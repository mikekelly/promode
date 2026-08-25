# Task 95 — Consumer-safe inlining: copied docs must resolve in the consumer's tree

## Brief
- **Orient** — the field audit's opinionate-side findings: `docs/audits/2026-08-24-overlay-mono-first-field-audit.md` (copied docs carry relative links and 37 citations to upstream-only nodes that cannot resolve in a consumer — a class hash-matching structurally cannot see); the install machinery: `INSTALL.md`, `scripts/inline-methodology.sh`, `.claude/README.md`, `docs/opinionate/alignment-node.md`; the staged consumer tree for real examples: /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/overlay-mono-opinionate (READ-ONLY there).
- **Specify** — make the delivered copies consumer-resolvable, TDD: (1) enumerate the link/citation classes in the delivered set (methodology docs, defs, brief chunks, register) that reference paths existing only in the opinionate repo; (2) decide per class: rewrite to an upstream URL-or-pinned-SHA citation, carry the cited node into the delivered set, or annotate as upstream-only — judgement, recorded in the task doc; (3) implement in the inline/install machinery so a consumer install produces resolvable copies, with a failing test first (a fixture consumer tree; assert no delivered file cites a path absent from the delivered set unless annotated); (4) the check crystallising this must be able to fail on the real defect (T2: plant one of the 37 real cases).
- **Why** — F3 (the consumer repo must be self-describing; a link is not a load) and the audit's finding that hash-matching cannot see this class. First field audit, first fix on our side.
- **Verified vs assumed** — *Verified:* the audit's finding + the 37-citation count (re-derive, don't trust). *Assumed:* class disposition is yours to propose.
- **Not / exit** — no edits in any overlay-mono tree; no register content changes; pathspec commits; re-inline + manifest; guard suite green; Outcome with the per-class disposition + count re-derivation.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — read-only on overlay-mono · **Established facts** — audit finding 2026-08-24 · **Pending goals / next step** — dispatched; task 96 (reconcile) waits on this

## Outcome
