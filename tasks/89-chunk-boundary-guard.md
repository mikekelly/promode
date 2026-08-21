# Task 89 — deterministic chunk-boundary check (M4's "split only at section boundaries" half)

## Brief
- **Orient** — M4 `principle-complete-brief` (split at section boundaries so the unordered SessionStart merge can't garble chunks), `scripts/check-hook-chunk-registration.sh` + `check-hook-output-limits.sh` (size and registration are guarded; boundary placement is review-enforced only — task 88's reviewer, `9901554`), the hook's extraction logic in `methodology/hooks/opinionate-main-context.sh` (how `<!-- CHUNK -->` splits the brief), `methodology/OPINIONATE_MAIN_AGENT.md` (five markers today, each immediately before a `## ` heading), the existing guard-guard pattern (`test-check-hook-chunk-registration.sh`).
- **Specify** — red-first: a check (extend `check-hook-chunk-registration.sh` or add `check-hook-chunk-boundaries.sh`, wired into `check-hooks.sh` + CI with a test companion) asserting that every extracted chunk's first non-blank line is a `## ` heading (chunk 1 may begin with the maintainer comment/banner the hook strips — replay the hook's own strip before asserting), and that no marker sits inside a fenced block. Fixtures: a marker mid-section (red), a marker inside a code fence (red), the real brief (green). Acceptance: red then green; `check-hooks.sh` green.
- **Why** — P7: a rule a reviewer has to re-check by hand each time is a rule that will eventually be missed; task 88 moved five markers by hand correctly — the next move may not.
- **Not / exit** — no brief edits; pathspec commits; `date` before dating; kill background processes; Outcome recorded. Fresh reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — red-first · **Established facts** — five markers, all on boundaries today · **Pending goals / next step** — dispatch

