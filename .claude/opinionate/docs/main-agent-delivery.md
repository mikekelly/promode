<!-- opinionate-source: untagged (38da7a3-dirty, 2026-08-25) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's -->
# Why the main-agent brief is delivered by a hook

**Supersession notes (2026-08-20, owner rulings, M3):**
- **Rev 5 — text-inlined everywhere.** This doc's "nothing is copied into a project" / "never copied into the project" statements are superseded: methodology text (brief, defs, delivery machinery) IS copied into project files on every harness, Claude Code included — see `docs/design/2026-08-20-multiharness-architecture.md` §6.3. Per-repo copies are made safe by reconciling against the pinned upstream SHA on re-run, not by never copying at all.
- **Rev 7 — no plugin at all.** This doc's "the plugin ships the hook" framing is superseded: the hook remains the Claude Code delivery *mechanism*, but as a project-resident template the CC playbook copies in, not a plugin-shipped hook (§6.4). The brief-isolation and why-a-hook arguments below are unaffected — the hook script is still what scopes the brief to the main agent only, whichever binding places it there.
- **Rev 8 (2026-08-21, owner ruling 4) — reference implementation, not a template that must be copied.** This hook script and this brief are the Claude Code **reference implementation** of delivery goal G1 (main-agent-only orientation): the audit **copies** them where the project's harness/model point matches the rows they cite — the cheapest rung of the constraint ladder, never mandated — and **derives** a realisation from the goal, its hazards and the opinion register's homes column where it doesn't, verifying either by external evidence (harness-recorded, sentinel-based) before the alignment node may say it works. So read rev 5's "copied into project files" as *realised in* project files — copied or derived. See `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md` and the architecture's §6.3/§6.6. The why-a-hook argument below is again unaffected: it explains why *Claude Code* realises the split with a SessionStart hook, which is exactly what a derived realisation on this harness would also have to reason about.

**Scope.** This doc explains the **Claude Code binding's** delivery mechanism. The *split* it implements — brief to the main agent only, subagents carrying their own methodology, `CLAUDE.md` left as the project's own file — is cross-harness doctrine that every supported harness must realise; the SessionStart hook is how Claude Code realises it, and another harness's playbook will use its own primitive. Read the reasoning below as "why a hook, given Claude Code's primitives", not as "why opinionate can only work this way".

Opinionate keeps its **main-agent orchestration brief out of `CLAUDE.md`** and delivers it via a SessionStart hook instead. The split:

- **`CLAUDE.md`** is the project's own file and the **root of the agent-knowledge graph** — auto-loaded into the main agent *and* every subagent, and maintained by agents over time. It holds project knowledge, not opinionate's methodology.
- **`OPINIONATE_MAIN_AGENT.md`** carries the main-agent methodology (principles + orchestration). It is injected to the **main agent only** by a SessionStart hook, and never goes in `CLAUDE.md`. *(Rev 8, 2026-08-21: the plugin-shipped, never-copied form this line used to describe is superseded — the brief and its hook are the CC **reference implementation**, realised in the project's own files by copy where the point matches and by derivation where it doesn't; see the notes at the top.)*
- **Subagents** carry their methodology in their own definitions, so they need nothing extra.

## Why the brief can't just go in CLAUDE.md

Subagents **do** load `CLAUDE.md`. (Verified: every custom/plugin subagent inherits both the project and user `CLAUDE.md`; only the built-in `Explore` and `Plan` agents skip it.) So if the main-agent orchestration — "you are a team lead, delegate everything, never do the work yourself" — lived in `CLAUDE.md`, it would leak into the phase agents, where it's actively wrong for an implementing agent (`senior-engineer`, `mid-level-engineer`) whose whole job is to do the work.

That's the crux: **orchestration** must not reach subagents. **Project knowledge** (the graph rooted at `CLAUDE.md`) is the opposite — it's meant for everyone. So orchestration goes to the hook; knowledge stays in `CLAUDE.md`.

## Why a SessionStart hook

No supported mechanism scopes content to the main agent except a hook:

- `CLAUDE.md` (and its `@imports`) load into subagents.
- Output styles apply to the whole session.
- The `agent` setting / `--agent` flag doesn't stop `CLAUDE.md` loading into subagents.

