# last30days Skill — Agent Guide

Multi-source research skill. Python scripts with search aggregation across Reddit, X, YouTube, TikTok, Instagram, Hacker News, Polymarket, Bluesky, Truth Social, and web.

## Structure
- `scripts/last30days.py` — main research engine
- `scripts/lib/` — search, enrichment, rendering modules
- `scripts/lib/vendor/bird-search/` — vendored X search client (do not modify)
- `SKILL.md` — skill definition (deployed to ~/.claude/skills/last30days/)
- `hooks/` — Claude Code hooks (SessionStart config check)
- `tests/` — test suite (pytest)

## Commands
```bash
python3 scripts/last30days.py "test query" --emit=compact   # Run research
python3 -m pytest tests/ -q                                  # Run tests
bash scripts/sync.sh                                         # Deploy to ~/.claude, ~/.agents, ~/.codex
```

## Conventions
- `lib/__init__.py` must be bare package marker (comment only, NO eager imports)
- Module `_log()` functions must gate behind `sys.stderr.isatty()` to avoid cluttering non-TTY output
- Errors shown to users must use `ui.format_error()` to strip URLs and humanize HTTP codes
- After edits: run `bash scripts/sync.sh` to deploy
- Git remotes: origin=private, upstream=public

## Config Resolution (runtime)
Priority (highest wins):
1. Environment variables (`OPENAI_API_KEY`, `XAI_API_KEY`, `SCRAPECREATORS_API_KEY`)
2. `.claude/last30days.env` — per-project, walks up from cwd
3. `~/.config/last30days/.env` — global config
4. `~/.codex/auth.json` — Codex login (OpenAI auth only)

## Generated Artifacts
Do not commit or modify:
- `~/.local/share/last30days/` — caches, model cache, SQLite store
- `~/Documents/Last30Days/` — auto-saved research reports
- `scripts/lib/vendor/` — vendored dependencies
