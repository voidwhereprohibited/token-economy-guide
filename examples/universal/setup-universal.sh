#!/usr/bin/env bash
# Run from your project root. Creates the shared files; skips any that already exist (safe to re-run).
set -e
K="$(dirname "$0")"
copy_if_missing() {  # $1 = kit file, $2 = destination
  if [ -e "$2" ]; then echo "skip (exists): $2"; else cp "$K/$1" "$2"; echo "created: $2"; fi
}
copy_if_missing AGENTS.md AGENTS.md
copy_if_missing HANDOFF.md HANDOFF.md
copy_if_missing CLAUDE.md CLAUDE.md            # Claude: imports @AGENTS.md
mkdir -p .gemini
copy_if_missing gemini-settings.json .gemini/settings.json
for f in .geminiignore .aiderignore .cursorignore; do copy_if_missing aiignore.txt "$f"; done
echo "Done. Edit AGENTS.md (keep it short). Codex reads AGENTS.md natively."
