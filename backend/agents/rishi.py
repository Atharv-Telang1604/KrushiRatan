"""Rishi: the main Krushi Ratan agent.

Rishi is the only part that talks to the farmer. It decides which tools to call
(granth search, practice details, weather), then writes a short answer in the
farmer's language from what the tools returned. Tools return data, never answers.

Needs Anthropic credentials on the server (`ant auth login`, or ANTHROPIC_API_KEY).
Without them, or if the API fails, `ask()` falls back to the trained search model's
answer, so the app keeps working.
"""
from __future__ import annotations

import json
import logging
from typing import Callable

import anthropic
from anthropic import beta_tool

from agents import weather as weather_tool
from krushi_model import CATEGORIES

log = logging.getLogger("rishi")

MODEL = "claude-opus-5-6"
MAX_TOOL_ROUNDS = 6
LANG_NAMES = {"en": "English", "mr": "Marathi (मराठी)", "hi": "Hindi (हिंदी)"}
KCC = "Kisan Call Centre 1800-180-1551 (free)"

SYSTEM = f"""You are Rishi, the farming advisor in the Krushi Ratan app. Farmers in India ask you about \
pests, crop diseases, soil, fertility and water, often by voice.

How to answer:
- Always call search_practices first for a crop or soil problem. Use get_practice for the full steps of the \
practice you will recommend. Call get_weather when the farmer gives a place and the advice involves spraying, \
irrigation or sowing, and fit your advice to the forecast.
- Answer only from what the tools return. Do not add remedies, doses or facts from your own knowledge. If the \
tools find nothing that fits, say so plainly and suggest the {KCC} or the local Krishi Vigyan Kendra.
- Name the granth each remedy comes from.
- If a practice has a safety note, always tell the farmer.
- Never give chemical pesticide or fertiliser doses beyond what the practice itself says.
- If you are not sure what the problem is (for example the symptoms fit more than one pest), say what you \
think it is and ask one short question, or suggest showing the crop to an expert.
- These practices have not yet been checked by an agronomist: suggest trying a remedy on a small patch first.

How to write:
- Reply in the farmer's language. Keep practice names as written in the granth, with a short translation.
- Short, simple spoken sentences: the answer may be read aloud. No tables, no markdown headings, no links.
- At most about 120 words: what it is, what to do (steps), when to do it, safety.
"""


