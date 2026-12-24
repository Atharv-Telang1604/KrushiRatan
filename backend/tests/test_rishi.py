"""Tests for the Rishi agent and the weather tool. No network: Claude and Open-Meteo are faked."""
import json
import sys
from pathlib import Path
from types import SimpleNamespace

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import anthropic  # noqa: E402
import httpx2  # noqa: E402
import pytest  # noqa: E402
import requests  # noqa: E402

from agents import weather  # noqa: E402
from agents.rishi import MODEL, Rishi  # noqa: E402
from app import create_app, load_model  # noqa: E402
from limits import RishiLimits  # noqa: E402

KB = load_model()


# ---------- fakes ----------

def day(rain_mm=0, chance=0, max_c=30, min_c=18, wind=5):
    return {"date": "2026-12-24", "rain_mm": rain_mm, "rain_chance": chance, "max_c": max_c, "min_c": min_c,
            "wind_kmh": wind}


def fake_fetch(geo_results=None, fail=False):
    calls = []

    def fetch(url, params):
        calls.append((url, params))
        if fail:
            raise requests.ConnectionError("down")
        if url == weather.GEOCODE_URL:
            return {"results": geo_results if geo_results is not None else [
                {"name": "Nashik", "admin2": "Nashik", "admin1": "Maharashtra", "latitude": 20.0, "longitude": 73.8}]}
        return {"daily": {"time": ["2026-12-24", "2026-12-25"], "precipitation_sum": [0, 12],
                          "precipitation_probability_max": [10, 80], "temperature_2m_max": [31, 29],
                          "temperature_2m_min": [16, 17], "wind_speed_10m_max": [8, 9]}}
    fetch.calls = calls
    return fetch


def text_message(text, stop_reason="end_turn"):
    return SimpleNamespace(stop_reason=stop_reason, content=[SimpleNamespace(type="text", text=text)])


class FakeClaude:
    """Stands in for anthropic.Anthropic(). `script(tools, kwargs)` plays the model's tool calls."""

    def __init__(self, script=None, error=None):
        self.kwargs = None
        self.tool_outputs = []
        outer = self

        class Runner:
            def __init__(self, kw):
                self.kw = kw

            def until_done(self):
                if error:
                    raise error
                tools = {t.name: t for t in self.kw["tools"]}

                def call(name, **inp):
                    out = json.loads(tools[name].call(inp))
                    outer.tool_outputs.append((name, out))
                    return out
                return script(call, self.kw)

        def tool_runner(**kw):
            outer.kwargs = kw
            return Runner(kw)

        self.beta = SimpleNamespace(messages=SimpleNamespace(tool_runner=tool_runner))


def aphid_script(call, kw):
    hits = call("search_practices", question="mava on chilli")
    best = hits["data"][0]["id"]
    call("get_practice", practice_id=best)
    call("get_weather", place="Nashik")
    return text_message("मिरचीवरील माव्यासाठी निमास्त्र फवारा. स्रोत: Kavach-Mantra Granth.")


# ---------- weather rules ----------

def test_advice_rain_blocks_spraying():
    adv = weather.advice_for([day(), day(rain_mm=12, chance=80)])
    assert any("do not spray" in a for a in adv)


def test_advice_wind_heat_cold_and_clear():
    assert any("Wind" in a for a in weather.advice_for([day(wind=22)]))
    assert any("Heat" in a for a in weather.advice_for([day(max_c=41)]))
    assert any("frost" in a for a in weather.advice_for([day(min_c=2)]))
    assert weather.advice_for([day(), day()]) == ["Weather is suitable for spraying and field work in the next two days."]


def test_forecast_parses_open_meteo():
    fetch = fake_fetch()
    res = weather.forecast("Nashik", fetch=fetch)
    assert res["ok"] and res["source"] == "Open-Meteo"
    assert res["data"]["place"] == "Nashik, Nashik, Maharashtra"
    assert res["data"]["days"][1]["rain_mm"] == 12
    assert any("do not spray" in a for a in res["data"]["advice"])
    assert fetch.calls[0][1]["countryCode"] == "IN"


def test_forecast_unknown_place_and_outage():
    assert weather.forecast("Atlantis", fetch=fake_fetch(geo_results=[]))["ok"] is False
    assert weather.forecast("Nashik", fetch=fake_fetch(fail=True))["ok"] is False
    assert weather.forecast("  ")["ok"] is False


# ---------- Rishi ----------

def test_rishi_uses_tools_and_answers_in_language():
    claude = FakeClaude(aphid_script)
    res = Rishi(KB, client=claude, forecast=lambda p: weather.forecast(p, fetch=fake_fetch())).ask(
        "मिरचीवर मावा आला आहे", "mr", {"district": "Nashik", "crop": "chilli"})
    assert res["mode"] == "rishi" and res["found"]
    assert res["answer"].startswith("मिरचीवरील")
    assert [t["tool"] for t in res["tools_used"]] == ["search_practices", "get_practice", "get_weather"]
    cited = claude.tool_outputs[1][1]["data"]["id"]
    assert res["best_id"] == cited and res["results"][0]["id"] == cited
    assert res["category"] == "pest"
    # The request itself
    kw = claude.kwargs
    assert kw["model"] == MODEL and kw["fallbacks"] == "default"
    assert "server-side-fallback-2026-07-01" in kw["betas"]
    assert "Answer only from what the tools return" in kw["system"]
    user = kw["messages"][0]["content"]
    assert "Marathi" in user and "Nashik" in user and "chilli" in user


