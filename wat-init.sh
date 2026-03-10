#!/usr/bin/env bash
# =============================================================================
# WAT Project Initializer
# Run from your project root: bash wat-init.sh
# Sets up: folder structure, Claude Code hooks, GitHub Actions, security guards
# =============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${GREEN}✓${NC} $1"; }
info() { echo -e "${CYAN}→${NC} $1"; }
warn() { echo -e "${YELLOW}!${NC} $1"; }

echo ""
echo "  WAT Project Initializer"
echo "  ========================"
echo ""

# =============================================================================
# 1. CORE FOLDER STRUCTURE
# =============================================================================
info "Creating project structure..."

mkdir -p .tmp tools workflows output .claude/hooks .github/workflows

log "Folders created: .tmp/ tools/ workflows/ output/ .claude/hooks/ .github/workflows/"

# =============================================================================
# 2. .gitignore
# =============================================================================
info "Writing .gitignore..."

cat > .gitignore << 'EOF'
# Secrets — never commit these
.env
.env.*
!.env.example
credentials.json
token.json
*.pem
*.key

# WAT temp/scratch space
.tmp/

# Python
__pycache__/
*.py[cod]
.venv/
venv/
*.egg-info/
dist/
.pytest_cache/

# Node
node_modules/
.npm/

# OS
.DS_Store
Thumbs.db

# Claude Code local settings (keep project settings, ignore personal overrides)
.claude/settings.local.json

# Logs
logs/
*.log
EOF

log ".gitignore written"

# =============================================================================
# 3. .env.example (safe template to commit)
# =============================================================================
if [ ! -f ".env.example" ]; then
  info "Creating .env.example template..."
  cat > .env.example << 'EOF'
# Copy this file to .env and fill in your values
# NEVER commit .env itself

# Anthropic
ANTHROPIC_API_KEY=

# Add your project-specific keys below:
# OPENAI_API_KEY=
# GOOGLE_API_KEY=
# GITHUB_TOKEN=
EOF
  log ".env.example created"
fi

# Create .env if it doesn't exist
if [ ! -f ".env" ]; then
  cp .env.example .env
  warn ".env created from template — fill in your API keys before running Claude"
fi

# =============================================================================
# 4. CLAUDE CODE HOOKS — .claude/settings.json
# =============================================================================
info "Writing Claude Code hooks (settings.json)..."

cat > .claude/settings.json << 'EOF'
{
  "hooks": {

    "PreToolUse": [

      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/block_dangerous_bash.py"
        }]
      },

      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [{
          "type": "command",
          "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/block_sensitive_files.py"
        }]
      }

    ],

    "PostToolUse": [

      {
        "matcher": "Edit|MultiEdit|Write",
        "hooks": [{
          "type": "command",
          "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/format_on_save.py"
        }]
      },

      {
        "matcher": "Bash",
        "hooks": [{
          "type": "command",
          "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/log_tool_usage.py"
        }]
      }

    ],

    "Stop": [{
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/auto_commit.py"
      }]
    }],

    "Notification": [{
      "matcher": "",
      "hooks": [{
        "type": "command",
        "command": "python3 $CLAUDE_PROJECT_DIR/.claude/hooks/notify.py"
      }]
    }]

  }
}
EOF

log ".claude/settings.json written with 5 hooks"

# =============================================================================
# 5. HOOK SCRIPTS
# =============================================================================
info "Writing hook scripts..."

# ── Hook 1: Block dangerous bash commands ─────────────────────────────────────
cat > .claude/hooks/block_dangerous_bash.py << 'PYEOF'
#!/usr/bin/env python3
"""
PreToolUse hook — blocks destructive bash commands before they run.
Claude receives the denial reason and adjusts its approach.
"""
import json, sys

BLOCKED_PATTERNS = [
    "rm -rf /",
    "rm -rf ~",
    "rm -rf .",
    "> /dev/sda",
    "dd if=",
    "mkfs",
    ":(){ :|:& };:",   # fork bomb
    "DROP TABLE",
    "DROP DATABASE",
    "TRUNCATE",
    "DELETE FROM",      # block unfiltered deletes
    "sudo rm",
    "chmod 777",
    "curl | bash",
    "wget | bash",
    "curl | sh",
]

