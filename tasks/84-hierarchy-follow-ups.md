# Task 84 — follow-ups from the ratified derivation hierarchy (task 81) + task 82's brief carry

## Brief
- **Orient** — task 81's Outcome + ratification (`tasks/81-register-derivation-hierarchy.md`), the decision node `docs/decisions/2026-08-21-register-derivation-hierarchy.md` (follow-up 0 with the CTO's recommended A2 wording shape), the register (F10, A2, Architecture block), `README.md` §Fork it, `goals/GOALS.md`'s inventory section (the boundary audit that rules rows in/out of goals), `methodology/OPINIONATE_MAIN_AGENT.md` §agent-knowledge (chunk 3, ~1,850 chars headroom) — task 82's reviewer: the delivered brief's broadcast-safety bullet is brief-only; ~20 words make it role-generic per M2(a); `scripts/check-register-derivations.sh`, `check-goal-citations.sh`, `check-hook-output-limits.sh`, checksum families.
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
   unchanged, slug unchanged, dated supersession note (2026-08-21, M3) quotes the old statement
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

### Code-reviewer round 1 — 2026-08-21 — **APPROVED**

Reviewed from a clean detached worktree of `53f0f76`. Both axes pass: the four items are what the
brief asked for (spec), and they follow the register/brief/goals conventions (standards). Findings
below are all non-blocking.

**Verified by reading + running the read-only guards** (the dispatch brief asked for item 5
explicitly; otherwise R2 keeps the suite with the implementer):

- `check-hooks.sh` full suite green; `check-register-derivations.sh` 244 rows / 11 foundations /
  424 edges, DAG in file order; `check-goal-citations.sh` 119/119; `check-register-integrity.sh`
  41 rows; `check-claude-md-imports.sh` 1/1; `check-inlined-copies.sh` 46 files + both settings
  fragments; `check-shared-principle-checksums.sh` 6 families; `check-alignment-node.sh` 82 claims.
- Chunk 3 = **8242 chars**, `ok` not `WARN` (proven band 9950). §agent-knowledge is **not** a
  checksum family — confirmed against the checker's six families (engineer body, worker body,
  §reporting, §behavioural-authority, §test-driven-development, "Maintaining orientation").
- Root `CLAUDE.md` untouched across `872463d..53f0f76`; 49 lines.
- Pathspec hygiene clean: each of the four commits touches only its own files; board commit
  `b14f41b` is not among them.
- A2's old statement is quoted **byte-verbatim** (compared against `30152fc^`) — M3 satisfied.
- A2 is a **leaf**: no row carries `A2` in its `derives-from`, so the re-wording weakened no
  dependant's justification. (Review question 1's dependant check: vacuously satisfied.)
- A2's new statement matches the node's follow-up-0 shape (a) almost word for word, keeps the slug
  and `derives-from: F10`, and is not vacuous — the increment over F10 is per-decision tagging
  *inside a draft*, which a reviewer can check on a CTO deliverable.

**Non-blocking findings**

1. **A2's homes were not re-read (node exit criterion).** Option (a)'s exit named "the CTO def and
   brief homes re-read against the new wording"; the Outcome records no such re-read, and
   `methodology/agents/chief-technology-officer.md:14` still carries the **old** A2 wording
   ("Weigh reversibility explicitly: spend depth on genuine one-way doors, decide cheap-to-reverse
   things quickly, and say which is which"). So the sharpened increment — every decision *tagged*,
   **tier** follows the tag, the tag is *part of the deliverable* — is instantiated in no home; the
   register's preamble says it indexes what the corpus instantiates. Not blocking: the brief fenced
   scope ("no other register statements; no playbook edits") and P10 says flag-don't-fix — but it
   should have been *flagged* in the Outcome, not left silent. Follow-up: either the CTO
   reversibility paragraph gains the tag-is-a-deliverable clause, or A2 stops claiming "tier".
2. **A2 re-imports F10's phrase.** The node's argument for keeping A2 was that its instruction goes
   *beyond* what "F10 states only as 'never assumed'"; the new statement re-appends "never
   assumed". Cosmetic — cutting it sharpens the increment (M1: state the opinion, not the parent).
3. **M2's homes column is now short one delivered home.** The brief's §agent-knowledge bullet
   carries M2(a)'s general broadcast-safety rule (same wording family as CRF §guardrails' "the
   main-agent brief is the sharpest case"), but M2's homes read `CM, RB, B-header v; CRF c`. The
   B-header is an HTML comment **stripped before delivery**, so this bullet is the only *delivered*
   carrier — and an RB sync of M2(a) would miss it. Recommend adding `B§agent-knowledge` to M2's
   homes (a homes-column edit, not a statement edit, so it was arguably in scope).
4. **README precision (item 2).** The sentence is accurate at the Fork-it altitude, cites the node,
   and makes no harness claim. Two nits: "every row names what it derives from" — M0 (the root) and
   retired rows carry `—`; and "244 rows" is an unguarded count that drifts on every row added
   (precedent: the equally unguarded "19 agent definitions").
5. **GOALS.md framing (item 3).** The row lands in the right table (Ruled out, axis `—`, precedent
   M0/M1/M3/M5/M7) and its substance checks out (F2 carries no decay label; each foundation's
   delivery does land via a dependant that has a goal). But the commit message and Outcome say it
   keeps "`check-goal-citations.sh`'s boundary audit complete" — the guard reads goal slugs, Serves
   blocks and binding tables **only**; it never parses the inventory tables. The boundary audit is
   GOALS.md's own prose inventory, as root `CLAUDE.md` states. Also the section header still reads
   "Inventory — every harness-pinned / model-pinned row" while the ruled-out table now holds
   several unlabelled rows (pre-existing, not introduced here).

**Findings considered and dismissed** (R5): *no new tests* — correct for a prose/register change
that adds no behaviour; the guard suite is the executable spec and all of it is green, so there is
no failing-test-first evidence to demand. *A2 vacuity* — rejected as a defect for the reason above.
*Chunk 1 at 9909 of the 9950 proven band* — untouched by this task; the checker reports `ok`.

**Not verified / assumptions:** did not exercise the delivered brief in a live session — chunk
sizes are the checker's count, not an observed hook delivery. Did not re-read all 244 rows for
other post-F-block wording collisions (the brief's "assumed" clause stands). Did not re-run the
marketing/product-lane suites (no rows there touched). No background processes started or left
running.
