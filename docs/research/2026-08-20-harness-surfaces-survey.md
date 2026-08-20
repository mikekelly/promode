# Harness agent-configuration survey: Codex + Grok Build

**Provenance:** web research by a promode:high-level-worker dispatch, 2026-08-20, documentation-only — **no live CLI runs; every fact below is docs-derived and unverified on a real binary.** Commissioned as raw material for per-harness promode install playbooks (the multi-harness / URL-distribution design conversation, 2026-08-20). Claude Code is deliberately absent — its facts live in the opinion register's Harness-pinned block.

**Currency:** Codex docs read 2026-08-20 at `learn.chatgpt.com` (pages carry **no visible date/version**; latest `openai/codex` release tag at read time = `rust-v0.149.0-alpha.4`, published 2026-08-20; locally installed at capture time: codex-cli 0.148.0). Grok Build docs read from `xai-org/grok-build@main` user guide, last commit 2026-08-19, mirrored at `docs.x.ai/build` (binary at research time: 0.2.106; by capture time the local install had jumped to **grok 1.0.5** — a GA-style re-versioning; expect doc/binary skew and treat mismatches as probe findings).

**Labels:** **[D]** documented in official docs · **[C]** community/third-party reported · **[NF]** not found in the public record.

---

## 1. OpenAI Codex (Codex CLI / Codex agent, 2026)

| Surface | Status | Fact |
|---|---|---|
| Orientation file | [D] | `AGENTS.md`, plus `AGENTS.override.md` per level; extra names via `project_doc_fallback_filenames` |
| Locations read | [D] | Global `~/.codex/` (or `$CODEX_HOME`), then project root (usually git root) → cwd, one file per directory |
| Merge | [D] | Concatenated root-down, blank-line joined; deeper file wins (appears later); **at most one file per directory**; empty files skipped |
| Size cap | [D] | `project_doc_max_bytes`, **32 KiB default**; adding stops at the cap |
| Build timing | [D] | Instruction chain built "once per run; in the TUI this usually means once per launched session" |
| Subagents | [D] | Yes. Built-ins `default`, `worker`, `explorer` |
| Custom roles | [D] | Standalone **TOML** files in `~/.codex/agents/` or `.codex/agents/`; required `name`, `description`, `developer_instructions` |
| Subagents inherit AGENTS.md? | **[NF]** | Not stated either way — see below |
| Subagent nesting | **[NF]** | Depth limit not documented |
| Hooks | [D] | 11 events incl. `SessionStart` **and** `SubagentStart`, both context-injecting |
| Per-project config | [D] | `.codex/config.toml`, trust-gated, with an ignored-key list |
| URL fetch from chat | [D] | No general fetch-a-URL tool documented; `web_search` modes; agent shell network **off** by default |

### AGENTS.md semantics [D]

Precedence: (1) global — `~/.codex/AGENTS.override.md` if present, else `~/.codex/AGENTS.md`, "only the first non-empty file at this level"; (2) project — from project root down to cwd, each directory checked for `AGENTS.override.md`, then `AGENTS.md`, then `project_doc_fallback_filenames`. "Codex concatenates files from the root down, joining them with blank lines. Files closer to your current directory override earlier guidance because they appear later in the combined prompt." A directory's `AGENTS.md` is **ignored** when an override exists beside it. Also documented: a `## Code Review Rules` section is consumed by Codex code review on GitHub.

Source: https://learn.chatgpt.com/docs/agent-configuration/agents-md (canonical; `developers.openai.com/codex/guides/agents-md` 308-redirects here).
[C] only: a `--print-instructions` flag dumping the merged chain (codex.danielvaughan.com, Apr 2026) — **not** in official docs.

### Subagents / custom roles [D]

Custom agent files "load as configuration layers for spawned sessions, so custom agents can override the same settings as a normal Codex session config" — optional keys include `model`, `model_reasoning_effort`, `sandbox_mode`, `mcp_servers`, `skills.config`. Resolution: explicit spawn value → `[agents]` default → parent's value, then the agent file overrides. Global keys: `agents.enabled` (default true), `agents.max_concurrent_threads_per_session` (legacy alias `agents.max_threads`), `agents.default_subagent_model`, `agents.default_subagent_reasoning_effort`, `agents.interrupt_message`. Roles can also be declared inline: `agents.<name>.config_file`, `agents.<name>.description`. A custom name matching a built-in takes precedence. Subagents inherit sandbox policy and permission mode.

