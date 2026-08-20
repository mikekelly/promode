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
<!-- REGISTER-ROWS:END -->

Seed set only (T-2a) — the full `⚙`-block migration out of the opinion register is T-2b, not this
task. See `docs/design/2026-08-20-multiharness-architecture.md` §2a for the row-shape rationale
and §9 for the task sequencing.
