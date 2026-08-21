# Task 71 — T-3b: alignment-node `realised: copied|derived` + retire `install: blocked-provisional`

## Brief
- **Orient** — rev 8 §0 tweakable 3 + §3 (`docs/design/2026-08-20-multiharness-architecture.md`), the decision node `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md` (C13: derived realisations have no upstream record), the node spec `docs/opinionate/alignment-node.md`, this repo's instance `docs/opinionate/ALIGNMENT.md`, `scripts/check-alignment-node.sh` + `test-check-alignment-node.sh` (task 67, reviewer-approved form), `scripts/inline-map.sh`.
- **Specify** — TDD: (1) every `artifacts:` manifest entry carries `realised: copied|derived`; `copied` entries are hash-compared as today; `derived` entries are **never** hash-compared against upstream (no upstream bytes exist) — the guard records them and the reconcile re-judges them against the register delta; red fixtures for a missing tag, an unknown value, and a `derived` entry that would otherwise read as drifted. (2) `install: blocked-provisional` removed from the install-state vocabulary (nothing blocks on a reference's grade under ruling 4); the guard rejects it; this repo's G13 row re-stated to the state that is true (the author decides from the row's facts and says why). (3) Spec + instance + `--write-manifest` updated (the writer emits `realised: copied` for everything `inline-map.sh` maps — this repo copies by construction). Acceptance: guard + test green, `check-hooks.sh` green, spec says why each field exists (M3).
- **Why** — without the tag every derived artifact reads as `drifted` on the next reconcile and gets clobbered by a copy — the exact failure the ruling's "never mandated" exists to prevent.
- **Verified vs assumed** — *Verified:* rev 8 ratified 2026-08-21 (task 69). *Assumed:* no consumer node exists yet, so the vocabulary change has no migration — state it in the spec anyway (P16).
- **Not / exit** — after task 67 is closed (shared files); pathspec commits; no `.claude/` edits; kill background processes before reporting; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — after 67 closes
- **Established facts** — see rev 8 §0.3
- **Pending goals / next step** — blocked on 67

## Outcome

**Done.** Two commits:

1. `5fcca92` — `realised: copied|derived` tag + `blocked-provisional` retirement.
   - `scripts/check-alignment-node.sh`: every `artifacts:` row now requires `realised:
     copied|derived`; a missing tag and an out-of-vocabulary value both fail the build; `derived`
     rows skip the hash-vs-manifest comparison entirely (never read as drift — no upstream bytes
     to compare against, C13), `copied` rows keep the existing hash-drift check. `INSTALL_VOCAB`
     drops `blocked-provisional`; the note-required case narrows to `blocked-user-step` only.
     `--write-manifest` emits `realised: copied` for every path `inline-map.sh` maps (this repo
     copies by construction).
   - `scripts/test-check-alignment-node.sh`: baseline fixture's two artifact rows gained `realised:
     copied` (required everywhere now); added fixtures for (a) an artifact entry with no `realised:`
     tag, (b) one with an out-of-vocabulary value, (c) a `derived` entry whose on-disk bytes were
     deliberately mutated to disagree with the manifest hash — asserted to **pass**, the fixture the
     whole tag exists for; and (d) `install: blocked-provisional` — asserted **rejected** as a
     retired token. Confirmed red for the right reason before implementing — fixture 20a (missing
     tag) was red as "expected breakage to be flagged" (the pre-fix guard's 2-field regex matched
     an untagged row cleanly and *accepted* it, no diagnostic at all — stronger red than a shape
     mismatch); the other three were red with the stated diagnostic. Green after.
   - `docs/opinionate/alignment-node.md`: spec gained the `realised:` field in the fence example, a
     new subsection explaining why the field exists and what it does (copied vs. derived drift
     rules, why untagged-derived reads as false-positive drift, why `--write-manifest` always emits
     `copied`, why the rejected log-only alternative fails), the vocabulary table lost
     `blocked-provisional`, and a note recording its retirement + the P16 no-migration-needed fact
     (no consumer node has ever carried the token).
   - `docs/opinionate/ALIGNMENT.md`: manifest regenerated (`--write-manifest`, 46 entries, all
     `realised: copied`). **G13** (`outside-in-verification-surface`) re-stated from
     `blocked-provisional` to `installed-unverified` — the verifier def's route to the harness's
     built-in `/verify` skill is installed in this tree and simply unexercised, exactly the same
     shape as G8/G10/G11/G12's rows; it was never a carrier-form question the provisional binding
     blocked, that coupling is what ruling 4 removes. Honesty note 3 and the `installed-unverified`
     summary paragraph rewritten to state the landed retirement rather than defer it; a new log
     entry records the change (not a new measurement — no carrier was exercised as part of it).
   - `INSTALL.md` and `goals/GOALS.md`: both forward pointers ("retiring the token is task 71's")
     rewritten to state the retirement as landed.

2. `5a8df3b` — relabelled `inline-methodology.sh`'s unstamped placeholder banner across all 46
   `methodology/` source files, `(methodology/ template — …)` → `(methodology/ reference
   implementation — …)`, per rev 8 §1's relabelling and the §6.6 inventory row deferred to this
   task. **Verified, not assumed, against the architecture doc's prediction**: that row expected
   this edit to "rewrite 46 banner lines + the manifest". Ran `./scripts/inline-methodology.sh`
   afterward — 0 files re-stamped (46 already current) — and `--write-manifest` — no diff. This is
   correct, not a miss: the placeholder text lives entirely inside the line
   `INLINE_BANNER_RE` matches, which the writer's unchanged-body "kept" check excludes from
   comparison before deciding whether to re-stamp, and the stamping `sub()` drops that trailing
   parenthetical for every already-stamped copy regardless of wording — confirmed no `.claude/`
   copy has ever carried the phrase. The fix is real (what a human reads in an un-inlined
   `methodology/` file, and what a fresh, never-before-stamped consumer install would show) but
   was never live in a stamped `.claude/` banner, so nothing downstream needed to move.

**Verification:** `./scripts/check-alignment-node.sh` and `./scripts/test-check-alignment-node.sh`
green (82 claims / 46 artifacts checked; all fixtures pass including the three new realised-tag
cases and the retired-token case). `./scripts/check-hooks.sh` green before both commits (it runs
`test-check-alignment-node.sh` as part of the invariant suite). No background processes were
started this session, so none needed killing. Commits are pathspec-scoped (no `git add -A`); no
`.claude/` file was hand-edited (the one `.claude/`-affecting step, `inline-methodology.sh`, ran
normally and wrote nothing, as recorded above).

**Not verified / assumptions:** I did not independently re-verify rev 8's ratification date or the
G9/G12 carrier facts already recorded in `ALIGNMENT.md` — took them as given per the doc's own
citations. The claim that "no consumer node has ever carried `blocked-provisional`" (P16, spec) is
asserted on the same basis the task brief gave it (no consumer exists yet), not independently
re-derived. I discovered mid-task that this worktree is shared with other concurrent sessions
(commits from tasks 70/72/73 landed interleaved with mine); my two commits were unaffected and the
guard stayed green throughout, but flagging it since the task brief's "task 70 is running read-only
in this tree" framing undersold that other write activity was happening concurrently.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed from a clean detached checkout of `5a15515`. Two axes kept separate (R1).

**Standards axis: passes.** All six guards green at `5a15515` (`check-alignment-node.sh` 82 claims /
46 artifacts, `test-check-alignment-node.sh`, `check-hooks.sh`, `check-goal-citations.sh`,
`check-inlined-copies.sh`, `check-shared-principle-checksums.sh`, `check-register-integrity.sh`,
`check-claude-md-imports.sh`). Pathspec hygiene clean — no `.claude/` file touched by any of the
three commits. The new fixtures are real, not tautological: four mutants of the guard
(derived-skip removed, `REALISED_VOCAB` check removed, `blocked-provisional` restored to
`INSTALL_VOCAB`, missing-tag diagnostic reworded) were each killed by exactly the intended fixture
and nothing else. Red was replayed independently by running the new tests against
`5fcca92^`'s guard; the fixtures' expected-diagnostic substrings do distinguish the new behaviour
from an unrelated failure. G13's restatement to `installed-unverified` is what its GOALS.md row
facts support: the carrier the row names is a `provisional` *binding* question, and
`.claude/agents/verifier.md` is installed (manifest row) and routes to `/verify` (def line 18),
unexercised here — the same shape as G8/G12. Spec's why and P16 note are honest as far as they go
(see B2). Banner relabel re-verified live, not taken on the author's word: re-ran
`./scripts/inline-methodology.sh` (0 re-stamped / 46 already current), `--write-manifest` (no
diff), `check-inlined-copies.sh` (green); mechanism confirmed — `INLINE_BANNER_RE` strips the whole
`opinionate-source:` line from both the re-stamp decision and the drift comparison, and
`INLINE_PLACEHOLDER` is the literal `unstamped`, not the reworded parenthetical, so no detector was
broken by the relabel.

**Spec axis: two blocking gaps — the `derived` lane, as shipped, cannot record a real derivation
and cannot survive the repo's own regeneration command.**

**B1 — the manifest set-equality leg was not generalised, and the omission is silent (V5, M6).**
Architecture §6.4's rev-8 guard-scope table assigns this leg to this task by name: *"its manifest
set-equality against `inline-map.sh` is this-repo-scoped (it assumes every artifact is a mapped
copy — **T-3b generalises it for `realised: derived`**)"*. It is untouched. Measured: adding
`- {path: .claude/agents/derived-local.md, sha256: …, realised: derived}` for a file that exists on
disk fails with *"the manifest records … which the inlining map does not write — a retired artifact
left recorded (M6)"*. A derived artifact is by definition one with no reference, so it necessarily
sits at a path the copy-map does not name — which is exactly the row the guard rejects. The only
`derived` row the guard accepts is one at a **mapped** path, i.e. one that is a copy by
construction. Fixture 20c is at a mapped path (`alpha.md`), which is why the suite does not reveal
this: the fixture "the whole tag exists for" pins the hash-skip but never exercises a real
derivation. Fix: exempt `realised: derived` rows from the manifest→map direction of the
set-equality check (keep the map→manifest direction intact — every mapped path must still be
recorded, or a copy goes invisible to drift detection), with a fixture at a non-mapped path. If the
deferral is deliberate instead, record it in the spec + task doc with its reason and a named
follow-up — §6.4 named T-3b, so silence reads as a miss.

**B2 — `--write-manifest` silently re-tags a `derived` row `copied` (C13's exact hazard).**
Measured on the shipped node: flip one row to `realised: derived`, run
`./scripts/check-alignment-node.sh --write-manifest`, and the row comes back `realised: copied` —
no warning, no test, no spec note. That is the task's own Why re-armed one step later: derive → run
the documented post-inline regeneration step → tag lost → next check hash-compares → `drifted` →
re-copy → the deliberate derivation is clobbered. The only thing standing between a fork and that
sequence is a comment in a script whose own header states *"Prose discipline alone is what failed
every time this repo turned a rule into a check"* (P7). Fix, compatible with the brief's "the writer
emits `realised: copied` for everything `inline-map.sh` maps": additionally never *downgrade* — either
carry an existing `realised: derived` through, or exit non-zero naming the rows that would be
re-tagged. Plus a fixture.

**Non-blocking (R5 — considered, stated, not blocking):**
- **N1.** Flipping a genuine `copied` row to `derived` disables drift detection for that row and the
  alignment guard stays green — measured. Not a code finding: the exemption is what §0.3(a)
  ratified, and in this repo `check-inlined-copies.sh` catches the mutated file anyway. But a
  consumer has no such second guard, so the spec should say plainly that `realised:` is a
  self-asserted claim the node cannot check, alongside the existing why.
- **N2.** The Psych oracle asserts the key set of `goals:` rows only; `artifacts:` rows have never
  been parser-checked, and the `realised:` field is the first artifacts-shape change since the
  oracle landed (T7). Low risk here — closed vocabulary, no flow-mapping metacharacters — but the
  oracle exists precisely to catch guard-vs-parser divergence on a shape change.
- **N3.** `INSTALL.md` §5 now claims "§9 below no longer names it"; §9 does still name
  `blocked-provisional`, inside its retirement parenthetical. One-word fix: "no longer names it *as
  a gap*".
- **N4.** R3, recorded not weighed: the Outcome states red was "the old 2-field regex rejected the
  3-field shape with a generic mismatch message". Replay against `5fcca92^` shows fixture 20a was
  red as a *missing flag* — the old guard **accepted** the untagged row — which is stronger red than
  claimed, but the Outcome states it inaccurately.
- **N5.** "template" survives in `scripts/inline-map.sh`, `scripts/inline-methodology.sh` and
  `check-inlined-copies.sh` prose/output, and in the shipped
  `methodology/hooks/opinionate-main-context.sh` (lines 48, 90 — "uninlined template"). §6.6's
  inventory row scoped this task to the banner text, so this is task-70 carry-forward, not a
  finding against this diff — flagged because one home is inside a `methodology/` reference
  implementation that ships.

**Not verified:** I did not re-derive rev 8's ratification, the G8/G9/G12 carrier facts, or the
harness-register rows those cite; I did not run the probe suites. The claim that no consumer node
has ever carried `blocked-provisional` was accepted on the same "no consumer exists yet" basis the
brief gave it (P16). No background processes were started.

### Round 2 — 2026-08-21 — REWORK addressed

Both blockers fixed, TDD, red confirmed against `5fcca92`'s guard via `git stash` (guard reverted,
tests run, guard restored) before applying either fix — not assumed from the round-1 finding text.

**B1 fixed** — `scripts/check-alignment-node.sh`: the manifest→map direction of the set-equality
check (`the manifest records $p, which the inlining map does not write`) now skips any path whose
row is tagged `realised: derived` (tracked via a newline-delimited `DERIVED_PATHS` string, not a
bash associative array — this repo's `/bin/bash` is 3.2, which has none). The map→manifest
direction (every mapped path must be recorded) is untouched. Two new fixtures at a real,
non-mapped path (`.claude/agents/orphan.md`, a file on disk with no `methodology/agents/orphan.md`
twin): a `derived` row there now **passes**; a `copied` row at the identical path still **fails**
with the original M6 diagnostic — isolating the fix to the tag, not the path.

**B2 fixed** — `write_manifest()`: before regenerating the block from `scripts/inline-map.sh`, it
now captures every existing `realised: derived` row verbatim (`grep -E`) and appends those lines,
untouched, to the freshly computed `copied` rows — path, hash, and tag survive a regenerate
byte-for-byte, hash never recomputed against a non-existent upstream. New fixture: inject a
`derived` row at a non-mapped path, run `--write-manifest`, assert the exact original line is still
present. (Debugging note, not a defect in the fix: the assertion's own `grep -qxF "pattern" file`
call was missing `--`, so BSD grep on this machine read the pattern's leading `- ` as an option and
errored — caught because the diagnostic branch's separate, unanchored `grep 'orphan.md'` showed the
row plainly present while the anchored check still reported failure; fixed by adding `--`. The
guard's actual behaviour was already correct at that point — verified by inspecting the written
file directly before touching the test.)

**Spec** (`docs/opinionate/alignment-node.md`) gained three paragraphs: the manifest↔map
one-directional exemption and its why (B1), the writer's never-downgrade rule and its why (B2), and
N1's self-asserted-claim caveat (`realised:` is unchecked against reality; `copied`↔`derived` both
silently disable/enable drift detection; this repo has `check-inlined-copies.sh` as an independent
second guard on the same claim, a consumer project does not).

**N2 addressed** — the Psych oracle (`yaml_oracle` in the test) now also asserts `artifacts:` row
shape: exact key set `path`/`sha256`/`realised`, no spurious or missing keys, no null values —
mirrors the existing `goals:` row assertion.

**N3 addressed** — `INSTALL.md`'s `provisional` grade note no longer claims §9 "no longer names"
`blocked-provisional`; it now says §9 cites the token only to state its retirement, never as a
state to report — true of both sides now.

**N4 addressed** — corrected in place in the Outcome above (not left as a standing inaccuracy):
fixture 20a's original red was the guard *accepting* the untagged row outright (no diagnostic to
mismatch), not a shape-mismatch message. Recorded here per R3 rather than only silently fixed,
since the round-1 finding named it as evidence not weighed.

**N5 — left, not fixed, as offered.** The "template" wording in `scripts/inline-map.sh`,
`scripts/inline-methodology.sh`, `check-inlined-copies.sh` (13 occurrences across three files,
prose and printed diagnostics) and `methodology/hooks/opinionate-main-context.sh` (2 comment lines,
a shipped reference implementation requiring re-inline + manifest regen to change) is not a trivial
comment-only edit at this scope — it is a multi-file wording sweep the architecture's own §6.6
inventory scoped to task 70, not to this task's banner-text row. Left for that task, as the review
offered.

**Verification (round 2):** `./scripts/check-alignment-node.sh` (82 claims, 46 artifacts) and
`./scripts/test-check-alignment-node.sh` (all fixtures, including 4 new: B1's derived/copied pair
at a non-mapped path, B2's write-manifest-preserves-derived-row, and the extended Psych oracle)
green. `./scripts/check-hooks.sh` green. Pathspec-only diff: `INSTALL.md`,
`docs/opinionate/alignment-node.md`, `scripts/check-alignment-node.sh`,
`scripts/test-check-alignment-node.sh`, this task doc — nothing in `playbooks/`, `.github/`, or
`check-hooks.sh` touched, per the standing constraint that tasks 72/73 own those in this shared
tree. No background processes were started this round; none to kill.

**Not verified / assumptions (round 2):** did not re-derive the B1/B2 findings independently before
reading them — took the reviewer's measured repro steps as given and re-confirmed them via my own
stash-based red check rather than trusting the description alone. Did not audit whether any other
guard besides `check-inlined-copies.sh` incidentally depends on `realised:` being truthful.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed from a clean detached checkout of `d46bc79`. Both round-1 blockers are properly fixed, and
the fixes are pinned by tests that fail when I break them.

**B1 closed.** Measured: a `realised: derived` row at a real non-mapped path now passes; the same
path tagged `copied` still fails with the M6 diagnostic — the fix is isolated to the tag, not the
path. Mutation-tested in **both** directions, which is what makes the pair of fixtures load-bearing
rather than decorative: removing the exemption kills fixture 15a; widening it to every row kills
15b *and* the pre-existing "entry the inlining map does not name" fixture. The map→manifest
direction is genuinely untouched.

**B2 closed.** Measured on the shipped node: `--write-manifest` now carries an existing `derived`
row through byte-for-byte. Two mutants — writer drops the row, writer re-tags it `copied` (the
round-1 defect) — are both killed by the new 23f-bis assertion. Red replayed independently against
`5fcca92`'s guard: **exactly two** failures, with the stated reasons, matching the author's claim.

**The `--` fix does not weaken the assertion.** `grep -qxF -- "- {path: …, sha256: <h>, realised:
derived}"` is a whole-line fixed-string match on path *and* hash *and* tag; without `--`, BSD grep
was erroring on the leading `- `, i.e. the assertion was inert. Adding `--` made it live, and M1/M2
above prove it now fails when the behaviour regresses. The Outcome's account of how it was found is
accurate.

**Probes requested by the dispatch, all measured:**
- **Stale `derived` row outliving a deleted file — correctly caught.** The `[ ! -f ]` existence
  check runs *before* the derived skip, so a derived row for a missing file fails ("which is not on
  disk"). It still fails after `--write-manifest`: the writer carries the row through rather than
  laundering the failure away by dropping it, so the human decides. Right behaviour.
- **`DERIVED_PATHS` prefix false-match — none.** `.claude/agents/orphan.md` tagged `derived` does
  **not** exempt `.claude/agents/orphan.md.bak` tagged `copied`; the latter still fails. `grep -qxF`
  is anchored whole-line, so the newline-string membership set is sound on bash 3.2.
- **Oracle key set for `artifacts:` rows — exact, and demonstrably live.** I ran the oracle body
  against mutated copies of the shipped node: a stripped tag aborts "missing key(s)", an added key
  aborts "spurious key(s)". N2 is properly closed, not just declared.
- **Collision (derived row at a path that IS mapped) — the one real gap, see NB1.**

N1/N3/N4 verified closed (spec's self-asserted-claim paragraph is honest and names the
consumer-side asymmetry; `INSTALL.md` §5's new wording is true of §9 as it now reads; the Outcome's
20a narration is corrected in place, R3). N5 deferral accepted as offered. All guards green at
`d46bc79` (alignment node 82 claims/46 artifacts, its test suite, hooks, goal citations, inlined
copies, checksum families, register integrity, CLAUDE.md imports). Pathspec clean — five files,
nothing in `.claude/`, `playbooks/` or `.github/`.

**NB1 (non-blocking, but fix it — follow-up) — a `derived` row at a path the map DOES name makes a
self-contradictory node that passes green.** The spec's new B2 paragraph asserts the invariant
*"those rows sit at paths the map never mentions"*, and the writer's carry-through depends on it —
but nothing checks it. Measured: tag a mapped path `derived`, run `--write-manifest`, and the node
comes back with **two rows for the same path**, one `copied` and one `derived` (bounded — it stays
at two across repeated regenerations), and `check-alignment-node.sh` reports ✓ verified. Neither
row wins; nothing states which should. There is no duplicate-path check on artifact rows (goal rows
have `seen_pairs`; artifacts have nothing). Reachable by the honest lane C13 itself describes: a
project derives at a point, upstream later ships a reference for it, the map starts naming the path.
**Not blocking** because no drift escapes — the `copied` row is still hash-checked — the duplicate
is visible in the file rather than silently lost (round 2 strictly improves on round 1's silent
drop here), and this repo cannot legitimately hold a derived row at all (§0.5). **Fix, one check:**
flag a `realised: derived` row whose path IS in `mapped_paths` — "a derived row at a path the map
writes claims two provenances for one file; re-tag it `copied` now a reference exists, or move it".
That turns the spec's stated invariant into the check it should have been (P7), and mechanically
removes the duplicate, since the writer would then only ever carry rows at non-mapped paths.

**NB2 (minor).** The oracle's negative control covers the `goals:` half only (the reconstructed
round-1 unquoted-note defect); the `artifacts:` half has no in-suite control. The oracle is not dead
— the goals control proves it still rejects — and I verified the artifacts assertions reject
externally, so this is a completeness note, not a vacuous-oracle risk.

**Not verified:** rev 8's ratification, the G8/G9/G12 carrier facts, and the harness-register rows
they cite were taken as given; probe suites not run; I did not audit whether any guard beyond
`check-inlined-copies.sh` depends on `realised:` being truthful (the author flagged the same gap).
No background processes started; both scratch worktrees removed.