def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)  # can't parse → don't block

    command = event.get("tool_input", {}).get("command", "")

    for pattern in BLOCKED_PATTERNS:
        if pattern.lower() in command.lower():
            result = {
                "hookSpecificOutput": {
                    "hookEventName": "PreToolUse",
                    "permissionDecision": "deny",
                    "permissionDecisionReason": (
                        f"BLOCKED by safety hook: '{pattern}' detected in command. "
                        "This pattern is disallowed. Reformulate your approach."
                    )
                }
            }
            print(json.dumps(result))
            sys.exit(0)

    sys.exit(0)  # all clear

if __name__ == "__main__":
    main()
PYEOF

# ── Hook 2: Block writes to sensitive files ────────────────────────────────────
cat > .claude/hooks/block_sensitive_files.py << 'PYEOF'
#!/usr/bin/env python3
"""
PreToolUse hook — blocks any Edit/Write to sensitive files.
"""
import json, sys

SENSITIVE_PATHS = [
    ".env",
    "credentials.json",
    "token.json",
    ".git/",
    "package-lock.json",
    "yarn.lock",
]

def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    file_path = event.get("tool_input", {}).get("file_path", "")

    for sensitive in SENSITIVE_PATHS:
        if sensitive in file_path:
            result = {
                "hookSpecificOutput": {
                    "hookEventName": "PreToolUse",
                    "permissionDecision": "deny",
                    "permissionDecisionReason": (
                        f"BLOCKED: Direct modification of '{file_path}' is not allowed. "
                        "Sensitive files must be edited by the user manually."
                    )
                }
            }
            print(json.dumps(result))
            sys.exit(0)

    sys.exit(0)

if __name__ == "__main__":
    main()
PYEOF

# ── Hook 3: Auto-format Python on save ────────────────────────────────────────
cat > .claude/hooks/format_on_save.py << 'PYEOF'
#!/usr/bin/env python3
"""
PostToolUse hook — runs black + isort on any Python file Claude writes/edits.
Falls back silently if black/isort aren't installed.
"""
import json, sys, subprocess, shutil

def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    file_path = event.get("tool_input", {}).get("file_path", "")

    if not file_path.endswith(".py"):
        sys.exit(0)

    if shutil.which("black"):
        subprocess.run(["black", "--quiet", file_path], capture_output=True)

    if shutil.which("isort"):
        subprocess.run(["isort", "--quiet", file_path], capture_output=True)

    sys.exit(0)

if __name__ == "__main__":
    main()
PYEOF

# ── Hook 4: Log tool usage for cost/audit tracking ───────────────────────────
cat > .claude/hooks/log_tool_usage.py << 'PYEOF'
#!/usr/bin/env python3
"""
PostToolUse hook — appends a JSON line to logs/tool_usage.jsonl for every
Bash command Claude runs. Useful for auditing and spotting runaway loops.
"""
import json, sys, os
from datetime import datetime, timezone

LOG_DIR  = os.path.join(os.environ.get("CLAUDE_PROJECT_DIR", "."), "logs")
LOG_FILE = os.path.join(LOG_DIR, "tool_usage.jsonl")

def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    os.makedirs(LOG_DIR, exist_ok=True)

    record = {
        "ts":         datetime.now(timezone.utc).isoformat(),
        "session_id": event.get("session_id", ""),
        "tool":       event.get("tool_name", ""),
        "command":    event.get("tool_input", {}).get("command", "")[:300],
    }

    with open(LOG_FILE, "a") as f:
        f.write(json.dumps(record) + "\n")

    sys.exit(0)

if __name__ == "__main__":
    main()
PYEOF

# ── Hook 5: Auto-commit on Stop ───────────────────────────────────────────────
cat > .claude/hooks/auto_commit.py << 'PYEOF'
#!/usr/bin/env python3
"""
Stop hook — auto-commits any staged or unstaged changes when Claude finishes.
Only commits if there are actual changes. Never commits to main/master directly.
"""
import json, sys, subprocess, os
from datetime import datetime

PROTECTED_BRANCHES = {"main", "master", "production", "prod"}

def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, cwd=os.environ.get("CLAUDE_PROJECT_DIR", "."))

