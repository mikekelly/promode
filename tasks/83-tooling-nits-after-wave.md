# Task 83 — tooling nits after the wave (inliner argument parsing; playbook-citation residual; merge FATAL message; probe-record preamble preservation)

## Brief
- **Orient** — `KANBAN_BOARD.md` §Ready cards: (a) `scripts/inline-methodology.sh` silently ignores unknown arguments (79's reviewer; `--write-manifest` belongs to `scripts/check-alignment-node.sh`, run after the inliner — `RUNBOOKS.md:33` has the two-command procedure); (b) task 78's three carried nits: `scripts/check-playbook-citations.sh` — a slug split *before* a hyphen passes silently (name it in the header + fixture, like the `codex-cli` residual); the inliner's merge FATAL message misattributes its likely cause ("not valid JSON" when both files are valid — the reachable case is a type collision); probe-record dated notes don't survive `runner_write_record` (`scripts/probes/lib/` writes `> "$out"` with no preamble preservation — task 78 items 7/8 added dated notes to `2026-08-21-claude-code-2.1.237-project-resident-binding.md` that a re-run would erase). Tests: `scripts/test-inline-methodology-merge.sh`, `scripts/test-check-playbook-citations.sh`, the probe lib's own tests if any (`scripts/probes/lib/`).
- **Specify** — TDD, red-first each: (1) the inliner rejects unknown arguments with usage (exit 2) and names the two-command procedure in that usage; (2) the playbook-citation guard's header names the before-hyphen residual with a fixture pinning it (or closes it if a structural rule exists — state why); (3) the merge FATAL message names the type-collision cause first, JSON validity second, with a fixture asserting the message; (4) `runner_write_record` preserves a record's preamble notes on re-run — define the convention (a marked block above the generated body, e.g. `<!-- PRESERVED-NOTES:START/END -->`, re-emitted verbatim) with a fixture; do NOT re-run any probe. Acceptance: fixtures red then green; `check-hooks.sh` green.
- **Why** — each is a reviewer-found trap the next agent walks into: a flag that silently no-ops, a guard hole named nowhere, a diagnostic that sends the reader to the wrong cause, a re-run that erases a dated correction.
- **Verified vs assumed** — *Verified:* each from its reviewer's measurement (task docs 78/79). *Assumed:* the probe lib has a single write point — confirm.
- **Not / exit** — no probe runs; no register/brief/def edits (task 82 owns those concurrently); pathspec commits; no `git stash`; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — red-first; no probe runs
- **Established facts** — sources on the board cards
- **Pending goals / next step** — dispatch

## Outcome

Done. Commit `5fe40b2` on `claude/promode-inline-claudemd-ba6c58`, 7 files (pathspec add, no
`git stash` used; task 82's concurrently-modified files — `methodology/OPINIONATE_MAIN_AGENT.md`,
`methodology/agents/constraint-reinforcer.md`, `runbooks/sync-a-shared-principle.md` — were left
untouched throughout).

1. **inline-methodology.sh arg parsing** — `[ "$#" -gt 0 ]` now exits 2 with usage naming the real
   two-command procedure (this script, then `check-alignment-node.sh --write-manifest`). RED:
   confirmed live (`bash scripts/inline-methodology.sh --bogus-flag` silently ran the real inliner
   before the fix — caught it having touched `.claude/opinionate/OPINIONATE_MAIN_AGENT.md` from
   task 82's dirty `methodology/`, reverted with `git checkout --`). Fixture added to
   `scripts/test-inline-methodology-merge.sh` (3 assertions: exit 2, usage names both commands,
   settings.json untouched). RED confirmed against the pre-fix script via
   `git show HEAD:scripts/inline-methodology.sh`, GREEN after.

2. **check-playbook-citations.sh before-hyphen residual** — a citation wrap-split BEFORE its
   hyphen (`demo-solid -fact`, shape-identical to a flag like `--version`) was silently invisible:
   `normalise_span`'s space-then-hyphen guard left it untouched, so it matched no known-row check
   and was never counted or flagged, riding on a block's other valid citations to stay green.
   CLOSED for the case that matters most: `normalise_span` now tries the whitespace-collapsed span
   against the known-row set first, falling back to the old flag-preserving heuristic only on no
   match — a real row can never collide with an ordinary flag, so this can't reopen the
   `codex --version` false-positive the existing heuristic guards against. NOT closed for a
   mistyped slug wrapped the same way (still passes silently — closing it would require dropping
   the flag guard entirely); documented as an accepted residual in the header, mirroring the
   existing `codex-cli` residual note, and pinned by two fixtures (one now-resolves, one
   still-silent) in `scripts/test-check-playbook-citations.sh`. RED confirmed (the "now resolves"
   fixture failed pre-fix for the right reason: block flagged "cites no register slug"). Real
   `playbooks/*.md` still pass (26 blocks) after the fix.

3. **Merge FATAL message** — reproduced the reachable type-collision case by hand (`worktree` as a
   scalar in consumer settings vs. an object leaf in the fragment's `recommended` block) and
   confirmed jq's actual failure is a runtime type error ("Cannot index string with string
   \"baseRef\""), not a parse error — yet the old message always said "not valid JSON". Fixed:
   check each file's own validity first (name that file specifically if it's genuinely invalid),
   and only when both parse clean does it name the TYPE COLLISION and include jq's own stderr.
   Extended `merge_fatal_case` in the test with optional expect/forbid substrings; added a third
   case for the type collision. RED confirmed against the pre-fix script for all three message
   assertions, GREEN after.

4. **Probe-record preserved notes** — confirmed the lib's single write point (the "Assumed" note
   in the brief): `runner_write_record` is the only place any probe suite writes a findings
   record (grep across `scripts/probes/`). Added a `<!-- PRESERVED-NOTES:START/END -->`
   convention: on write, any such block already in `$out` is read back and re-emitted verbatim
   right after the header table, before the generated body. RED confirmed with a standalone
   before/after harness diffing the pre-fix (`git show HEAD:...`) and current `runner.sh` on the
   same synthetic record (pre-fix: note ERASED on re-run; post-fix: SURVIVED) — the in-suite
   fixture in `scripts/probes/test-probe-lib.sh` needed `RUNNER_LIB="${RUNNER_LIB:-...}"` to
   actually be overridable for that RED replay (was a hardcoded assignment; fixed). Also wrapped
   the real, already-existing two dated notes in
   `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`
   (task 78 items 7/8) in the new markers so they are now actually protected — a 4-line addition,
   no prose changed. Did NOT run any probe.

