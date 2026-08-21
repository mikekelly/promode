# Task 78 — wave carry-forwards sweep (review-derived hygiene, no owner input needed)

## Brief
- **Orient** — `KANBAN_BOARD.md` §Ready (every card below came from a reviewer's non-blocking note in tasks 64–77; each names its source), the task docs cited, `runbooks/sync-a-shared-principle.md`, `scripts/check-hooks.sh` (every guard must stay green; checksum families; `check-playbook-citations.sh`; `check-alignment-node.sh`; `check-goal-citations.sh`).
- **Specify** — one batch, each item closed or declined-with-why in the Outcome, red-first wherever a guard changes:
  1. `scripts/check-hook-output-limits.sh`: a `PROVEN=9950` measured bound beside the docs' `CAP=10000` (task 76 — the measured bracket is 9,950 survives / 10,400 doesn't; a chunk between PROVEN and CAP is a WARN naming the probe, not a FAIL) — fixture in `test-check-hook-output-limits.sh`.
  2. `docs/design/2026-08-20-multiharness-architecture.md`: one dated rev-8 addendum note (never a rewrite of ratified text) covering the node path now following the project's graph root (§4 step 4, §6.5, file-touch table — task 77 I-6) and L205's vocabulary list still carrying retired `blocked-provisional` (task 71).
  3. `scripts/check-playbook-citations.sh` (**before T-6**): a citation hard-wrapped inside its backticks falls through to prose — normalise internal whitespace before the namespace match (fixture: `codex.md:101–102` shape); widen the namespace guard to `codex-`/`grok-`/model-register slugs (both `codex-*` rows exist and are cited) — fixtures for a typo'd `codex-` slug (task 72 reviewer).
  4. `playbooks/codex.md`: restore the dropped clause in the run-notes §3a quote ("which is the surface the brief-delivery hook would use"); tighten the routed-doc exemplar (task 73 N4/N5).
  5. `scripts/check-alignment-node.sh`: duplicate-path check on artifact rows (task 71 NB1) + extend the oracle's negative control to the `artifacts:` half (NB2).
  6. `.github/workflows/hook-output-limits.yml`: `command -v X || apt install … && …` precedence runs the installs unconditionally — `if ! command -v …; then …; fi` for jq and ruby; make the `en_US.UTF-8` locale half deterministic (generate the locale or use `C.UTF-8`) (task 67/77 reviewers).
  7. `README.md` harness table: the 2026-08-21 record now carries 4 confirmed, not 2; and the record's C12 paragraph reads the hook count as subagent-isolation corroboration — a dated note, not a rewrite (task 68 reviewer).
  8. Probe 23/24 `claim:` strings → match their `observed:` wording ("not exposed", "exposed as") in the probe scripts; do not hand-edit the generated record (task 64 reviewer).
  9. `check-inlined-copies.sh`: an orphan-hook-*event* check — a settings event opinionate doesn't declare but which registers an opinionate script (task 64 reviewer).
  10. Doc residues: `methodology/docs/managing-promode-retirement.md:36` `promode:auditor`; `methodology/docs/main-agent-delivery.md:54` link broken from the inlined home (`../../../`); `scripts/README.md` "every guard the playbook names" quantifier.
  11. Guard's-guard gap: `test-check-hook-agent-gating.sh` and `test-check-hook-chunk-registration.sh` (both branches; wired into `check-hooks.sh` + CI).
  12. Board hygiene cards: `worktree.baseRef: "head"` in `.claude/settings.json` → the template is `methodology/hooks/settings.hooks.json`'s merge — decide whether a recommended-settings fragment belongs in the methodology (it does per README → Recommended settings; if you add it, the merge test covers it) ; M6 phantom "(migration note)" at the register; two stale worktrees `lucid-agnesi` (safe) / `amazing-dirac` — list, do NOT remove (owner confirm).
  Acceptance: every numbered item in the Outcome with closed/declined + why; all guards green; `CLAUDE.md` ≤ 50 lines; `methodology/` edits re-inlined with `--write-manifest` in the same commit.
- **Why** — each is a small reviewer-found defect that will otherwise be re-found by the next reviewer; batching them is cheaper than twelve dispatches, and none needs a decision the owner hasn't already made.
- **Verified vs assumed** — *Verified:* each item's evidence is in the cited task doc's verdict block. *Assumed:* no item conflicts with another (if two do, say so and sequence).
- **Not / exit** — no register row rewrites (dated notes only); no probe re-runs; no changes to `~/code/overlay-mono`; pathspec commits (several, by theme); no `git stash`; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — dated notes never rewrites; guards green
- **Established facts** — sources per item on the board
- **Pending goals / next step** — dispatch

## Outcome
