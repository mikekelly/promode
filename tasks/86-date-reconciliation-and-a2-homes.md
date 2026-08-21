# Task 86 — date reconciliation (the "2026-08-22" cluster was written on 2026-08-21) + CPO/CMO as A2 homes

## Brief
- **Orient** — `date` and `git log --date=short` both say **2026-08-21**; from task 74 onward the orchestrator wrote "2026-08-22" into durable records — **corrected list, per `git log --all -S'2026-08-22'` and the actual content grep** (the first draft of this bullet wrongly named `INSTALL.md`, the alignment node, and the playbooks, none of which ever carried it, and missed `CLAUDE.md`, `README.md`, `runbooks/sync-a-shared-principle.md`, and `scripts/check-register-derivations.sh`, which did — see the round-1 review below): `CLAUDE.md`, `DONE.md` entries, `KANBAN_BOARD.md` owner ruling 5 and card text, `README.md`, supersession notes in the register / positioning node / `GOALS.md`, `runbooks/sync-a-shared-principle.md`, `scripts/check-register-derivations.sh`, task docs 79–84, `docs/audits/2026-08-22-wave-aar-evidence.md`, `docs/decisions/2026-08-22-register-derivation-hierarchy.md`, reviewer verdict headings — 16 files by grep (17 once `check-register-derivations.sh` surfaced mid-fix); git author dates are the truth. Task 85's reviewer (`f1e60c2`) found it; the reverse chronology it causes ("Superseded 2026-08-22 … Edited 2026-08-21") is the visible symptom. Second item: task 85's reviewer showed `methodology/agents/chief-product-officer.md:14` and `chief-marketing-officer.md:14` are calibrated copies of the CTO's pre-supersession A2 sentence — main-agent ruling: **they are A2 homes** the homes column under-records; register row A2's homes column gains `CPO c; CMO c` and both defs get the same increment task 85 gave the CTO (`b4b33b8`), each in its own role voice (product / marketing one-way doors).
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

### Code-reviewer round 1

**2026-08-21 — REWORK.** One blocking finding. Item (2) is clean; item (1)'s corrections are
correct everywhere I could re-derive them — the defect is in the one artifact whose only job is
provenance accuracy.