## Outcome
- **2026-08-21.** Added `scripts/check-hook-chunk-boundaries.sh` (new guard) + `scripts/test-check-hook-chunk-boundaries.sh` (guard's guard, same fixture-harness pattern as `test-check-hook-chunk-registration.sh`), wired into `scripts/check-hooks.sh` and `.github/workflows/hook-output-limits.yml`; also documented the new guard in `scripts/README.md`'s consumer-interface table.
- **What it checks.** (1) replays the delivering hook's own `<!-- CHUNK -->` split + leading-comment-strip + leading-blank-strip pipeline (`methodology/hooks/opinionate-main-context.sh`) for every chunk 1..N (N = markers + 1), asserting the resulting first line is a `## ` heading; (2) scans the raw brief for any `<!-- CHUNK -->` marker line falling inside a fenced (` ``` `) code block. Consumer interface matches the existing chunk guards: `METHODOLOGY_DIR` / `BRIEF_FILE` (no `HOOKS_FILE` — this guard never reads hook registrations).
- **Red-first, confirmed for the right reason.** Before writing the real detection logic, ran the test companion's two failing fixtures (a marker mid-section; a marker inside a fence) against a **no-op stub** guard (`echo ...; exit 0`) standing in for `check-hook-chunk-boundaries.sh`. Both fixtures correctly reported "expected breakage to be flagged" — i.e. they exercise real detection requirements, not vacuous assertions — while the real-brief fixture passed vacuously under the stub too (expected, since the stub always exits 0). Restored the real implementation; all three fixtures then passed for the right reason (checked the actual failure/pass text, not just exit codes).
- **Verified:** direct run against the real brief reports 5 markers → 6 chunks, all six resolving to their actual `## ` headings (Role, Delegation map, Prompting subagents, Feature knowledge base, Execution, After action review) — matches the five markers found today. Full `scripts/check-hooks.sh` run is green end-to-end, including the two new entries.
- **Coordination note.** A background sub-dispatch was made in error early in this task (the mid-level-engineer role executes its own brief, it does not orchestrate) — corrected mid-task per the coordinator's message. The stray child agent had independently produced a near-identical `test-check-hook-chunk-boundaries.sh` and the exact same `check-hooks.sh`/CI wiring before being caught mid-write; those wiring edits were verified correct and kept, the test fixtures' expected-diagnostic substrings were reconciled to the check script's actual (self-written, red-verified) messages, and the guard script itself is this session's own verified content (the child's initial draft was overwritten by a concurrent `Write` before any diagnosis). The child agent (id `a9b6747191c00d606`) could not be stopped via `TaskStop` (ownership mismatch) but produced no further changes after this point; not independently confirmed dead.
- **Commit:** see `git log` — task doc + guard files landed together.

### Code-reviewer round 1 — 2026-08-21 — REWORK

Reviewed from a clean detached worktree of `c0a07ce`. Spec axis (R1) is clean: every acceptance
criterion in the Brief is met, and the detection logic is correct — I re-derived the red evidence
rather than taking the stub run's word for it (R3). Standards axis fails on two claims the
artifacts make and do not hold.

**Verified by mutation of the real brief** (stronger than the no-op-stub evidence, which showed
only that the fixtures demand detection): mid-section marker → FAIL naming chunk 2 and printing the
offending line; marker before a `### ` sub-heading → FAIL (correct under M4/M7 — a `###` split
orphans the parent `##` section's tail, which is exactly the unordered-merge hazard); marker inside
the fence at L197–215 immediately before the fenced `## Brief` → caught by check 1 while check 2
passed it, so the two checks are genuinely complementary, not redundant; a fence *documenting* the
literal marker → FAIL, which is correct, because the hook's `awk` split runs on the raw file
*before* its `sed` comment strip, so a documented marker really would split the brief (the strip
must NOT precede the fence scan, and the guard has that ordering right); marker inside the leading
maintainer comment → FAIL; trailing marker (empty last chunk) → FAIL. Prose that merely mentions the
marker inline is unaffected — only a whole-line match splits. All six chunks extracted by the guard
are byte-identical to the live hook's `additionalContext` today.

**REWORK-1 — the replayed pipeline can drift silently, and the header claims it cannot (P7, M3/P4).**
`extract_chunk()` is a verbatim copy of the hook's `awk | sed | awk` pipeline, but the header states
it is "replayed here rather than re-derived, so this guard breaks exactly when the hook's splitting
behaviour and the check's model of it diverge." That is the inverse of the truth: if the hook's
split changes, this guard keeps passing against its stale copy. Nothing else catches it —
`check-hook-output-limits.sh` only measures size (a re-split brief is still under cap), and the test
companion exercises only the guard's own copy. The repo's precedent one file away is to *invoke* the
hook (`check-hook-output-limits.sh` runs the registered command and reads `additionalContext`), and
the repo's convention for byte-identical duplicated content everywhere else is a checksum family
plus a `Documented calibrations` entry; this has neither. Fix either way: (a) invoke the hook — it
takes `$1`=brief path, `$2`=chunk, needs `{"hook_event_name":"SessionStart"}` on stdin, and chunk 1
carries a two-line banner to skip (confirmed working against fixture paths); or (b) keep the copy
and make the claim true — assert at runtime that the hook still contains the pipeline being
replayed, and correct the comment. This is the task's own why (P7) applied to the guard's own copy.

**REWORK-2 — the new `scripts/README.md` row advertises a consumer interface nothing holds.**
The row was added to "Running these guards against a consumer project", but no case was added to
`scripts/test-guards-consumer-interface.sh` — whose contract that same README states: it runs the
documented invocation against a synthetic consumer, "then **breaks the consumer and asserts the
guard fails** — without that half, a green line is equally consistent with a guard that ignored the
overrides and re-checked this repo". Every other row in the table has a pass+break pair; this one
does not. The break-half matters here concretely: pointed at a synthetic consumer whose brief is
missing (the exact break the harness uses for `check-hook-output-limits.sh`), the documented
invocation printed `no brief — nothing to check` and **exited 0** — a green line for a project it
never opened, the class task 77 hardened `check-hook-output-limits.sh` against. In fairness,
`check-hook-chunk-registration.sh` shares that exit-0, so the pattern is not novel — but the brief is
this guard's *only* input, so a missing brief means it checked literally nothing, and the new README
row is what puts it in front of a consumer. Add the pass+break case; make the missing-brief path
fail, or record why exit-0 is right given the sibling.

**Considered, not blocking (R5).** (i) The fence tracker only matches fences at column 0, so a marker
inside an indented (list-nested) fence prints `ok no marker sits inside a fenced code block` — but
check 2 still FAILs it on the fence content, so nothing escapes; only the diagnostic is less precise.
A one-line comment noting the limit would keep the header's flat statement of the fence rule honest.
Same for `~~~` fences (the brief uses backticks only). (ii) `set -uo pipefail` without `-e` matches
the sibling guards' accumulate-`fail=1` style — within norms.

**Green and clean.** Full `scripts/check-hooks.sh` in the clean worktree: 36 checks, exit 0, no
FAIL/WARN, both new entries running. CI wiring correct — the check runs via the runner and the test
is also listed in "Test the checkers", the same double-run the sibling chunk guards have. Pathspec
hygiene clean: `c0a07ce` touches exactly its six files, `505c134` doc+board, `2b9b68e` board only;
both scripts committed mode 755.

**Provenance (stray child `a9b6747191c00d606`).** The live working tree is clean — `git status
--porcelain --untracked-files=all` is empty, so there is no foreign uncommitted diff to report, and
nothing of the child's survives outside the reviewed commit. The committed artifacts were judged on
their own behaviour, not on the author's reconciliation account.

**Not verified:** that the stray child agent is actually dead (no process carries that id, but
absence of a matching process is not proof of termination); the guard's behaviour under a
`CRLF`-line-ending or non-UTF-8 brief; that CI passes on the GitHub runner (judged by reading the
workflow plus a local suite run — R2, the reviewer does not re-run the suite in CI).

### Round 2 (2026-08-21) — REWORK addressed

Addressed both blocking findings from the round-1 review (`5e78c19`):

- **Blocking 1 (P7/P4 — stale-copy divergence).** `extract_chunk()` no longer reimplements the
  hook's split/strip pipeline inline; `deliver_chunk()` invokes the REAL delivery hook
  (`methodology/hooks/opinionate-main-context.sh`) with SessionStart-shaped stdin and the
  brief/chunk-number args, the same way `check-hook-output-limits.sh` runs hooks under test, then
  reads `additionalContext` back via jq. Chunk 1's two-line banner (`Opinionate — ... —
  orchestration brief:\n\n`) is stripped before checking its first content line. The fence scan
  (check 2 in the old numbering, now check 1) stays a raw-file scan as instructed — a marker
  inside a fence never survives to a delivered chunk, so it can only be caught by reading the
  source the hook reads. Header rewritten to state what the guard now actually does (invokes the
  hook; breaks when the hook's real splitting behaviour changes) rather than the inverted claim
  the reviewer flagged.
  - **Regression proof, red-first.** Built a fixture (`FIXTURE_C` in the test companion) where the
    raw brief's marker sits correctly on a boundary but a fixture delivery hook answers chunk 2
    with stray leading prose ahead of its heading — simulating exactly the hook-side divergence
    the round-1 implementation was blind to. Ran it against the SAVED round-1 script
    (`c0a07ce:scripts/check-hook-chunk-boundaries.sh`): passed vacuously (green) — confirmed red
    for the right reason (the exact gap named). Ran it against the new hook-invoking
    implementation: correctly FAILs with `does not start with a "## " heading`. Fixture now lives
    permanently in `scripts/test-check-hook-chunk-boundaries.sh`.
- **Blocking 2 (missing brief must FAIL + consumer-interface coverage).** A missing `BRIEF_FILE`
  now prints `FAIL  no brief found (...) — this guard's only input is missing, nothing was
  checked` and exits 1 (previously `no brief — nothing to check` + exit 0 — a vacuous pass for a
  broken consumer install). Added the pass+break pair to
  `scripts/test-guards-consumer-interface.sh` (`boundaries-ok` / `boundaries-broken`, following the
  existing `run_hook_guard` helper — it already sets `METHODOLOGY_DIR`, which is now the guard's
  own hook-resolution path too). **Red-first, confirmed:** ran the new break case
  (`a consumer whose brief file is missing`) against the saved round-1 script — it reported "the
  guard passed a BROKEN consumer — it is not reading the consumer at all", i.e. failed the
  expectation for the exact reason the reviewer named. Restored the fixed guard: the pair passes.
- **Non-blocking (done, cheap).** Fence tracker now recognises `~~~` fences and indented fences of
  either kind (`^[[:space:]]*(```|~~~)`), tracked as two independent toggles.

**Verified this round:** `scripts/test-check-hook-chunk-boundaries.sh` — 5/5 fixtures pass (mid-
section, in-fence, hook-divergence, missing-brief, real-brief); `scripts/test-guards-consumer-
interface.sh` — full run green including the new pair; `scripts/check-hook-chunk-boundaries.sh` run
directly against the real brief — unchanged result (6 chunks, all six headings). Full
`scripts/check-hooks.sh` — exit 0, all entries green, no FAIL/WARN.

**Not verified / assumptions:** did not re-confirm the stray child agent (`a9b6747191c00d606`) is
terminated — same caveat as round 1, no new evidence either way this round. Did not test CRLF-
line-ending or non-UTF-8 brief inputs (round-1 reviewer's note, not re-raised as blocking, not
addressed here — flagging it stays live if wanted). CI-runner behaviour judged by local
`scripts/check-hooks.sh` + reading the workflow diff, not an actual GitHub Actions run.

### Code-reviewer round 2 — 2026-08-21 — APPROVED

Reviewed `6b27ff2` from a clean detached worktree. Both round-1 blocking findings are genuinely
fixed — verified by re-deriving the evidence, not by reading the round-2 Outcome (R3).

**Blocking 1 (drift) — closed, and proved the hard way.** `deliver_chunk()` invokes
`$METHODOLOGY_DIR/hooks/opinionate-main-context.sh` — the real script path, resolved off the same
variable as the brief, so a consumer run measures that consumer's own hook. The decisive test is
the one the round-1 version could not pass: I mutated the **real hook** three separate ways and the
guard caught every one. (a) split off-by-one (`BEGIN { seg = 0 }`) → chunk 6 empty, FAIL — note
chunk 1 silently became `## Delegation map`, i.e. the Role section dropped from delivery entirely;
(b) comment-strip stage deleted → chunk 1 first delivered line `<!--`, FAIL; (c) leading-blank
strip deleted → every chunk `<empty>`, FAIL. The hook was restored and the worktree confirmed
clean after. I also independently reproduced the fixture-C regression claim: the saved
`c0a07ce:scripts/check-hook-chunk-boundaries.sh` passes that fixture **green (exit 0)** while the
new script FAILs it for the stated reason — the fixture is real red, not a tautology.

**Blocking 2 (unheld consumer contract) — closed.** A missing brief now FAILs (`this guard's only
input is missing, nothing was checked`, exit 1), and `test-guards-consumer-interface.sh` carries the
pass+break pair (log lines 5–6). The break-half discriminates properly: the guard reads the
consumer's deleted brief and fails, where a guard ignoring the overrides would have passed against
this repo. The pass-half also proves the consumer's *hook* is resolved and run, since a missing one
would have tripped the new `no delivery hook found` FAIL.

**Seven brief-side mutations re-run against the new guard: all still caught** — mid-section marker,
`### ` sub-heading, marker in the L197 fence before a fenced `## Brief`, fenced documentation of the
marker, trailing marker, marker in the maintainer comment, indented fence. The indented-fence case
is now caught by the fence scan itself (was falling through to the delivery check), and `~~~`
fences are recognised. Robustness on the new external dependency: a present-but-non-executable hook
fails closed (empty `additionalContext` → FAIL), as does a hook that errors — no silent pass.

**Green:** test companion 5/5; `test-guards-consumer-interface.sh` full run green (19 ok);
`scripts/check-hooks.sh` — 36 checks, exit 0, no FAIL/WARN. Worktree clean after all mutations;
live tree clean, nothing foreign uncommitted.

**Considered, not blocking (R5).** (i) The per-fence-character tracker introduces a narrow FALSE
POSITIVE the previous version did not have: a lone `~~~` line inside a backtick fence leaves the
tilde toggle stuck on, so a later legitimate marker outside any fence is flagged. Reproduced:
`## A` / ```` ``` ```` / `~~~` / ```` ``` ```` / `<!-- CHUNK -->` → "marker sits inside a fenced code
block (line 7)". The real brief is unaffected, and the failure direction is loud rather than a
laundered pass, so this is a nit — but the CommonMark rule (a fence closes only on its own
character, and no fence opens while inside one) would remove it in two conditions. (ii) The header's
numbered list is inverted relative to the code: header `1.` is the delivery check and `2.` the
fence scan, while the inline comments run `check 1` = fence, `check 2` = delivery. Same
comment-vs-code class round 1 blocked on, at nit severity. (iii) The test companion's closing
success line still advertises only the mid-section and in-fence fixtures, understating its now-five
coverage.

**Not verified:** that the stray child agent `a9b6747191c00d606` is terminated (no process carries
the id; absence of a match is not proof — unchanged from round 1); CRLF / non-UTF-8 brief inputs;
an actual GitHub Actions run (judged by reading the workflow and running the suite locally — R2).
