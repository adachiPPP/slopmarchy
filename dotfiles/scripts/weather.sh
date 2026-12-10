#!/usr/bin/env sh
# Real weather lookup via Open-Meteo (no API key).
# Usage: sh weather.sh "Japan" "Tokyo"
# Prints: current conditions + 5-day forecast lines.
country="${1:-Japan}"
state="${2:-Tokyo}"

python3 - "$country" "$state" <<'PY'
import json, sys, urllib.parse, urllib.request

country, state = sys.argv[1], sys.argv[2]

def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "slopmarchy-weather/1.0"})
    with urllib.request.urlopen(req, timeout=8) as r:
        return json.load(r)

try:
    q = urllib.parse.urlencode({"name": state, "count": 10, "language": "en", "format": "json"})
    geo = get("https://geocoding-api.open-meteo.com/v1/search?" + q)
    results = geo.get("results") or []
    if not results:
        print("location not found")
        sys.exit(0)

    def score(r):
        rc = (r.get("country") or "").lower()
        cc = country.lower()
        return 0 if rc == cc else (1 if cc in rc or rc in cc else 2)

    best = min(results, key=score)
    lat, lon = best["latitude"], best["longitude"]
    place = "%s, %s" % (best.get("name", state), best.get("country", country))

    params = urllib.parse.urlencode({
        "latitude": lat, "longitude": lon,
        "current": "temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m",
        "daily": "temperature_2m_max,temperature_2m_min,weather_code",
        "timezone": "auto", "forecast_days": 5,
    })
    w = get("https://api.open-meteo.com/v1/forecast?" + params)
    cur = w.get("current", {})
    daily = w.get("daily", {})

    codes = {
        0: "Clear sky", 1: "Mainly clear", 2: "Partly cloudy", 3: "Overcast",
        45: "Fog", 48: "Depositing rime fog", 51: "Light drizzle", 53: "Drizzle",
        55: "Heavy drizzle", 61: "Light rain", 63: "Rain", 65: "Heavy rain",
        71: "Light snow", 73: "Snow", 75: "Heavy snow", 80: "Rain showers",
        81: "Heavy showers", 82: "Violent showers", 95: "Thunderstorm",
    }
    desc = codes.get(cur.get("weather_code"), "unknown")
    temp = cur.get("temperature_2m")
    wind = cur.get("wind_speed_10m")
    humid = cur.get("relative_humidity_2m")

    print("PLACE:" + place)
    print("NOW:%.1fC|%s|wind %.0f km/h|humidity %.0f%%" % (temp, desc, wind, humid))
    for i in range(len(daily.get("time", []))):
        d = daily["time"][i]
        lo = daily["temperature_2m_min"][i]
        hi = daily["temperature_2m_max"][i]
        dc = codes.get(daily["weather_code"][i], "unknown")
        print("DAY:%s|%.0f/%.0fC|%s" % (d, lo, hi, dc))
except Exception as e:
    print("weather unavailable: %s" % e)
PY
