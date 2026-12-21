# Changelog
## [Unreleased] - 2026-12-21
### Added
- Section 4: Ponytail, and a table of independent tests from JetBrains, Kontext and Computing for Geeks. Sources [J1]-[J5], [S20].
- Section 8.6: why the Windows hook doesn't need a PowerShell execution policy change.
### Changed
- Section 4 ranking: Ponytail enters at 4; rtk moves from 3 to 15 and caveman from 6 to 14, because independent tests found no reliable cost saving. The rows between them move up.
- `context-warn` scripts: the 400 KB limit is now a setting at the top, with a note that it may be too low.
- Section 8: the Windows scripts, except `ask-local.ps1`, are now marked as tested on Windows 11.
### Fixed
- `count-tokens` scripts (both versions): estimates were 30% to 58% too low for current Claude models. They now show one figure for Claude (2.5 characters per token) and one for other models (4), and report missing files.

## [Unreleased] - 2026-12-10
### Added
- Added a clickable table of contents at the top of the README.
- Section 11, three new habits: 9 turn corrections into rules (nightly routine, merge duplicates, add a hard check for repeat mistakes), 10 free AI first (Ollama for text, Cloudflare FLUX.1 schnell for images), 11 search the web for the known fix first. Sources [T8]-[T11], [O2], [CF1], [CF2].
- Section 12 "Creating a bot: existing guides": a list of 12 existing GitHub guides and templates for building bots and agents, each marked Official or Community.
### Changed
- Section 11, habit 1: one orchestrator bot, others report once. Habit 6: put about three rules in startup instructions (with a "restate them" line) and keep detailed rules in a rulebook that loads only when needed.

## [Unreleased] - 2026-11-12
### Added
- Section 11 "Lessons from running a team of AI bots": eight sourced habits, plus first-hand lessons (bots waking each other used most of a weekly limit in about two days; raw scan logs; review chains on everything; a shipped app failed because prerequisites weren't auto-installed).
### Changed
- Repo name and clone/path examples updated to token-economy-guide (https://github.com/voidwhereprohibited/token-economy-guide).

## [Unreleased] - 2026-11-04
### Added
- v2 findings: Grok cache rules (append-only, pass back encrypted reasoning), Fast mode cost, shared X Subscription pool; Grok Build subsection (lazy MCP via search_tool/use_tool, trims in ~/.grok/config.toml, project file limits, 20,000-byte cap and GROK_MAX_MCP_OUTPUT_BYTES, copy-paste config) citing xai-org/grok-build docs; Grok Build 0.2.93 upload report (medium confidence).
- Claude Code ~30.4k starting overhead (devaireviews, medium); Codex bug #37305 (all providers except OpenAI/Azure) and codex-rescue/MemStrata warning; Ollama context-size defaults; arXiv 2607.12161 summary (Codex −12.49% is reconstructed, wall time +238%); finkrouter (avoid every version) and claude-token-tracker-mcp warnings with a read-only check.
- Section 0 "Grok (xAI API) quick wins": prompt caching, `prompt_cache_key`, 200k long-context pricing, `allowed_tools`, server-side tool cost, US regional endpoint 1.1× (all from docs.x.ai).
- Section 9 "MCP tool costs": per-tool table (Claude Code, Codex `omit_tools_from`, Gemini `tools.exclude`, Cursor CLI `agent mcp list`/`list-tools`, Grok, Antigravity), Codex and Gemini config examples, hidden costs, Toolport (btsouth/toolport), free tiers (Gemini CLI → Antigravity CLI on 18 Jun 2026), neutral LiteLLM version note (GHSA-92x9-889m-jgmw; StepSecurity 1.106.4), SANDWORM_MODE (Endor Labs only).
- Unverified rows kept with confidence labels: x-grok-conv-id header, xAI compaction test, Claude `/doctor` 25k warning, Codex `-c` override, Antigravity eager loading.
- Prerequisites, Troubleshooting and License sections; CONTRIBUTING.md, CHANGELOG.md, .gitignore.
- MIT LICENSE (2026, voidwhereprohibited).
- "⚠️ Unverified" labels: maintainer savings claims, Windows scripts (untested on real Windows), Gemini/Codex Windows config paths, Antigravity AGENTS.md support, codegraph Node issue.
### Changed
- Fact-check fixes (verified against primary sources): Node 22 LTS+; `/effort` cache note limited to older models; `MAX_THINKING_TOKENS` marked no-effect on current models (Windows example switched to BASH_MAX_OUTPUT_LENGTH); 134k→5k attributed to a third party; Codex 32 KiB is a total (`project_doc_max_bytes`); benchmark described accurately (−5% to −43%, old Claude Code 2.1.116, rtk not measured); Ollama Windows models path `%HOMEPATH%\.ollama`; Ollama 64k+ context; "no credits" limited to local models; caveman skill-only install, proxy and ~3% figure; codegraph issues #3219/#2959; unscoped `codegraph` npm and unrelated `rtk` crate warnings; rtk #1784 marked open; `pipx install code-review-graph`; pinned `ccusage@20.0.48`, `repomix@1.18.1`; real install commands replace "already installed"; removed unverifiable "rtk needs rg".
- Linked sources: ccusage npm page, codegraph install.sh, caveman INSTALL.md (30+ agents); ranked-table stars/dates now attributed to each linked GitHub repo page (4 Nov 2026).
- count-tokens command made copy-paste ready (`bash /path/...`). Placeholder SSH hosts made obvious.
- Gateway list reworded neutrally ("not reviewed by us; use at your own risk"); unsourced star counts removed.
### Removed
- MAX_THINKING_TOKENS from examples/*/settings.json (no effect on current models).
- Unlinked figures: 185k weekly npm downloads, codegraph Node security-fix issue, Ollama 32–64k context / 8–15 GB RAM numbers, watch-list and tokenpilot star counts.
- Unsourced LiteLLM incident claim.
### Fixed
- `examples/hooks/context-warn.sh`: file size now read with `wc -c`, works on Linux and macOS (was GNU-only `stat -c`).
- `examples/universal/setup-universal.sh`: explicit `[ -e ]` checks; re-running skips existing files instead of failing under `set -e`.