Spawning is **model-decided, not a documented tool name**: "Codex can also delegate when applicable project or skill instructions request it"; the docs describe triggering only in prose ("spawn two agents", "use one agent per point").

Source: https://learn.chatgpt.com/docs/agent-configuration/subagents

**The AGENTS.md-reaches-subagents question is unanswerable from the public record.** The only official sentence linking the two is about *triggering*: "Current local Codex releases delegate when you ask directly or when applicable `AGENTS.md` or skill instructions request it." There is no statement that a spawned agent does or does not receive the project instruction chain. (A `WebFetch` summariser asserted it does; the page text does not support that — treat as unverified.)

[C] `openai/codex` issue #15250 (closed 2026-03-20, 16 comments): repo-local `.codex/agents/*.toml` reported not visible from tool-backed Codex sessions exposing a `spawn_agent` tool surface, contrary to docs. Notable both as a docs-vs-behaviour gap and as the only sighting of a spawn tool name (`spawn_agent`). Not verified beyond the issue metadata + opening body.

### Hooks [D]

Events — during a turn: `PreToolUse`, `PermissionRequest`, `PostToolUse`, `PreCompact`, `PostCompact`, `UserPromptSubmit`, `SubagentStop`, `Stop`; at session/subagent start: `SessionStart`, `SubagentStart`; main-thread end: `SessionEnd` ("doesn't run for subagents").

Locations: `~/.codex/hooks.json`, `~/.codex/config.toml` (inline `[hooks]`), `<repo>/.codex/hooks.json`, `<repo>/.codex/config.toml`, plus plugin-bundled `hooks/hooks.json`. "If more than one hook source exists, Codex loads all matching hooks. Higher-precedence config layers don't replace lower-precedence hooks." Project-local hooks load only in a trusted project; non-managed command hooks need trust review (`--dangerously-bypass-hook-trust` bypasses per invocation).

Injection: `SessionStart` — matcher on `source` (`startup`, `resume`, `clear`, `compact`); "Plain text on `stdout` is added as extra developer context", or JSON `hookSpecificOutput.additionalContext`. After compaction, `source: "compact"` hooks run before the next model request, delivering context to the immediate continuation mid-turn. `SubagentStart` — matcher on `agent_type`; input adds `agent_id`, `agent_type`; "**Plain text on stdout is added as extra developer context for the subagent**"; `continue: false` does not stop the subagent. Common output fields: `continue`, `stopReason`, `systemMessage`, `suppressOutput`. Output size: default **~2,500-token** threshold, overrideable per handler with `additionalContextLimit` (0 = no limit); oversized output spills to disk and sends a preview. Subagent hooks use the **parent session id**.

**[NF]:** whether `SessionStart` itself fires for a subagent's own session. `SessionEnd` explicitly excludes subagents and `SubagentStart` exists separately, but no sentence states `SessionStart` is main-agent-only. This is exactly the bit a main-agent-only-injection objective binds on — it needs a live probe, not the docs.

Source: https://learn.chatgpt.com/docs/hooks

### Commands / skills / config [D]

Skills are the current surface (`~/.codex/skills`, `/skills`, arbitrary paths via `skills.config` entries with `path` + `enabled`). **Custom prompts are deprecated in favour of skills**: `~/.codex/prompts/*.md`, top-level Markdown only, invoked as `/prompts:<name>`; restart needed after edits.

Config: user `~/.codex/config.toml`; **project-scoped `.codex/config.toml` exists but loads only when the project is trusted**, and cannot override machine-local keys — `openai_base_url`, `chatgpt_base_url`, `apps_mcp_product_sku`, `model_provider`, `model_providers`, `notify`, `profile`, `profiles`, `experimental_realtime_ws_base_url`, `otel` are ignored there. Profiles live at `$CODEX_HOME/<name>.config.toml` (`--profile`). `projects.<path>.trust_level` marks trust; untrusted projects "skip project-scoped `.codex/` layers, including project-local config, hooks, and rules". Admin-enforced `requirements.toml` can constrain e.g. `allowed_sandbox_modes`, `allowed_web_search_modes`. `experimental_instructions_file` is deprecated → `model_instructions_file`.

