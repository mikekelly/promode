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
why if you don't"). Reasons: (1) the mechanism is correctly opt-in — a fresh record with nothing
hand-added needs no markers, and my own fixture already pins "a record with no notes gets no
marker scaffold added"; flipping that would be reversing a decision the review approved, not
extending it. (2) With the convention now documented in the two homes a probe author would
actually consult before or while hand-editing a record, the discoverability gap the review named
is closed without adding a permanent empty comment block to every one of the ~50 findings records
in `scripts/probes/*/findings/` for the common case (nothing hand-added — most records, most of
the time). (3) An always-present empty scaffold is exactly the kind of thing R7's baseline-quality
axis would flag the other way — clutter with no payoff — if a record was never going to carry a
note.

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
commit, no `git stash`, no probe run, no background processes. Not verified (round 2): whether
any of the ~50 existing findings records elsewhere in `scripts/probes/*/findings/` carry
hand-added notes outside the markers that would benefit from the same wrap applied to
`2026-08-21-claude-code-2.1.237-project-resident-binding.md` in round 1 — out of scope for this
task and not checked.
