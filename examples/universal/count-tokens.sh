#!/usr/bin/env bash
# Rough, tool-agnostic token estimate (~4 chars per token for English/code).
# Usage: ./count-tokens.sh AGENTS.md CLAUDE.md HANDOFF.md
for f in "$@"; do c=$(wc -c < "$f"); echo "$f: ~$((c/4)) tokens (re-sent every turn if it's an instructions file)"; done