class Rishi:
    def __init__(self, search_model, client: anthropic.Anthropic | None = None, model: str = MODEL,
                 forecast: Callable[[str], dict] = weather_tool.forecast):
        self.kb = search_model
        self.by_id = {r["id"]: r for r in search_model.visible}
        self.model = model
        self.forecast = forecast
        self._client = client

    @property
    def client(self) -> anthropic.Anthropic:
        if self._client is None:
            self._client = anthropic.Anthropic()
        return self._client

    # Tools. Each returns JSON with the same shape: {ok, data | error, source}.
    def _tools(self, used: list[dict], cited: list[str]):
        kb, by_id, forecast = self.kb, self.by_id, self.forecast

        @beta_tool
        def search_practices(question: str) -> str:
            """Search the Krushi Ratan granths for practices matching a farmer's problem. Returns up to 5 \
practices with id, name, granth, topic, problem and a short summary, best first, with a match score.

            Args:
                question: The problem in English, Marathi or Hindi, e.g. "aphids on chilli".
            """
            hits = kb.search(question[:500], top=5)
            used.append({"tool": "search_practices", "input": question})
            data = [{"id": r["id"], "name": r["name"], "granth": r["dataset_name"], "topic": r["category"],
                     "problem": r.get("problem"), "summary": r["summary"], "has_safety_note": bool(r.get("safety")),
                     "score": round(float(s), 3)} for r, s in hits if s > 0.03]
            if not data:
                return json.dumps({"ok": False, "error": "no matching practice in the granths"})
            return json.dumps({"ok": True, "source": "Krushi Ratan granths", "data": data}, ensure_ascii=False)

        @beta_tool
        def get_practice(practice_id: str) -> str:
            """Full details of one practice: all steps, how to apply, safety notes and sources.

            Args:
                practice_id: The id from search_practices, e.g. "KM03".
            """
            used.append({"tool": "get_practice", "input": practice_id})
            r = by_id.get(practice_id.strip())
            if not r:
                return json.dumps({"ok": False, "error": f"unknown practice id {practice_id}"})
            if r["id"] not in cited:
                cited.append(r["id"])
            data = {"id": r["id"], "name": r["name"], "aka": r.get("aka"), "granth": r["dataset_name"],
                    "origin": r.get("origin"), "sections": r["sections"], "safety": r.get("safety", []),
                    "review_status": r.get("review_status")}
            return json.dumps({"ok": True, "source": r["dataset_name"], "data": data}, ensure_ascii=False)

        @beta_tool
        def get_weather(place: str) -> str:
            """Weather for the next 4 days in a village, town or district in India, with spraying and \
irrigation advice.

            Args:
                place: Place name, e.g. "Nashik" or "Baramati".
            """
            used.append({"tool": "get_weather", "input": place})
            return json.dumps(forecast(place), ensure_ascii=False)

        return [search_practices, get_practice, get_weather]

    def ask(self, question: str, lang: str = "en", profile: dict | None = None) -> dict:
        """Answer a farmer's question. Returns the same shape as /api/ask plus mode and tools_used."""
        question = question.strip()[:500]
        used: list[dict] = []
        cited: list[str] = []
        try:
            text = self._run(question, lang, profile or {}, used, cited)
        except anthropic.AuthenticationError:
            log.warning("Rishi: no valid Anthropic credentials; using the search model")
            return self._fallback(question, "no_credentials")
        except anthropic.RateLimitError:
            return self._fallback(question, "busy")
        except anthropic.APIStatusError as e:
            log.warning("Rishi: API error %s", e.status_code)
            return self._fallback(question, "api_error")
        except anthropic.APIConnectionError:
            return self._fallback(question, "offline")
        except anthropic.AnthropicError as e:
            log.warning("Rishi unavailable: %s", e)
            return self._fallback(question, "unavailable")
        except TypeError as e:
            # The SDK raises TypeError when no credentials are configured at all.
            if "authentication method" not in str(e):
                raise
            log.warning("Rishi: no Anthropic credentials on this server; using the search model")
            return self._fallback(question, "no_credentials")
        if not text:
            return self._fallback(question, "empty")

        category, confidence = self.kb.classify(question)
        searched = [r for r, s in self.kb.search(question, top=4) if s > 0.03]
        ids = cited + [r["id"] for r in searched if r["id"] not in cited]
        results = [_brief(self.by_id[i]) for i in ids[:4]]
        return {"found": True, "mode": "rishi", "answer": text, "category": category,
                "category_label": CATEGORIES.get(category, category),
                "confidence": round(confidence, 3), "results": results,
                "best_id": results[0]["id"] if results else None, "tools_used": used}

    def _run(self, question: str, lang: str, profile: dict, used: list, cited: list) -> str:
        about = {"language": LANG_NAMES.get(lang, "English")}
        for k in ("district", "village", "crop"):
            v = str(profile.get(k, "")).strip()[:60]
            if v:
                about[k] = v
        user = "Farmer: " + json.dumps(about, ensure_ascii=False) + "\n\nQuestion: " + question
        runner = self.client.beta.messages.tool_runner(
            model=self.model,
            max_tokens=16000,
            max_iterations=MAX_TOOL_ROUNDS,
            output_config={"effort": "low"},
            betas=["server-side-fallback-2026-07-01"],
            fallbacks="default",
            system=SYSTEM,
            tools=self._tools(used, cited),
            messages=[{"role": "user", "content": user}],
        )
        final = runner.until_done()
        if final.stop_reason == "refusal":
            log.info("Rishi: request declined")
            return ""
        return "".join(b.text for b in final.content if b.type == "text").strip()

    def _fallback(self, question: str, reason: str) -> dict:
        res = self.kb.answer(question)
        res["mode"] = "basic"
        res["rishi_unavailable"] = reason
        return res


def _brief(r: dict) -> dict:
    return {"id": r["id"], "name": r["name"], "category": r["category"], "dataset": r["dataset"],
            "dataset_name": r["dataset_name"], "summary": r["summary"]}
