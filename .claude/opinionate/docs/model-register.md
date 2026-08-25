<!-- opinionate-source: untagged (62d3e64-dirty, 2026-08-21) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's -->
# Model register

A first-class surface, sibling of the opinion register (`opinion-register.md`) and the harness
register (`harness-register.md`), living beside them. Architecture spec:
`docs/design/2026-08-20-multiharness-architecture.md` §2a (rev 4, ratified 2026-08-20). This
register is one of the framework's three decay axes — see [Decay axis](#decay-axis) below.

## Purpose

**This register indexes; it does not fork.** Every row's evidence lives elsewhere — a committed
probe findings record for a mechanism fact, or a named dated source for a performance fact — and
the row exists only to give that evidence a stable slug, a one-line claim, a citation, a currency
stamp, and a verdict. **No observation prose**: a row needing more than one line to state its
claim is quoting evidence, and quoting evidence belongs back in the record or source, not here.

## The two fact classes (owner refinement, rev 4)

Different provenance rules, one boundary doctrine: **probe mechanisms, cite performance — never
the reverse** (architecture spec §2a).

- **mechanism** — effort-knob existence/applicability, context windows, harness-integration
  behaviour (`inherit` resolution, effort-silently-discarded, no-effort-control). First-party,
  probe-suite-fed, deterministic. Citation: `` `<findings-file>#<probe-id>` ``.
- **performance** — quality rankings, cost-per-quality, effort-vs-quality/cost curves. Third-party
  only, cited from a named source entry in `docs/model-performance-sources.md` — the source-
  selection opinion's own home (never listed here). Citation: `` `docs/model-performance-sources.md#<source-entry>` `` **plus** the dated upstream link for the specific claim. A performance
  row citing an org absent from that node is an integrity-checker FAILURE — that's what makes the
  selection opinion structurally enforced rather than remembered.

No self-run quality benchmarks; no mechanism claims taken from third parties where a probe settles
them (`docs/model-performance-sources.md`'s "Known biases" section is the standing evidence for
that half — see its aggregator-fabrication finding).

## Row shape

```
| slug | class | claim | citation | verified-as-of | verdict |
```

- **slug** — stable, citable, lowercase-hyphenated.
- **class** — `mechanism` / `performance` / `docs-read` / `calibration` (C7a: the format must make
  a cited row impossible to mistake for a probed one).
- **claim** — one line, no observation prose.
- **citation** — see [The two fact classes](#the-two-fact-classes-owner-refinement-rev-4) above.
- **verified-as-of** — the model id or catalogue-version the citation was measured against, e.g.
  `claude-haiku-4-5-20251001`.
- **verdict** — the record's own vocabulary (`confirmed` / `diverged` / `inconclusive` /
  `manual-only`, plus `provisional` for a `[DEV-RUN]`/`[NO PASS]` row).

## Decay axis

**model-pinned** — re-verify on a **model release** (a distinct trigger the pre-rev-4 corpus
lumped under `⚙`), and, for `performance`-class rows, additionally on the cited eval org's own
updates (methodology bump, index reweighting, a leaderboard going quiet). Fed by the probe suites
for `mechanism` rows and by `docs/model-performance-sources.md`'s named orgs for `performance`
rows; currency-checked by the audit (model-release watch, plus the `⌛`-style handling for
performance rows — including the source entry's own liveness, not just the row's date).

Word-labels, never glyphs, per the owner's 2026-08-20 ratification (§2a) — `model-pinned`
replaces the model-fact residue that used to hide inside the opinion register's overloaded `⚙`
block.

## The known-empty-cell exception

Effort-vs-quality/cost curves may not exist upstream for a given model/effort knob — eval orgs
rarely publish per-effort-level curves, and the boundary doctrine forbids producing them
ourselves. Such cells stay **honestly empty** — a named gap, never a silently self-measured fill.
See `docs/model-performance-sources.md`'s "Effort / reasoning-budget coverage" section.

## Who writes a row — two lanes

Same two lanes as the harness register (architecture spec §2a): a **currency-lane** re-probe
updates only `verified-as-of` + `verdict` on an unchanged slug/claim, no ratification; a
**semantic-lane** new row, wording change, or verdict flip is proposed by the probe/research task
and landed by ratification.

## Rows

<!-- REGISTER-ROWS:START -->
| slug | class | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|---|
| haiku-no-effort-control | mechanism | Haiku exposes no reasoning-effort control; an effort level set on a Haiku-pinned def is silently ignored. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#51-manual-haiku-no-effort-control` | claude-haiku-4-5-20251001 | manual-only |
| sonnet-and-haiku-ids-live | mechanism | Live model self-report confirms the current session-model id strings claude-sonnet-5 and claude-haiku-4-5-20251001 are what a running subagent actually reports. | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md#10-agent-frontmatter-model-and-effort` | claude-sonnet-5 claude-haiku-4-5-20251001 | confirmed |
| per-model-context-windows-manual | docs-read | Every currently pinned model has a 1M-token context window and effort levels low/med/high(default)/xhigh/max, docs-confirmed rather than probe-observed; the on-file per-model label set (Fable 5 / Opus 4.8 / Sonnet 5) predates the corpus's current Opus 5 naming, so re-check current labels before citing this row. | `docs/decisions/2026-07-context-monitor.md#Per-model windows + effort levels` | 2026-07-08 | manual-only |
<!-- REGISTER-ROWS:END -->

Seeded T-2a row plus the T-2b `⚙`-block migration (`tasks/60-decay-axis-migration.md`, 2026-08-20):
`sonnet-and-haiku-ids-live` and `per-model-context-windows-manual` are the model-fact
residue the opinion register's old Harness-pinned block used to inventory inline (O13's
model-reference table ids that are actually resolvable, and O43(f)'s per-model context-window
facts). Neither `cc-`-prefixes its slug, unlike the harness-register rows this task minted —
these are model-axis facts, not harness-axis ones, even though the evidence for
`sonnet-and-haiku-ids-live` happened to come out of a Claude Code probe run; the seeded row
(`haiku-no-effort-control`) set that precedent first. `per-model-context-windows-manual` cites
`docs/decisions/2026-07-context-monitor.md` directly rather than probe 55 — probe 55's own claim
line is generic ("verified against documentation rather than by observation") and carries none
of the per-model specifics, while the decision node's fact (f) does; its `verified-as-of` is the
decision node's own date (2026-07-08), not a harness version, and its claim declines to restate
the decision node's now-stale model-label set (Opus 4.8, superseded by Opus 5 in this corpus) —
a model-axis row that copies a label the corpus has since renamed launders exactly the kind of
staleness this register exists to catch. **Not migrated:** O13's Fable 5 / Opus 5 model ids have
no committed findings-record or dated-source file behind them — only a "live session preamble"
hand-wave in the brief, and a `DONE.md` changelog line that names the ids but is not probe-grade
evidence (R3) — flagged, not invented, per the migration's own-existing-citation-only rule; see
the opinion register's Harness-pinned block. No `performance`-class row is seeded here:
`docs/model-performance-sources.md`
carries no ready-to-cite figure this task can point at without mining one, and mining a
performance fact is out of scope for both T-2a and T-2b (NOT new probing, NOT self-run benchmarks).
See `docs/design/2026-08-20-multiharness-architecture.md` §2a and §9.