**Blocking — the DONE.md correction note asserts three carriers that never carried the error (M3, R3).**
`DONE.md:6-9` reads: "Every entry below dated 2026-08-22 — plus the matching supersession notes in
the register, `KANBAN_BOARD.md`, **`INSTALL.md`**, the positioning node, `goals/GOALS.md`, **the
alignment node**, and two file names — was written with an inferred date". Re-derived:
`git log --all -S'2026-08-22' -- INSTALL.md` → **0 commits**; same for `docs/opinionate/ALIGNMENT.md`
and for `playbooks/*` (named in the brief's Orient bullet, which is where this list came from).
Those three files have never contained the string `2026-08-22` in any commit in this repo's history.
`ALIGNMENT.md`'s only change in `f587cef` is a manifest sha256 rewrite — a mechanical consequence of
the register edit, not a corrected date.

The list is also wrong in the other direction: `CLAUDE.md`, `README.md`,
`runbooks/sync-a-shared-principle.md` and `scripts/check-register-derivations.sh` **did** carry the
error and the note doesn't name them.

Why this blocks rather than being a wording nit: this task exists because an unverified claim was
written into durable records, and its stated Why is "M3: provenance accuracy is what dated notes are
for". The correction note is the permanent record of the repair — a future agent auditing it will
grep `INSTALL.md` for a corrected date, find none, and be unable to tell whether the note or the
repair is wrong. R3 applies to the brief as much as to a commit message: the Orient bullet's file
list is the author's claim, and the agent's **own** grep was the evidence that disagreed with it —
the Outcome's own 16-file enumeration omits all three, so the commit contradicts itself. The commit
message of `f587cef` got the list right ("DONE.md, KANBAN_BOARD.md, the opinion register's
supersession notes, the positioning node, GOALS.md, two file names, and task docs 79-84"); only the
durable note inherited the brief's error.

*Fix:* restate the note's carrier list from the grep, or drop the enumeration and point at `f587cef`
as the record of exactly what changed. One-line edit; no re-inline needed (DONE.md is not inlined).

**Verified clean (re-derived, not taken from the Outcome):**
1. **Survivors** — `grep -rn '2026-08-22' --include='*.md' .` returns 15 hits across 5 files
   (`KANBAN_BOARD.md:8`, `DONE.md:6/9/11/14`, `tasks/82:187`, `tasks/85` ×3, `tasks/86` ×7). Every
   one is forensic (quoting/analysing the error), the fix arrow, or the correction note itself; none
   names an event date. A whole-tree grep (all file types) finds no others — no `.claude/` copy and
   no provenance stamp carries `2026-08-22`.
2. **Direction of the correction** — reconstructed each file by applying the naive
   `s/2026-08-22/2026-08-21/g` to `f587cef^` and diffing against `f587cef`: **zero** deviation in 11
   of 14 files, and the 3 deviations are exactly the deliberate preservations (the KANBAN arrow,
   `tasks/82:187`, the ALIGNMENT manifest sha) plus DONE.md's new note. Date tallies on removed vs
   added lines: `2026-08-20` 9→9 and every July date unchanged — **no note written 08-20 or earlier
   was dragged to 08-21**. 94 occurrences converted.
3. **08-21 is the true date** — `git log --all -S'2026-08-22'` over the 11 content-carrying files
   lists 27 originating commits, **all** dated 2026-08-21; `git log --all --format=%ad` shows the
   repo's newest date is 2026-08-21 and no commit exists on 08-22. Well past the 5-file spot-check.
4. **Renames** — `git log --follow` traces both files through `f587cef` to their originals
   (`9fa34d7`/`4853458`; `853625d`). Both old names are gone repo-wide except inside `tasks/86`'s own
   brief text (forensic); all 9 new-name references resolve to real files. Broken-link sets before
   and after are **identical (25 each)** — this task introduced none. (Those 25 are pre-existing
   stale `plugins/promode/…` and `docs/main-agent-delivery.md` paths; out of scope, noted below.)
5. **Correction note placement/shape** — head of `DONE.md`'s block, dated, names the cause (inferred
   date), the repair (reconciled to git, task 86), and deliberately preserves task 85's entry as a
   quote (`say` → `said`, so the past-tense quote reads correctly). Structurally right; only the
   carrier list is false.
6. **A2 homes (item 2) — clean.** Homes column `CTO; CPO c; CMO c; B routes …`, dated note reads
   "Homes widened 2026-08-21", matching `a3c42e6`'s commit date — right this time. Both def
   sentences carry the increment in genuine role voice, keeping each role's own exemplars (CPO: "the
   top of the goal hierarchy, a persona the whole roadmap will be built around", and its pre-existing
   "quickly"; CMO: "a category you're staking, a positioning the whole funnel inherits") rather than
   copying CTO's — a real `c` calibration, not a paste. M1 holds: the increment instills the opinion
   (the tag is part of the deliverable; depth and tier follow it) with F10's why inline, and teaches
   no mechanics. A3's adjacent sentence was already present in both defs and was **not** touched or
   duplicated. **Checksum families re-derived from the script itself** (`scripts/check-shared-principle-checksums.sh:183-207`):
   the six families are engineer-body, worker-body, §reporting, §behavioural-authority,
   §test-driven-development, "Maintaining orientation" — `chief-product-officer.md` and
   `chief-marketing-officer.md` appear in **none** of them, and the edited paragraph sits in
   `## Your role`, an untracked section. Claim confirmed.
