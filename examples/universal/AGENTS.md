# AGENTS.md — shared rules for every AI tool (keep under ~60 lines; sent every turn)
## Project
One sentence about what this is.
## Commands
- test: `npm test -- --silent 2>&1 | tail -40`
- build: `npm run build 2>&1 | tail -20`
## Rules
- Be brief. No recap unless asked.
- Search (grep/rg) before opening files. Open only what you need.
- Never read: node_modules/ dist/ build/ *.lock *.min.js logs/ .env*
- When a task is done: update HANDOFF.md (format inside it) and tell me to start a fresh chat.
