# Task 84 — follow-ups from the ratified derivation hierarchy (task 81) + task 82's brief carry

## Brief
- **Orient** — task 81's Outcome + ratification (`tasks/81-register-derivation-hierarchy.md`), the decision node `docs/decisions/2026-08-22-register-derivation-hierarchy.md` (follow-up 0 with the CTO's recommended A2 wording shape), the register (F10, A2, Architecture block), `README.md` §Fork it, `goals/GOALS.md`'s inventory section (the boundary audit that rules rows in/out of goals), `methodology/OPINIONATE_MAIN_AGENT.md` §agent-knowledge (chunk 3, ~1,850 chars headroom) — task 82's reviewer: the delivered brief's broadcast-safety bullet is brief-only; ~20 words make it role-generic per M2(a); `scripts/check-register-derivations.sh`, `check-goal-citations.sh`, `check-hook-output-limits.sh`, checksum families.
- **Specify** — four small items, one commit each: (1) **A2** re-worded as the Architecture-block head at its altitude — what F10 demands of a *design draft*: tag every decision with its reversibility class, depth and tier follow the tag; `derives-from: F10`; dated supersession note quoting the old statement (M3); slug unchanged. (2) **README §Fork it**: one sentence that the register now opens with a Foundations block and every row says what it derives from — so a fork disagrees at the level the disagreement lives (cite the node). (3) **GOALS.md inventory**: one line ruling the F-rows out as goals (they are premises, not delivery mechanics) so `check-goal-citations.sh`'s boundary audit stays complete. (4) **Brief chunk 3**: the ~20 words — the broadcast-safety bullet states that *any* role's execution method hoisted into orientation reaches every role (the brief is the sharpest case) — re-measure chunk 3 with `check-hook-output-limits.sh`; no new chunk expected. Re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit as any `methodology/` edit. Acceptance: all guards green (derivations, goal citations, output limits, chunk registration, checksum families, inlined copies, register integrity); root `CLAUDE.md` untouched.
- **Why** — each closes a loop the ratified hierarchy opened (A2's vacuity; the fork's reading of the new structure; the goals boundary) or a reviewer found (the delivered brief's narrower bullet).
- **Verified vs assumed** — *Verified:* ratification text above; chunk 3 headroom per task 82's reviewer (re-measure). *Assumed:* no other row needs re-wording after the F-block — if the derivation guard or your reading says otherwise, report, don't expand scope.
- **Not / exit** — no other register statements; no playbook edits; pathspec commits; no `git stash`; task 83's round 2 may be editing `scripts/probes/` + its tests concurrently — not yours; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — four items, one commit each; slugs stable
- **Established facts** — 81 ratified; 82 approved
- **Pending goals / next step** — dispatch

## Outcome