7. **Inlined copies + manifest** — `.claude/` copies of both defs and the register differ from
   `methodology/` only in the `opinionate-source:` provenance stamp (the inliner's own transform);
   the edited line 14 of each def and the A2 row are byte-identical across both trees. All three
   manifest sha256 entries match the real file hashes.
8. **Guards** — all green, and the counts match the Outcome exactly: `check-hooks.sh` ✓,
   derivations (244 rows, 11 foundations, 424 edges), register integrity (41 rows), goal citations
   (119), inlined copies ✓, playbook citations (2 playbooks, 26 blocks, 122 assertions), shared-principle
   checksums ✓, `check-claude-md-imports.sh` ✓. `CLAUDE.md` is **49** lines.
9. **Pathspec hygiene** — all three commits are tight: `f587cef` 18 files (all date-bearing plus the
   consequential manifest), `a3c42e6` 7 files (two defs + register + their inlined copies + manifest),
   `af0636c` the task doc alone. No stray files, no `-a`.
10. **Scope call on `scripts/check-register-derivations.sh` — sound, and a positive.** The header
    read "since task 81 (2026-08-22)"; task 81 is `9fa34d7`, 2026-08-21. It is an event date inside
    the acceptance criterion's literal wording; the acceptance grep's `--include='*.md'` would have
    missed it, so fixing it closed a latent survivor rather than widening scope. Comment-only, no
    behaviour change, and disclosed in the Outcome. Correct judgement.

**Non-blocking (flagged, not required for this task):**
- **A3 has the same unrecorded-home defect A2 was minted to fix.** `chief-marketing-officer.md:14`
  ends "Present a recommendation with the strongest rejected alternatives — not a survey", and the
  register's Components entry for AG-cmo already cites "(A3)" — but A3's homes column reads
  `CTO; CPO v; B§execution c`, omitting CMO. Identical class to this task's finding, one row down.
  Worth a follow-up card; P10 says flag rather than fix here, but it should have been *flagged* in
  the Outcome and wasn't.
- **25 pre-existing broken relative `.md` links** repo-wide (stale `plugins/promode/…` paths from the
  retired plugin form; `docs/main-agent-delivery.md` relative-depth slips in `constraint-reinforcer.md`
  and `methodology/docs/main-agent-delivery.md`). Unchanged by this task — noted only because the
  rename check surfaced them.
- The brief's own Orient bullet (`tasks/86:4`) carries the same false carrier list. Leaving it is
  defensible as historical framing, but a one-line Outcome note saying the brief's list was wrong
  would close the loop.

**Dismissed, with reasons:** the mixed `opinionate-source` stamps across `.claude/` (27 at `62d3e64-dirty`,
3 at `f587cef-dirty`, others older) are **not** drift — the inliner only restamps files it rewrites,
and `check-inlined-copies.sh` passes; this is the repo's established pattern. The `-dirty` suffix is
likewise normal for in-flight inlining here. `DONE.md`'s "Every entry below dated 2026-08-22" now
describes a state that no longer exists, but the past-participle reading ("[that was] dated") is the
plain one and the next clause disambiguates — wording, within project norms (R5).

**Register slugs:** blocking finding → **M3** (rationale/provenance travels and must be true), **R3**
(the brief is narration, not evidence), **P1** (evidence over assumptions). Verified-clean items →
**M1** (opinions not tutorials), **M2/M3** (multiple homes, why travels), **K5** (one idea one home),
**A2**, **A3**, **F10**, **P10** (flag don't fix), **R1** (spec and standards kept separate), **R2**
(judged by reading, suite not run), **R5** (dismissals stated).

**Not verified / assumptions:** did not run the guard suite's live-harness equivalent — no Claude
Code session was started, so hook *delivery* rests on the guards' simulation (same caveat the
implementer recorded, R2: the implementer runs the suite; I re-ran the read-only guards only). Did not
check `overlay-mono` or any other external checkout for links to the two old date-stamped filenames —
I inherited the brief's assumption that none exists rather than re-deriving it. Reviewed at worktree
HEAD `bf3e4d0`, one commit past the nominated `af0636c`; `bf3e4d0` is a single-line `KANBAN_BOARD.md`
board update and I treated it as out of scope. Did not independently re-derive task 85's "~28
supersession notes" figure — my 94-occurrence count is of raw string occurrences, which is a different
unit and not a contradiction of it. No background processes were started.

### Round 2 — 2026-08-21 (REWORK addressed)

Fixed the one blocking finding: `DONE.md`'s correction note dropped its false enumeration (it had
named `INSTALL.md`, the alignment node, and the playbooks as carriers — none ever contained
`2026-08-22` per `git log --all -S'2026-08-22'`, and it omitted `CLAUDE.md`, `README.md`,
`runbooks/sync-a-shared-principle.md`, and `scripts/check-register-derivations.sh`, which did) and
now points at `f587cef`'s own diff as the carrier record instead of re-enumerating. The same false
list in this doc's Orient bullet (line 4) is corrected to match. No re-inline needed — `DONE.md` and
this task doc are not inlined templates. No register edit — task 87 owns that file this round.

Commit: `c07d8ef` (DONE.md + task doc, pathspec).

**Not verified / assumptions:** did not re-run the full guard suite for this round — the fix touches
only prose in two non-inlined, non-guarded files (`DONE.md`, this task doc), so no guard covers it;
confirmed by inspection that neither file appears in `check-inlined-copies.sh`'s manifest. Took the
reviewer's `git log --all -S'2026-08-22'` re-derivation as given rather than re-running it myself.

### Code-reviewer round 2

**2026-08-21 — APPROVED.** The round-1 blocking finding is fixed, and fixed well. Two precision nits
below are non-blocking, with reasons stated.

**Blocking finding cleared.** `DONE.md`'s correction note no longer enumerates carriers. It now names
the error, states the evidence (`git shows nothing in this repo committed on 2026-08-22`), and points
at **`f587cef`'s own diff** as the carrier record. Re-verified every remaining claim in it:
- "nothing committed on 2026-08-22" — `git log --all --format=%ad` tops out at 2026-08-21. True.
- "none of which ever carried the string per `git log --all -S'2026-08-22'`" — re-ran for all three:
  `INSTALL.md` 0 commits, `docs/opinionate/ALIGNMENT.md` 0, `playbooks/*` 0. True.
- "missed four files that did" — `CLAUDE.md`, `README.md`, `runbooks/sync-a-shared-principle.md`,
  `scripts/check-register-derivations.sh` each carried exactly 1 occurrence at `f587cef^`. True.

Pointing at the commit instead of re-enumerating is the better repair, not merely an acceptable one:
the enumeration was the failure mode twice over (brief → note), and a diff cannot drift out of sync
with itself. K5 — one idea, one home; `f587cef` is that home.