Sources: https://learn.chatgpt.com/docs/config-file/config-reference · https://developers.openai.com/codex/custom-prompts

### Network / URL fetch [D]

`web_search = disabled | cached | indexed | live`, **default `"cached"`** — "cached uses an OpenAI-maintained index without external web access; indexed permits external access only when gated by the search index; if you use `--yolo` or another full access sandbox setting, it defaults to `"live"`". Sandbox modes: `workspace-write` (default for version-controlled folders) and `read-only`; macOS Seatbelt, Linux bwrap+seccomp, Windows WSL2/native. "By default, the agent runs with network access turned off"; enable via `[sandbox_workspace_write] network_access = true`. So: **no documented "fetch this URL and read it" tool in the CLI**; instructions in a remote file reach the agent only via `web_search = "live"` retrieval or an explicitly network-enabled shell. Approval policies: `on-request`, `never`, `untrusted`.

Source: https://learn.chatgpt.com/docs/agent-approvals-security

---

## 2. Grok Build (xAI)

Product name **confirmed [D]**: "Grok Build", CLI binary `grok`, repo `xai-org/grok-build` (Apache-2.0), docs at `docs.x.ai/build/*` where the vendor is styled **"SpaceXAI"**. [C] launch: early beta 2026-05-14 (SuperGrok Heavy), broadened 2026-05-25 — press coverage, launch date not verified against an official dated page.

