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

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed `f8da22c` from a clean tree at that SHA. Spec axis (does it do what ruling 8 + the brief
asked) and standards axis (register conventions) reported separately below.

**Re-derived independently — the new-row call holds (spec).** O49 is not an O18 restatement.
Grepped the orchestration/product/review blocks: `O18` is scoped to the pre-work interview,
`O42` to the ratification artifact (and already records the A3 kinship O49 inherits transitively),
`A3` is the *subagent draft's* content not the main→user presentation, `O41` is comprehension of
accumulated risk, `PD10` holds demonstrate-over-describe only at the product surface (its own
homes column says "mechanics of O29"). Nothing in the register carries (a) demonstrate-rather-than-
describe *at the decision surface* or (b) surface-sized-to-the-choice. The row earns its place.

**Verified green, by running them here:** `check-hooks.sh` (incl. output-limits, agent-gating,
chunk-registration), `check-inlined-copies.sh` (46 files match, settings fragment verbatim),
`check-shared-principle-checksums.sh`, `check-register-derivations.sh` (**246 rows, 11 foundations,
432 edges, DAG in file order**), `check-register-integrity.sh` (41), `check-goal-citations.sh`
(119), `check-claude-md-imports.sh`, `check-alignment-node.sh` (82 claims / 13 goals / 46
artifacts). Chunk sizes measured, not taken on trust: 6341 / 136 / 8341 / **8965** / **7988** /
6743 / 8067 — exactly the Outcome's numbers, all under the 9,950 WARN bound, no 7th marker needed.
`CLAUDE.md` untouched; commit carries 7 files, all in scope; dates match `date` (2026-08-21).

**Blocking 1 — the row's `derives-from` points the opposite way from the row's own claim (M0-kin
internal coherence; Foundations preamble).** The statement says the rule "sits *above* the surfaces
that already instantiate it (O18 …, O42 …)", but the field lists `O18, O42` as **parents** —
"what you would have to reject first to reject this row". Follow O49 upward and you arrive at two
rows it declares to be below it; reject O49 and neither instance falls with it, which is precisely
what the field promises a fork. The register's own precedent for extracting a general rule above
existing ones runs the other way: when `F9 less-is-the-default` was minted, the pre-existing
instances were amended to derive from it (`P5 → F9`, `P6 → P5, F9`, `O12 → F9, F1`, `PD1 → F9`,
`T18 → F9, T12`), and family heads behave the same (`T11 → O29`, `PD10 → O29`) — heads are parents
and sit earlier. Placement rule 3 has the branch for exactly this case ("at the block head if its
parents are all foundations"), and `check-register-derivations.sh` rule 4 (a non-foundation target
must appear earlier) means the two readings are not interchangeable — they imply different
positions in the block. Pick one and make prose and field agree: **(a)** O49 at the Orchestration
block head with foundation-only parents (F4, and F9/F10 which its carve-outs already cite),
amending O18 and O42 to add O49 — the F9 precedent, and the wiring the prose asserts; or **(b)**
keep the sibling wiring (`F4, O18, O42, O48`) and drop the "sits above … rather than inside either"
framing for "states once what O18 and O42 each apply at their own surface". (a) is the stronger
reading — the row's whole argument for existing is that it generalises two instances — but this is
a hierarchy call the owner ratifies, so state the choice and its why in the Outcome either way.
Note ruling 8's own wiring ("deriving from F4, O48") is compatible with (a); the O18/O42 edges were
added on top of it by this draft.

**Blocking 2 — the load-bearing owner quote is not banked anywhere it can be checked (F3, F8, R3).**
`grep -rn "very dense"` finds it in exactly two places: this task doc and the register row itself.
`KANBAN_BOARD.md` §Owner rulings item 8 — the canonical verbatim home, and the one the row's own
parenthetical points at ("verbatim on `KANBAN_BOARD.md` §Owner rulings item 8") — carries only the
"demonstrating options, contextualising it, possibly even using temporary html pages" seed, not the
structured-question density verdict and not the card-page acceptance. Yet the **entire sizing
clause** and the brief's `AskUserQuestion` line rest on that verdict, relayed through the
coordinator. Rulings 4 and 5 set the pattern: the owner's words are banked inline in the rulings
block. Fix: append a dated addendum to ruling 8 with the verdict verbatim, or, if it was never
typed by the owner directly, label it in the row as coordinator-relayed rather than quoted — a
quotation whose source the repo cannot produce is the narration risk R3 exists for.