**The 17-carrier claim — list correct, total correct, derivation misattributed.** Re-derived against
`git show --stat f587cef` (18 paths):
- minus `docs/opinionate/ALIGNMENT.md`, which is a manifest sha256 rewrite (a mechanical consequence
  of the register edit) and per `git log --all -S` never carried the string,
- **= 17 carriers**, of which **16** had date-content corrected and **1** —
  `docs/audits/…-wave-aar-evidence.md` — is a **filename-only** carrier (the rename shows `| 0`).

So "17" is right and the named list is right. But the bullet explains it as "16 files by grep (17
once `check-register-derivations.sh` surfaced mid-fix)", and that attribution is off: the script is
*inside* the 16 content-corrected files (it carried 1 occurrence), not an addition to them. The
actual 17th is the wave-aar filename. The stale "16" is inherited from the brief's now-discredited
count, so the bullet corrects the list while keeping a baseline derived from the uncorrected one.
*Suggested one-line fix:* "— 17 carriers: 16 with corrected date content, plus the filename-only
`docs/audits/…-wave-aar-evidence.md` rename (`git show --stat f587cef` also lists `ALIGNMENT.md`, a
mechanical manifest rewrite, not a carrier)."

**Non-blocking nit — the note attributes the playbooks mention to the wrong artifact.** The note says
an earlier draft *of this note* "named `INSTALL.md`, the alignment node, and the playbooks". The
superseded note named `INSTALL.md` and the alignment node; **the playbooks came from the brief's
Orient bullet**, not the note. `c07d8ef`'s commit message gets this exactly right ("and (via the
brief) the playbooks") — only the note dropped the qualifier. *Fix:* add "via the brief" to match.

**Why these two are not blocking, given round 1 blocked on a false claim in this same note (R5).**
The round-1 defect asserted that three files carried a wrong date **in the repo's history** — a claim
a future auditor would act on, grepping `INSTALL.md` and finding nothing, unable to tell whether the
note or the repair was wrong. Both nits here are claims about *superseded drafts and a count's
derivation*: the substantive assertion ("none of the three ever carried the string") is true of all
three, the carrier list is correct, the total is correct, and the note now explicitly de-authorises
its own enumeration in favour of the commit. No reader is led to a wrong action. Different magnitude,
different kind — flagged for a future touch, not worth another round.

**Also verified:**
- **Pathspec** — `c07d8ef` touches `DONE.md` + the task doc only; `4d9d018` the task doc only
  (filling the `<pending>` hash). Nothing else moved. The board update is a separate commit
  (`71a8732`, one line of `KANBAN_BOARD.md`), past the nominated target and out of scope.
- **Round-1 verdict block preserved** — diffed the round-1 section at `3aab31a` against HEAD:
  identical but for one trailing blank line. The REWORK finding stays readable rather than being
  rewritten away (M3). Across both commits the only removal from pre-existing content is the single
  Orient-bullet line.
- **Round-2 entry dated 2026-08-21**, matching `date` (Fri Aug 21 2026) and both commits' author
  dates. The date that caused this whole task is right in the record of its own repair.
- **The "no guard covers this" reasoning holds** — neither `DONE.md` nor the task doc appears in
  `docs/opinionate/ALIGNMENT.md`'s manifest (0 matches), so no re-inline was owed. Re-ran the guards
  anyway: `check-hooks.sh`, derivations, register integrity, inlined copies, `@`-imports — all rc=0.
  `CLAUDE.md` 49 lines.
- **Concurrent writes explained and confirmed out of scope** — the register/brief/manifest
  modifications I flagged in round 1 are task 87's (`1d88956`), under separate review. They are not
  in either round-2 commit, and the working tree is clean at HEAD.

**Register slugs:** cleared finding → **M3** (provenance travels and must be true), **R3**, **P1**,
**K5** (the diff is the carrier record's one home). Nits → **M3**, **P4** (the why must be accurate to
be useful). Process → **R1** (spec/standards separated), **R2** (judged by reading), **R5**
(dismissals stated with reasons), **P10** (flagged, not fixed).

**Not verified / assumptions:** re-derived the carrier sets and the three zero-commit claims myself,
but did **not** re-run the full round-1 sweep (naive-substitution reconstruction, link resolution,
checksum families, A2 item (2)) — those were verified at `af0636c` and neither round-2 commit touches
any file involved, which I confirmed from the two commits' stat rather than by re-deriving. Did not
run a live Claude Code session; hook delivery still rests on the guards' simulation (R2). Reviewed at
worktree HEAD `71a8732`, one commit past the nominated `4d9d018`; treated that board line as out of
scope. Took the coordinator's statement that `1d88956` is task 87's work as given rather than
reviewing that commit. No background processes were started.
