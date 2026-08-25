<!-- opinionate-source: untagged (caa228b-dirty, 2026-08-21) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's -->
# Harness register

A first-class surface, sibling of the opinion register (`opinion-register.md`), living beside it.
Architecture spec: `docs/design/2026-08-20-multiharness-architecture.md` §2a (rev 4, ratified
2026-08-20). This register is one of the framework's three decay axes — see
[Decay axis](#decay-axis) below.

## Purpose

**This register indexes; it does not fork.** The sole home of evidence for every row below is a
committed probe findings record under `scripts/probes/<harness>/findings/`. A row exists to give
that evidence a stable slug, a one-line claim, a citation into the record, a currency stamp, and
the record's own verdict — never to restate what the record already says. **No observation
prose**: a row needing more than one line to state its claim is quoting evidence, and quoting
evidence belongs back in the record, not here.

## Row shape

```
| slug | claim | citation | verified-as-of | verdict |
```

- **slug** — stable, citable, lowercase-hyphenated (`cc-effort-param-silently-discarded`). Once a
  fact is cited from two places, it earns a slug (the second-consumer rule) — see §2 of the
  architecture spec.
- **claim** — one line, no observation prose.
- **citation** — `` `<findings-file>#<probe-id>` `` (or the equivalent run-notes file for a
  provisional dev-run row). The probe id must appear in the cited file — that's what
  `check-register-integrity.sh` asserts.
- **verified-as-of** — the harness binary version the citation was measured against, e.g.
  `claude-code 2.1.237`.
- **verdict** — the record's own vocabulary, reused not re-invented: `confirmed` / `diverged` /
  `inconclusive` / `manual-only`, plus `provisional` for a `[DEV-RUN]`/`[NO PASS]` row (§7 of the
  architecture spec — the run has not yet landed as a committed pass).

## Decay axis

**harness-pinned** — re-verify on a harness release. Fed by the probe suites
(`scripts/probes/<harness>/`); currency-checked by the audit/reconcile flow and (once it exists)
`runbooks/re-probe-the-harness.md`. This replaces the overloaded `⚙` marker for harness-behaviour
facts — word-labels, never glyphs, per the owner's 2026-08-20 ratification (§2a).

## Who writes a row — two lanes

- **Currency lane (mechanical, direct):** a re-probe that re-confirms an existing claim updates
  only that row's `verified-as-of` + `verdict` — no ratification needed, but the slug and claim
  text must stay byte-unchanged (the integrity checker's currency-lane guard).
- **Semantic lane (ratified):** a new row, a claim-wording change, or a verdict flip
  (`confirmed`→`diverged`, `provisional`→anything) is proposed by the probe task and landed by
  ratification — it drags playbooks and goal bindings with it.

## Rows

<!-- REGISTER-ROWS:START -->
| slug | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|
| cc-brief-gating-not-on-agent-id | SessionStart never carries agent_id for a subagent; the documented gating filter is unexercised on this version — isolation still holds via an absent channel, not the filter. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#04-sessionstart-subagent-gating` | claude-code 2.1.237 | diverged |
| cc-effort-param-silently-discarded | A per-dispatch `effort` parameter is accepted by the Agent/Task schema and silently stripped; no error surfaces. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#08-agent-dispatch-effort-parameter` | claude-code 2.1.237 | confirmed |
| cc-model-override-honoured | A per-dispatch `model` override is honoured, and the subagent's own-model preamble signal still reflects the override. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#09-per-dispatch-model-override` | claude-code 2.1.237 | confirmed |
| cc-import-in-repo-only | @-import targets resolve only for in-repo paths; an absolute path pointing outside the project does not load. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#17-import-targets-in-repo-only` | claude-code 2.1.237 | confirmed |
| cc-nested-fanout-works | A subagent can dispatch its own nested subagent (a grandchild); nested Agent fan-out works. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#13-subagent-can-dispatch-subagent` | claude-code 2.1.237 | confirmed |
| codex-role-pins-model-and-effort | A Codex role file resolves both model AND effort per role; unlike Claude Code's per-dispatch effort, neither is silently discarded. | `scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md#06-role-model-and-effort-overrides` | codex-cli 0.148.0 | confirmed |
| codex-hook-trust-is-separate-act | Writing hooks.json and enabling it are two separate acts on Codex; only a per-invocation bypass flag was found, not a persisted headless trust grant. | `scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md#12-hook-trust-gate-and-headless-act` | codex-cli 0.148.0 | confirmed |
| grok-primary-def-main-only-provisional | A primary-session agent definition appears main-agent-only on Grok — dev-run evidence only, not yet a committed pass. | `scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md#04-primary-agent-def-is-main-only` | grok 1.0.5 | provisional |
| grok-claude-import-not-followed-provisional | `grok inspect` shows no entry for a CLAUDE.md @-import target — suggestive only; the probe that would confirm content-inlining has never run. | `scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md#13-claude-import-not-followed` | grok 1.0.5 | provisional |
| cc-claude-md-reaches-subagent | A project CLAUDE.md is loaded into every subagent's context, not only the main agent's. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#01-claude-md-reaches-subagent` | claude-code 2.1.237 | confirmed |
| cc-import-transcluded-into-subagent | An @-imported file's content is transcluded into every agent's context, subagents included. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#02-claude-md-import-reaches-subagent` | claude-code 2.1.237 | confirmed |
| cc-import-silent-drop-missing-target | A missing @-import target is dropped silently: the session starts normally and sibling imports still land. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#03-import-missing-target-silent-drop` | claude-code 2.1.237 | confirmed |
| cc-stop-main-agent-only | Stop fires for the main agent only (no agent_id in stdin); subagents fire SubagentStop, which carries agent_id. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#05-stop-hook-is-main-agent-only` | claude-code 2.1.237 | confirmed |
| cc-stop-injection-forces-continuation | additionalContext on Stop forces a continuation turn and sets stop_hook_active on the following Stop call. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#06-stop-additional-context-forces-continuation` | claude-code 2.1.237 | confirmed |
| cc-hook-output-10k-truncation | A SessionStart hook's additionalContext is truncated past a cap of ~10,000 that counts CHARACTERS, not bytes: the head survives, the tail is dropped. The UNIT is measured; the THRESHOLD keeps its tilde — probe 25 brackets it (9,950 chars survives, 10,400 does not) and never pins it, so "10,000" remains the documentation's figure. The unit is an elimination, not a preference: a 9,600-char / 12,600-byte payload arrived whole in the same session that a 10,400-char / 10,400-byte one lost its tail, so a byte threshold would have to be both above 12,600 and at most 10,400. The 9,950-char / 10,150-byte sample was built to dominate a real brief chunk-1 emission on field chars, field bytes, raw stdout chars and raw stdout bytes, so a ~9.9k-character chunk is delivered whole whichever string the harness counts. Probe 07 (record 2026-08-20) established the truncation half on ASCII filler, where a character is a byte — its "~10,000 chars" was the docs' word, not a measurement of the unit. | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md#25-hook-output-cap-unit-bytes-or-chars` | claude-code 2.1.237 | confirmed |
| cc-frontmatter-model-and-effort-live | Agent frontmatter accepts model: (inherit resolves to the session model) and effort:. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#10-agent-frontmatter-model-and-effort` | claude-code 2.1.237 | confirmed |
| cc-plugin-root-expands-in-agent-def | ${CLAUDE_PLUGIN_ROOT} expands inside a plugin agent definition, so def-directed doc reads resolve. (Currency note, 2026-08-20, owner ruling — no plugin packaging: still true of the harness, no longer load-bearing for opinionate; templates carry repo-relative paths instead.) | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#11-plugin-root-expands-in-agent-def` | claude-code 2.1.237 | confirmed |
| cc-plugin-commands-args-and-root | Plugin commands execute as user-typed flows; $ARGUMENTS and ${CLAUDE_PLUGIN_ROOT} expand in the body. (Currency note, 2026-08-20, owner ruling — no plugin packaging: still true of the harness, no longer load-bearing for opinionate; commands ship as project-resident templates instead.) | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#12-plugin-command-arguments-and-root` | claude-code 2.1.237 | confirmed |
| cc-dispatch-defaults-to-background | An Agent dispatch that does not specify run_in_background runs asynchronously and notifies on completion. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#14-agent-dispatch-defaults-to-background` | claude-code 2.1.237 | confirmed |
| cc-subtree-claude-md-transclusion | A subtree CLAUDE.md loads on-interaction and its @-imports transclude like the root's — confirmed in 10/10 clean trials at PROBE_SUBTREE_TRIALS=10 (the suite's own default run separately measured 3/3; 13/13 is the two-record aggregate, see the opinion register's retained paragraph). | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-probe15-n10.md#15-subtree-claude-md-and-import` | claude-code 2.1.237 | confirmed |
| cc-verify-skill-bundling-inconclusive | The harness ships a built-in 'verify' skill for driving the running app from the outside. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#16-verify-skill-available` | claude-code 2.1.201 2026-07-07 | inconclusive |
| cc-env-override-outranks-frontmatter | CLAUDE_CODE_SUBAGENT_MODEL overrides a subagent def's own model: frontmatter. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#18-subagent-model-env-override` | claude-code 2.1.237 | confirmed |
| cc-workflow-percall-effort-manual | The Workflow tool's agent() accepts a per-call effort, unlike Agent/Task dispatch. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#50-manual-workflow-per-call-effort` | claude-code 2.1.202 2026-07-10 | manual-only |
| cc-stop-injection-attachment-type-manual | Stop-hook injections persist in the transcript as type:attachment / attachment.type:hook_additional_context. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#52-manual-stop-injection-attachment-type` | claude-code 2.1.202 2026-07-08 | manual-only |
| cc-compact-boundary-entry-manual | A compact_boundary system entry is written for both auto and manual compaction, in the same transcript file. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#53-manual-compact-boundary-entry` | claude-code 2.1.202 2026-07-08 | manual-only |
| cc-genuine-prompt-discriminator-manual | A genuine user prompt is distinguishable from a hook-forced continuation in the transcript. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#54-manual-genuine-prompt-discriminator` | claude-code 2.1.202 2026-07-08 | manual-only |
| cc-worktree-baseref-head-manual | Worktree isolation honours a baseRef: head setting, so an isolated agent starts from the current head. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#56-manual-worktree-baseref-head` | claude-code 2.1.201 2026-07-07 | manual-only |
| cc-reference-venue-manual | The reference venue (claude.ai/design) is addressable, deterministically obtainable at an exact version, and its movement is observable. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#57-manual-reference-venue` | 2026-07-10 designsync-probe-no-cc-version | manual-only |
| cc-peer-cli-codex-manual | A peer CLI (Codex) is installed and drivable for unprimed parallel answers. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#58-manual-parallel-peer-codex` | claude-code 2.1.237 | manual-only |
| cc-fanout-notification-bubbling-manual | Background fan-out inside a subagent bubbles duplicate task notifications to the root session. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#59-manual-subagent-fanout-notification-bubbling` | claude-code 2.1.201 2026-07-07 | manual-only |
| cc-commands-model-invocable-manual | Plugin commands stay model-visible and model-invocable, not merely user-typed. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#60-manual-commands-model-invocable` | claude-code 2.1.201 2026-07-07 | manual-only |
| cc-import-labelled-block-placement-manual | @-imported content is appended as a labelled block after the CLAUDE.md body, not spliced in at the @-line. | `tasks/10-opinion-register.md#appended as a labelled` | claude-code 2.1.201 2026-07-07 | manual-only |
| cc-project-resident-binding-delivers | A project-resident binding — a SessionStart hook declared in the project's own .claude/settings.json plus .claude/agents/ defs, no plugin — delivers every brief chunk under the 10k cap and makes every def dispatchable, firing exactly the registered hooks. | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md#21-project-resident-inline-delivery` | claude-code 2.1.237 | confirmed |
| cc-project-agent-names-unnamespaced | Project .claude/agents/ defs are exposed for dispatch under their bare frontmatter name, in one flat list with the harness's own built-ins — no project namespace prefix (unlike plugin-scoped `plugin:agent` ids). | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md#21-project-resident-inline-delivery` | claude-code 2.1.237 | confirmed |
| cc-project-agent-name-colon-not-exposed | A project .claude/agents/ def whose name: contains a colon is not exposed in the session roster under any name, and dispatching it returns no such agent — silently, with no load-time diagnostic (a bare-named def in the same directory is the control). | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md#23-project-agent-name-with-colon` | claude-code 2.1.237 | confirmed |
| cc-project-command-namespace-from-path | A project command's namespace comes from its directory: .claude/commands/<dir>/<name>.md is exposed as <dir>:<name>, a flat .claude/commands/<name>.md as bare <name> (init field: slash_commands). | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md#24-project-command-namespacing` | claude-code 2.1.237 | confirmed |
| cc-project-def-directed-relative-read | A project-resident agent def can direct a repo-relative read (.claude/opinionate/docs/<doc>.md) and the subagent receives that file — the replacement for ${CLAUDE_PLUGIN_ROOT}-rooted def-directed reads. | `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md#22-project-agent-def-directed-read` | claude-code 2.1.237 | confirmed |
| cc-sendmessage-queued-to-running-agent-lost-manual | A SendMessage "queued for delivery at its next tool round" to a mid-turn agent is not reliably acted on (observed: one explicit non-receipt, one delivered-but-unacknowledged); no bounce either way; only the "Resuming agent" (idle) path has been reliable — steers to running agents need receipt confirmation. Mechanism unsettled. | `docs/research/2026-08-20-sendmessage-queued-loss.md#cc-sendmessage-queued-loss` | claude-code 2.1.237 2026-08-20 | manual-only |
<!-- REGISTER-ROWS:END -->

Full `⚙`-block migration (T-2b, `tasks/60-decay-axis-migration.md`) landed 2026-08-20: every fact the
opinion register's old Harness-pinned block inventoried now has a row above, citing
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md` (or its probe-15 n=10
companion, or — for the one fact whose only evidence predates this suite's directory layout —
`tasks/10-opinion-register.md`) by probe id. **`verified-as-of` is the date the underlying
evidence actually has, not the date this findings record happened to be filed under**: a probe
that ran fresh on 2.1.237 and produced a real, freshly-measured observation (every `confirmed`/
`diverged` row here) is dated 2.1.237; a `manual-only` row, or `cc-verify-skill-bundling-
inconclusive` (whose `inconclusive` verdict was never overturned, only re-described), carries
the older date its evidence was actually established on (2026-07-07/08/10 per row) — laundering
the newer date onto a fact that was never actually re-verified is the exact currency failure
this register exists to prevent. See `docs/design/2026-08-20-multiharness-architecture.md` §2a for the
row-shape rationale and §9 for the task sequencing.
