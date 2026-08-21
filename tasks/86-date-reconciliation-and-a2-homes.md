# Task 86 — date reconciliation (the "2026-08-22" cluster was written on 2026-08-21) + CPO/CMO as A2 homes

## Brief
- **Orient** — `date` and `git log --date=short` both say **2026-08-21**; from task 74 onward the orchestrator wrote "2026-08-22" into durable records (DONE.md entries, `KANBAN_BOARD.md` owner ruling 5 and card text, supersession notes in the register / INSTALL.md / positioning node / GOALS.md / alignment node / playbooks, task docs 74–85, `docs/audits/2026-08-22-wave-aar-evidence.md`, `docs/decisions/2026-08-22-register-derivation-hierarchy.md`, reviewer verdict headings) — 16 files by grep; git author dates are the truth. Task 85's reviewer (`f1e60c2`) found it; the reverse chronology it causes ("Superseded 2026-08-22 … Edited 2026-08-21") is the visible symptom. Second item: task 85's reviewer showed `methodology/agents/chief-product-officer.md:14` and `chief-marketing-officer.md:14` are calibrated copies of the CTO's pre-supersession A2 sentence — main-agent ruling: **they are A2 homes** the homes column under-records; register row A2's homes column gains `CPO c; CMO c` and both defs get the same increment task 85 gave the CTO (`b4b33b8`), each in its own role voice (product / marketing one-way doors).
- **Specify** — (1) **Date reconciliation**: every `2026-08-22` that names a date something *happened* (a note, an entry, a heading, a ruling) → `2026-08-21`, verified per file against `git log --format=%ad --date=short -- <file>` (nothing in this repo was committed on 08-22); rename the two files to `2026-08-21-…` with `git mv` and update every link to them (grep; the README/RUNBOOKS/board/task docs/register cite them); leave any `2026-08-22` that is genuinely a *future* reference (unlikely — list any you keep with why). Add one dated correction note at the top of DONE.md's 08-21 block: the cluster was written with an inferred date and reconciled to git on 2026-08-21 (task 86) — so the error and the repair both stay readable (M3). (2) **A2 homes**: register A2 homes column `CTO; B routes …` → add `CPO c; CMO c` (dated note); sync the two def sentences; re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit; confirm neither paragraph is in a checksum family. Acceptance: `grep -rn '2026-08-22' --include='*.md' .` returns only justified survivors listed in the Outcome; all links to the renamed files resolve; all guards green (`check-hooks.sh`, derivations, register integrity, goal/playbook citations, inlined copies, alignment node); `CLAUDE.md` ≤ 50 lines.
- **Why** — M3: provenance accuracy is what dated notes are for; a date that was never true misorders every chain it sits in, and two defs still carrying a superseded opinion is M0's tracked-not-applied failure.
- **Verified vs assumed** — *Verified:* `date` = 2026-08-21; git has no 08-22 commits; the calibrated-copy finding (`f1e60c2`). *Assumed:* no external consumer links to the two renamed files (none exists — overlay-mono's worktree is untouched and links to nothing here by date).
- **Not / exit** — no other content edits; two commits (dates; A2 homes); pathspec; no `git stash`; kill background processes; Outcome recorded. Fresh reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — git dates are the truth; M3 note; links
- **Established facts** — 16 files; two renames
- **Pending goals / next step** — dispatch

## Outcome

**Done 2026-08-21.** Two commits.

**(1) Date reconciliation** (`f587cef`). 16 files (per grep, task 85's count) had every `2026-08-22`
naming an event verified per-file against `git log --format=%ad --date=short -- <file>` (all 16 →
2026-08-21) and corrected: `CLAUDE.md`, `DONE.md`, `KANBAN_BOARD.md`, `README.md`,
`docs/decisions/…-register-derivation-hierarchy.md`, `docs/design/2026-08-20-opinionate-positioning.md`,
`goals/GOALS.md`, `methodology/docs/opinion-register.md` (+ its inlined copy), `runbooks/sync-a-shared-principle.md`,
tasks 79/80/81/82/84. Plus one file the task brief's 16 didn't name but the same grep-for-content pass
found: `scripts/check-register-derivations.sh`'s header comment. The two dated files were `git mv`'d to
`2026-08-21-…`; every link (KANBAN_BOARD.md, DONE.md, README.md, tasks 81/84, GOALS.md, the register ×2)
now resolves. A dated correction note now heads `DONE.md`'s block.

**Justified survivors** (grep still finds `2026-08-22`, all deliberate): `tasks/85-cto-def-a2-sync.md`
(5 occurrences, all forensic — the reviewer quoting/analysing the discovered error; rewriting them would
launder a correct finding about a wrong date into a claim that no discrepancy existed) · `tasks/86-…md`
(this doc, describing the bug — same reasoning as 85) · `KANBAN_BOARD.md:8`'s task-86 card, the arrow
notation `2026-08-22 → 2026-08-21` describing the fix itself · `DONE.md`'s new correction note (quotes
the error on purpose) and the task-85 DONE entry (`said 2026-08-22`, past tense, quoting what was
written) · `tasks/82-…md:187`, the reviewer's note that "the 2026-08-22 dating of notes … matches tasks
80/81's existing convention" — analysis of the (then-normal-looking, now-known-wrong) practice, left
intact rather than rewritten into a claim of a discrepancy that never existed. No genuinely future
reference was found — the brief's "unlikely" held.

**(2) A2 homes** (`a3c42e6`). Register A2 gained `CPO c; CMO c` in its homes column with a dated note.
`chief-product-officer.md:14` and `chief-marketing-officer.md:14` — task 85's reviewer-found calibrated
copies of the CTO's pre-supersession A2 sentence — now carry the same tagged-reversibility-class
increment task 85 gave the CTO (`b4b33b8`), each in its own role voice (product one-way doors for CPO;
marketing one-way doors for CMO). Confirmed against `check-shared-principle-checksums.sh`: neither
paragraph is in a checksum family (A2 is a `c`-calibrated row, not a `v`-verbatim one). Re-inlined +
`./scripts/check-alignment-node.sh --write-manifest` in the same commit.

**Guards green throughout**: `check-hooks.sh`, `check-register-derivations.sh` (244 rows, 424 edges),
`check-register-integrity.sh` (41 rows), `check-goal-citations.sh` (119 citations), `check-inlined-copies.sh`
(46 files), `check-playbook-citations.sh` (122 assertions), `check-shared-principle-checksums.sh`.
`CLAUDE.md` is 49 lines. Working tree clean; no background processes were started.

**Not verified / assumptions:** did not run a live Claude Code session to confirm hook delivery — relied
on the guard suite's simulation, same as the guards themselves rely on. Assumed (per the brief) no
external consumer links to the two renamed files by their old date-stamped name — did not check
`overlay-mono` or any other checkout. The "16 files by grep" count in the brief matched what I found via
content-grep, plus one extra (`check-register-derivations.sh`'s comment) the brief didn't enumerate but
which was clearly the same class of error and inside the same acceptance criterion (every `2026-08-22`
naming an event → `2026-08-21`); I fixed it rather than leaving it, on the grounds that the brief's file
list was illustrative ("16 files by grep") not an exhaustive allowlist, and the acceptance grep is
directory-wide. Did not re-derive `tasks/85`'s "~28 supersession notes" count independently — took it as
given per that task's own caveat about it being approximate.
