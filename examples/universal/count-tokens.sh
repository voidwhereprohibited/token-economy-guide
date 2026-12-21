#!/usr/bin/env bash
# Rough token estimate. Usage: ./count-tokens.sh AGENTS.md CLAUDE.md HANDOFF.md
# Current Claude models: ~2.5 characters per token. Most other models: ~4.
# For a better Claude number, run /context in Claude Code.
for f in "$@"; do
  [ -f "$f" ] || { echo "$f : not found"; continue; }
  c=$(wc -m < "$f")
  echo "$f: ~$((c*2/5)) tokens on current Claude models, ~$((c/4)) on most others (re-sent every turn if it's an instructions file)"
done