**Blocking 3 — the bounding carve-out never reaches the brief (M2, M3).** The row bounds itself:
"a decidable choice is still few options, one thread, one next step (O48, F9), and a demonstration
never stands in for the gate an irreversible action needs (F10)". Neither home carries it.
§clarifying-outcomes now says a multi-dimensional choice "earns a rendered page, one panel per
option" with no bound, and §user-communication's closing carve-out line ("walk them through when
asked, gate the irreversible, let a *why* run long") is O48's, not this rule's — so the brief, the
only text the main agent actually reads, licenses a six-panel page without the few-options /
one-thread bound that makes it safe. M2's rule is that a doc (or a register row) never substitutes
for the inline copy, and M3 that the why travels with it. One clause fixes it; chunk 3 has ~985
characters of headroom to the WARN bound.

**Not blocking — considered, with reasons.**
1. **Length/altitude.** At 3,235 characters O49 is now the **longest row in the register** — past
   M0 (3,181) and 45% over O48 (2,233) — against a preamble that says the register carries the
   statement while the full opinionated text lives in the homes, whose combined text here is about
   a third of it. Not blocking (provenance, the carve-outs and the why all earn their words), but
   three trims are available and two of them are M1/F6 tutorial: **"one panel per option"** is
   rendering mechanics the pinned model does not need taught (it appears in the brief too — trim
   both); the five-form list ("a page, a mock, a diff, a side-by-side, a worked example")
   duplicates the mechanism clause's substrate enumeration; and the sentence justifying placement
   relative to O18/O42 is task-doc material — this doc already carries it in full. Resolving
   blocking 1 as (a) removes the need for that sentence entirely.
2. **The sizing clause is an opinion, correctly.** Proportioning the surface to the choice is taste,
   not mechanism, and the harness-specific forms are properly quarantined in the mechanism clause.
   One residue: "earns a **rendered page**" presumes a rendering surface exists, which F2 calls
   substrate — a phrasing like "a surface that can hold the options side by side" would carry the
   same opinion on a harness with no page. Not blocking: the row carries no `harness-pinned` marker
   *and* flags the missing evidence rather than minting a goal or a harness row, which is the
   honest call absent a probe (V5).
