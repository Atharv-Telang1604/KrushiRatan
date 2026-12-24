import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import pytest  # noqa: E402

from app import create_app  # noqa: E402


@pytest.fixture()
def client():
    return create_app().test_client()


def test_health(client):
    r = client.get("/api/health")
    assert r.status_code == 200 and r.json["practices"] == 125


def test_hidden_row_not_served(client):
    names = [p["name"] for p in client.get("/api/practices").json]
    assert "Diagnostic Ritualistic Observation" not in names


def test_search_and_detail(client):
    rows = client.get("/api/practices?q=aphids").json
    assert rows and rows[0]["name"] in ("Neemastra", "Dashparni Ark (Extract)")
    d = client.get(f"/api/practices/{rows[0]['id']}").json
    assert d["sections"] and d["review_status"] == "pending_agronomist_review"


def test_category_filter(client):
    rows = client.get("/api/practices?category=soil_test").json
    assert len(rows) == 29 and all(r["category"] == "soil_test" for r in rows)


def test_ask_marathi(client):
    r = client.post("/api/ask", json={"question": "मिरचीवर मावा आला आहे", "lang": "mr"}).json
    assert r["found"] and r["category"] == "pest"
    assert r["results"][0]["name"] in ("Neemastra", "Dashparni Ark (Extract)")


def test_ask_unknown(client):
    r = client.post("/api/ask", json={"question": "qqq zzz"}).json
    assert r["found"] is False


def test_ask_requires_question(client):
    assert client.post("/api/ask", json={}).status_code == 400


def test_problems(client):
    probs = {p["problem"] for p in client.get("/api/problems").json}
    assert {"Aphids", "Stem Borer", "Powdery Mildew", "Nematodes"} <= probs


def test_404(client):
    assert client.get("/api/practices/NOPE").status_code == 404


def test_ids_unique():
    import json
    kb = json.loads((Path(__file__).resolve().parents[1] / "data" / "kb.json").read_text(encoding="utf-8"))
    ids = [r["id"] for r in kb]
    assert len(ids) == len(set(ids))
