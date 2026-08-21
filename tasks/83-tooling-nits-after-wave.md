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
