# Task 90 — owner ruling 8: present choices so the user's choice is easy

## Brief
- **Orient** — `KANBAN_BOARD.md` §Owner rulings item 8 (verbatim + the incident that prompted it). Register: O18 `clarify-outcomes-first` (one question at a time, *with your recommended answer*), O42 `plans-lead-with-tweakables` (a ratification artifact is a reaction surface), O41 `user-comprehension-gate`, O48 `adhd-friendly-user-interaction` (shape; the closing next step is the user's), F4 (the conduit carries cognitive load), PD10 `reacting-beats-imagining` (variants mounted so the user reacts rather than imagines — the product-design kin). The brief: §clarifying-outcomes, §planning ("lead with the tweakables"), §user-communication — find chunks + headroom (`scripts/check-hook-output-limits.sh`; all six chunks are well under cap after task 88's rebalance). Harness facts: Claude Code affords rendered surfaces (the Artifact tool, inline widgets, `AskUserQuestion` with option previews) — these are substrate; cite via a mechanism clause to G10/G-whatever binds user-interaction surfaces, or flag the gap in GOALS.md §Flagged (never mint a goal).
- **Specify** — draft for main-agent ratification: (1) one Orchestration row (slug e.g. `choices-arrive-decidable`, `derives-from: F4, O18, O42, O48`): a choice put to the user arrives *decidable* — each option named with what it is, what it costs, the evidence behind it, and the agent's recommendation; options are demonstrated rather than described wherever a rendered page, a mock, a diff, or a side-by-side makes reacting easier than imagining (PD10's kin at the decision surface); a bare "ratify X" is the anti-pattern; why: F4 — the cognitive load of *constructing* the decision is the agent's, only the *judgement* is the user's. Mechanism clause for the rendering surfaces. (2) The brief: a sentence in §clarifying-outcomes or §user-communication (decisions not mechanics; name the surfaces this reference implementation has — Artifact, widgets, option previews — as examples, ruling 4) and, if §planning's "lead with the tweakables" is the natural home, a clause there; re-measure chunks. (3) Re-inline + `./scripts/check-alignment-node.sh --write-manifest` same commit; guards green (derivations, register integrity, output limits, checksum families). Acceptance: the row derives and resolves; the brief text under cap; no mechanics in the row.
- **Why** — the owner was handed "ratify (a)–(f)" with no context: the agent had the evidence and the recommendation and asked the user to go and assemble them. F4 says that assembly is the agent's job.
- **Verified vs assumed** — *Verified:* the ruling and its trigger. *Assumed:* no existing row already says this at decision altitude (O18's "with your recommended answer" is the nearest — if the generalised opinion is O18's, propose restating O18 instead of a new row; say which and why).
- **Not / exit** — main-agent surface; no playbook edits; pathspec commits; `date` before dating; no `git stash`; kill background processes; Outcome recorded. Fresh reviewer, then ratification.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — M4; no mechanics in rows · **Established facts** — ruling 8 · **Pending goals / next step** — dispatch

## Outcome

**2026-08-21 — drafted for main-agent ratification (not yet reviewed or ratified).**

**The O18-vs-new-row call: a new row, O49 `choices-arrive-decidable`.** O18 is scoped to the
pre-work outcome interview and its subject is acceptance criteria; its "with your recommended
answer" clause is one *instance* of the general rule, as O42's reaction-ordered plan is another at
the ratification artifact. The incident ruling 8 names — "ratify (a)–(f)" — landed at neither: a
post-work ratification ask, which O18 does not reach. Restating O18 would have to broaden a row
whose only home is B§clarifying-outcomes to cover ratification asks and mid-flight calls, and would
leave O42's clause a sibling instance with no shared parent. So the rule is stated once, above both,
with `derives-from: F4, O18, O42, O48` — the two instances stay where they are and the row says
explicitly why it sits above them. The *demonstrate-rather-than-describe* half has no existing home
at all: PD10 has it at the product-design surface (variants mounted in the real app), nothing had it
at the decision surface.

**Coordinator input folded in (owner verdict, same date):** the harness's structured-question tool,
even with a description per option, was "very dense and lacks context" for the six-way ratification;
a rendered card page (one card per option — incident, clause, lands-in, cost, recommendation,
accept/decline) was the acceptable form. That became the row's **sizing** clause (a short reply
carries a binary; anything multi-dimensional earns a rendered page) plus the verdict in the row's
dated note, and both surface families are named in the mechanism clause.

**Landed (one commit):**
- `methodology/docs/opinion-register.md` — O49 appended to the Orchestration block after O48
  (placement rule 3: after the last of its parents inside its block). Mechanism clause cites the
  **gap**, not a goal.
- `goals/GOALS.md` §Flagged **item 6** (new; appended, not renumbered) — no goal binds
  user-interaction surfaces and no `harness-register.md` / `model-register.md` row records one on
  any harness. Nothing minted.
- `methodology/OPINIONATE_MAIN_AGENT.md` — one sentence at the end of §clarifying-outcomes'
  first paragraph, and one clause appended to §planning's "lead with the tweakables". Both name
  this reference implementation's surfaces (`Artifact`, an inline widget, `AskUserQuestion`'s
  per-option descriptions with the density verdict) per ruling 4.
- Re-inlined + `check-alignment-node.sh --write-manifest` in the same commit.

**Chunk sizes (`scripts/check-hook-output-limits.sh`, cap 10,000 codepoints):** chunk 3
(§clarifying-outcomes) 8,030 → **8,965**; chunk 4 (§planning) 7,632 → **7,988**. Others unchanged
(6,341 / 8,341 / 6,743 / 8,067 + systemMessage 136). All six stay under the measured 9,950 WARN
bound, so no 7th chunk marker was needed.

**Constraints for whoever picks this up:** the row is a *draft* — ratification is the owner's.
The §Flagged item is a flag, never a mint: do not turn it into a goal row without a ratified call
and probe-grade harness rows to grade.

**Guards green:** `check-hooks.sh`, `check-inlined-copies.sh`, `check-shared-principle-checksums.sh`,
`check-register-derivations.sh` (246 rows, 432 edges, DAG in file order),
`check-register-integrity.sh`, `check-goal-citations.sh`, `check-claude-md-imports.sh`,
`check-alignment-node.sh`.
