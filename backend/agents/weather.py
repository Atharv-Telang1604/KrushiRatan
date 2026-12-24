"""Weather tool (Climate Kavach, basic): forecast for an Indian place + farm advice.

Data: Open-Meteo (free, no key). The advice is plain rules, not AI, so the same
forecast always gives the same advice.
"""
from __future__ import annotations

from typing import Callable

import requests

GEOCODE_URL = "https://geocoding-api.open-meteo.com/v1/search"
FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
DAILY = ["precipitation_sum", "precipitation_probability_max", "temperature_2m_max",
         "temperature_2m_min", "wind_speed_10m_max"]

# Thresholds for the advice rules.
RAIN_PROB = 60       # % chance of rain
RAIN_MM = 5          # mm in a day
WIND_KMH = 15        # spraying drifts above this
HOT_C = 38
COLD_C = 4

Fetch = Callable[[str, dict], dict]


def _http_get(url: str, params: dict) -> dict:
    r = requests.get(url, params=params, timeout=8)
    r.raise_for_status()
    return r.json()


def advice_for(days: list[dict]) -> list[str]:
    """Farm advice from a daily forecast. days[0] is today."""
    out: list[str] = []
    if not days:
        return out
    soon = days[:2]
    if any(d["rain_chance"] >= RAIN_PROB or d["rain_mm"] >= RAIN_MM for d in soon):
        out.append("Rain is likely today or tomorrow: do not spray (it will wash off) and hold back irrigation.")
    if any(d["wind_kmh"] > WIND_KMH for d in soon):
        out.append(f"Wind above {WIND_KMH} km/h: spray drifts. Spray only early morning when it is calm.")
    if any(d["max_c"] >= HOT_C for d in days):
        out.append(f"Heat of {HOT_C}°C or more: irrigate in the evening and avoid spraying in the afternoon.")
    if any(d["min_c"] <= COLD_C for d in days):
        out.append("Very cold nights: frost risk. Light irrigation in the evening helps protect crops.")
    if not out:
        out.append("Weather is suitable for spraying and field work in the next two days.")
    return out


def forecast(place: str, fetch: Fetch = _http_get) -> dict:
    """Return {ok, data, source} for a village, town or district in India."""
    place = (place or "").strip()[:80]
    if not place:
        return {"ok": False, "error": "no place given"}
    try:
        geo = fetch(GEOCODE_URL, {"name": place, "count": 1, "countryCode": "IN", "language": "en"})
        hits = geo.get("results") or []
        if not hits:
            return {"ok": False, "error": f"place not found in India: {place}"}
        g = hits[0]
        wx = fetch(FORECAST_URL, {"latitude": g["latitude"], "longitude": g["longitude"], "daily": ",".join(DAILY),
                                  "timezone": "Asia/Kolkata", "forecast_days": 4})
    except (requests.RequestException, ValueError, KeyError) as e:
        return {"ok": False, "error": f"weather service unavailable ({type(e).__name__})"}
    d = wx.get("daily") or {}
    days = []
    for i, date in enumerate(d.get("time", [])):
        days.append({
            "date": date,
            "rain_mm": d["precipitation_sum"][i] or 0,
            "rain_chance": d["precipitation_probability_max"][i] or 0,
            "max_c": d["temperature_2m_max"][i],
            "min_c": d["temperature_2m_min"][i],
            "wind_kmh": d["wind_speed_10m_max"][i] or 0,
        })
    where = ", ".join(x for x in [g.get("name"), g.get("admin2"), g.get("admin1")] if x)
    return {"ok": True, "source": "Open-Meteo", "data": {"place": where, "days": days, "advice": advice_for(days)}}
