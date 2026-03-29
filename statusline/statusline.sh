#!/usr/bin/env bash
# Claude Code statusline for macOS/Linux
# Displays: project dir | ctx tokens | ZenMux 5h quota | ZenMux 7d quota

# Load .env for non-interactive shells (macOS doesn't expose .zshrc vars to subprocesses)
[ -f ~/.claude/.env ] && set -a && . ~/.claude/.env && set +a

# Read stdin and pass to Python via env var (avoids multiple python3 processes)
export _STATUSLINE_CTX
_STATUSLINE_CTX=$(cat)

python3 << 'PYEOF'
import json, os, datetime, ssl, urllib.request, urllib.error, subprocess
from datetime import timezone

CACHE_FILE = os.path.expanduser("~/.claude/statusline-zenmux-cache.json")
CACHE_TTL  = 30  # seconds
api_key    = os.environ.get("ZENMUX_MANAGEMENT_API_KEY", "")

# --- Parse stdin context ---
try:
    ctx = json.loads(os.environ.get("_STATUSLINE_CTX", "{}"))
except Exception:
    ctx = {}

cwd      = (ctx.get("workspace") or {}).get("current_dir") or ctx.get("cwd") or ""
dir_name = os.path.basename(cwd) if cwd else "unknown"

# --- Git branch ---
def get_git_branch(cwd):
    try:
        result = subprocess.run(
            ["git", "rev-parse", "--abbrev-ref", "HEAD"],
            cwd=cwd or None,
            capture_output=True, text=True, timeout=2,
        )
        branch = result.stdout.strip()
        if branch and branch != "HEAD":
            return branch
        # detached HEAD: show short commit hash
        result2 = subprocess.run(
            ["git", "rev-parse", "--short", "HEAD"],
            cwd=cwd or None,
            capture_output=True, text=True, timeout=2,
        )
        h = result2.stdout.strip()
        return h if h else None
    except Exception:
        return None

branch = get_git_branch(cwd)
dir_label = f"{dir_name} ({branch})" if branch else dir_name

cw    = ctx.get("context_window") or {}
usage = cw.get("current_usage") or {}
total = sum(float(usage.get(k) or 0) for k in [
    "input_tokens", "output_tokens",
    "cache_creation_input_tokens", "cache_read_input_tokens",
])
if total <= 0:
    total = float(cw.get("total_input_tokens") or 0) + float(cw.get("total_output_tokens") or 0)
ctx_text = f"{total / 1000:.0f}K" if total >= 1000 else str(int(total))

# --- Cache helpers ---
def read_cache(allow_stale=False):
    try:
        with open(CACHE_FILE) as f:
            d = json.load(f)
        ts  = datetime.datetime.fromisoformat(d["timestamp"].replace("Z", "+00:00"))
        age = (datetime.datetime.now(timezone.utc) - ts).total_seconds()
        if age < CACHE_TTL or allow_stale:
            return d.get("data")
    except Exception:
        pass
    return None

def write_cache(data):
    try:
        with open(CACHE_FILE, "w") as f:
            json.dump({"timestamp": datetime.datetime.now(timezone.utc).isoformat() + "Z", "data": data}, f)
    except Exception:
        pass

# --- ZenMux quota (optional) ---
def fetch_subscription(api_key):
    url = "https://zenmux.ai/api/v1/management/subscription/detail"
    headers = {"Authorization": f"Bearer {api_key}"}
    req = urllib.request.Request(url, headers=headers)
    try:
        resp = urllib.request.urlopen(req, timeout=5)
    except urllib.error.URLError:
        resp = urllib.request.urlopen(req, timeout=5, context=ssl._create_unverified_context())
    d = json.loads(resp.read().decode())
    if d.get("success") and d.get("data"):
        return d["data"]
    return None

subscription = read_cache()
if subscription is None and api_key:
    try:
        subscription = fetch_subscription(api_key)
        if subscription:
            write_cache(subscription)
    except Exception:
        pass
    if subscription is None:
        subscription = read_cache(allow_stale=True)

def fmt_pct(used, max_val):
    try:
        m = float(max_val or 0)
        return f"{float(used or 0) / m * 100:.0f}%" if m > 0 else "--"
    except Exception:
        return "--"

def fmt_time(val, fmt):
    try:
        t = datetime.datetime.fromisoformat(str(val).replace("Z", "+00:00")).astimezone()
        return t.strftime(fmt)
    except Exception:
        return "--"

q5_text = q5_reset = q7_text = q7_reset = "--"
if subscription:
    q5       = subscription.get("quota_5_hour") or {}
    q7       = subscription.get("quota_7_day")  or {}
    q5_text  = fmt_pct(q5.get("used_flows"), q5.get("max_flows"))
    q5_reset = fmt_time(q5.get("resets_at"), "%H:%M")
    q7_text  = fmt_pct(q7.get("used_flows"), q7.get("max_flows"))
    q7_reset = fmt_time(q7.get("resets_at"), "%m-%d %H:%M")

print(f"{dir_label} | ctx {ctx_text} | 5h {q5_text} @{q5_reset} | 7d {q7_text} @{q7_reset}")
PYEOF