| Surface | Status | Fact |
|---|---|---|
| Orientation files | [D] | `Agents.md`, `Claude.md`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENT.md`, `AGENTS.md` — **every** match in a directory loads |
| Rules dirs | [D] | `<dir>/.grok/rules/`, `.claude/rules/`, `.cursor/rules/` (all `*.md`), plus home-level equivalents |
| Merge | [D] | Home rules first, then repo root → cwd; deeper wins; alphabetical within a rules dir |
| Size cap | [D] | **None** — "loaded in full; there is no character cap and no truncation" |
| Subagents | [D] | Yes, `spawn_subagent` tool; **max nesting depth 1**, enforced with a depth-limit error |
| Custom roles | [D] | Agent definitions (`.md`) in `.grok/agents/`, `~/.grok/agents/`; roles (`[subagents.roles.*]`, `.grok/roles/*.toml`); personas (`[subagents.personas.*]`, `.grok/personas/*.toml`) |
| Subagents inherit AGENTS.md? | **[NF]** | Never stated |
| Hooks | [D] | 15 events; `SessionStart` **"does not fire for a subagent's own session"** |
| Session-start context injection | [D] | **Not possible** — "For events like `SessionStart` or `PostToolUse`, stdout is ignored" |
| Per-project config | [D] | `.grok/config.toml` — MCP servers, plugins, permission rules **only** |
| URL fetch from chat | [D] | Dedicated `web_fetch` tool, plus `web_search`; SSRF fail-closed on local hosts |

### Orientation files [D]

Filenames checked per directory, in order: `Agents.md`, `Claude.md`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENT.md`, `AGENTS.md`. **Unlike Codex, "Grok loads every matching file in a directory"** (case-insensitive duplicates deduped). Claude compatibility (default on) also scans `~/.claude/` and per-level `.claude/CLAUDE.md`, `.claude/CLAUDE.local.md`; Cursor compatibility scans `~/.cursor/`. Discovery order: home rules (`$GROK_HOME/rules/` default `~/.grok/rules/`, then `~/.claude/rules/` per `compat.claude.rules`, `~/.cursor/rules/` per `compat.cursor.rules`) → every directory from repo root down to cwd (cwd only, outside a git repo). Deeper files take precedence. Contents are injected "as a project-instructions message at the start of the conversation". Gitignored files are skipped. Files outside the initial set are detected lazily when Grok touches those directories. Session-level: `--rules` / `--append-system-prompt` (wrapped in a `<human_rules>` block, appended to the default prompt) and `--system-prompt-override` / `--system-prompt` (verbatim replacement, skips default prompt *and* `--rules`). `grok inspect` lists loaded instruction files with paths and approximate token counts.

Sources: https://docs.x.ai/build/features/project-rules · `crates/codegen/xai-grok-pager/docs/user-guide/12-project-rules.md`

### Subagents, roles, personas [D]

Enabled by default; disable with `GROK_SUBAGENTS=0` or `[subagents] enabled = false`. `spawn_subagent` parameters: `prompt`, `description`, `subagent_type` (default `general-purpose`), `background` (default false; retrieve via `get_command_or_subagent_output`), `isolation` (`none` | `worktree`), `resume_from` (continue a completed subagent's conversation — same session, same agent type), `cwd`. Built-in types: `general-purpose`, `explore`, `plan`; "Project- or user-defined agents can add new types or shadow these built-ins by name."

Three distinct customisation objects:

- **Agent definitions** — `.md` files in `.grok/agents/` or `~/.grok/agents/`; they configure "the whole session: model, tools, prompt mode, system prompt", apply to primary session or subagent, and carry YAML frontmatter (`name`, `description`, `tools`, `mcpInheritance`, and — for plugin agents — a forbidden `permissionMode: bypassPermissions`). **Partially documented**: the user guide has no dedicated agents page; the frontmatter schema is only visible through examples in `16-subagents.md` / `09-plugins.md`. Env override `GROK_AGENT` takes "custom agent definition path or name". Headless `--agents <JSON>` passes inline subagent definitions.
- **Roles** — `[subagents.roles.<name>]` with `description`, `default_capability_mode`, `model`, `prompt_file`; also `.grok/roles/*.toml`, `~/.grok/roles/*.toml`.
- **Personas** — subagent-only behavioural overlay "injected into the subagent's conversation as a `<system-reminder>`"; fields `instructions`, `instructions_file`, `description`, `inputs`/`outputs` (typed I/O contracts for chaining), `model`, `reasoning_effort`, `default_isolation`. Discovery `.grok/personas/*.toml` → `~/.grok/personas/*.toml` → bundled (read-only); inline config wins. Explicitly **not** a spawn parameter: "The main agent does not pass a persona name when it spawns a child" — personas apply through resolution and roles.

Resolution of model/effort: spawn override → role default → persona default → parent session. Isolation follows the same order but defaults to `none` rather than inheriting. A requested-but-unresolvable persona fails the spawn. Capability modes: `read-only`, `read-write`, `execute`, `all` (default for `general-purpose`); "Capability mode is not a spawn argument." Per-type control: `[subagents.toggle]`, `[subagents.models]`; without an override a subagent inherits the parent's model. MCP: subagents inherit already-connected parent servers by default, tunable via frontmatter `mcpInheritance: all | none | named | except`. Depth: "Only the top-level session spawns subagents… the maximum nesting depth is one. If a subagent calls `spawn_subagent`, the call fails with a depth-limit error."

**[NF]:** whether project rules / AGENTS.md reach a spawned subagent. The config doc labels `AGENTS.md` "Project instructions (system prompt)" and the subagent doc says a resumed child's "system prompt and tools are re-rendered from the current agent definition" — but no sentence states whether the project-instructions message is present in a child session. Needs a live probe.

Source: `…/user-guide/16-subagents.md`

### Hooks [D] — the decisive constraint

Events: `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionDenied`, `Stop`, `StopFailure`, `StopCancelled`, `Notification`, `SubagentStart`, `SubagentStop` (alias `SubagentEnd`), `PreCompact`, `PostCompact`, `SessionEnd`.

Two facts that bind hard on a main-agent-only-injection objective, pulling in opposite directions:

1. **Isolation is free**: `SessionStart` — "A session starts. **Does not fire for a subagent's own session.**" (`SessionEnd` carries `subagentType` for a child so a host can distinguish teardown.)
2. **But there is nothing to inject with**: only `PreToolUse` (deny / `updatedInput`) and `Stop`/`SubagentStop` (block-stop + `additionalContext`) consume stdout. "`SubagentEnd` is accepted as an alias… every other event is passive." And explicitly: "For events like `SessionStart` or `PostToolUse`, **stdout is ignored**. Just exit 0 on success." The documented `SessionStart` use is "export environment variables or run setup scripts". So a Codex/Claude-Code-style session-start context injection has **no documented equivalent**; the only documented model-visible hook text arrives at `Stop`/`SubagentStop` (`{"hookSpecificOutput": {"hookEventName": "Stop", "additionalContext": "…"}}`) or as a `PreToolUse` deny reason.

Locations: `~/.grok/hooks/*.json` (always trusted), `<project>/.grok/hooks/*.json` (**requires trust** — `/hooks-trust` or `--trust`, recorded in `~/.grok/trusted_folders.toml`; untrusted project hooks are silently skipped), `~/.claude/hooks.json` and `~/.cursor/hooks.json` compat (Cursor's camelCase names are accepted and mapped), plus config-file hooks and plugin hooks. Matcher semantics are per-event (tool name, subagent type, start source, end reason, compaction trigger, error type); `Stop` and `UserPromptSubmit` matchers are ignored with a warning. Timeouts: 5 s default, **600 s for `Stop`/`SubagentStop`** (explicitly "matching Claude Code"); all failures fail-open — only an explicit `deny` blocks. Inside a subagent, frontmatter `Stop` hooks are auto-remapped to `SubagentStop`; "A `Stop` hook only gates the main agent." Subagent identity is `subagentType` in the event payload, "not `agent_type`" (an explicit noted divergence from Claude Code). HTTP runners exist alongside shell runners; runner-injected env vars are reserved and stripped if user-set.

Source: `…/user-guide/10-hooks.md`

### Skills, plugins, per-project config [D]

Skills: `SKILL.md` with YAML frontmatter — `name`, `description`, `when-to-use`, `paths` (gitignore globs for conditional visibility), `allowed-tools`, `argument-hint`, `user-invocable` (default true → surfaces as a slash command), `disable-model-invocation`, `metadata`; kebab-case for multi-word keys. Discovery: `./.grok/skills/` traversed to repo root, `~/.grok/skills/`, plugin `skills/`, `[skills] paths`, plus `.claude`/`.cursor` vendor trees.

Plugins bundle skills, commands, agents, hooks, MCP and LSP; discovery `./.grok/plugins/`, `~/.grok/plugins/`, marketplace (`[[marketplace.sources]]`, `known_marketplaces.json`), `--plugin-dir`. Plugin agents are namespaced `plugin-name:agent-name` and **cannot** declare `mcpServers` or hooks in frontmatter, nor set `permissionMode: bypassPermissions`.

**Per-project config is narrow**: `.grok/config.toml` carries "Project-scoped MCP servers, plugins, and permission rules… (**other settings load only from `~/.grok/config.toml`**)" plus `[mcp] max_output_bytes`. Project-scoped MCP servers override same-name globals by full replacement. Other project-scoped paths: `.grok/skills/`, `.grok/plugins/`, `.grok/agents/`, `.grok/hooks/`, `.grok/lsp.json`, `.grok/sandbox.toml`, and `AGENTS.md`. Consequence for an installer: `[subagents]`, `[toolset]`, model and compat settings **cannot** be project-scoped through `config.toml` — only through the file-based `.grok/agents|roles|personas` trees.

Sources: https://docs.x.ai/build/features/skills-plugins-marketplaces · `…/user-guide/05-configuration.md`, `08-skills.md`, `09-plugins.md`

### Network / URL fetch [D]

A first-class `web_fetch` tool exists: `[toolset.web_fetch]` with `allow_local` off by default ("SSRF fail-closed" — loopback only when enabled; private, link-local and cloud-metadata ranges stay blocked), env toggles `GROK_WEB_FETCH`, `GROK_WEB_FETCH_ALLOW_LOCAL`. `[toolset.web_search]` takes `allowed_domains` (max 5) / `excluded_domains`, mutually exclusive, and the configured policy "is **authoritative**: it cannot be bypassed by the model"; config is read at session start, so mid-session edits don't apply. `web_search = "grok-4.5"` names the model backing the search tool. Sandbox profiles: `off`, `workspace`, `devbox`, `read-only`, `strict`, or a custom profile (`GROK_SANDBOX`, `.grok/sandbox.toml`) — the researcher **did not read `18-sandbox.md`**, so per-profile network defaults are unverified.

---

## What the public record cannot answer (the live-probe backlog)

1. **Codex:** does a spawned subagent receive the AGENTS.md instruction chain? Not stated. Only the delegation-*trigger* link is documented.
2. **Codex:** does `SessionStart` fire for a subagent's own session? Not stated (`SessionEnd` explicitly doesn't; `SubagentStart` exists separately). Items 1–2 are precisely the facts a "reaches the main agent only" objective binds on.
3. **Codex:** subagent nesting depth — undocumented (Grok documents depth 1 explicitly).
4. **Grok Build:** do project rules / AGENTS.md reach a subagent session? Not stated.
5. **Grok Build:** the `.grok/agents/*.md` frontmatter schema has no dedicated doc page — fields are inferable only from scattered examples.

## Notes for the constraints files

- The two harnesses invert each other on the injection question. **Codex** gives a real session-start injection channel (`SessionStart` → `additionalContext`, ~2,500-token default, raisable via `additionalContextLimit`) *and* a separate per-subagent one (`SubagentStart` → developer context) — so main-only delivery is achievable but must be *verified*, not assumed. **Grok Build** guarantees `SessionStart` never fires in a subagent, but its `SessionStart` stdout is ignored — there is no documented way to inject text at session start at all; the orientation-file tree is the only documented start-of-session prompt surface (candidate binding: a primary-session agent definition carrying the system prompt).
- Codex's AGENTS.md cap (32 KiB, one file per directory) vs Grok's uncapped, all-matching-files-per-directory load is the sharpest divergence for anything that writes orientation files.
- Both gate project-local hooks/config behind an explicit trust act (Codex `projects.<path>.trust_level`; Grok `/hooks-trust` → `trusted_folders.toml`), so a repo-shipped hook does not run on first clone.
- Grok reads `CLAUDE.md`, `.claude/rules/`, `~/.claude/hooks.json` and `.claude/skills` trees by default (Claude compatibility), so a Claude-Code-shaped install is partly picked up as-is — the reverse is not true. Cross-harness bleed: orientation surfaces are shared across every harness that reads them; each file may carry only what is safe under the union of its readers' semantics.

## Not verified / assumptions

No CLI was run — everything is documentation reading. `learn.chatgpt.com` pages carry no dates, so Codex facts are "current as published", tied to no version (2026-08-20 release tag used as currency proxy only). Grok facts come from `main`-branch source docs (commit 2026-08-19), which may lead or lag the released binary. Grok's `18-sandbox.md`, `22-permissions-and-safety.md` and `13-memory.md` were downloaded but not read in full. Codex's skills/plugins pages were read only via search summaries — the `~/.codex/skills` and prompts-deprecation facts are second-hand from an official-page search snippet. Issue #15250 was read as metadata + opening body only.

## Research-method findings (capture-worthy)

- `learn.chatgpt.com/docs/*` is now the canonical Codex docs home — `developers.openai.com/codex/*` 308-redirects there, and `WebFetch` returns the redirect rather than following it: fetch the `learn.chatgpt.com` URL directly.
- Both docs sites are JS-shell-free enough that `curl -sL` + a tag-strip yields verbatim text — do this whenever a *verbatim* claim matters: the `WebFetch` summariser **twice asserted facts the page did not contain** (Codex subagents inheriting AGENTS.md; a Codex nesting limit).
- Grok Build's full user guide is plain markdown in-repo at `xai-org/grok-build:crates/codegen/xai-grok-pager/docs/user-guide/*.md` — cheaper and more precise than the rendered docs site.

## Sources

[Codex AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) · [Codex Subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents) · [Codex Hooks](https://learn.chatgpt.com/docs/hooks) · [Codex Config Reference](https://learn.chatgpt.com/docs/config-file/config-reference) · [Codex Agent approvals & security](https://learn.chatgpt.com/docs/agent-approvals-security) · [Codex Custom Prompts](https://developers.openai.com/codex/custom-prompts) · [openai/codex#15250](https://github.com/openai/codex/issues/15250) · [Grok Build overview](https://docs.x.ai/build/overview) · [Grok Build project rules](https://docs.x.ai/build/features/project-rules) · [Grok Build skills/plugins/marketplaces](https://docs.x.ai/build/features/skills-plugins-marketplaces) · [xai-org/grok-build user guide](https://github.com/xai-org/grok-build/tree/main/crates/codegen/xai-grok-pager/docs/user-guide) · [codex.danielvaughan.com (community)](https://codex.danielvaughan.com/2026/03/26/agents-md-advanced-patterns/)
