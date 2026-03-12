#!/bin/bash
set -euo pipefail

# Check if last30days has any configuration source available.
# Mirrors runtime resolution in scripts/lib/env.py:
#   1. Environment variables
#   2. .claude/last30days.env (walk up from cwd)
#   3. ~/.config/last30days/.env (global config)
#   4. Codex auth (~/.codex/auth.json)

GLOBAL_ENV="$HOME/.config/last30days/.env"
CODEX_AUTH="${CODEX_AUTH_FILE:-$HOME/.codex/auth.json}"

# Helper: warn if file permissions are too open
check_perms() {
  local file="$1"
  if [[ ! -f "$file" ]]; then return; fi
  local perms
  perms=$(stat -f '%Lp' "$file" 2>/dev/null || stat -c '%a' "$file" 2>/dev/null || echo "")
  if [[ -n "$perms" && "$perms" != "600" && "$perms" != "400" ]]; then
    echo "/last30days: WARNING — $file has permissions $perms (should be 600)."
    echo "  Fix: chmod 600 $file"
  fi
}

# Walk up from cwd looking for .claude/last30days.env (matches env.py _find_project_env)
dir="$(pwd)"
while true; do
  candidate="$dir/.claude/last30days.env"
  if [[ -f "$candidate" ]]; then
    check_perms "$candidate"
    exit 0
  fi
  parent="$(dirname "$dir")"
  [[ "$parent" == "$dir" || "$parent" == "$HOME" ]] && break
  dir="$parent"
done

# Check global config
if [[ -f "$GLOBAL_ENV" ]]; then
  check_perms "$GLOBAL_ENV"
  exit 0
fi

# Check env vars (any one is sufficient)
if [[ -n "${OPENAI_API_KEY:-}" ]]; then exit 0; fi
if [[ -n "${SCRAPECREATORS_API_KEY:-}" ]]; then exit 0; fi
if [[ -n "${XAI_API_KEY:-}" ]]; then exit 0; fi

# Check Codex auth
if [[ -f "$CODEX_AUTH" ]]; then
  exit 0
fi

# No config found — inform user
cat <<'EOF'
/last30days: No API keys configured.

Create .claude/last30days.env with your API keys, or create
~/.config/last30days/.env globally. At minimum, SCRAPECREATORS_API_KEY
or OPENAI_API_KEY is required. See the README for setup instructions.
EOF
