"""Krushi Ratan API (Flask).

  python app.py                 # http://localhost:5000
  gunicorn -w 2 -b 0.0.0.0:5000 app:app

Endpoints
  GET  /api/health
  GET  /api/stats                         counts per dataset/category + model metrics
  GET  /api/categories
  GET  /api/practices?q=&category=&dataset=&limit=
  GET  /api/practices/<id>
  GET  /api/problems                      pests and diseases with their remedies (Kavach-Mantra Granth)
  GET  /api/soil-tests                    soil testing methods (Bhumi Geeta)
  POST /api/ask      {"question": "...", "lang": "en|mr|hi"}   search model only (fast, no AI)
  POST /api/rishi    {"question", "lang", "profile": {"district", "crop"}}   Rishi agent; falls back to /api/ask
"""
from __future__ import annotations

import json
import os
from collections import Counter
from pathlib import Path

import joblib
from flask import Flask, abort, jsonify, request
from flask_cors import CORS

from agents import weather
from agents.rishi import KCC, Rishi
from krushi_model import CATEGORIES, KrushiSearch
from limits import RishiLimits

HERE = Path(__file__).resolve().parent
MODEL_PATH = HERE / "model" / "krushi_search.joblib"
KB_PATH = HERE / "data" / "kb.json"
METRICS_PATH = HERE / "model" / "metrics.json"

MAX_QUESTION = 500


def load_model() -> KrushiSearch:
    if MODEL_PATH.exists():
        return joblib.load(MODEL_PATH)
    # No trained file yet (fresh checkout): train in memory from the knowledge base.
    return KrushiSearch(json.loads(KB_PATH.read_text(encoding="utf-8")))


def public(r: dict, full: bool = False) -> dict:
    keys = ["id", "name", "aka", "category", "dataset", "dataset_name", "origin", "summary",
            "problem", "problem_type", "urgency", "deficiency", "elements", "review_status"]
    out = {k: r[k] for k in keys if r.get(k)}
    out["category_label"] = CATEGORIES.get(r["category"], r["category"])
    out["has_safety_note"] = bool(r.get("safety"))
    if full:
        out.update(sections=r["sections"], safety=r.get("safety", []), sources=r.get("sources", ""))
    return out


NOTE = ("Answers come from the Krushi Ratan datasets and are pending agronomist review. "
        f"For urgent crop problems call the {KCC}.")


def rishi_configured() -> bool:
    """Whether this server has Anthropic credentials (for /api/health; the SDK reads them itself)."""
    keys = ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_PROFILE", "ANTHROPIC_FEDERATION_RULE_ID")
    return any(os.environ.get(k) for k in keys) or (Path.home() / ".config" / "anthropic").exists()


def client_ip() -> str:
    # Behind Render's (or any) proxy the farmer's address is the first X-Forwarded-For entry.
    fwd = request.headers.get("X-Forwarded-For", "")
    return fwd.split(",")[0].strip() or request.remote_addr or "?"


def create_app(anthropic_client=None, forecast=weather.forecast, limits: RishiLimits | None = None) -> Flask:
    """anthropic_client and forecast can be swapped out in tests."""
    app = Flask(__name__)
    app.json.ensure_ascii = False
    CORS(app, resources={r"/api/*": {"origins": os.environ.get("CORS_ORIGINS", "*").split(",")}})

    model = load_model()
    by_id = {r["id"]: r for r in model.visible}
    rishi = Rishi(model, client=anthropic_client, forecast=forecast)
    limits = limits or RishiLimits(per_ip_per_hour=int(os.environ.get("RISHI_PER_IP_PER_HOUR", 20)),
                                   per_day=int(os.environ.get("RISHI_PER_DAY", 500)))
    metrics = json.loads(METRICS_PATH.read_text(encoding="utf-8")) if METRICS_PATH.exists() else {}

    @app.get("/api/health")
    def health():
        return {"ok": True, "practices": len(model.visible),
                "rishi": anthropic_client is not None or rishi_configured()}

    @app.get("/api/stats")
    def stats():
        return {
            "practices": len(model.visible),
            "by_dataset": Counter(r["dataset_name"] for r in model.visible),
            "by_category": Counter(r["category"] for r in model.visible),
            "model": {k: v for k, v in metrics.items() if k != "farmer_misses"},
        }

    @app.get("/api/categories")
    def categories():
        counts = Counter(r["category"] for r in model.visible)
        return jsonify([{"id": c, "label": l, "count": counts.get(c, 0)} for c, l in CATEGORIES.items()])

    @app.get("/api/practices")
    def practices():
        q = (request.args.get("q") or "").strip()[:MAX_QUESTION]
        category = request.args.get("category") or None
        dataset = request.args.get("dataset") or None
        try:
            limit = max(1, min(200, int(request.args.get("limit", 200))))
        except ValueError:
            abort(400, "limit must be a number")
        if q:
            rows = [r for r, _ in model.search(q, top=200, category=category)]
        else:
            rows = [r for r in model.visible if not category or r["category"] == category]
        if dataset:
            rows = [r for r in rows if r["dataset"] == dataset]
        return jsonify([public(r) for r in rows[:limit]])

    @app.get("/api/practices/<pid>")
    def practice(pid: str):
        r = by_id.get(pid)
        if not r:
            abort(404, "practice not found")
        return public(r, full=True)

    @app.get("/api/problems")
    def problems():
        groups: dict[str, dict] = {}
        for r in model.visible:
            if r["dataset"] != "kavach":
                continue
            g = groups.setdefault(r["problem"], {"problem": r["problem"], "type": r["problem_type"], "remedies": []})
            g["remedies"].append(public(r))
        return jsonify(list(groups.values()))

    @app.get("/api/soil-tests")
    def soil_tests():
        return jsonify([public(r) for r in model.visible if r["category"] == "soil_test"])

    @app.post("/api/ask")
    def ask():
        body = request.get_json(silent=True) or {}
        q = str(body.get("question", "")).strip()
        if not q:
            abort(400, "question is required")
        res = model.answer(q[:MAX_QUESTION])
        res["question"] = q[:MAX_QUESTION]
        res["lang"] = body.get("lang", "en")
        res["note"] = NOTE
        return res

    @app.post("/api/rishi")
    def ask_rishi():
        body = request.get_json(silent=True) or {}
        q = str(body.get("question", "")).strip()
        if not q:
            abort(400, "question is required")
        lang = body.get("lang") if body.get("lang") in ("en", "mr", "hi") else "en"
        profile = body.get("profile") if isinstance(body.get("profile"), dict) else {}
        refused = limits.allow(client_ip())
        if refused:
            res = model.answer(q[:MAX_QUESTION])
            res.update(mode="basic", rishi_unavailable=refused)
        else:
            res = rishi.ask(q[:MAX_QUESTION], lang, profile)
        res.update(question=q[:MAX_QUESTION], lang=lang, note=NOTE)
        return res

    @app.errorhandler(400)
    @app.errorhandler(404)
    def err(e):
        return {"error": e.description}, e.code

    return app


app = create_app()

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 5000)), debug=False)
