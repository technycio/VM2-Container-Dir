#!/usr/bin/env python3
"""
Fetches and displays today's sunset time for each major US time zone
using the free sunrise-sunset.org API.

Usage:
    python3 sunset.py
"""

import json
import sys
import urllib.request
import urllib.error
from datetime import datetime, timezone
from zoneinfo import ZoneInfo

# Representative cities for each US time zone (contiguous)
ZONES = [
    {
        "label": "Eastern",
        "city": "New York",
        "tz": "America/New_York",
        "lat": 40.7128,
        "lng": -74.0060,
    },
    {
        "label": "Central",
        "city": "Chicago",
        "tz": "America/Chicago",
        "lat": 41.8781,
        "lng": -87.6298,
    },
    {
        "label": "Mountain",
        "city": "Denver",
        "tz": "America/Denver",
        "lat": 39.7392,
        "lng": -104.9903,
    },
    {
        "label": "Pacific",
        "city": "Los Angeles",
        "tz": "America/Los_Angeles",
        "lat": 34.0522,
        "lng": -118.2437,
    },
]

API_URL = "https://api.sunrise-sunset.org/json"


def fetch_sunset(lat: float, lng: float) -> datetime:
    """Fetch the sunset time (UTC) for a given latitude/longitude today."""
    url = f"{API_URL}?lat={lat}&lng={lng}&date=today&formatted=0"
    req = urllib.request.Request(url, headers={"User-Agent": "sunset-cli/1.0"})

    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode())
    except urllib.error.URLError as e:
        raise RuntimeError(f"Network error: {e}") from e
    except json.JSONDecodeError as e:
        raise RuntimeError(f"Invalid API response: {e}") from e

    if data.get("status") != "OK":
        raise RuntimeError(f"API returned status: {data.get('status')}")

    sunset_str = data["results"]["sunset"]
    # The API returns ISO 8601 with +00:00 suffix
    return datetime.fromisoformat(sunset_str)


def format_time(dt: datetime) -> str:
    """Format a datetime as '6:02 PM EST'."""
    time_part = dt.strftime("%-I:%M %p")
    tz_abbr = dt.strftime("%Z")
    return f"{time_part} {tz_abbr}"


def main() -> None:
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    print(f"\n  US Sunset Times — {today}")
    print("  " + "─" * 45)
    print(f"  {'Time Zone':<12} {'City':<16} {'Sunset':>14}")
    print("  " + "─" * 45)

    errors = []

    for zone in ZONES:
        try:
            sunset_utc = fetch_sunset(zone["lat"], zone["lng"])
            local_tz = ZoneInfo(zone["tz"])
            sunset_local = sunset_utc.astimezone(local_tz)
            sunset_str = format_time(sunset_local)
            print(f"  {zone['label']:<12} {zone['city']:<16} {sunset_str:>14}")
        except RuntimeError as e:
            errors.append((zone["label"], str(e)))
            print(f"  {zone['label']:<12} {zone['city']:<16} {'ERROR':>14}")

    print("  " + "─" * 45)

    if errors:
        print("\n  Errors:")
        for label, msg in errors:
            print(f"    {label}: {msg}")
        print()
        sys.exit(1)

    print()


if __name__ == "__main__":
    main()
