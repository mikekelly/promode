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

All four items landed, one pathspec commit each, all guards green.

1. **A2 reworded** (`30152fc`): Architecture-block head restated at its own altitude — what F10
   demands of a design draft (tag every decision with its reversibility class; depth and tier
   follow the tag; the tag is part of the deliverable, never assumed). `derives-from: F10`
   unchanged, slug unchanged, dated supersession note (2026-08-22, M3) quotes the old statement
   verbatim. `check-register-derivations.sh`: 244 rows / 11 foundations / 424 edges, still a clean
   DAG.
2. **README §Fork it** (`4e711d7`): one sentence naming the Foundations block + the `derives-from`
   field as the level a fork disagrees at, citing the decision node.
3. **GOALS.md inventory** (`664ca71`): one row added to the "Ruled out — with why" table — F1–F10
   are premises other rows derive from, not delivery mechanics, so they carry no goal.
   `check-goal-citations.sh`: 119/119 resolve.
4. **Brief chunk 3** (`3d78549`): broadcast-safety bullet reworded so the principle is stated
   role-generically (any role's execution method hoisted into shared orientation reaches every
   role) with the main-agent brief named as the sharpest instance, per task 82's reviewer /
   M2(a). Chunk 3 size: **8098 → 8242 chars** (headroom now 1758, was 1902) — no new chunk;
   `check-hook-output-limits.sh` reports all 7 outputs within the 10000 cap.

Every `methodology/` edit (items 1 and 4) was re-inlined (`./scripts/inline-methodology.sh`) and
the manifest rewritten (`./scripts/check-alignment-node.sh --write-manifest`) in the same commit.

**Guards run and green:** `check-hooks.sh` (full suite, exit 0 — includes output-limits,
agent-gating, chunk-registration, and all probe/lib test suites), `check-register-derivations.sh`,
`check-goal-citations.sh`, `check-register-integrity.sh`, `check-claude-md-imports.sh`,
`check-inlined-copies.sh` (all 46 inlined files aligned, settings.json hook fragments match).
Root `CLAUDE.md` untouched (only `@`-import target `methodology/docs/opinion-register.md`
changed, which the import resolves live).

No `git stash` used. No background processes were started or left running (`jobs -l` empty).
Task 83's round 2 activity (`b14f41b`, board-only) landed concurrently and was left alone —
confirmed via `git diff HEAD~4..HEAD` that KANBAN_BOARD.md's change came from that commit, not
from this task's edits.

**Not verified / assumptions:** did not re-run the marketing/product-lane test suites (out of
scope — no rows there were touched). Assumed the CTO's follow-up-0 wording shape in the decision
node was final and did not need re-ratification, per the task brief's framing ("the CTO's
recommended shape"). A fresh `code-reviewer` pass (requested in the brief) was not run by this
agent — flagging for the dispatcher to spawn it unprimed.