`scripts/check-hooks.sh` green (full suite, including `check-playbook-citations.sh` and every
probe-lib test). Not verified: whether any other consumer of `inline-methodology.sh`'s exit
contract (CI, a runbook, another script) invokes it with arguments that were previously silently
swallowed — grep found none in this repo, but an external caller is out of scope to check.
Fresh code-reviewer recommended next per the brief.

### Code-reviewer round 1 — 2026-08-21 — REWORK

Reviewed from a clean detached worktree of `8e931b4`. `check-hooks.sh` green there (full suite).
Verdict is **REWORK** on one narrow item (item 4's discoverability); items 1–3 are approved as
written, and item 4's mechanism itself is correct and verified.

**Spec axis.** Three of the brief's four acceptance items are met and independently reproduced;
the fourth is met in mechanism but misses its stated criterion ("define the convention" — the
review brief's "documented where the next probe author will see it").

**Standards axis.** Clean. Pathspec hygiene holds: `5fe40b2` is exactly the 7 named files,
`8e931b4` exactly the task doc; neither touches `.claude/` (0 paths), and neither touches any
task-82-owned file (`OPINIONATE_MAIN_AGENT.md`, `constraint-reinforcer.md`,
`sync-a-shared-principle.md`, `opinion-register.md`) — no trace of the reverted RED-run
re-inline. `check-inlined-copies.sh` green: all 46 inlined files match their `methodology/`
templates and `settings.json` carries the fragment's registrations verbatim (M6). All ten
deletions in the diff read and accounted for — old FATAL echo lines, the old `normalise_span`
case arm, the hardcoded `RUNNER_LIB=`, the `merge_fatal_case` signature, two call-site arg
lines. No check or validation was removed under cover of a fix (R3).

**Failing-test-first evidence (P2/O26) — replayed, not taken on the report's word (R3).**
Each item's fixture was re-run against the pre-fix script recovered from `5fe40b2^`:
- Items 1+3 (`INLINER=` pointed at the pre-fix `inline-methodology.sh` beside a copied
  `inline-map.sh`): exactly and only the new assertions fail — `exits 2 … expected [2], got [0]`,
  `settings.json is left untouched … got [{…}]` (proving the silent no-op really ran the
  inliner), `message wrongly claims 'is not valid JSON'`, and both invalid-JSON cases failing to
  name the specific file. Every pre-existing assertion stays green, so the RED is the new
  behaviour, not harness breakage.
- Item 2 (pre-fix guard swapped into a repo copy): `FAIL expected to pass: a valid slug
  hard-wrapped BEFORE its hyphen …` — RED for the stated reason; the residual fixture passes on
  both sides by design (it pins a decision, not a change).
- Item 4 (`RUNNER_LIB=` pointed at the pre-fix `runner.sh` — the hardcoded-to-overridable change
  is what makes this replayable, and it earns its place): `FAIL preserved notes: a hand-added
  dated note was ERASED by a re-run`; GREEN on current. The two companion assertions (generated
  body still updates; no scaffold added to a marker-less record) pass on both sides, correctly —
  they are guards on the fix, not the fix's own red.
No assertion recomputes its expected value the implementation's way (T7); every one of them
disagrees with the pre-fix code.

**Item 1 — approved.** Verified live: `METHODOLOGY_DIR=… CLAUDE_DIR=… inline-methodology.sh`
with no args still works (exit 0, 46 files into a temp tree, real `.claude/` untouched);
`--write-manifest` and `--help` both exit 2 with usage naming both commands of the RUNBOOKS.md:33
procedure, and neither runs the inliner. The check sits after `set -euo pipefail` and before any
write.

**Item 2 — approved; the trade is sound.** `normalise_span` resolving the whitespace-collapsed
span against the known-row set *before* the flag-preserving fallback cannot reopen the
`codex --version` false positive, because the new branch fires only on a literal register-row
match and `codex --version` collapses to `codex--version`, which is no row. Real playbooks still
green at **2 playbooks, 26 blocks, 122 assertions**. The header names the residual and mirrors
the existing `codex-cli` residual note's shape (R5 — a dismissed finding with a stated reason).
Considered, not blocking: a valid *opinion*-register slug wrapped the same way still reads as
prose, since `normalise_span` consults `slug_known` and not `opinion_slug_known` — behaviourally
a no-op, because a recognised opinion slug is deliberately not counted toward `cites>0` either,
so both paths end in "no flag".

**Item 3 — approved; the reachable-cause claim is real, not asserted.** Reproduced end-to-end:
the fragment's `recommended.worktree` is an object leaf (`{"baseRef":"head"}`), so
`fill_absent_leaves` walks `["worktree","baseRef"]`, and a scalar `"worktree"` in the consumer's
settings yields jq's runtime `Cannot index string with string "baseRef"` — not a parse error.
The new message names the TYPE COLLISION, quotes jq's own error naming the leaf, and leaves
`settings.json` byte-unchanged. The invalid-JSON branches still name the *specific* invalid file.
`$jqerr` is removed on both the success and the failure path.

**Item 4 — mechanism approved, documentation is the REWORK.**
- *Byte-identity confirmed as demanded:* `git show 5fe40b2 -- <the record>` is **4 insertions, 0
  deletions** — the two markers and their blank lines, nothing else; and everything the markers
  enclose is the two hand-added blockquote notes from task 78 items 7/8, with the generated body
  (`Produced by …` onward) untouched and outside the block.
- *Round-trip verified* by driving `runner_write_record` against a copy of the real record: the
  notes come back verbatim in the right position, and a second round trip is idempotent. One
  cosmetic wrinkle, not blocking: command substitution strips the blank line that sits just
  inside `<!-- PRESERVED-NOTES:END -->`, so the first re-run moves that blank from inside the
  block to after it. Markdown rendering is unaffected and it is stable thereafter.

**The one REWORK item — the convention is not where the next probe author will look (K2/K4/K5).**
The convention lives in exactly two places: a comment inside `runner_write_record`
(`scripts/probes/lib/runner.sh:93–104`) and a comment in `scripts/probes/test-probe-lib.sh`.
It is *not* in `scripts/probes/README.md`, and it is not in `runbooks/re-probe-the-harness.md`
— and that runbook explicitly names the README as the convention home: *"The convention (probe
contract, verdict vocabulary, the honesty rules the whole thing turns on) lives in
`scripts/probes/README.md`."* Why this blocks rather than being a nit: the mechanism is
**opt-in**, and a fresh findings record is written with **no markers at all**. The next harness
upgrade renders `findings/<newdate>-…md` bare; an agent hand-adding a dated correction there —
precisely what task 78 did unprompted, and the whole reason this item exists — has no signal
that wrapping is required, and the note is erased on the next run. The defect is closed for the
one record that now carries markers and left open for every future one. The existing record's
markers are self-documenting only for that file.
*Fix (small):* add the convention to `scripts/probes/README.md` — §"The eight rules that make a
record worth trusting" is its natural home, since the rule is "a hand-added correction survives a
re-run only if wrapped in the markers" — and/or a line under the runbook's **Then** step 1. No
code change needed; the mechanism and its fixture are correct as they stand.

**Non-blocking notes (R5 — considered, not blocking):**
1. `--help` exits 2 rather than 0. Defensible (the script has no options at all, and the usage
   text is still printed, so the reader gets the fix), but a reader who types `--help` gets a
   failure exit. Leave or change deliberately.
2. The arg fixture's `case` carries a second, looser arm (`*"check-alignment-node.sh"*`) that
   would pass a usage string never naming `inline-methodology.sh`. The first arm already covers
   the ordered mention; the fallback only weakens the assertion.
3. The preserved-notes fixture greps for the note text anywhere in the file. It would not catch a
   writer that re-emitted the block verbatim but in the wrong position, which is part of the
   stated convention ("right after the header table"). A position assertion would close it.

**Not verified:** I did not run any probe (per the brief), did not run the suite in the dirty
working worktree (only the clean detached one at `8e931b4`), and did not check external callers
of `inline-methodology.sh`'s exit contract outside this repo — the implementer's own not-verified
line already carries that. `shellcheck` is not installed on this machine, so the three modified
shell scripts were reviewed by reading plus live execution, not statically.

**Register slugs:** P2/O26 (failing-test-first), T7 (independent oracle), R1 (two axes), R2
(judged by reading + reproduction, suite not re-run as authorship), R3 (narration weighted zero;
deletions read), R5 (dismissed findings stated), R7 (baseline quality), K2/K4/K5 (the REWORK
item — capture into a cold-readable, linked home), M6 (inlined-copy hygiene), O19 (Outcome
recorded before reporting), P7 (crystallised as fixtures, not prose).

### Round 2 — 2026-08-21 — implementer response to REWORK

Commit `8553c2d` on `claude/promode-inline-claudemd-ba6c58`. Addressed the one blocking item and
all four non-blocking notes from the round-1 review (`de704ee`).

**Blocking item closed.** Added the preserved-notes convention as rule 9 in
`scripts/probes/README.md`'s "The nine rules that make a record worth trusting" (was "eight"),
and a line under `runbooks/re-probe-the-harness.md`'s **Then** step 1 pointing at that rule. Both
are the homes the runbook itself names ("The convention ... lives in
`scripts/probes/README.md`") and the home a probe author re-probing after an upgrade actually
reads, closing the gap the review named: a fresh record after the next harness upgrade now has a
documented, discoverable convention to apply, not just a working mechanism buried in a function
comment.

**Deliberately did not add an empty scaffold on first write** (the review's "consider ..., say
why if you don't"). **Correction (round 3):** the reasoning below originally gave three legs; leg
(1) is dropped as non-load-bearing — "my own fixture already pins it" is circular (a fixture that
encodes the decision under review cannot also justify it) — and the record count in what is now
leg (2) was wrong ("~50", unchecked) and is corrected to the real count, 9: `find scripts/probes
-path "*/findings/*.md"` — 7 machine-generated by `runner_write_record`, 2 hand-written
`*-run-notes.md` companions it never touches (round-2 review, `2187e43`). The decision itself is
unchanged and stands on leg (2) alone: with the convention now documented in the two homes a probe
author would actually consult before or while hand-editing a record, the discoverability gap the
review named is closed without adding a permanent empty comment block to every one of the 9
findings records in `scripts/probes/*/findings/` for the common case (nothing hand-added — most of
them, most of the time). An always-present empty scaffold is exactly the kind of thing R7's
baseline-quality axis would flag the other way — clutter with no payoff — if a record was never
going to carry a note.

**Non-blocking notes, all four addressed cheaply:**
1. `--help`/`-h` now exits 0 with the same usage text, instead of the generic exit-2 path.
   RED confirmed live before the fix (`--help exits 0` failed, `got [2]`); GREEN after.
2. Dropped the fixture's looser fallback `case` arm (`*"check-alignment-node.sh"*`) that would
   have passed a usage string never naming `inline-methodology.sh` — one assertion now, requiring
   both commands in order.
3+4. The preserved-notes fixture in `scripts/probes/test-probe-lib.sh` now asserts the block's
   interior is byte-identical to the hand-added text (via `diff`, not `grep -q`) on the FIRST
   re-run, asserts its POSITION (between the `**Suite**` row and the `Produced by` line, via line
   numbers), and re-asserts identity across a SECOND re-run. This caught the exact bug the review
   flagged live: `runner.sh`'s bare `$(awk ...)` capture strips trailing newlines from command
   substitution, so a block whose interior legitimately ends in a blank line (the real shape —
   note text, then a blank line, then `PRESERVED-NOTES:END`) lost that blank line on every
   re-run. RED confirmed against the round-1 committed `runner.sh` (`git show 8e931b4:...`):
   `diff` reported `3d2 <` — the missing blank line, exactly as described. Fixed by capturing
   with a trailing sentinel (`printf 'X'`, stripped via `${preserved%X}`), which preserves the
   interior's own trailing newline(s) exactly, and switching the re-emit from `printf '%s\n'` to
   `printf '%s'` since the captured content already carries its own terminal newline. GREEN after
   — byte-identical from the first re-run, not merely "stable after the second".

`scripts/check-hooks.sh` green (full suite) after this round too. `git status --short .claude`
confirmed empty before and after every manual `--help`/argument-check invocation run against the
real tree (no METHODOLOGY_DIR/CLAUDE_DIR override — these exit before any write). Pathspec
commit, no `git stash`, no probe run, no background processes. Not verified (round 2, as
originally written — corrected count, round 3): whether any of the 9 existing findings records
elsewhere in `scripts/probes/*/findings/` (corrected from an unchecked "~50" — see round 3 below)
carry hand-added notes outside the markers that would benefit from the same wrap applied to
`2026-08-21-claude-code-2.1.237-project-resident-binding.md` in round 1 — out of scope for this
task and not checked.

### Code-reviewer round 2 — 2026-08-21 — REWORK

Reviewed from a clean detached worktree of `b9a8e91`. `check-hooks.sh` green there (full suite);
`check-inlined-copies.sh` green (46 files match templates, `settings.json` verbatim — M6).
Verdict is **REWORK on one narrow, ~10-minute item**. The engineering in `8553c2d` is approved
in full — the round-1 blocking item is genuinely closed and one of the non-blocking notes turned
out to be a real bug, correctly found and fixed. What blocks is a claim in the recorded rationale
that was never checked, and the three live instances checking it would have surfaced.

**Round-1 blocking item — CLOSED, well.** Rule 9 in `scripts/probes/README.md` reads as a rule
with its why, not a mechanism note: it states the invariant (a hand-added correction survives only
if wrapped), the reason (`runner_write_record` regenerates the whole record from `results.jsonl`
— right for machine output, wrong for a human note), the precedent (task 78's two notes, cited to
the record), the consequence (silently overwritten), and its enforcement (`test-probe-lib.sh`).
The section heading was updated eight→nine rather than left stale. The runbook line sits under
**Then** step 1 ("Commit the findings record") — the step a probe author lands on straight after a
run — and points at rule 9 with a compressed why rather than duplicating it (K5/M3 both honoured:
one home for the full rationale, a pointer plus enough why to act at the second).

**Failing-test-first evidence — replayed, not taken on the report's word (R3).**
- `--help` against the round-1 inliner: `FAIL --help exits 0 … expected [0], got [2]`; GREEN
  after, 56 settings-merge tests pass. Verified live: `--help` and `-h` both exit 0 with the full
  usage; `--bogus` still exits 2; the real tree stays clean.
- The byte-identity fixture against `8e931b4`'s committed `runner.sh`: `FAIL … the block's
  interior drifted from the hand-added text on the first re-run — 3d2 <` — the exact missing
  blank line reported. GREEN after. The position and second-re-run assertions pass on *both*
  sides, correctly: round 1 was already positioned right and already stable-after-first, so the
  byte-identity assertion is the one doing the discriminating, and the report's characterisation
  ("byte-identical from the first re-run, not merely stable after the second") is accurate.
- The bug is real and the fix is right. `preserved="$(awk …; printf 'X')"` then `${preserved%X}`
  makes the capture exact, and the re-emit correctly drops to `printf '%s'` since the captured
  bytes already carry their own terminal newline. I closed my own round-1 cosmetic note against
  the *real* file, not just the fixture: driving `runner_write_record` over a copy of
  `2026-08-21-claude-code-2.1.237-project-resident-binding.md` now round-trips **byte-identical**
  through the header and the whole preserved block.
- Note 2's tightening is correct — one strict arm requiring both commands in order; the arm that
  would have accepted a usage never naming this script is gone.

**The "no empty scaffold" reasoning — conclusion right, one leg wrong, one leg unsound.**
The conclusion is correct and I would have reached it too: with rule 9 and the runbook line in
place, an always-present empty marker block is clutter with no payoff. But of the three legs:
- Leg (2) is the sound one and it carries the decision on its own.
- Leg (1) — "my own fixture already pins it; flipping that would be reversing a decision the
  review approved" — should carry no weight. A fixture that encodes the decision under review
  cannot also justify it; tests are changed with cause all the time. Stating it as a reason makes
  a circular argument look like evidence.
- Leg (3)'s premise is **factually wrong**: `scripts/probes/*/findings/` holds **9** records, not
  "~50" — 7 machine-generated, 2 hand-written `*-run-notes.md` companions the writer never
  touches. The figure is repeated in the not-verified line. It is load-bearing in a permanent
  decision record, and it was never checked (P1 — an assumption acted on and not flagged as one).

**The blocking finding: three other generated records carry unwrapped hand-added notes (P1/K2).**
The single `ls` that would have corrected "~50" is the same action that surfaces this. Counting
blockquote lines *outside* code fences in each machine-generated record:
- `findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md` — 29 lines, from line 11
- `findings/2026-08-20-claude-code-2.1.237-probe15-n10.md` — 7 lines, from line 11
- `findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md` — 23 lines, from line 13

All three sit in exactly the protected position — right after the header table, before
`Produced by` — and all three have **zero** markers. The generator emits no blockquote lines of
its own (confirmed by reading `runner_write_record`'s body rendering: bullets, tables and fenced
blocks only), so every one of these is hand-added prose at live erasure risk: re-run that probe
with the same `PROBES_RECORD` and it is gone. This is not hypothetical clutter. The
`hook-output-cap-unit` note is itself a **"Round 2 (2026-08-21)"** correction of a probe whose
`OBSERVED:` clause carried two inferences — the highest-value class of note in the corpus, and
precisely the class rule 9 exists to protect. Task 83 has closed the defect in one of the four
places it occurs and left it live in the other three.

The Outcome does declare this honestly as not-verified and out of scope (P14 satisfied — I am not
calling this concealment). But "not verified" is not "named as a follow-up", and an untracked
follow-up is the thing that evaporates (K2). I am not asking for the wraps to be applied in this
task; I am asking for them to stop being invisible.

**To clear round 3 (do not re-open anything else):**
1. Name the three records as a follow-up card on `KANBAN_BOARD.md` (or `IDEAS.md`), listing them
   by path, so the wrap is tracked rather than resting on a not-verified line inside a closed
   task doc. Applying the wraps here instead is also fine — it is a 4-line edit per file with no
   prose change, exactly as round 1's was — but tracking is the minimum.
2. Correct "~50" to the real count in both places it appears in the round-2 Outcome, and drop
   leg (1) or mark it as not load-bearing. The decision stands on leg (2); a permanent record
   should not carry a wrong number and a circular argument as its stated why (P4/M3 — the
   rationale travels with the rule, so a wrong rationale travels too).

**Non-blocking (R5 — considered, not blocking):**
1. `--help` writes its usage to stderr rather than stdout. Exit 0 is the part that mattered and
   it is fixed; the stream is a smaller convention point, mentioned once and not pressed.
2. `case "${1:-}"` inspects only the first argument, so `-h --write-manifest` exits 0. Harmless —
   nothing is executed on that path — and the common typo shape is covered.
3. An empty marker pair (markers with nothing between them) is dropped entirely on re-write, since
   the emit is guarded by `[ -n "$preserved" ]`. Consistent with the opt-in design; noting it so
   it reads as a consequence someone can see rather than a surprise.
4. `extract_preserved` in the fixture reuses the writer's own awk extraction to build the expected
   value. Not a T7 violation in effect: the ground truth is the hand-authored `hand-note.txt`, and
   the same extractor applied to two different files still catches any re-emission drift — proven
   by the fixture going red against the round-1 runner. Worth knowing it would not catch a bug in
   the extraction rule itself.

**Standards axis — clean.** `8553c2d` is exactly the 6 named files, `b9a8e91` exactly the task
doc; neither touches `.claude/` (0 paths) and neither touches any task-84-owned file (`GOALS.md`,
root `README.md`, the registers are all untouched — the only README in the diff is
`scripts/probes/README.md`, task 83's own). All 13 deletions read: the old single `if` block
replaced by the `usage()` function, the two loose `case` arms, the bare `$(awk …)` capture and its
`printf '%s\n'`, the "eight rules" heading. No check or validation removed under cover of a fix.

**Not verified:** no probe was run (per the brief); the suite was run only in the clean detached
worktree at `b9a8e91`, not the working tree; I classified the three flagged records by reading
`runner_write_record`'s rendering and by fence-aware blockquote counting, not by re-running their
probes to observe an actual erasure; `shellcheck` is not installed here, so the shell changes
were judged by reading plus live execution, not statically.

**Register slugs:** P1 (the unchecked "~50" and the records it hid), P2/O26 (RED replayed for both
new fixtures), P4/M3 (rationale travels — so a wrong rationale does too), T7 (oracle independence,
note 4), R1 (two axes), R2 (judged by reading and reproduction), R3 (narration weighted zero;
deletions read), R4 (leg-by-leg rubric on the scaffold argument rather than a gestalt "reasoning
looks fine"), R5 (dismissed findings stated), R7 (baseline quality), K2/K5 (rule 9's home and the
untracked follow-up), M6 (inlined-copy hygiene), O19 (Outcome before reporting), P14 (the
implementer's not-verified line is honest and credited as such).

### Round 3 — 2026-08-21 — implementer response to REWORK

Addressed the round-2 review's (`2187e43`) one blocking item and its correction request.

**Blocking item closed — the three unwrapped records now carry the wrap.** Applied
`<!-- PRESERVED-NOTES:START -->` / `<!-- PRESERVED-NOTES:END -->` around the hand-added
blockquote in each, exactly in place (no content moved, nothing reworded):
- `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md`
  (lines 11–39, 29 lines)
- `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-probe15-n10.md`
  (lines 11–17, 7 lines)
- `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md`
  (lines 13–35, 23 lines — the probe-25 round-2 correction the reviewer flagged as the
  highest-value class)

Verified each diff is insertions-only, zero deletions: `git diff` on all three shows `5
insertions(+)`, `0 deletions`, and `git diff | grep '^-'` (excluding the `---` file header)
returns nothing for any of the three. Since nothing outside the markers moved or changed, the
generated body (header table, `Produced by` line, `## Summary` onward) is byte-identical to
before — insertion-only is sufficient proof of that, not a separate check.

**Round-tripped one through `runner_write_record` on a copy, to prove survival.** Copied
`2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md` (the highest-value one) to a scratch
path, built a minimal `results.jsonl`, and called `runner_write_record` against the copy with a
new run date. The preserved block's content — including the "Probe 07 is now cited by no
register row" paragraph — came back byte-identical (diffed programmatically, not eyeballed), and
the generated run date updated to the new value, confirming this is folding, not freezing.

Note on position: unlike the other two files (and round 1's file), this record's hand-added block
sits AFTER the `Produced by` line rather than before it — an artifact of how it was originally
hand-edited. Wrapping it in place (as instructed) preserves it exactly where it already is; on a
future re-run through `runner_write_record`, the block will land in the writer's one canonical
position (right after the header table, before `Produced by`), which is a few lines earlier than
its current hand-edited spot. That is expected and not a defect: the convention guarantees
survival and a canonical position, not preservation of a position that predates the convention.

**Corrected the "~50" figure to 9** (`find scripts/probes -path "*/findings/*.md"` — 7
machine-generated, 2 hand-written `*-run-notes.md` companions) in both places it appeared in the
round-2 Outcome text above: the reasoning paragraph and the not-verified line. Both are edited in
place rather than re-derived from scratch, so the correction is visible against what it corrects
(P4/M3 — a wrong rationale travels with the rule same as a right one, so leaving the original
sentence and marking the correction is more honest than silently rewriting history).

**Dropped leg (1) of the no-empty-scaffold reasoning as non-load-bearing**, per the review: "my
own fixture already pins it" is circular — a fixture that encodes the decision under review
cannot also justify it. The decision (no empty scaffold on first write) is unchanged and now
rests on the documentation leg alone (rule 9 + the runbook line close the discoverability gap
without needing a permanent empty comment block on every record).

`scripts/check-hooks.sh` green (full suite) after this round, including
`check-playbook-citations.sh` (2 playbooks, 26 blocks, 122 assertions — unaffected, these edits
are outside `playbooks/`) and every probe-lib test. No probe was run. `git status --short .claude`
confirmed empty. Pathspec commit, no `git stash`, no background processes.

**Not verified (round 3):** whether every OTHER record in the corpus (the two hand-written
`*-run-notes.md` companions, and the two other generated Claude Code records —
`2026-08-20-claude-code-2.1.237.md` and `2026-08-21-claude-code-2.1.237-project-resident-binding.md`,
the latter already wrapped in round 1) carries any further unwrapped note outside the three now
fixed and the one fixed in round 1 — read all 9 filenames via `find`, but did not re-read every
line of the 5 not touched by this task for a stray unwrapped blockquote; the round-2 review's own
methodology (fence-aware blockquote counting against `runner_write_record`'s known output shape)
is the more thorough check and was not independently re-run here for the untouched files.

### Code-reviewer round 3 — 2026-08-21 — APPROVED

Reviewed from a clean detached worktree of `633cac3`. Both round-2 items are closed, and both of
the author's declared unverified items are now verified by me with no residue found. Task 83 is
done.

**Guards, all green in the clean worktree:** `check-hooks.sh` (full suite), `check-inlined-copies.sh`
(46 files match templates, `settings.json` verbatim — M6), `check-register-integrity.sh` (41 rows
index-integral — the added markers did not disturb any row's citation into these records), and
`check-playbook-citations.sh` (2 playbooks, 26 blocks, 122 assertions).

**The wraps are provably content-neutral (R3 — read the deletions).** `git show --numstat`:
5 insertions / **0 deletions** per record, exactly as claimed. Stronger than the count: every
single added line across the three files is either a `PRESERVED-NOTES` marker or a blank line —
zero added lines carry prose, and zero lines were removed. No note text was touched.

**Item 1 — the census, re-run over all nine records with my own method. COMPLETE, no residue.**
I did not take the author's scope on trust; I re-counted fence-aware blockquote lines *and*
widened the search past blockquotes to any non-generated prose (the coordinator's "or 'Note'
paragraphs"), scanning the whole preamble region between the `**Suite**` row and `## Summary`
outside preserved blocks, plus a tail-shape check:

| kind | notes outside fences | markers | record |
|---|---|---|---|
| generated | 29 | 2 | `2026-08-20-…-plugin-enablement.md` |
| generated | 7 | 2 | `2026-08-20-…-probe15-n10.md` |
| generated | 23 | 2 | `2026-08-21-…-hook-output-cap-unit.md` |
| generated | 112 | 2 | `2026-08-21-…-project-resident-binding.md` (round 1) |
| generated | 0 | 0 | `2026-08-20-claude-code-2.1.237.md` |
| generated | 0 | 0 | `codex/…-codex-cli-0.148.0.md` |
| generated | 0 | 0 | `grok/…-grok-1.0.5.md` |
| hand-written | 0 | 0 | `codex/…-run-notes.md` |
| hand-written | 0 | 0 | `grok/…-run-notes.md` |

Four generated records carried hand-added notes; **all four are now wrapped**. The other three
generated records have nothing to protect. The two `*-run-notes.md` companions are hand-written
documents, not `runner_write_record` output (no findings header, no `Produced by` line), so the
writer never touches them — and they carry no notes anyway. The non-blockquote sweep returned
**nothing** in any of the nine. The author's first unverified item is closed with zero residue,
and the defect this task exists to fix is now closed everywhere it occurs, not just where it was
first noticed.

**Round-tripped every wrapped record through `runner_write_record`, not just the one the author
checked.** All four interiors come back **BYTE-IDENTICAL**. That is the property that matters:
in each record, the protected note — including the probe-25 correction, the "13 of 13" evidence
note, and the plugin-enablement follow-up — survives a re-run unchanged.

**Item 2 — the relocation note. Correct call, honestly flagged, and I agree with it.** Measured
rather than reasoned about: in `hook-output-cap-unit.md` the block currently sits 28 lines *after*
`Produced by`, and the first re-run moves it to the canonical slot (the END→`Produced by` gap goes
`-28` → `2`). Interior byte-identical across that move; nothing duplicated, nothing lost. Judging
it (R4, pairwise against the alternative): the alternative — a writer that preserves a block
wherever it happens to sit — is strictly worse. It would need to encode arbitrary positions, and
rule 9 and the runner comment both define one canonical position precisely so a reader always
knows where to look. Canonicalising on write *is* the convention doing its job, the note reads the
same in either position (it is a preamble caveat about the run, not a gloss on the verdict
vocabulary line it currently trails), and the author flagged the consequence instead of letting a
future reader discover it in a diff. Approved as expected behaviour.

**The "~50" correction is done the right way.** Corrected to 9 in both places, with the round-2
Outcome amended *in place under a visible* `**Correction (round 3):**` *marker* and a
cross-reference, rather than silently rewritten — so the error and its correction both stay
readable (M3: the rationale travels, and so must its repair). Leg (1) is dropped with the
circularity named explicitly ("a fixture that encodes the decision under review cannot also
justify it"), and the decision now rests on the documentation leg alone, which is the leg that
always carried it. The residual "~50" strings in the file are all inside my own review blocks
quoting the original, or inside the correction notes themselves — correctly left alone.

**Non-blocking (R5 — considered, not blocking):**
1. The two records wrapped at the canonical position carry **one extra blank line** between
   `PRESERVED-NOTES:END` and `Produced by` (gap 3, where the writer emits 2 — the round-1-fixed
   record already has 2). The first re-run silently removes it. It sits *outside* the preserved
   block, does not touch the note, renders identically in markdown, and is self-correcting — so
   it is a nit, not a repeat of round 2's bug, which was inside the block and lost content
   position. Deleting one blank line in each would make all four records byte-stable from the
   start rather than after their next run. Worth a moment if anything else ever touches these
   files; not worth a round 4 on its own.
2. `hook-output-cap-unit.md`'s note could simply be moved to the canonical position now — a pure
   cut-paste with no prose change — so the committed file already matches what a re-run produces
   and no future reader meets a surprising relocation diff. Optional; the flagged-as-expected
   route is legitimate.

**Standards axis — clean.** `633cac3` is exactly the three records plus the task doc: zero
`.claude/` paths, and no task-84- or task-85-owned file touched. Appended and pathspec-committed
this block only, leaving task 85's in-flight working-tree changes untouched.

**Not verified:** no probe was run (per the brief), so the round-trips were driven by calling
`runner_write_record` directly on scratch copies with an empty `results.jsonl` — that exercises
the preserved-block path exactly, but regenerates an empty findings body, so I compared preserved
interiors and marker positions rather than whole files; I did not observe a real erasure by
re-running a probe; guards were run only in the clean detached worktree at `633cac3`, not in the
working tree; `shellcheck` is not installed on this machine.

**Register slugs:** P1 (census re-measured rather than accepted), P7 (the convention is
crystallised as rule 9 plus a fixture, not prose), P14 (both declared unverified items closed,
and my own stated), R1 (two axes), R2 (judged by reading and reproduction), R3 (numstat and the
zero deletions read, not the commit message), R4 (relocation judged pairwise against the
alternative writer design), R5 (nits stated with reasons), R7 (baseline quality), K2/K5 (rule 9's
home; the follow-up is now closed rather than tracked), M3 (the correction preserves its own audit
trail), M6 (inlined-copy hygiene), O19 (Outcome recorded before reporting).