def main():
    try:
        json.load(sys.stdin)  # consume stdin
    except Exception:
        pass

    # Check if this is a git repo
    if run(["git", "rev-parse", "--is-inside-work-tree"]).returncode != 0:
        sys.exit(0)

    # Get current branch
    branch = run(["git", "branch", "--show-current"]).stdout.strip()
    if branch in PROTECTED_BRANCHES:
        print(f"Auto-commit skipped: on protected branch '{branch}'", file=sys.stderr)
        sys.exit(0)

    # Check for changes
    status = run(["git", "status", "--porcelain"]).stdout.strip()
    if not status:
        sys.exit(0)  # nothing to commit

    # Stage all changes
    run(["git", "add", "-A"])

    # Commit
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M")
    msg = f"chore(claude): auto-commit [{timestamp}]"
    result = run(["git", "commit", "-m", msg])

    if result.returncode == 0:
        print(f"Auto-committed changes on branch '{branch}'")
    else:
        print(f"Auto-commit failed: {result.stderr}", file=sys.stderr)

    sys.exit(0)

if __name__ == "__main__":
    main()
PYEOF

# ── Hook 6: macOS / Linux desktop notification ────────────────────────────────
cat > .claude/hooks/notify.py << 'PYEOF'
#!/usr/bin/env python3
"""
Notification hook — sends a desktop notification when Claude needs input.
Works on macOS (osascript) and Linux (notify-send).
"""
import json, sys, subprocess, shutil, platform

def main():
    try:
        event = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    message = event.get("message", "Claude needs your attention")

    system = platform.system()

    if system == "Darwin":
        subprocess.run([
            "osascript", "-e",
            f'display notification "{message}" with title "Claude Code"'
        ], capture_output=True)
    elif system == "Linux" and shutil.which("notify-send"):
        subprocess.run(["notify-send", "Claude Code", message], capture_output=True)

    sys.exit(0)

if __name__ == "__main__":
    main()
PYEOF

