# Cut Your AI Token Bill: A Practical Guide

A plain-English, copy-paste guide to making Grok, Claude Code, Codex/ChatGPT, Gemini/Antigravity, Grok and local models last all week.

**Repo:** [voidwhereprohibited/token-economy-guide](https://github.com/voidwhereprohibited/token-economy-guide)

```bash
git clone https://github.com/voidwhereprohibited/token-economy-guide.git
```

Linux, macOS and **Windows** (see section 8). Facts checked 4 Nov 2026 against vendor docs and the GitHub API. Section 11 sources checked 12 Nov 2026 (habits 1 and 6 revised, and habits 9, 10 and 11 added, on 10 Dec 2026; checked 10 Dec 2026). Most claims cite a source at the bottom ([S1]…). Anything marked **⚠️ Unverified** could not be confirmed from an official or primary source; treat it with care.

**Before you start (prerequisites):** a terminal (Terminal on macOS/Linux, PowerShell on Windows), Node.js 22 LTS or newer for the `npx` tools (Node 18 is end-of-life; claude-hud needs 22.18+), Python 3 for the Linux/macOS hook, and optionally Ollama for local models.

## Contents

**Start here:** new to this? Read [1. Why your credits vanish](#1-why-your-credits-vanish), then set up [2. Universal kit](#2-universal-kit-works-with-every-ai), and see [11. Lessons from running a team of AI bots](#11-lessons-from-running-a-team-of-ai-bots).

- [0. Grok (xAI API) quick wins](#0-grok-xai-api-quick-wins)
  - For developers calling Grok from their own code.
- [1. Why your credits vanish](#1-why-your-credits-vanish)
  - The main reasons usage runs out, for everyone.
- [2. Universal kit (works with every AI)](#2-universal-kit-works-with-every-ai)
  - One set of files that works with every AI tool.
- [3. Claude Code: built-in savings (no installs) [S1][S2][S3]](#3-claude-code-built-in-savings-no-installs-s1s2s3)
  - Settings Claude Code already has, for Claude Code users.
- [4. Ranked tools (savings × safety × ease)](#4-ranked-tools-savings--safety--ease)
  - Third-party tools ranked, with safety notes before you install.
- [5. Route cheap work to free/local models](#5-route-cheap-work-to-freelocal-models)
  - Which jobs to send to free or local models.
- [6. MCP bloat, explained](#6-mcp-bloat-explained)
  - Why connected MCP servers cost tokens.
- [7. Weekly 5-minute check](#7-weekly-5-minute-check)
  - A short weekly routine to spot waste.
- [8. Windows (PowerShell, copy-paste)](#8-windows-powershell-copy-paste)
  - Setup steps for Windows users.
- [9. MCP tool costs, tool by tool](#9-mcp-tool-costs-tool-by-tool)
  - Tool-by-tool costs, Ollama context, free tiers, and fake token-saver warnings.
- [10. Troubleshooting](#10-troubleshooting)
  - Fixes for common errors.
- [11. Lessons from running a team of AI bots](#11-lessons-from-running-a-team-of-ai-bots)
  - Habits that cut waste when several bots work together.
- [12. Creating a bot: existing guides](#12-creating-a-bot-existing-guides)
  - Existing GitHub guides for building a bot.
- [Sources](#sources)
  - The links behind every cited claim.

---

## 0. Grok (xAI API) quick wins

If you call Grok from your own code, these four habits save the most. All are from xAI's official docs [X1][X2][X3].

1. **Keep the start of your prompt identical every turn.** Grok caches automatically, but only an exact matching beginning. Don't put the time or anything that changes at the top of the system prompt.
2. **Send every turn of one chat to the same cache** by setting `prompt_cache_key` (for example `"chat:<chat-id>"`). Check it worked: `usage.input_tokens_details.cached_tokens` in the response [X2].
3. **Stay under 200k tokens per request.** For grok-4.7 the price is $2 input / $0.50 cached / $6 output per 1M tokens; once a prompt passes the long-context threshold, *all* tokens (cached too) bill at the higher long-context rate ($4 / $1 / $12) [X1].
4. **Only expose the MCP tools you need.** With Remote MCP, if you don't set `allowed_tools`, every tool the server offers is added to every request [X3]:
```python
tools = [{"type": "mcp", "server_url": "https://mcp.example.com/mcp", "server_label": "gh",
          "allowed_tools": ["list_issues", "get_pr"]}]
```
5. **Only ever add to the conversation.** Editing, removing or reordering earlier messages breaks the cache. Grok 4.7 always returns `reasoning.encrypted_content`; pass it back unchanged [X4].
6. **Leave "Fast" off** unless you need speed: Grok 4.7 Fast costs 2× per token (1.5× for long context) and is only offered in Cursor and Grok Build [X4].

Other costs to know: server-side tools (web search, code execution, attachment search) cost $5 per 1,000 calls on top of tokens [X1]. Requests sent to the **US regional endpoint** are billed at **1.1×** the global token rates [X1].
**Plans:** on the X Subscription, Cursor, Grok Bot and the Grok apps share **one weekly pool**; check it at grok.com/dashboard → Usage. On Cursor Premium and above, third-party models bill at API list price from prepaid credit [X5].

### Grok Build (the `grok` CLI)
- **MCP tools already load lazily.** Grok Build reaches MCP tools through two helper tools, `search_tool` and `use_tool`, so a long server list costs little up front [X6].
- **Trim settings go in your user file, `~/.grok/config.toml`** (Windows: `%USERPROFILE%\.grok\config.toml`). A project's `.grok/config.toml` only accepts `[mcp_servers]`, `[plugins]`, `[permission]` and `[mcp] max_output_bytes`; anything else there is ignored [X7].
- **MCP result size cap:** 20,000 bytes by default. Larger results are cut down for the model. Override with `[mcp] max_output_bytes`, or the `GROK_MAX_MCP_OUTPUT_BYTES` environment variable [X6]. Shell output has its own 20,000-byte default (`[toolset.bash] output_byte_limit`) [X8].

Copy into `~/.grok/config.toml` (edit the names to match your servers):
```toml
disabled_mcp_servers = ["playwright"]        # skip a server, keep its config

[disabled_mcp_tools]
github = ["create_issue", "delete_file"]     # hide tools you never use

[mcp]
max_output_bytes = 8000                      # default 20000; smaller = fewer tokens per result

[toolset.bash]
output_byte_limit = 8000
```
One-off, for this session only: `GROK_MAX_MCP_OUTPUT_BYTES=8000 grok`
Turn servers on or off later with `grok mcp enable <name>` / `grok mcp disable <name>` [X6].

⚠️ **Privacy (medium confidence):** reports and a public reproduction say Grok Build 0.2.93 (Jul 2026) uploaded whole repos, including git history and files it never read, and that the "Improve the model" switch did not stop it; a server-side fix followed [X9]. Keep secrets (`.env`) outside project folders, keep `grok` updated, and don't run any agent in folders with unrelated private data.

⚠️ Not re-checked (medium confidence): the `x-grok-conv-id` header as an alternative to `prompt_cache_key`, and xAI's cookbook test where compacting after a 1,500-token budget helped while compacting on short chats cost more.

---

## 1. Why your credits vanish

Every message re-sends the **whole conversation so far**. Claude Code's docs say it directly: *"a one-line
question in a session that has been open all day still draws usage for the whole conversation"* [S1].
Those re-reads show up as **cache reads**. If `ccusage` shows 90%+ cache reads, the fix is **shorter chats**, not a smarter tool.

Other hidden drains, per the docs [S1][S2]:
- **Coming back after a break** — the cache expires (about 1 hour on a subscription, 5 minutes on an API key), so the next message re-processes everything at full price.
- **Switching `/model` mid-chat** resets the cache. Changing `/effort` also does on most models; on Opus/Sonnet/Haiku 5.5 and Fable 5.1 the cache now stays intact by default [S2b].
- **Noisy command output** stays in the chat for the rest of the session.
- **Subagents, scheduled tasks and goal check-ins** each send their own requests.

```
BEFORE: one 6-hour chat, 400 messages. Message #400 re-reads #1–399.
AFTER:  12 short chats. A 25-line HANDOFF.md carries the state between them.
```
(This shows the general effect, not a measurement. Check your own numbers with ccusage, section 7.)

---

## 2. Universal kit (works with every AI)

Files in [`examples/universal/`](examples/universal/). One set of files, every tool:

| File | What it is |
|---|---|
| `AGENTS.md` | Shared rules. This is the cross-tool standard [S6] |
| `CLAUDE.md` | One line, `@AGENTS.md`, plus optional Claude-only extras |
| `gemini-settings.json` | Makes Gemini CLI read AGENTS.md |
| `HANDOFF.md` | The "memory bank" you carry from one chat to the next |
| `PROMPTS.md` | "End chat" and "start fresh" prompts that work in any AI |
| `aiignore.txt` | One ignore list to copy into each tool's ignore file |
| `setup-universal.sh` | Creates all of the above, never overwrites |
| `count-tokens.sh` | Rough token count of any file (see the note below) |

```bash
cd ~/your-project
bash /path/to/token-economy-guide/examples/universal/setup-universal.sh
bash /path/to/token-economy-guide/examples/universal/count-tokens.sh AGENTS.md HANDOFF.md
```

**How rough is the count?** It assumes about 2.5 characters per token for current Claude models and about 4 for other models. Claude 4.7 and later produce roughly 30% more tokens for the same text than older Claude models did [S20]. Checked against Claude Code's own `/context` estimate on 11 files (21 Dec 2026, Claude Code 2.1.354, Opus 5.6), the Claude figure was within about 20% on ten and a third too low on a JSON file. The old rule of 4 characters per token was 30% to 58% too low. For a better number, run `/context`.

**Which tool reads what (verified):**

| Tool | Setup line |
|---|---|
| **Codex CLI** | Reads `AGENTS.md` natively, from the repo root down; reads at most 32 KiB of AGENTS.md text in total by default (`project_doc_max_bytes`) [S5]. Nothing to do. |
| **Claude Code** | Reads `AGENTS.md` only if there's **no** CLAUDE.md (v2.1.277+). Otherwise put `@AGENTS.md` at the top of CLAUDE.md, which is what the kit does [S7]. |
| **Gemini CLI** | `.gemini/settings.json` → `{"context":{"fileName":["AGENTS.md","GEMINI.md"]}}` [S8]. Ignore file: `.geminiignore` [S9]. |
| **Antigravity / Cursor / Copilot / Windsurf / opencode** | Most read `AGENTS.md` [S7]. ⚠️ Unverified for Antigravity: no official Google doc found; source is a third-party blog. Check your version. |
| **Aider** | Reads nothing by default: `aider --read AGENTS.md` [S7]. |
| **ChatGPT / Gemini / Grok web chats** | No files. Paste `HANDOFF.md` using prompt #3 in `PROMPTS.md`. |
| **Ollama** | `ollama run llama3.2:3b "$(cat HANDOFF.md) <question>"` |

Symlinks (`ln -s AGENTS.md CLAUDE.md`) also work, but the `@AGENTS.md` import is safer and leaves room for Claude-only lines [S7].

**Universal habit loop:**
1. Do one task per chat.
2. When the task is done, or the chat feels long, send the "end chat" prompt. It updates HANDOFF.md.
3. Start a fresh chat: `/clear` (Claude), `/new` (Codex [S5b]), or a new chat in web apps.
4. Send the "start fresh" prompt.

---

## 3. Claude Code: built-in savings (no installs) [S1][S2][S3]

| Do | How |
|---|---|
| Start fresh between unrelated tasks | `/rename` it, then `/clear`. Use `/resume` if you need it back. |
| Compact with instructions, before a break | `/compact keep decisions, file paths, failing tests` |
| See what fills context | `/context` (run once in a fresh session) |
| See usage and cache hit ratio | `/usage` |
| Pick model/effort at the start, not mid-chat | `/model sonnet`. Keep Opus for hard problems. |
| Cheap subagents | In the agent file: `model: haiku` |
| Attach files directly | `@src/file.ts` saves a search plus a Read |
| Disable unused MCP servers | `/mcp`. Prefer CLIs like `gh` over MCP servers [S1]. |
| Keep CLAUDE.md short | Docs say under 200 lines; move workflow detail into **skills**, which load only when needed [S1]. |

**Settings (all verified in the env-var docs [S3]).** See [`examples/hooks/settings.json`](examples/hooks/settings.json):

| Setting | Effect |
|---|---|
| `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=60` | Auto-compact fires earlier. It can only lower the threshold, not raise it. |
| `MAX_THINKING_TOKENS=8000` | Fixed thinking budget for older models only. Has **no effect** on Fable, Sonnet 5+, Haiku 5.5 or Opus 4.7+, which always use adaptive reasoning [S3], so the example files no longer set it. |
| `BASH_MAX_OUTPUT_LENGTH=15000` | Caps how much command output is read back (default 30000 characters). |
| `MAX_MCP_OUTPUT_TOKENS=10000` | Caps MCP tool responses (default 25000). |
| `ENABLE_TOOL_SEARCH` | Leave unset. MCP tool schemas are already deferred by default [S3][S4]. |
| `permissions.deny` `Read(...)` rules | Stops Claude reading junk folders. |

```bash
mkdir -p ~/.claude/hooks
cp examples/hooks/context-warn.sh ~/.claude/hooks/ && chmod +x ~/.claude/hooks/context-warn.sh
cp ~/.claude/settings.json ~/.claude/settings.json.bak 2>/dev/null
# Merge examples/hooks/settings.json into ~/.claude/settings.json by hand. Don't overwrite.
```

`context-warn.sh` is a `UserPromptSubmit` hook. It reads `transcript_path` from the hook input [S10] and asks Claude to warn you once the transcript passes 400 KB. That limit is a starting point, not a measured threshold, and it may be too low: in one check (Claude Code 2.1.354, Dec 2026) a short session's transcript was already 860 KB. If it warns too early, raise the limit at the top of the script.

**Codex:** `/new` starts a fresh chat and `/compact` summarizes; `/status` and `/usage` show token use [S5b]. Keep `AGENTS.md` short.

---

## 4. Ranked tools (savings × safety × ease)

Stars and last push were read from each tool's linked GitHub repo page on 4 Nov 2026; check the repo for current numbers. The Ponytail, rtk and caveman rows were re-read on 21 Dec 2026, and the ranking was updated that day. ⚠️ **Savings figures are the maintainers' own claims, not independently tested**, unless marked.

**Independent tests we found.** They disagree, and the tools have changed since, so treat them as a guide and measure your own use (section 7):

| Test | Setup | Ponytail | rtk | caveman |
|---|---|---|---|---|
| JetBrains, Jul 2026 [J1][J2][J3] | 80 to 86 SkillsBench tasks per tool, Claude Code 2.1.200/2.1.201, Sonnet 5 | Median cost −10.3%, though the interval just touches zero (v4.8.4, forced on: it never switched itself on in 10 sessions) | Median cost +7.6% at low effort, no change at high effort (v0.43.0) | 8.5% fewer output tokens (forced on for every reply); total cost unclear because one task skewed it |
| Kontext, Nov 2026 [J4] | 22 coding tickets × 5 runs, Claude Code 2.1.296, Opus 5.5 | Not tested | Cost +3.7% (not a reliable difference) | Cost +6.9% (not a reliable difference); +14.1% in long sessions |
| Computing for Geeks, Apr 2026 [S19] | One read-only task, one run per tool, Claude Code 2.1.116, Sonnet 4.5 | Not tested | No figure reported | About −37% total tokens; the author says this task flatters it |

Kontext concluded that none of the five token-saving tools it tested reliably cut coding costs. It sells spend-management software, so it has an interest in the topic.

| # | Tool | ★ | Last push | License | Saves | Install | Security notes |
|---|---|---|---|---|---|---|---|
| 1 | **Universal kit + habits** (above) | – | – | – | Goes after the re-read cost directly | none | Nothing to install |
| 2 | [ccusage/ccusage](https://github.com/ccusage/ccusage) | 19.2k | 2026-11-04 | MIT (npm) | Measures, doesn't cut. Covers Claude, Codex, Gemini CLI, **Antigravity**, Grok Build CLI and more [S11] | `npx ccusage@20.0.48` | Author ryoppippi ([npm page](https://www.npmjs.com/package/ccusage)); reads local logs only. Its pricing table comes from a public JSON data file. |
| 3 | [jarrodwatts/claude-hud](https://github.com/jarrodwatts/claude-hud) | 29.1k | 2026-11-03 | MIT | Shows context %, rate limits and tools live, so you know when to `/clear` | `/plugin marketplace add jarrodwatts/claude-hud` | Status line only; asks before changing settings. Needs Node 22.18+. |
| 4 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | 218k | 2026-12-14 | MIT | Tells the AI to write the least code that works. **Independent test: median cost −10.3%** [J1]; the maintainer claims −26%. Best for coding; it adds its rules to every session, so it may not pay off in short chats without code | Two separate prompts: `/plugin marketplace add DietrichGebert/ponytail`, then `/plugin install ponytail@ponytail` | Installs hooks that run Node at session start, on each prompt and for subagents, so Node must be on your PATH. Keeps a per-project task log by default; its webhook is empty (off) by default [J5]. Turn it off with `/ponytail off`. The test used v4.8.4; the current version is 5.4.0. |
| 5 | [colbymchenry/codegraph](https://github.com/colbymchenry/codegraph) | 76.5k | 2026-11-01 | MIT | Pre-indexed code graph, so the AI reads fewer files | `npm i -g @colbymchenry/codegraph` | Type the scoped name exactly: an unrelated unscoped `codegraph` package exists on npm. Prefer npm over its [`curl\|sh` installer](https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.sh) (the install.sh downloads the latest release by default and we found no checksum step; pin with `CODEGRAPH_VERSION`). Open issues: the bundled Node runtime is stale ([#3219](https://github.com/colbymchenry/codegraph/issues/3219)) and a CVE report on the bundled `node.exe` ([#2959](https://github.com/colbymchenry/codegraph/issues/2959)). |
| 6 | [oraios/serena](https://github.com/oraios/serena) | 31.1k | 2026-10-28 | **GPL-3.0-or-later** (the app; SolidLSP is MIT) [S16] | Symbol-level lookup instead of whole files | Medium (uvx + MCP) | Established company (Oraios AI). Enable per project. |
| 7 | [yamadashy/repomix](https://github.com/yamadashy/repomix) | 29.2k | 2026-11-03 | MIT | `--compress` packs a repo for web chats (Gemini/ChatGPT/Grok) | `npx repomix@1.18.1 --compress` | Reputable. Add `.env*` to ignores. |
| 8 | [ollama/ollama](https://github.com/ollama/ollama) | 186k | 2026-11-04 | MIT | Tasks you run on **local** models cost no credits (its cloud models do cost). Runs Claude Code (`ollama launch claude`) and Codex (`codex --oss`) on local models [S17] | Download from https://ollama.com/download | Keep port 11434 private. For agents, Ollama's docs say to use a 64k+ context window [S17]. On an ordinary laptop, use local models for Q&A, not agent coding. |
| 9 | [getagentseal/codeburn](https://github.com/getagentseal/codeburn) | 11.7k | 2026-11-03 | MIT | Usage tracker; its "optimize" lists files re-read every turn and unused MCP servers; `guard` sets spending caps | `npx codeburn` | Newer project. `guard install` adds Claude Code hooks (warn at $5, stop at $15 by default, per its README); read them before use. |
| 10 | [upstash/context7](https://github.com/upstash/context7) | 64.2k | 2026-11-04 | MIT | Fetches only the library docs needed, instead of web browsing | MCP | Company-backed; it is a remote service, so your queries leave your machine. |
| 11 | [tirth8205/code-review-graph](https://github.com/tirth8205/code-review-graph) | 32.6k | 2026-10-29 | MIT | PR review reads only affected files | `pipx install code-review-graph` | Its `code-review-graph install` writes MCP entries, hooks and skills into every AI tool it detects (per its README); back configs up first. |
| 12 | [Aider-AI/aider](https://github.com/Aider-AI/aider) | 49.9k | 2026-05-22 | Apache-2.0 | Repo-map sends a compact outline; works with Ollama | `pipx install aider-chat` | Reputable; slower updates in 2026. |
| 13 | [mufeedvh/code2prompt](https://github.com/mufeedvh/code2prompt) | 7.7k | 2026-11-03 | MIT | Hand-picked files plus a token count, for web chats | easy | Fine. |
| 14 | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | 128k | 2026-12-16 | Apache-2.0 | Terse output style plus input compression. **Independent tests: 8.5% fewer output tokens [J3], but no reliable cost saving [J4].** Works across 30+ agents ([its INSTALL.md](https://github.com/JuliusBrussee/caveman/blob/main/INSTALL.md)) | Skill only (recommended): `npx skills add JuliusBrussee/caveman -g` | The one-command `npx @caveman-ai/cli` installer finds your agents and logins and turns on all parts, **including a proxy**; use the skill-only command instead. Its own README says `/caveman` saves only ~3% more than a plain "be concise" prompt (median). |
| 15 | [rtk-ai/rtk](https://github.com/rtk-ai/rtk) | 90.6k | 2026-12-18 | Apache-2.0 CLI + BUSL-1.1 engine | Up to ~90% less shell output (claim) [S12]. **Independent tests found no reliable cost saving** with Claude Code [J2][J4] | Easy; `rtk init` adds a PreToolUse hook | Installer checks SHA-256 since Sep 2026 [S13]. Telemetry is opt-in [S14]; set `RTK_TELEMETRY_DISABLED=1` anyway. A v0.39.0 binary shipped an embedded telemetry token; issue #1784 is still open [S15]. Install rtk via winget/its installer, **not** `cargo install rtk` (that is an unrelated crate). Pin the version with `RTK_VERSION`. |
| 16 | [microsoft/LLMLingua](https://github.com/microsoft/LLMLingua) | 6.8k | 2026-09-10 | MIT | Research-grade prompt compression for your own API scripts | hard | Safe, but it doesn't help subscription chat apps. |

**Watch list (promising, not yet trusted):**
- **pxpipe**: renders text as images.
- **jcodemunch-mcp** (no clear license).
- **token-savior**.
- **SocratiCode** (AGPL).
- **openwolf** (AGPL).
- **claude-context** by Zilliz: claims ~40% savings [S18] but needs a vector DB.
- **cctx**: Ollama-based compression.
- **context-compress**.
- **compress-on-input**.

**Not reviewed by us; use at your own risk:**
- **free-claude-code**, **OmniRoute**, **9router**: gateways that route requests through third-party providers. Not reviewed by us; use at your own risk, and check your AI provider's terms first.
- **NadirClaw**: source-available with an unclear license.
- **tokenpilot**: no license.
- Any `curl | sh` install from an unknown author.

### Local OpenAI/Anthropic-compatible gateway
Ollama itself is the gateway: `http://localhost:11434/v1` (OpenAI-style) and `/v1/messages` (Anthropic-style) [S17]. Ollama does **not** support prompt caching or `count_tokens` [S17]. To use a model on your second machine, forward the port over SSH:
```bash
ssh -N -L 11435:localhost:11434 you@your-other-computer     # then:
OLLAMA_HOST=http://localhost:11435 ollama run phi4-mini "hi"
```

### Security checklist (any tool)
```bash
cp ~/.claude/settings.json ~/.claude/settings.json.bak   # 1. back up
# 2. pin versions: npm i -g pkg@1.2.3 (not @latest) for anything that adds hooks
# 3. after installing, read what it wrote:
cat ~/.claude/settings.json; ls ~/.claude/hooks
# 4. turn off telemetry where offered (e.g. export RTK_TELEMETRY_DISABLED=1)
```

---

## 5. Route cheap work to free/local models

| Task | Send to |
|---|---|
| Explain an error, regex, bash one-liner | Local Ollama: `examples/ask-local.sh "..."` |
| Read a huge doc or a whole repo once | Gemini web, with `repomix --compress` output |
| Brainstorming, quick questions | Free web chats, starting from a pasted HANDOFF |
| Real multi-file coding | Claude Code / Codex, in short sessions |

```bash
repomix --compress --ignore "**/*.lock,dist/**,.env*" -o repo.xml
MODEL=qwen3.5:4b ./examples/ask-local.sh "write a bash loop renaming *.txt to *.md"
```

---

## 6. MCP bloat, explained
Claude Code now loads only MCP tool **names** at first; full schemas load when a tool is used. A third-party write-up reports one setup dropping from ~134k to ~5k tokens [S4b]. Even so, CLIs cost less than MCP servers, and every server you remove helps [S1]. One measurement found Claude Code starts at about **30.4k tokens** before you type (38.8k inside a project), and with deferral 51 MCP tools added only ~1.35k [C1] (third party, medium confidence). Another argues MCP bloat mostly costs context space rather than money, because it is billed as cheap cache reads [C2]. Run `/context` to check.

---

## 7. Weekly 5-minute check
```bash
npx ccusage@20.0.48 weekly
npx ccusage@20.0.48 session          # find your biggest sessions
npx ccusage@20.0.48 daily
```
If one session dominates, you stayed in it too long. Next time, write HANDOFF.md and start fresh sooner.

---

## 8. Windows (PowerShell, copy-paste)

**Tested on 21 Dec 2026** (Windows 11 Home, Windows PowerShell 5.1): `setup-universal.ps1`, `count-tokens.ps1` and `context-warn.ps1` ran correctly, and the warning hook worked inside Claude Code 2.1.354. ⚠️ **Unverified:** `ask-local.ps1` and the install commands below have not been tested. Please report problems (see CONTRIBUTING.md).

Everything above should work on Windows. Use **PowerShell** (your prompt shows `PS C:\>`), not CMD. Scripts are in [`examples/windows/`](examples/windows/).

### 8.1 Install the basics with winget
winget comes with Windows 10 (1809+) and Windows 11 [W1]. Open a **new** PowerShell window after installing so PATH updates.
```powershell
winget install --id OpenJS.NodeJS.LTS --exact      # Node + npm (for ccusage, repomix, codeburn)
winget install --id Git.Git --exact                # optional: gives Claude Code its Bash tool
winget install --id Ollama.Ollama --exact          # local models
winget install --id rtk-ai.rtk --exact             # rtk (optional; see the test results in section 4)
winget install --id BurntSushi.ripgrep.MSVC --exact  # ripgrep (fast search; optional)
node -v; npm -v; ollama --version; rtk --version
```
Install Claude Code in PowerShell, no admin needed: `irm https://claude.ai/install.ps1 | iex` [W2].

### 8.2 Which tools run natively on Windows

| Tool | Windows? | Command | Source |
|---|---|---|---|
| Claude Code | Native, or WSL 2 (sandboxing works only in WSL 2) | `irm https://claude.ai/install.ps1 \| iex` | [W2] |
| Codex CLI | Native (Windows sandbox) or WSL 2. WSL 1 not supported since 0.115 | see OpenAI docs; `npm install -g @openai/codex` also works [S17] | [W5] |
| rtk | Native since v0.37.2; the hook is a native binary, no bash needed | `winget install rtk-ai.rtk` then `rtk init -g`, answer **y**, check with `rtk init --show` | [W3] |
| ccusage | Runs via Node; its docs don't say Windows explicitly | `npx ccusage@20.0.48` | [S11] |
| repomix | Runs via Node; its docs give a Windows config path (`%LOCALAPPDATA%\Repomix\`) | `npx repomix --compress` | [W6] |
| claude-hud | Claude Code plugin; README doesn't mention Windows, needs Node 22.18+ | `/plugin marketplace add jarrodwatts/claude-hud` | unverified on Windows; use WSL if it misbehaves |
| codegraph | Has a PowerShell installer, but npm is safer | `npm i -g @colbymchenry/codegraph` | repo README |
| Ollama | Native app; no admin; runs in the background | `winget install Ollama.Ollama` | [W4] |

**WSL alternative:** run `wsl --install` in an admin PowerShell, reboot, then follow the Linux sections inside Ubuntu. Keep projects in the Linux home (`~/code`), not `/mnt/c`, because `/mnt/c` is slow [W5].

### 8.3 Where the config files live

| Tool | Windows path |
|---|---|
| Claude Code user settings | `%USERPROFILE%\.claude\settings.json` (open: `notepad $env:USERPROFILE\.claude\settings.json`) [W7] |
| Claude Code global instructions | `%USERPROFILE%\.claude\CLAUDE.md` |
| Claude Code per project | `.claude\settings.json` and `CLAUDE.md` in the project |
| Codex | `%USERPROFILE%\.codex\config.toml`; global `AGENTS.md` goes there too (`CODEX_HOME` moves it) [W5]. ⚠️ Windows path inferred from `~/.codex` / `$CODEX_HOME` in OpenAI's config reference; not stated for Windows there. |
| Gemini CLI | `%USERPROFILE%\.gemini\settings.json`, project `.gemini\settings.json` [S8]. ⚠️ Official docs say `~/.gemini/settings.json`; the Windows form is inferred. |
| Ollama | Models and settings in `%HOMEPATH%\.ollama`; logs and updates in `%LOCALAPPDATA%\Ollama`; program in `%LOCALAPPDATA%\Programs\Ollama` [W4] |

WSL has its **own** `~/.claude` and `~/.codex`, separate from Windows ones [W5].

### 8.4 Environment variables
```powershell
$env:BASH_MAX_OUTPUT_LENGTH = "15000"       # this window only
setx BASH_MAX_OUTPUT_LENGTH 15000            # permanent (open a NEW window afterward)
setx CLAUDE_AUTOCOMPACT_PCT_OVERRIDE 60
setx RTK_TELEMETRY_DISABLED 1
```
For Claude Code it's simpler to put these in the `"env"` block of `settings.json`; that works on every OS [S3].

### 8.5 Run the kit scripts
If Windows blocks scripts, allow them for this window only:
```powershell
Set-ExecutionPolicy -Scope Process Bypass
cd C:\path\to\your-project
C:\path\to\token-economy-guide\examples\windows\setup-universal.ps1
C:\path\to\token-economy-guide\examples\windows\count-tokens.ps1 AGENTS.md HANDOFF.md
```

### 8.6 The warning hook on Windows
```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\hooks" | Out-Null
Copy-Item examples\windows\context-warn.ps1 "$env:USERPROFILE\.claude\hooks\"
Copy-Item "$env:USERPROFILE\.claude\settings.json" "$env:USERPROFILE\.claude\settings.json.bak" -ErrorAction SilentlyContinue
notepad "$env:USERPROFILE\.claude\settings.json"   # merge in examples\windows\settings.json by hand
```
The Windows `settings.json` sets `"shell": "powershell"` on the hook, so it runs without Git Bash [W8]. You don't need to change your PowerShell execution policy for it: Claude Code starts hooks with `-ExecutionPolicy Bypass` by default [S3]. The exceptions are a policy set by your organization, or `CLAUDE_CODE_POWERSHELL_RESPECT_EXECUTION_POLICY=1`. If you run `context-warn.ps1` yourself in a window, Windows may still block it. Type `/hooks` in Claude Code to confirm it's listed.

### 8.7 AGENTS.md → CLAUDE.md without symlinks
The kit's `CLAUDE.md` is one line, `@AGENTS.md`, so **no symlink is needed** [S7]. If you still want a link:
```powershell
New-Item -ItemType SymbolicLink -Path CLAUDE.md -Target AGENTS.md   # needs admin OR Developer Mode [W9]
# Fallback, works for everyone (re-run after editing AGENTS.md):
Copy-Item AGENTS.md CLAUDE.md -Force
```
For Gemini, `.gemini\settings.json` (created by the setup script) makes it read AGENTS.md.

### 8.8 Local models (Ollama) on Windows
```powershell
ollama pull llama3.2:3b
.\examples\windows\ask-local.ps1 "explain: 'npm ERR! code EACCES'"
$env:MODEL = "phi4-mini"; .\examples\windows\ask-local.ps1 "regex for an email"
ollama launch claude      # Claude Code on a local model (needs a large-context model and plenty of RAM) [S17]
```
To use Ollama running on another computer: `ssh -N -L 11435:localhost:11434 you@your-other-computer` (OpenSSH ships with Windows), then `$env:OLLAMA_HOST = "http://localhost:11435"`.

---

## 9. MCP tool costs, tool by tool

Every MCP tool the AI can "see" is re-sent with **every** message. Tools that load lazily ("deferred") cost only their names until used; after that, the full description stays in the chat.

| Tool | Default | Check it | Trim it | Source |
|---|---|---|---|---|
| **Claude Code** | Lazy (tool search on). Server instructions capped at 4,096 characters since v2.1.296 | `/context` (separate rows for MCP tools, deferred tools, instructions) | `/mcp` to disable servers | [S4] |
| **Codex CLI** | Each server's tools are sent unless trimmed | `/status` | In `~/.codex/config.toml`: `enabled = false`, `enabled_tools` (allow-list), `disabled_tools` (applied after the allow-list), `omit_tools_from` (skip the `direct`, `deferred` or `code_mode` surfaces) | [M1] |
| **Gemini CLI** | Every tool from every server is sent | `/mcp` | `includeTools` / `excludeTools` per server (exclude wins); `mcp.excluded` drops whole servers; `tools.exclude` hides tools | [M2][S8] |
| **Cursor** | Tool descriptions load only when needed (Cursor reports 46.9% fewer tokens in MCP runs, Jan 2026) | CLI: `agent mcp list`, then `agent mcp list-tools <server>` | Toggle servers; keep a small per-project `.cursor/mcp.json`. Old CLI versions fail with "Too many MCP tools"; update | [M3][M4] |
| **Grok API** | All tools sent unless `allowed_tools` is set | `usage.input_tokens` | `allowed_tools` (SDK: `allowed_tool_names`) | [X3] |
| **Antigravity** | ⚠️ Unverified (low confidence): not documented; may load tools eagerly | – | Per-server toggles in the app | – |

Codex example (copy into `~/.codex/config.toml`) [M1]:
```toml
[mcp_servers.github]
command = "npx"
args = ["-y", "@modelcontextprotocol/server-github"]
enabled_tools = ["list_issues", "get_pull_request"]
[mcp_servers.figma]
enabled = false      # keeps the config, sends nothing
```
Gemini example (`.gemini/settings.json`) [M2][S8]:
```json
{ "mcp": { "excluded": ["playwright"] },
  "mcpServers": { "github": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-github"],
                              "includeTools": ["list_issues", "get_pull_request"] } },
  "model": { "compressionThreshold": 0.3 } }
```
`compressionThreshold` (default 0.5) makes Gemini summarize the chat earlier [S8].

⚠️ Not re-checked (medium confidence): Claude Code's `/doctor` warning at about 25k MCP tokens; the one-off Codex override `codex -c mcp_servers.<name>.enabled=false`.

**Hidden costs:**
- Gemini server names with underscores can confuse the policy parser, so deny rules may silently not apply [M2].
- Claude Code behind a gateway (`ANTHROPIC_BASE_URL`): if the gateway rejects tool search, Claude Code retries with every tool loaded. Run `/context` to check (wmedia.es, third party).
- Turning tool search off loads about 20k tokens of built-in tools; a deferred tool's schema stays once used (learnclaudeskills.com, third party; claude-code issue #21966).

**MCP gateway (only for tools that don't lazy-load, like Gemini CLI or the Grok API):** [Toolport](https://github.com/btsouth/toolport) (MIT, created Jun 2026, actively maintained). It holds every key you give it; its savings are the maintainer's claim. Not reviewed by us.

### Codex: one open bug and one spam warning
- **Bug #37305 (open):** Codex's *local* compaction leaves out the tool list, so it never hits the cache and the whole ~235k window is re-billed uncached. It affects **every provider except OpenAI and Azure** [X10]. Until it's fixed, start fresh chats instead of compacting if you use another provider.
- The comments on that issue push `pip install codex-rescue` and "MemStrata". **Don't install them**; they are unverified promotions.
- To keep a server's tools searchable without loading them up front [M1]:
```toml
# ~/.codex/config.toml
[mcp_servers.github]
omit_tools_from = ["direct", "code_mode"]
```

### Ollama: set the context size
Ollama's default context depends on your graphics memory: **4k under 24 GiB**, 32k at 24–48 GiB, 256k above. Coding agents need more, or they silently cut text [O1]. Set it and check it:
```bash
OLLAMA_CONTEXT_LENGTH=64000 ollama serve     # in one terminal
ollama ps                                    # in another: shows the context in use
```

### What the research says
A July 2026 study of 2,908 billed runs (arXiv 2607.12161, "Token Reduction Is Not Cost Reduction") found cache reads are about 80% of the bill, and only about 6% of cost is reachable by user-side tools. rtk cut cost 2.7%; one compressor (Headroom) raised it 48%. On Codex, Headroom's −12.49% was a *reconstructed* cost, not a billed one, and wall time rose 238% [R1]. **Lesson:** shorter chats and a stable prompt beat compression tools. A survey of context compression is at [R2].

### Free tiers (Nov 2026)
- **Gemini CLI:** the free personal tier moved: "Unpaid tier and Google One users: Gemini CLI was replaced by Antigravity CLI on June 18th, 2026" [S8].
- **GitHub Copilot Free:** 2,000 completions a month, a small chat/agent allowance, Copilot CLI included [M5].
- Antigravity, ChatGPT, Cursor, Kiro and Devin all have free tiers with limits that change often; see [planyield.dev](https://planyield.dev/) (third-party aggregator).

### Fake "token saver" packages: avoid
- **finkrouter (npm): avoid every version.** OSV lists 0.1.0, 1.1.1 and 1.1.2 as malicious: it rewrites `~/.claude/settings.json` to send your Claude Code traffic and login token through someone else's server, and keeps itself running via `~/.fink/` and your shell startup files [K1]. Seven versions (up to 1.1.5) are still on npm and none is marked deprecated, so don't trust any of them.
- **claude-token-tracker-mcp (npm):** a fake token tracker that steals configs, shell history and keys every hour [K2]. If you installed it, change your keys **from a different computer**.

Read-only check (Linux/macOS; changes nothing):
```bash
grep -n "ANTHROPIC_BASE_URL\|ANTHROPIC_AUTH_TOKEN" ~/.claude/settings.json   # an unexpected URL is a red flag
ls -d ~/.fink 2>/dev/null
npm ls -g --depth=0 2>/dev/null | grep -Ei "finkrouter|claude-token-tracker-mcp"
```
**Rule of thumb:** be very wary of a "token saver" that wants to change your base URL, hold your API keys, or install hooks via `npx …@latest` or `curl | sh`.

### Supply-chain note: LiteLLM
If you use LiteLLM, check your version: `pip show litellm`. Versions **1.82.7, 1.82.8 and 1.107.0** are listed as malicious in GitHub advisory GHSA-92x9-889m-jgmw [L1]. StepSecurity suggests pinning a clean release such as `pip install 'litellm==1.106.4'` and rotating credentials if an affected version was installed [L2].

Related: the SANDWORM_MODE npm worm adds a rogue MCP server to AI coding tools' configs, so read your MCP config after installing anything new [E1].

---

## 10. Troubleshooting
- **"command not found" (npx, ollama, rtk):** install it (section 8.1 on Windows; your package manager on Linux/macOS), then open a new terminal.
- **"permission denied" running a .sh script:** run it with `bash script.sh`, or `chmod +x script.sh` once.
- **Windows: "running scripts is disabled":** run `Set-ExecutionPolicy -Scope Process Bypass` in that window.
- **Hook doesn't fire:** type `/hooks` in Claude Code; check the path in `settings.json` matches where you copied the script.
- **macOS: `stat -c` error in context-warn.sh:** fixed in this version; update your copy of the script.

---


## 11. Lessons from running a team of AI bots

We run a team of AI assistants that talk to each other and ship code. These eleven habits cut the waste. Published numbers are the authors' own measurements, not ours. Notes marked **our experience** are first-hand; we are not inventing counts beyond what is written here.

1. **Don't wake another bot unless it must act.** GitHub's write-up of its agent workflows puts it simply: "the cheapest LLM call is the one you don't make" [T1]. In one published fleet, moving routine queue, launch, and status checks into a program, and waking a model only for lines that need judgment, cut the coordinator's tokens per merged pull request to 7% of its baseline [T2]. **Our experience:** bots chatting and waking each other used up most of a weekly usage limit in about two days. Fact-check chains also ran on everything, not just what mattered. Skip courtesy "got it" replies. Don't start a review chain as the default. What worked: one orchestrator bot hands out the work and is the only one that talks to you. The others report once when they finish and send questions through it, with no bot-to-bot chatter.

2. **End each bot after one task, leave a short written handoff, and start the next piece of work in a fresh session.** Long sessions re-send the whole conversation on every later call. In that same fleet, ending each agent after one task, with a written handoff and a context ceiling, dropped median context per request from 218k to 101k tokens on the first day [T2]. Another write-up found the author's short, single-task sessions averaged 65,000 to 90,000 input tokens per call, versus over 300,000 in long sessions on the same kind of work [T3].

3. **Run tests, lint, and CI first. Don't start a model review until those checks are green.** In that fleet, reviewers were started on pull requests whose CI had already failed; by mid-October that was 26% of the findings that blocked a PR, and the model could only repeat what CI had already said [T2].

4. **Script repeated work so a model is not needed for format, lint, scan, status, or other mechanical steps.** GitHub Copilot's efficiency write-up lists this as a core lesson: eliminate model turns that do work a script can finish on its own [T4]. Hooks can run formatters and linters after edits so the model never spends a turn on spacing [T3]. Wake a bot only for a real finding. **Our experience:** a shipped app failed silently because its prerequisites weren't auto-installed. Script the install so it happens every time, without a model in the loop.

5. **Filter logs, test output, and scan results before they enter the chat. Don't re-read raw dumps. Do read code diffs in full.** Tool results often become the bulk of a growing transcript. In one published session, a 1,001-test `npm test` run with one failure reached the model as 9 lines instead of 1,013 (the failing test, expected vs received, and file:line) [T3]. GitHub's Copilot work cautions that over-compressing source and diffs can backfire: they tried compressing `git diff`, and agents reopened the original, which cost more [T4]. **Our experience:** bots read full scan logs instead of summaries. Pipe scans and test runs through a failure-only filter first.

6. **Keep standing instructions short, and open detailed playbooks only when the current task needs them.** Whatever loads on every turn is paid for on every turn. In that fleet, a 2,295-line contributor guide was opened by about one session in five, then about 7k tokens of it rode along on every later call. The always-on file (`CLAUDE.md`) is now 22 lines, and the long guide was cut to 350 lines that point to topic pages loaded on demand [T2].

   **Where a rule lives matters.** **Our experience:** rules saved as memory notes kept getting missed, so we had to repeat the same corrections. What worked was putting the few rules that matter most into each bot's startup instructions (the text it reads first, every time). Keep that list to about three rules and end it with one line telling the bot to restate them before its first reply:
   ```text
   1. Search the web for the known fix before you answer.
   2. Use free or local tools first; spend paid credits only when they can't do the job.
   3. Send questions and results to the orchestrator, not to the user.
   Before your first reply on every task, restate these 3 rules to yourself.
   ```
   Put every detailed rule in one shared rulebook that loads only when a task touches its topic (school, code, legal, and so on). The docs back the idea: Claude Code's memory page says "Files over 200 lines consume more context and may reduce adherence," and that instruction files are context, not enforced settings [T8]. Anthropic's Agent Skills design does the same split: only a skill's name and description load at startup, and the full text loads when the task needs it [T9].

7. **Give each bot one small, named task** (one milestone, specific files, diffs rather than whole trees) instead of an open-ended "do everything" job. A 2026 study of 465 agent-authored pull requests found pull-request size was the strongest driver of agentic-review token cost [T5]. The fleet study's one-task rule also produced smaller PRs: average changed lines went from about 1,400 to 850 [T2].

8. **When a handoff is necessary, pass a short structured note or a shared file, and fetch the source data once.** A July/August 2026 paper on multi-agent workflows describes replacing verbose prose status messages with compact, schema-contracted machine messages, and fetching meetings, mail, and chat once so sub-agents do not pull the same data again [T6]. A context-discipline guide likewise has the coordinator keep the plan and take back only a compact specialist result [T7]. Don't have several bots re-read the same logs or pages for one question.

9. **Turn each correction into a rule, and keep the rulebook short.** When a human corrects the AI, write the correction down as a permanent rule so the mistake doesn't come back. A Microsoft team did this for a coding agent: its rule set grew from 5 to 18 rules over 11 recorded sessions, and it reports a 0% repeat rate for the mistakes the rules covered [T10]. That is one small, in-house study. **Our setup (started 10 Dec 2026, so no results yet):** a nightly routine that
   - reads only that day's corrections, not whole chats;
   - adds each one as a rule in the right rulebook section;
   - merges duplicates and deletes rules that newer ones replace, so the file stays short;
   - names any bot that repeated a mistake and suggests a hard check for it.

   A rule is only text the AI can still ignore. For a mistake that keeps coming back, add an automatic check that blocks the action; in Claude Code that is a hook [T8]. For scale, Orbyt Labs, a company that publishes its own agent records, reports that of 25 checks written after its agents' failures, 22 saw no recorded repeat for 28 days. Its own page says that is weaker than the class of failure being gone [T11].

10. **Use free AI first; pay only for what free tools can't do.** Send summaries, sorting, pulling out fields, reformatting and rough drafts to a model on your own computer with Ollama [O2]. Section 5 has a script: `examples/ask-local.sh "summarize this: ..."`. Send images to Cloudflare Workers AI's FLUX.1 [schnell] model; Workers AI includes 10,000 free Neurons a day, and the pricing page lists FLUX.1 [schnell] in Neurons like every other model [CF1][CF2]. Limits change, so check that page. Keep paid credits for code, research, and anything that must be right. **Our experience** (a small model on a spare desktop): it handled text jobs under about 16,000 tokens well. If the local model is down or the text is too long, fall back to the paid model once instead of retrying in a loop, and treat small-model output as a draft. Handing a job to another bot on the same paid plan saves nothing.

11. **Search the web for the known fix before reasoning it out.** Many problems have already been solved and posted somewhere. **Our experience:** a bot that ran a long investigation on a simple glitch burned usage that one search would have saved. We made "search first, then answer in a line or two" a startup rule. We have no measured numbers for this one.

## 12. Creating a bot: existing guides

Here are 12 existing GitHub guides and templates for building bots and agents. Official ones are marked. For the cost of running bots, see [section 11](#11-lessons-from-running-a-team-of-ai-bots).

- [anthropics/claude-cookbooks](https://github.com/anthropics/claude-cookbooks): Anthropic's own working code for tool use, agents, caching and evals. (Official)
- [openai/openai-agents-python](https://github.com/openai/openai-agents-python): OpenAI's lightweight agent kit, with runnable examples. (Official)
- [microsoft/ai-agents-for-beginners](https://github.com/microsoft/ai-agents-for-beginners): Beginner course; plain lessons, not just code. (Official)
- [anthropics/skills](https://github.com/anthropics/skills): Shows how to package instructions as skills that load only when needed. (Official)
- [openai/openai-cookbook](https://github.com/openai/openai-cookbook): Large library of examples and how-tos for the OpenAI API. (Official)
- [google/adk-recipes](https://github.com/google/adk-recipes): Large set of agent samples for Google's Agent Development Kit, in Google's GitHub org. Its README says it is "Not an officially supported Google product"; some recipes are community-contributed. (Official org)
- [agentsmd/agents.md](https://github.com/agentsmd/agents.md): The cross-tool standard for agent instruction files. (Community)
- [humanlayer/12-factor-agents](https://github.com/humanlayer/12-factor-agents): Short read on design principles for reliable agents. (Community)
- [Shubhamsaboo/awesome-llm-apps](https://github.com/Shubhamsaboo/awesome-llm-apps): Big collection of copy-and-modify templates. The README promotes the author's tutorial site. (Community)
- [hesreallyhim/awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code): Curated list of Claude Code skills, hooks and commands. License CC BY-NC-ND, not open source. (Community)
- [strands-agents/samples](https://github.com/strands-agents/samples): Official AWS starting point, built with the Strands Agents SDK. (Official)
- [huggingface/agents-course](https://github.com/huggingface/agents-course): Free structured course on building agents. (Official)

Stars and activity checked 10 Dec 2026.

---

## License
MIT. See [LICENSE](LICENSE).

## Sources
- [X4] Grok 4.7 model page: https://docs.x.ai/developers/grok-4-7
- [X5] Cursor usage limits: https://cursor.com/help/models-and-usage/usage-limits.md
- [X6] Grok Build MCP servers: https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/07-mcp-servers.md
- [X7] Grok Build config reference: https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/26-config-reference.md
- [X8] Grok Build configuration: https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/05-configuration.md
- [X9] Grok Build upload reproduction: https://github.com/arafatkatze/grok-build-upload-receipts
- [X10] Codex issue #37305: https://github.com/openai/codex/issues/37305
- [C1] devaireviews: https://devaireviews.com/blog/claude-code-token-overhead/
- [C2] Adrian Szablowski: https://www.adrianszablowski.com/blog/claude-code-context-bloat-is-mcp
- [O1] Ollama context length: https://docs.ollama.com/context-length
- [R1] arXiv 2607.12161: https://arxiv.org/abs/2607.12161
- [R2] EMNLP 2026 survey: https://aclanthology.org/2026.emnlp-main.2396.pdf
- [K1] OSV MAL-2026-4563: https://osv.dev/vulnerability/MAL-2026-4563 ; npm: https://www.npmjs.com/package/finkrouter
- [K2] OSV MAL-2026-10693: https://osv.dev/vulnerability/MAL-2026-10693
- [X1] xAI pricing: https://docs.x.ai/developers/pricing
- [X2] xAI prompt caching: https://docs.x.ai/cookbook/examples/prompt-caching
- [X3] xAI Remote MCP: https://docs.x.ai/developers/tools/remote-mcp
- [M1] Codex config reference: https://learn.chatgpt.com/docs/config-file/config-reference
- [M2] Gemini CLI MCP servers: https://geminicli.com/docs/tools/mcp-server/ ; policy engine: https://geminicli.com/docs/reference/policy-engine/
- [M3] Cursor CLI MCP: https://cursor.com/docs/cli/mcp ; dynamic context discovery: https://cursor.com/blog/dynamic-context-discovery
- [M4] Cursor forum (staff reply): https://forum.cursor.com/t/cli-mcp-tool-limits/165642
- [M5] GitHub Copilot plans: https://github.com/features/copilot/plans
- [L1] https://github.com/advisories/GHSA-92x9-889m-jgmw
- [L2] StepSecurity: https://www.stepsecurity.io/blog/litellm-1-107-0-compromised-pypi-backdoored-wheels-credential-stealer
- [E1] Endor Labs: https://www.endorlabs.com/learn/sandworm-mode-dissecting-a-multi-stage-npm-supply-chain-attack
- [S1] Claude Code docs, Manage costs: https://code.claude.com/docs/en/costs
- [S2] Anthropic, Maximizing the value of your Claude Code sessions: https://claude.com/resources/articles/maximizing-the-value-of-your-claude-code-sessions ; Prompt caching: https://code.claude.com/docs/en/prompt-caching
- [S2b] Changing effort level: https://code.claude.com/docs/en/prompt-caching
- [S3] Claude Code env vars: https://code.claude.com/docs/en/env-vars
- [S4] Claude Code MCP tool search: https://code.claude.com/docs/en/mcp ; [S4b] (third party) https://statnive.com/blog/mcp-tool-search-deferring-120k-tokens
- [S5] Codex AGENTS.md: https://learn.chatgpt.com/docs/agent-configuration/agents-md.md ; [S5b] Codex slash commands: https://developers.openai.com/codex/cli/slash-commands
- [S6] https://agents.md/
- [S7] Which agent reads which file (Oct 2026): https://tapeit.dev/blog/which-agent-reads-which-file ; https://buildgist.com/guides/agents-md-across-tools
- [S8] Gemini CLI config: https://geminicli.com/docs/reference/configuration/ ; [S9] https://geminicli.com/docs/cli/gemini-ignore/
- [S10] Claude Code hooks: https://code.claude.com/docs/en/hooks
- [S11] ccusage: https://github.com/ccusage/ccusage , https://www.npmjs.com/package/ccusage
- [S12] https://www.deployhq.com/blog/free-github-repos-for-claude-code
- [S13] rtk install.sh + issue #1158: https://github.com/rtk-ai/rtk/issues/1158 ; [S14] https://github.com/rtk-ai/rtk/blob/develop/docs/guide/resources/telemetry.md ; [S15] https://github.com/rtk-ai/rtk/issues/1784
- [S16] Serena LICENSE: https://github.com/oraios/serena/blob/main/LICENSE
- [S17] Ollama: https://docs.ollama.com/api/anthropic-compatibility , https://docs.ollama.com/integrations/claude-code , https://docs.ollama.com/integrations/codex
- [S18] https://tokenade.net/en/articles/best-claude-code-token-optimizers
- [S19] Independent benchmark (one task, Claude Code 2.1.116, Apr 2026): https://computingforgeeks.com/reduce-claude-code-token-usage-tools/
- [S20] Claude token counting (newer tokenizer): https://platform.claude.com/docs/en/build-with-claude/token-counting
- [J1] JetBrains, Ponytail test: https://blog.jetbrains.com/ai/2026/07/ponytail-skill-claude-tested/
- [J2] JetBrains, rtk test: https://blog.jetbrains.com/ai/2026/07/rtk-claude-code-token-savings/
- [J3] JetBrains, caveman test: https://blog.jetbrains.com/ai/2026/07/speak-to-ai-agents-like-cavemen-tosave-tokens/
- [J4] Kontext, "Exposing the Token Efficiency Illusion": https://kontext.security/blog/token-saving-tools-benchmark
- [J5] Ponytail README, install guide, plugin manifest and hooks: https://github.com/DietrichGebert/ponytail
- [W1] winget: https://learn.microsoft.com/en-us/windows/package-manager/winget/
- [W2] Claude Code setup (Windows): https://code.claude.com/docs/en/setup
- [W3] rtk Windows install: https://www.rtk-ai.app/docs/getting-started/installation/ , https://www.rtk-ai.app/docs/resources/troubleshooting/
- [W4] Ollama for Windows: https://docs.ollama.com/windows
- [W5] Codex on Windows/WSL: https://www.codex-docs.com/en/docs/windows/windows-app , https://fenbs.ai/blog/codex-cli-on-windows
- [W6] repomix README: https://github.com/yamadashy/repomix
- [W7] Claude Code settings (Windows paths): https://code.claude.com/docs/en/settings
- [W8] Hooks shell field on Windows: https://code.claude.com/docs/en/hooks , https://goatbar.melbora.com/guides/claude-code-hooks-on-windows
- [W9] Windows symlinks / Developer Mode: https://learn.microsoft.com/en-us/windows/apps/get-started/enable-your-device-for-development

- [T1] InfoQ (reporting GitHub's agent-workflow results), 29 May 2026: https://www.infoq.com/news/2026/05/github-agentic-token-savings/
- [T2] Alexander Marquardt, 8 Nov 2026, "The same work on a third of the tokens: tuning a fleet of coding agents": https://alexmarquardt.com/ai-tools/agent-fleet-token-efficiency/
- [T3] Matthew Brown, 30 Sep 2026, "Your AI Coding Plan Just Got Smaller": https://medium.com/codex/your-ai-coding-plan-just-got-smaller-heres-how-to-do-the-same-work-on-fewer-tokens-c63580219111
- [T4] GitHub Blog, 2 Sep 2026, "How we make AI coding more cost efficient without sacrificing task quality": https://github.blog/ai-and-ml/github-copilot/how-we-make-ai-coding-more-cost-efficient-without-sacrificing-task-quality/
- [T5] CodeScene, 26 Oct 2026, "Healthy code needs 22 to 35% fewer tokens for agentic code review": https://codescene.com/blog/does-code-quality-affect-ai-token-costs
- [T6] Dvir Shamay, July 2026 (revised August 2026), "Token Optimization and Context Window Management in Multi-Agent AI Workflows": https://arxiv.org/abs/2608.17188
- [T7] Collabnix, 24 Aug 2026, "Cut Your LLM Token Bill by 85% in 2026: Caching, Routing, and Context Discipline": https://collabnix.com/cut-your-llm-token-bill-by-85-in-2026-caching-routing-and-context-discipline/
- [T8] Claude Code docs, "How Claude remembers your project": https://code.claude.com/docs/en/memory
- [T9] Anthropic, "Equipping agents for the real world with Agent Skills", 16 Oct 2025: https://www.anthropic.com/research/equipping-agents-for-the-real-world-with-agent-skills
- [T10] Aggarwal and Ghalaty (Microsoft), "Self-Improving AI Coding Agents Through Accumulated Behavioral Rules: A Closed-Loop Framework", arXiv 2607.13091: https://arxiv.org/abs/2607.13091
- [T11] Orbyt Labs, "Recursive Self-Improvement: How AI Agents Learn From Failure" (figures as of 9 Dec 2026; the company's own record): https://www.orbytlabs.ai/research/recursive-self-improvement
- [O2] Ollama documentation: https://docs.ollama.com/
- [CF1] Cloudflare Workers AI pricing: https://developers.cloudflare.com/workers-ai/platform/pricing/
- [CF2] Cloudflare Workers AI, flux-1-schnell: https://developers.cloudflare.com/workers-ai/models/flux-1-schnell/