### What actually isolates the brief (amended 2026-08-20)

**Isolation is structural, not filtered.** On Claude Code **2.1.237** (probe `04-sessionstart-subagent-gating`, findings record `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md`) `SessionStart` **never fires for a subagent's own session** — measured across the four documented sources *and* a `.*` wildcard matcher whose positive control held, with the recorder proven reachable from inside the subagent's session (a `PreToolUse` payload carrying the child's `agent_id`), so a silent recorder is not the explanation. The subagent-scoped event is **`SubagentStart`**, carrying `agent_id` + `agent_type` — and opinionate registers nothing on it (verified against `hooks.json`). So there is no channel for the brief to reach a subagent.

**The `agent_id` gate in `opinionate-main-context.sh` stays, unchanged.** It now describes a filter this version never exercises, but it is one `grep` on stdin: it costs nothing, it guards a regression of *undocumented* behaviour (nothing promises SessionStart will keep skipping subagent sessions), and `agent_id` remains the documented main-vs-subagent discriminator elsewhere in the hook API. `scripts/check-hook-agent-gating.sh` keeps asserting it — the check is now a guard on the belt-and-braces layer rather than proof of the isolation itself.

One residual, named honestly by the probe: reachability from inside the subagent session was demonstrated for a **`PreToolUse`** hook, not for a hook in the SessionStart family. A SessionStart-family hook that is unreachable-by-construction inside a subagent session would produce the same silence.

Earlier wording (superseded, kept per M3 so the change is visible): "A subagent invocation includes an `agent_id` field on stdin; the hook injects `PROMODE_MAIN_AGENT.md` as `additionalContext` only when `agent_id` is absent (the main agent). Subagents receive nothing." — the *conclusion* held on every version probed; the *mechanism* attributed to it did not.

Verified behaviour:

- The injected context **does not cascade** into subagents.
- `SessionStart` re-fires on `clear` and `compact`, so the brief **survives `/clear` and compaction** — provided the hook matches all four sources (`startup|resume|clear|compact`). Miss the `compact` matcher and the brief is silently dropped after the first compaction.

## How it's delivered

The hook (`methodology/hooks/`) and the brief (`methodology/OPINIONATE_MAIN_AGENT.md`) are opinionate's **reference implementation** of this delivery goal; a project gets them realised in its own files — copied where its harness/model point matches, derived where it doesn't — and re-running the install reconciles that realisation. *(Rev 8, 2026-08-21, supersedes this paragraph's "the plugin ships the hook … nothing is copied into a project, and updating the plugin updates the brief" — there is no plugin, and the text is realised project-side.)* (This shipped delivery is what let the per-project-install skill be retired — see [`managing-promode-retirement.md`](managing-promode-retirement.md).) Because Claude Code caps each hook output string at 10,000 chars, the brief is split at `<!-- CHUNK -->` markers into self-contained parts, each injected as a separate SessionStart output — see the brief's own header and `scripts/check-hook-output-limits.sh`.

## The trade-off

The shared principles live in `OPINIONATE_MAIN_AGENT.md` (for the main agent) and in each phase-agent definition (for subagents) — a deliberate redundancy, the cost of keeping orchestration out of `CLAUDE.md` and making each agent self-contained.

A user-typed activation-command opt-in was considered as a replacement for this hook and rejected — see the decision node: `docs/decisions/2026-07-activate-command-rejection.md`.

*(**Superseded 2026-08-25, task 95 (M3).** This note used to explain how the three `../../../` links above resolved — from the **inlined** home, `.claude/opinionate/docs/`, three levels up to the repo root — and recorded a 2026-08-21 correction of one that said `../../`. The rule it describes is gone with the links: a repo-root-relative path resolves upstream and nowhere else, because the consumer's repo root has no `docs/decisions/` at all, so "which home does it resolve from" was the wrong question — the answer was neither. All three are now backticked node names, resolved against the upstream origin the file's own `opinionate-source:` banner carries. Kept rather than deleted because the earlier reasoning was correct about the homes and wrong only about the destination existing: `docs/decisions/2026-08-25-consumer-resolvable-citations.md`.)*