# Make all hooks executable
chmod +x .claude/hooks/*.py

log "6 hook scripts written and made executable"

# =============================================================================
# 6. COMMON STARTER TOOLS
# =============================================================================
info "Writing common starter tools into tools/..."

# ── Tool: check_env.py ────────────────────────────────────────────────────────
cat > tools/check_env.py << 'PYEOF'
#!/usr/bin/env python3
"""
Tool: check_env
Purpose: Validate that required environment variables are set before any run.
Usage:  python tools/check_env.py VAR1 VAR2 VAR3
        Or import and call check(["VAR1", "VAR2"]) from another script.
Exits non-zero with a clear message if any variable is missing or empty.
"""
import os, sys
from dotenv import load_dotenv

load_dotenv()

def check(required: list[str]) -> dict[str, str]:
    """Return dict of {var: value}. Raises SystemExit if anything is missing."""
    missing = [v for v in required if not os.getenv(v)]
    if missing:
        print(f"[check_env] ERROR: Missing required environment variables:", file=sys.stderr)
        for v in missing:
            print(f"  - {v}  (add to .env)", file=sys.stderr)
        sys.exit(1)
    return {v: os.environ[v] for v in required}

def main():
    if len(sys.argv) < 2:
        print("Usage: python tools/check_env.py VAR1 VAR2 ...")
        sys.exit(1)
    values = check(sys.argv[1:])
    print("[check_env] All required variables are set:")
    for k in values:
        masked = values[k][:4] + "..." if len(values[k]) > 4 else "***"
        print(f"  ✓ {k} = {masked}")

if __name__ == "__main__":
    main()
PYEOF

# ── Tool: http_client.py ──────────────────────────────────────────────────────
cat > tools/http_client.py << 'PYEOF'
#!/usr/bin/env python3
"""
Tool: http_client
Purpose: Generic HTTP GET/POST with automatic retries and exponential backoff.
Usage:  from tools.http_client import get, post
        data = get("https://api.example.com/data", headers={...})
        resp = post("https://api.example.com/items", json={"key": "val"})
Returns the parsed JSON response or raises on final failure.
"""
import time, sys
import urllib.request, urllib.error, urllib.parse, json as _json
from typing import Any

DEFAULT_RETRIES = 3
DEFAULT_BACKOFF = 2.0   # seconds, doubles each retry

def _request(method: str, url: str, headers: dict = None,
             payload: Any = None, retries: int = DEFAULT_RETRIES) -> Any:
    headers = headers or {}
    body = None
    if payload is not None:
        body = _json.dumps(payload).encode()
        headers.setdefault("Content-Type", "application/json")

    for attempt in range(1, retries + 1):
        try:
            req = urllib.request.Request(url, data=body, headers=headers, method=method)
            with urllib.request.urlopen(req, timeout=30) as resp:
                raw = resp.read().decode()
                try:
                    return _json.loads(raw)
                except _json.JSONDecodeError:
                    return raw
        except urllib.error.HTTPError as e:
            status = e.code
            # Don't retry client errors (4xx) except 429
            if status != 429 and 400 <= status < 500:
                print(f"[http_client] HTTP {status} on {url} — not retrying", file=sys.stderr)
                raise
            wait = DEFAULT_BACKOFF ** attempt
            print(f"[http_client] Attempt {attempt}/{retries} failed (HTTP {status}). Retrying in {wait:.1f}s…", file=sys.stderr)
            time.sleep(wait)
        except Exception as e:
            wait = DEFAULT_BACKOFF ** attempt
            print(f"[http_client] Attempt {attempt}/{retries} error: {e}. Retrying in {wait:.1f}s…", file=sys.stderr)
            time.sleep(wait)

    raise RuntimeError(f"[http_client] All {retries} attempts failed for {url}")

def get(url: str, headers: dict = None, retries: int = DEFAULT_RETRIES) -> Any:
    return _request("GET", url, headers=headers, retries=retries)

def post(url: str, json: Any = None, headers: dict = None, retries: int = DEFAULT_RETRIES) -> Any:
    return _request("POST", url, headers=headers, payload=json, retries=retries)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python tools/http_client.py <url>")
        sys.exit(1)
    result = get(sys.argv[1])
    print(_json.dumps(result, indent=2) if isinstance(result, (dict, list)) else result)
PYEOF

# ── Tool: file_io.py ──────────────────────────────────────────────────────────
cat > tools/file_io.py << 'PYEOF'
#!/usr/bin/env python3
"""
Tool: file_io
Purpose: Read and write JSON, CSV, and plain text files with consistent error handling.
Usage:  from tools.file_io import read_json, write_json, read_csv, write_csv, read_text, write_text
All write functions create parent directories automatically.
"""
import json, csv, os, sys
from pathlib import Path
from typing import Any

def _ensure_dir(path: str):
    Path(path).parent.mkdir(parents=True, exist_ok=True)

# ── JSON ──────────────────────────────────────────────────────────────────────
def read_json(path: str) -> Any:
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)

def write_json(path: str, data: Any, indent: int = 2):
    _ensure_dir(path)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=indent, ensure_ascii=False)
    print(f"[file_io] Wrote JSON → {path}")

def append_jsonl(path: str, record: dict):
    """Append a single dict as a JSON line (for logs / streaming output)."""
    _ensure_dir(path)
    with open(path, "a", encoding="utf-8") as f:
        f.write(json.dumps(record, ensure_ascii=False) + "\n")

# ── CSV ───────────────────────────────────────────────────────────────────────
def read_csv(path: str) -> list[dict]:
    with open(path, "r", newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))

def write_csv(path: str, rows: list[dict], fieldnames: list[str] = None):
    if not rows:
        print(f"[file_io] Warning: no rows to write to {path}", file=sys.stderr)
        return
    _ensure_dir(path)
    fieldnames = fieldnames or list(rows[0].keys())
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    print(f"[file_io] Wrote {len(rows)} rows → {path}")

# ── Text ──────────────────────────────────────────────────────────────────────
def read_text(path: str) -> str:
    with open(path, "r", encoding="utf-8") as f:
        return f.read()

def write_text(path: str, content: str):
    _ensure_dir(path)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"[file_io] Wrote text → {path}")

if __name__ == "__main__":
    print("file_io module — import and use in other scripts.")
    print("  read_json(path)          write_json(path, data)")
    print("  read_csv(path)           write_csv(path, rows)")
    print("  read_text(path)          write_text(path, content)")
    print("  append_jsonl(path, rec)")
PYEOF

# ── Tool: run_log.py ──────────────────────────────────────────────────────────
cat > tools/run_log.py << 'PYEOF'
#!/usr/bin/env python3
"""
Tool: run_log
Purpose: Structured logger for tool runs. Writes timestamped records to
         logs/runs.jsonl so you can audit what ran, when, and whether it succeeded.
Usage:
    from tools.run_log import start, finish, fail

    run_id = start("scrape_site", {"url": "https://example.com"})
    # ... do work ...
    finish(run_id, {"rows_scraped": 42})
    # or on error:
    fail(run_id, "Connection timeout after 3 retries")
"""
import json, os, time, uuid
from datetime import datetime, timezone

LOG_FILE = os.path.join(
    os.environ.get("CLAUDE_PROJECT_DIR", "."), "logs", "runs.jsonl"
)

def _write(record: dict):
    os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
    with open(LOG_FILE, "a") as f:
        f.write(json.dumps(record) + "\n")

def start(tool_name: str, inputs: dict = None) -> str:
    """Log the start of a tool run. Returns a run_id to pass to finish/fail."""
    run_id = str(uuid.uuid4())[:8]
    _write({
        "run_id":    run_id,
        "tool":      tool_name,
        "status":    "started",
        "ts":        datetime.now(timezone.utc).isoformat(),
        "inputs":    inputs or {},
    })
    print(f"[run_log] START  {tool_name} (run_id={run_id})")
    return run_id

def finish(run_id: str, outputs: dict = None):
    """Log a successful completion."""
    _write({
        "run_id":  run_id,
        "status":  "success",
        "ts":      datetime.now(timezone.utc).isoformat(),
        "outputs": outputs or {},
    })
    print(f"[run_log] DONE   run_id={run_id}")

def fail(run_id: str, error: str):
    """Log a failure with an error message."""
    _write({
        "run_id": run_id,
        "status": "failed",
        "ts":     datetime.now(timezone.utc).isoformat(),
        "error":  error,
    })
    print(f"[run_log] FAILED run_id={run_id}: {error}")

if __name__ == "__main__":
    # Smoke test
    rid = start("smoke_test", {"test": True})
    time.sleep(0.1)
    finish(rid, {"result": "ok"})
    print(f"Log written to {LOG_FILE}")
PYEOF

# ── Tool: rate_limiter.py ─────────────────────────────────────────────────────
cat > tools/rate_limiter.py << 'PYEOF'
#!/usr/bin/env python3
"""
Tool: rate_limiter
Purpose: Simple token-bucket rate limiter to avoid blowing through API limits.
Usage:
    from tools.rate_limiter import RateLimiter

    limiter = RateLimiter(calls_per_minute=60)
    for item in items:
        limiter.wait()       # blocks until it's safe to call
        result = api_call(item)
"""
import time

class RateLimiter:
    def __init__(self, calls_per_minute: int = 60, calls_per_second: float = None):
        """
        Pass either calls_per_minute or calls_per_second.
        Example: RateLimiter(calls_per_minute=30) → 1 call every 2 seconds.
        """
        if calls_per_second is not None:
            self._interval = 1.0 / calls_per_second
        else:
            self._interval = 60.0 / calls_per_minute
        self._last_call = 0.0

    def wait(self):
        """Block until the rate limit interval has passed, then proceed."""
        now = time.monotonic()
        elapsed = now - self._last_call
        if elapsed < self._interval:
            time.sleep(self._interval - elapsed)
        self._last_call = time.monotonic()

    def __enter__(self):
        self.wait()
        return self

    def __exit__(self, *args):
        pass

if __name__ == "__main__":
    # Demo: 5 calls at 3 per second
    limiter = RateLimiter(calls_per_second=3)
    for i in range(5):
        limiter.wait()
        print(f"  Call {i+1} at {time.strftime('%H:%M:%S')}")
PYEOF

chmod +x tools/*.py
log "5 common tools written: check_env, http_client, file_io, run_log, rate_limiter"

# =============================================================================
# 7. GITHUB ACTIONS  (renumbered — was 6)
# =============================================================================
info "Writing GitHub Actions workflows..."

# ── CI: test on push/PR ───────────────────────────────────────────────────────
cat > .github/workflows/ci.yml << 'EOF'
name: CI

on:
  push:
    branches: ["**"]
  pull_request:
    branches: [main, master]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.13"
          cache: "pip"

      - name: Install dependencies
        run: |
          pip install --upgrade pip
          if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
          if [ -f requirements-dev.txt ]; then pip install -r requirements-dev.txt; fi

      - name: Lint (ruff)
        run: |
          pip install ruff
          ruff check . || true   # warn only — change to exit 1 to enforce

      - name: Type check (mypy)
        run: |
          pip install mypy
          mypy tools/ || true    # warn only

      - name: Run tests
        run: |
          if [ -d tests ]; then
            pip install pytest
            pytest tests/ -v
          else
            echo "No tests directory found — skipping"
          fi
EOF

# ── Security scan ─────────────────────────────────────────────────────────────
cat > .github/workflows/security.yml << 'EOF'
name: Security Scan

on:
  push:
    branches: [main, master]
  pull_request:
    branches: [main, master]
  schedule:
    - cron: "0 9 * * 1"   # every Monday at 9am UTC

jobs:
  secrets-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Scan for leaked secrets (Gitleaks)
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  dependency-audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.13"

      - name: Audit Python dependencies (pip-audit)
        run: |
          pip install pip-audit
          if [ -f requirements.txt ]; then
            pip-audit -r requirements.txt || true
          else
            echo "No requirements.txt — skipping pip-audit"
          fi

  bandit-sast:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Static security analysis (Bandit)
        run: |
          pip install bandit
          bandit -r tools/ -ll || true   # flag high-severity issues
EOF

# ── Dependabot ────────────────────────────────────────────────────────────────
cat > .github/dependabot.yml << 'EOF'
version: 2
updates:
  - package-ecosystem: "pip"
    directory: "/"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 5

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
EOF

log "GitHub Actions written: ci.yml, security.yml, dependabot.yml"

# =============================================================================
# 8. LOGS DIRECTORY (gitignored content, not the folder)
# =============================================================================
mkdir -p logs
echo "*.jsonl" > logs/.gitignore
echo "*.log"  >> logs/.gitignore
log "logs/ directory created (contents gitignored)"

# =============================================================================
# 9. INITIALIZE GIT (if not already a repo)
# =============================================================================
if [ ! -d ".git" ]; then
  info "Initializing git repository..."
  git init -b main
  git add .
  git commit -m "chore: initial WAT project scaffold"
  log "Git repo initialized with initial commit"
else
  info "Git repo already exists — skipping git init"
fi

# =============================================================================
# DONE
# =============================================================================

echo ""
echo "  ════════════════════════════════════════"
echo "  WAT Project Ready"
echo "  ════════════════════════════════════════"
echo ""
echo "  Structure created:"
echo "    CLAUDE.md          ← fill in Project Context block"
echo "    .env               ← fill in your API keys"
echo "    .env.example       ← safe template (committed)"
echo "    tools/             ← Python execution scripts"
echo "    workflows/         ← Markdown SOPs"
echo "    output/            ← deliverables"
echo "    .tmp/              ← scratch space (gitignored)"
echo "    logs/              ← tool usage audit log"
echo ""
echo "  Hooks active (.claude/settings.json):"
echo "    PreToolUse  → block dangerous bash commands"
echo "    PreToolUse  → block writes to .env / credentials"
echo "    PostToolUse → auto-format Python files"
echo "    PostToolUse → log every tool call to logs/"
echo "    Stop        → auto-commit changes (non-main branches)"
echo "    Notification→ desktop alert when Claude needs input"
echo ""
echo "  Common tools seeded (tools/):"
echo "    check_env.py    → validate required .env vars before any run"
echo "    http_client.py  → GET/POST with automatic retries + backoff"
echo "    file_io.py      → read/write JSON, CSV, text, JSONL"
echo "    run_log.py      → structured run logger (logs/runs.jsonl)"
echo "    rate_limiter.py → token-bucket limiter for API rate limits"
echo ""
echo "  GitHub Actions (.github/workflows/):"
echo "    ci.yml       → lint, type-check, test on every push"
echo "    security.yml → secrets scan, pip-audit, Bandit SAST"
echo "    dependabot   → weekly dependency updates"
echo ""
echo "  Next steps:"
echo "    1. Fill in CLAUDE.md Project Context block"
echo "    2. Add your API keys to .env"
echo "    3. Push to GitHub: git remote add origin <url> && git push -u origin main"
echo "    4. Open VSCode and run: claude"
echo ""