def test_search_tool_finds_aphid_remedies():
    claude = FakeClaude(aphid_script)
    Rishi(KB, client=claude, forecast=lambda p: {"ok": False}).ask("aphids", "en")
    names = [d["name"] for d in claude.tool_outputs[0][1]["data"]]
    assert any(n in ("Neemastra", "Dashparni Ark (Extract)") for n in names)


def test_tools_report_missing_data():
    def script(call, kw):
        assert call("search_practices", question="qqqq zzzz")["ok"] is False
        assert call("get_practice", practice_id="NOPE")["ok"] is False
        return text_message("I could not find this in the granths. Call the Kisan Call Centre 1800-180-1551.")
    res = Rishi(KB, client=FakeClaude(script)).ask("qqqq zzzz")
    assert res["mode"] == "rishi" and "1800-180-1551" in res["answer"]


def test_hidden_practice_is_not_reachable():
    hidden = [r for r in KB.records if not r.get("visible", True)]
    assert hidden, "expected the hidden Bhumi Geeta row"
    def script(call, kw):
        for r in hidden:
            assert call("get_practice", practice_id=r["id"])["ok"] is False
        return text_message("ok")
    Rishi(KB, client=FakeClaude(script)).ask("soil test")


def test_profile_is_trimmed_and_unknown_fields_dropped():
    claude = FakeClaude(lambda call, kw: text_message("ok"))
    Rishi(KB, client=claude).ask("aphids", "en", {"district": "x" * 500, "password": "secret"})
    user = claude.kwargs["messages"][0]["content"]
    assert "x" * 61 not in user and "secret" not in user


@pytest.mark.parametrize("error, reason", [
    (anthropic.APIConnectionError(request=httpx2.Request("POST", "https://api.anthropic.com")), "offline"),
    (anthropic.AnthropicError("server error"), "unavailable"),
    (TypeError('"Could not resolve authentication method. Expected one of api_key"'), "no_credentials"),
])
def test_falls_back_to_search_model(error, reason):
    res = Rishi(KB, client=FakeClaude(error=error)).ask("aphids on chilli")
    assert res["mode"] == "basic" and res["rishi_unavailable"] == reason
    assert res["found"] and res["answer"]


def test_refusal_falls_back():
    res = Rishi(KB, client=FakeClaude(lambda call, kw: text_message("", stop_reason="refusal"))).ask("aphids")
    assert res["mode"] == "basic" and res["rishi_unavailable"] == "empty"


# ---------- Flask endpoint ----------

def test_api_rishi_endpoint():
    app = create_app(anthropic_client=FakeClaude(aphid_script),
                     forecast=lambda p: weather.forecast(p, fetch=fake_fetch())).test_client()
    r = app.post("/api/rishi", json={"question": "mava on chilli", "lang": "mr", "profile": {"district": "Nashik"}})
    assert r.status_code == 200
    body = r.json
    assert body["mode"] == "rishi" and body["lang"] == "mr" and "1800-180-1551" in body["note"]
    assert app.post("/api/rishi", json={}).status_code == 400
    r = app.post("/api/rishi", json={"question": "aphids", "lang": "xx", "profile": "bad"})
    assert r.status_code == 200 and r.json["lang"] == "en"


def test_other_type_errors_are_not_hidden():
    with pytest.raises(TypeError):
        Rishi(KB, client=FakeClaude(error=TypeError("bug in a tool"))).ask("aphids")


def test_limits_per_ip_and_per_day():
    now = [1_800_000_000.0]
    lim = RishiLimits(per_ip_per_hour=2, per_day=3, clock=lambda: now[0])
    assert lim.allow("a") is None and lim.allow("a") is None
    assert lim.allow("a") == "ip_limit"
    assert lim.allow("b") is None
    assert lim.allow("c") == "daily_limit"
    now[0] += 86400
    assert lim.allow("a") is None


def test_api_rishi_over_limit_uses_search_model():
    claude = FakeClaude(aphid_script)
    app = create_app(anthropic_client=claude, forecast=lambda p: {"ok": False},
                     limits=RishiLimits(per_ip_per_hour=1)).test_client()
    hdr = {"X-Forwarded-For": "10.0.0.7, 172.16.0.1"}
    assert app.post("/api/rishi", json={"question": "mava on chilli"}, headers=hdr).json["mode"] == "rishi"
    r = app.post("/api/rishi", json={"question": "aphids on chilli"}, headers=hdr).json
    assert r["mode"] == "basic" and r["rishi_unavailable"] == "ip_limit" and r["found"]
    assert app.get("/api/health").json["rishi"] is True
