#!/usr/bin/env python3
"""Print Claude usage limits as JSON. Reads the token Claude Code already stores; never refreshes it."""
import json, os, sys, urllib.request, urllib.error

path = os.path.expanduser("~/.claude/.credentials.json")
try:
    token = json.load(open(path))["claudeAiOauth"]["accessToken"]
    req = urllib.request.Request(
        "https://api.anthropic.com/api/oauth/usage",
        headers={"Authorization": "Bearer " + token, "anthropic-beta": "oauth-2025-04-20"},
    )
    d = json.load(urllib.request.urlopen(req, timeout=15))
    out = {k: d.get(k) for k in ("five_hour", "seven_day")}
except urllib.error.HTTPError as e:
    out = {"error": "HTTP %d%s" % (e.code, " (start Claude Code to refresh login)" if e.code == 401 else "")}
except Exception as e:
    out = {"error": str(e)}
print(json.dumps(out))
