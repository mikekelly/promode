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