3. **The verdict is recorded as fit, not ban** — explicitly ("about *fit to the choice*, not a ban
   on the tool") and consistently in the brief ("fit a small, shallow choice and go dense fast past
   that"). Correct, and dated 2026-08-21 throughout, matching `date`.
4. **A3 overlap** ("what it costs, the evidence, your recommendation" vs recommendation + strongest
   rejected + why) is real but not a duplication: A3 governs a subagent's draft, O49 the main
   agent's presentation to the user, and O42 — already labelled A3's presentation-side kin — sits
   between them. Considered, not blocking.
5. **Brief §planning clause** is right at its altitude: decision + why ("has only moved the work,
   not carried it") + an in-brief pointer rather than a second copy of the surfaces. Ruling 4 is
   honoured — `Artifact`, an inline widget and `AskUserQuestion` are *named* as this reference
   implementation's forms, never taught.
6. **GOALS §Flagged item 6** is honest, appended without renumbering, and correctly refuses to mint.
   Its section preamble frames only one direction ("a goal needing an opinion the register does not
   carry"); item 6 is the reverse (an opinion whose mechanism no goal binds), so at a glance it
   reads as misfiled — a one-clause widening of that preamble would fix it. Non-blocking.
7. **§user-communication carries no pointer** to the new rule though it is O48's home and the
   nearest neighbour in subject. Both chunks are delivered, so nothing is lost; noted only because
   blocking 3's fix may naturally land there.

**Not verified:** I did not run a live session to confirm the two edited chunks are delivered whole
(the size check is the proxy, per its own header); inlined-copy equivalence rests on
`check-inlined-copies.sh`'s hashes, not an eyeball diff of `.claude/`; and the owner's verdict could
not be checked against any repo record — that absence *is* blocking 2. Per R2 I ran the repo's
invariant checks (they are not the test suite) but judged the change itself by reading.

---

## Outcome — REWORK round 1 addressed (2026-08-21)

Reviewer verdict `2883ecc`: REWORK on three points; the new-row call itself held.

1. **`derives-from` direction fixed — option (a), block head.** O49 moved to the **Orchestration
   block head** (before O1) with **`derives-from: F4`** — a single foundation. O48 could *not* be
   kept as a parent: the checker's rule 4 requires a non-foundation target to appear earlier in the
   file, and O18/O42 gaining O49 forces O49 above them, i.e. above O48 too. The register's own
   placement rule 3 says exactly this case — "at the block head if its parents are all foundations"
   — so the placement is the rule, not an exception. F4 alone is the honest parent: to reject
   "choices arrive decidable" you reject "the main agent is the user's conduit and carries their
   cognitive load". F9/F10/O48 **bound** the row (carve-outs) rather than justify it, so they stay
   prose citations, not edges. **O18 → `F4, O49`** and **O42 → `F4, F10, O49`**. The
   placement-justification sentence ("which is why the rule sits above…") is deleted — the DAG now
   says it. Derivations guard: 246 rows, **431** edges (was 432: +2 in/−3 out), DAG in file order.
2. **Owner quote re-pointed.** The row's parenthetical now cites `KANBAN_BOARD.md` §Owner rulings
   item 8 *and its same-day dated addendum* as the home of the density verdict — no longer relayed
   through this task.
3. **Carve-out reached the brief.** §clarifying-outcomes now closes: "The carve-outs still bound it:
   few options, one thread, one next step, and a demonstration never stands in for the gate an
   irreversible action needs."

Trims done: "one panel per option" dropped from row **and** brief (mechanics); the five-form
demonstration list dropped from the row (the mechanism clause carries the forms); GOALS.md §Flagged
preamble widened to cover the mirror direction (an opinion whose mechanism no goal binds).

**Row length:** 3,200 → **2,723** chars. **Chunk sizes:** chunk 3 8,965 → **9,093** (carve-out in,
trim out); chunk 4 **7,988** unchanged; others unchanged. All under the 9,950 WARN bound.
Re-inlined + manifest rewritten in the same commit; all eight guards green.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed `50a7e20` (plus the banked addendum at `ebbfa71`) against round 1's three blocking items.
All three are closed, and I re-ran every check rather than reading the claims.

**Blocking 1 — derives-from direction: fixed, and fixed the stronger way.** O49 is now the
Orchestration block head with `derives-from: F4`; `O18 → F4, O49` and `O42 → F4, F10, O49`; the
"sits above" sentence is gone because the field now says it. `check-register-derivations.sh`:
**246 rows, 11 foundations, 431 edges, DAG in file order** — one fewer edge than round 1, as
expected (four parents replaced by one, two children gaining one each: 432 − 4 + 1 + 2 = 431).
**One parent is enough here** — three ways: the checker requires ≥1; placement rule 3 names the
foundation-only case explicitly; and single-foundation parentage is the register's norm for rows
that ground a family (`PD1 → F9`, `A2 → F10`, `R4 → F8`, `V1 → F8`, `V5 → F8`). More importantly it
is the *right* one under the field's own definition: reject F4 — the main agent as the user's
conduit, carrying their cognitive load — and O49 has nothing to stand on; reject F9 or F10 and the
row is merely unbounded, not unfounded, which is exactly why they belong in the carve-out prose and
not in the field. Dropping O48 was forced (rule 4) and costs nothing: the attention-scarcity why it
was carrying is stated in F4 itself.

**Blocking 2 — provenance: banked.** `ebbfa71` puts the verdict verbatim in `KANBAN_BOARD.md`
ruling 8 as a dated same-day addendum — fuller than the round-1 relay ("this is very dense and
lacks context, I don't think the ask a user a question tool does a good job here") — and the row
now *paraphrases and points there* rather than holding the quote itself, which is the right way
round (K5: the verbatim has one home). Fit-not-ban survives in both places.

**Blocking 3 — carve-out reached the brief, and bounds exactly what the row bounds.** Compared
clause by clause: row — "still few options, one thread, one next step (O48, F9), and a
demonstration never stands in for the gate an irreversible action needs (F10)"; brief — "The
carve-outs still bound it: few options, one thread, one next step, and a demonstration never stands
in for the gate an irreversible action needs." Same two bounds, same order, slugs correctly dropped
at the brief's altitude. §planning needs no copy: its clause already routes to §clarifying-outcomes.

**Mechanics re-read: clean.** "one panel per option" is out of both row and brief; the five-form
list is out of the row. What remains is opinion or its why. "Earns a rendered page" stays the one
substrate-flavoured phrase, and it stays correctly quarantined — the harness forms live in the
mechanism clause and the brief, the missing evidence is flagged not minted. Row 3,235 → 2,750 chars
by my count (the commit's 3,200 → 2,723 differs by a constant ~30 — a measurement basis, not a
discrepancy); no longer the register's longest.

**No other row owes O49 an edge — checked, not assumed.** Scanned every row of the product,
architecture, review, verification and marketing blocks. Two are genuine near-misses and both are
convergent, not downstream: `PD10 reacting-beats-imagining` (its justification is O29 — a decision
needing a reactable answer gets a prototype — plus product taste; delete O49 and PD10 stands
unharmed, so "PD10's kin at the decision surface" in the row is the accurate relation and an edge
would overstate it), and `mk-volume-then-curate` ("curate to 2–4 concepts for stakeholder approval
— 10 is a menu nobody finishes"), whose stated why is F9 menu-fatigue, already its parent. `A3`,
`O41` and `R6` all sit on the agent→orchestrator side of the conduit, not the orchestrator→user
side O49 governs. Nothing to add.

**Verified green by running:** `check-hooks.sh`, `check-register-derivations.sh` (above),
`check-inlined-copies.sh` (46), `check-shared-principle-checksums.sh`, `check-register-integrity.sh`
(41), `check-goal-citations.sh` (119), `check-claude-md-imports.sh`, `check-alignment-node.sh` (82
claims). Chunk sizes measured: 6341 / 136 / 8341 / **9093** / 7988 / 6743 / 8067 — chunk 3 matches
the claim, chunk 4 unchanged, all under the 10,000 cap and the 9,950 proven bound. 7 files, all in
scope; `CLAUDE.md` untouched across `2883ecc..a2d93c6`; dates 2026-08-21 per `date`.

**Non-blocking, for the owner's ratification rather than rework.**
1. **Orchestration is now the register's only non-monotonic block** (`O49 O1 O2 …`; every other
   block reads in id order). Placement rule 3 sanctions it and this is its first live application,
   so ratifying the row also ratifies the reading convention that **id no longer implies position**
   — worth being deliberate about (O22: a corpus-wide convention is decided at ratification time,
   not discovered later). If it is ratified, a half-line in the Foundations placement rule saying
   so would stop a future editor "restoring" id order; if it is not, the alternative is renumbering
   the row, which costs a citable id.
2. **The `O18 → O49` edge is looser than most.** O18 is a bundle and only its "with your
   recommended answer" clause instantiates O49, so a fork rejecting O49 must *revisit* O18, not
   drop it. That looseness has precedent (`O39 → F4, O13, F2` is the same shape) and needs no fix;
   noting it so the fork-surface reading is not over-claimed.
3. **§clarifying-outcomes is now the largest chunk at 9,093** — 857 characters below the proven
   bound. The next principle that lands there will likely force a 7th marker; that is M4 working as
   designed (split at a section boundary, never demote a principle), just worth knowing before the
   next edit rather than during it.
4. **Board ruling 8's absorption note still reads "(deriving from F4, O48)"** — the plan at ruling
   time, now superseded by what landed (`F4`, with O48 as a prose bound). The owner's verbatim is
   untouched and correct; only the author-written parenthetical is stale. A five-word amendment
   when the row is ratified would keep the board honest.

**Not verified:** no live session was run to confirm the two edited chunks are delivered whole (the
size check is the proxy, as its own header states); inlined-copy equivalence rests on
`check-inlined-copies.sh`'s hashes rather than an eyeball diff of `.claude/`; and I read the owner's
addendum as banked text — I have no independent channel to the owner, so its accuracy as a record
of what was said is the coordinator's claim, now at least citable and dated (which is what round 1
asked for). Per R2 the repo's invariant checks are not a test suite; the change itself was judged
by reading.

### Main-agent ratification — 2026-08-21
Ratified at `50a7e20` (owner ruling 8 + its dated addendum; wording reviewed two rounds). O49 `choices-arrive-decidable` heads the Orchestration block with F4 as its single parent (F9/F10/O48 bound it as prose carve-outs); O18 and O42 now derive from it. Accepted with the ratification: Orchestration is the register's one non-monotonic block — id no longer implies position (placement rule 3; a half-line for the placement rule is carried). The O18 → O49 edge is a bundle-row edge (one clause instantiates) — precedented, noted.
