# Task 95 — Consumer-safe inlining: copied docs must resolve in the consumer's tree

## Brief
- **Orient** — the field audit's opinionate-side findings: `docs/audits/2026-08-24-overlay-mono-first-field-audit.md` (copied docs carry relative links and 37 citations to upstream-only nodes that cannot resolve in a consumer — a class hash-matching structurally cannot see); the install machinery: `INSTALL.md`, `scripts/inline-methodology.sh`, `.claude/README.md`, `docs/opinionate/alignment-node.md`; the staged consumer tree for real examples: /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/overlay-mono-opinionate (READ-ONLY there).
- **Specify** — make the delivered copies consumer-resolvable, TDD: (1) enumerate the link/citation classes in the delivered set (methodology docs, defs, brief chunks, register) that reference paths existing only in the opinionate repo; (2) decide per class: rewrite to an upstream URL-or-pinned-SHA citation, carry the cited node into the delivered set, or annotate as upstream-only — judgement, recorded in the task doc; (3) implement in the inline/install machinery so a consumer install produces resolvable copies, with a failing test first (a fixture consumer tree; assert no delivered file cites a path absent from the delivered set unless annotated); (4) the check crystallising this must be able to fail on the real defect (T2: plant one of the 37 real cases).
- **Why** — F3 (the consumer repo must be self-describing; a link is not a load) and the audit's finding that hash-matching cannot see this class. First field audit, first fix on our side.
- **Verified vs assumed** — *Verified:* the audit's finding + the 37-citation count (re-derive, don't trust). *Assumed:* class disposition is yours to propose.
- **Not / exit** — no edits in any overlay-mono tree; no register content changes; pathspec commits; re-inline + manifest; guard suite green; Outcome with the per-class disposition + count re-derivation.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — read-only on overlay-mono (honoured; no write, no git op) · **Established facts** — audit finding 2026-08-24, count re-derived both ways (below) · **Pending goals / next step** — DONE; task 96 (reconcile) is unblocked and will pick up the new banner format on its re-inline

## Outcome

**Done 2026-08-25** — commit `8fb8897`.

### Count re-derivation (verified, not trusted)

The audit's "37 backtick citations to 12 upstream-only `docs/decisions|design/…` nodes"
**reproduces exactly** against the staged consumer tree using its own pattern: 37 refs, 12
distinct nodes. The same pattern at upstream HEAD gives 45 / 15 (the pin is 249 commits behind).

Widening to the real class — fence-aware extraction of markdown-link targets *and* backticked
path tokens across the whole delivered set, resolved against the delivered set and the whole
upstream file list rather than one `docs/` prefix — gives **106 unresolvable citations in 12 of
the 46 delivered files**, 71 of them in the copied opinion register alone, plus the audit's 3
hard-broken relative links. The audit's narrower pattern was a floor, not the class.

Classes 1–5 below sum to exactly those 106 (58 + 12 + 23 + 10 + 3); class 6 is one citation drawn
from class 3, dispositioned differently, not an additional one. Counted at HEAD before the fix;
re-counted after, the guard reports 0 across all 46 delivered files.

### Per-class disposition

| # | Class | Count | Disposition | Why |
|---|---|---|---|---|
| 1 | Backtick citations to upstream rationale nodes (`docs/decisions|design|audits|research/`, `docs/model-performance-sources.md`, `docs/opinionate/alignment-node.md`) | 58 | **Annotate at the banner** — the C8 stamp names the upstream origin; the bare path resolves as `<origin>/blob/<sha>/<path>` | Provenance, not a read-directive. One machine-written line per file beats ~7KB of URL boilerplate through the corpus's densest prose (F9, M8), and it is *loaded* with the file rather than linked from it (K6) |
| 2 | `goals/GOALS.md` | 12 | same as 1 | same |
| 3 | Upstream dev-loop machinery + task docs (`scripts/`, `scripts/probes/`, `runbooks/`, `tasks/`) | 23 | same as 1 | A consumer must *not* run these; naming them as upstream is the correct outcome |
| 4 | `methodology/…` — the fork surface | 10 | same as 1 | The cited node has a delivered counterpart, but the *fork surface* genuinely is upstream's `methodology/` tree; the banner points at the fork, a baked URL would not |
| 5 | Hard-broken relative links `../../../docs/…` (`main-agent-delivery.md:5,7,54`) | 3 | **Rewrite to backticked node names**, covered by class 1 | A rendered link that 404s is the actively-misleading form the banner cannot rescue; the other ~100 provenance refs are already written this way |
| 6 | The **brief's** citations | 1 (already counted in class 3) | **Rewrite to an absolute upstream URL** | The delivery hook strips HTML comments, so the brief is the one delivered file whose banner never reaches its reader — no rule-3 rescue |
| 7+8 | **Not flagged, by design**: consumer-owned prescriptive paths (`docs/product/…`, `docs/marketing/…`, `.claude/settings.json`, `.claude/opinionate/…`, `CLAUDE.md`, `.opinionate/memory`) and illustrative non-paths (`src/checkout.ts`, `.../abm-playbook.md`, fenced examples) | 60 combined | **Leave** | The consumer-owned ones name the tree the install creates; the illustrative ones name no file in the upstream repo, so the guard's membership test excludes them by construction — no hand-kept allowlist to go stale. The split between the two is eyeballed, not measured: the guard never has to make it, so nothing turns on it |

**"Carry the cited node into the delivered set" was not needed for any class:** every upstream-only
citation was checked and none is an actionable read-directive. The def-directed reads all point at
`.claude/opinionate/docs/…`, which resolves.

### Machinery

- `scripts/inline-methodology.sh` — the stamp gains ` — upstream <origin> ; repo-relative paths
  cited here are upstream's, not this project's`, origin derived from the checkout's own `origin`
  remote (M0: a fork's copies point at the fork). **An old-format stamp on an unchanged body is
  upgraded in place, tag/SHA/date intact** — without it the clause reaches only files whose bodies
  changed (3 of 46 on this reconcile).
- `methodology/hooks/opinionate-main-context.sh` — trims the clause out of the human-facing session
  line, which is unchanged from before.
- `scripts/check-consumer-resolvable-citations.sh` + its guard's guard, both in `check-hooks.sh`
  and CI. **Framework-dev-only** (it stops *upstream* shipping unresolvable copies), recorded in
  `scripts/README.md` alongside the other two.

### Decision node

`docs/decisions/2026-08-25-consumer-resolvable-citations.md` — carries the two rejected
alternatives, including the audit's own suggested disposition (rewrite all 106 to inline URLs) and
why it lost on cost, fork-incorrectness and a standing authoring tax.
