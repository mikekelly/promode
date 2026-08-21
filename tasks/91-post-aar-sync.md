# Task 91 — post-AAR sync under owner ruling 9 (findings generalised to opinion altitude)

## Brief
- **Orient** — `KANBAN_BOARD.md` §Owner rulings item 9 (verbatim, incl. the refinement: a procedure-shaped finding is a symptom of an opinion gap at altitude; three outcomes) and the AAR outcomes (a)–(f) recorded there; `docs/audits/2026-08-21-wave-aar-evidence.md` (the evidence per finding); register rows O30 `aar-meta-and-actionable`, O6 `worktree-isolation-conditional`, F8, T2, F5, F7, O38, M2; the brief `methodology/OPINIONATE_MAIN_AGENT.md` §after-action-review and §background-delegation (worktree bullet) — chunk sizes via `scripts/check-hook-output-limits.sh`; `methodology/agents/agent-analyzer.md` (AAR evidence role); `runbooks/sync-a-shared-principle.md`; `scripts/check-shared-principle-checksums.sh` (engineer body ×2, worker body ×4, §reporting ×7, §behavioural-authority ×5, §TDD ×3, "Maintaining orientation" ×4 — any edit to a family member must be applied to every member); `goals/GOALS.md` G12 (isolation, per-harness how). Ready nits to fold in: the register's placement rule gains a half-line that id no longer implies position in a block with a non-foundation head (O49); `scripts/check-hook-chunk-boundaries.sh`'s fence tracker — a lone `~~~` inside a backtick fence sticks the toggle (apply CommonMark's open/close rule, red-first).
- **Specify** — (1) **O30** gains ruling 9's clause at opinion altitude (a procedure-shaped finding is a symptom; three outcomes; the procedure is the clue not the rule), `derives-from` += F6, F9; dated note (M3); the brief §after-action-review and `agent-analyzer.md` carry it in their own voices (decisions, not mechanics). (2) **O6** restated: isolation is the *default* for parallel work — one task, one isolated checkout from current head, merged back deliberately; the shared tree is for chained work done serially — harness-free (slug unchanged; dated note quoting the old text; `· mechanism: → G12`); the brief's worktree bullet follows (this reference implementation's mechanism — `worktree.baseRef: "head"` — stays named there, ruling 4). (3) Run **(a), (b), (e), (f)** through the three outcomes and record the verdict per finding in the Outcome: (a) "a deterministic checker must be shown able to fail on the real tree" vs T2 — does T2 reach the engineer defs and cover guards, or is it a homes fix / a one-clause sharpening of T2?; (b) "a durable record's claims about itself are measured when written" vs F8/P1 — P1 is in SE/ME/WK; is the durable-record case a sharpening of P1 (one clause, durable records only) or already held?; (e) "a negative result is evidence only when the instrument was shown able to produce a positive" vs F8/P1 — same test; (f) "a role executes its own brief; nested dispatch only for a bounded sub-question" vs F5/F7/O38 and the engineer body — held, unhomed, or missing? Mint or sharpen **only at altitude**, never a procedure; a homes fix is a homes-column edit + the def sentence; "held" means no edit and the evidence cited. (4) (d) no change. (5) The two Ready nits. Re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit as any `methodology/` edit; all guards green; `CLAUDE.md` ≤ 50 lines if touched.
- **Why** — the wave's AAR produced six procedure-shaped findings; ruling 9 says the reflex to write them down is F6's tutorial trap by another door, and that each is a symptom of an opinion gap to be found at altitude — this task is the first application of that rule, and its per-finding verdicts are the precedent.
- **Verified vs assumed** — *Verified:* the rulings and AAR evidence. *Assumed:* the three-outcome test is applied by reading the failing role's actual prompt (the def / the delivered brief), not the register alone — state which prompt you read per finding.
- **Not / exit** — no playbook edits; pathspec commits (one per numbered item); `date` before dating; no `git stash`; you are the only agent writing; kill background processes; Outcome recorded with the per-finding verdict table. Fresh reviewer, then main-agent ratification (O33).

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — altitude only; checksum families; M4 · **Established facts** — ruling 9; outcomes (a)–(f) · **Pending goals / next step** — dispatch

## Outcome

### Item 4 — finding (d), receipt-confirmed steers: **no change** (outcome 1)

Verdict recorded before the rest of the Outcome, since "no change" is a result that has to be
written down to be a decision rather than an omission.

- **Failing role: none.** (d) is the one AAR item that proposes *keeping* a practice, so ruling 9's
  three outcomes resolve at (1) without an edit: the wave's own evidence is 24 receipt-confirmation
  requests, 24 confirmations (`docs/audits/2026-08-21-wave-aar-evidence.md` §4), against 2 pre-wave
  incidents (1 lost, 1 delivered-but-unacted) before the practice existed — a clean before/after that
  says the gap it was designed for is closed.
- **Nothing minted, nothing sharpened.** The mechanism it guards against is already banked as a
  harness fact (`harness-register.md` row `cc-sendmessage-queued-to-running-agent-lost-manual`, cited
  from O5's mechanism clause) and the brief's §background-delegation already states the queued-to-next-
  tool-round behaviour. A register row saying "ask for receipt confirmation" would be the procedure
  ruling 9 forbids — the opinion above it (O5: re-use established context; F8: the confirmation is the
  evidence that the steer landed) is already stated and already reaches the orchestrator.
- **Deliberately not taken:** the evidence pass's §5 suggestion of a pointer from `B§background-delegation`
  to "the wave AAR transcript-derived confirmation rate" as a citable precedent. It is a mechanism
  pointer into a dated audit doc, it costs brief budget under M4, and the practice it would justify is
  already the default behaviour — flagged here rather than added.

## Outcome (2026-08-21 — draft for main-agent ratification, O33)

### Per-finding verdict table (ruling 9's three outcomes)

The test was applied by reading **the failing role's actual prompt** — the def or the delivered brief
section, not the register row — and each verdict names which prompt was read.

| finding | prompt read (the failing role's own) | what was already there | outcome | what landed |
|---|---|---|---|---|
| **(a)** a deterministic checker must be shown able to fail on the real tree | `methodology/agents/senior-engineer.md` §test-driven-development (byte-identical in `mid-level-engineer.md`; `chief-technology-officer.md` shares the §TDD family) | **T2 verbatim** — "Confirm red for the expected reason … read the failure message" | **(3) under-stated** — T2 pins the *reason* for a red and is silent on its *subject*; all five wave cases (65/66/72/75, 71-adjacent) produced a genuine red **on a fixture** and still shipped a checker that could not fail on the corpus it guards, so the row as written was satisfied by the defect | one clause on **T2** (the red must come from the real subject; a fixture-only red shows the fixture is wrong), synced across the §TDD family; `derives-from` += P1 |
| **(b)** a durable record's claims about itself are measured when written | engineer body §Principles (P1 verbatim, identical in the worker body) + §Reporting; brief §Principles | **P1** — "never infer behaviour from **names**"; **F8** — claims about **behaviour** | **(3) under-stated** — both letters are about behaviour and about what you *read*; neither covers a static claim an artifact makes about **itself** (a count, "every row carries X", an inference wearing an `OBSERVED:` label). Six round-1 blockers by six different agents in one wave (64, 67×2, 68, 70, 73, 76) plus the orchestrator's own handoff (§5) = systematic, not a lapse | face (i) of one **P1** clause |
| **(e)** a negative result is evidence only when the instrument was shown able to produce a positive | same prompts as (b); plus the brief's calibrated P1 copy | the brief carries **half** of it, main-agent-only and about a *report's* silence ("a negative claim … requires a search, never an inference from a report's silence") — nothing about an *instrument's* silence, and **no subagent def carries any of it** | **(3) under-stated at altitude, and unhomed where it failed** — the two are one gap, so this is face (ii) of the same clause, not a second row | face (ii) of the **P1** clause; synced across the v family (engineer body ×2, worker body ×4) and the brief's copy |
| **(f)** a role executes its own brief; nested dispatch only for a bounded sub-question | `methodology/agents/mid-level-engineer.md` (the role that failed, task 89) | **O38** gives the lane's *direction* (bounce up, absorb down) and never says what a role does with work it **holds**; **O8** is dispatcher-side and brief-resident (main agent only); F5/F7 ground it without stating it. The *worker* body already carries the idea in prose — "take the task you were dispatched with and execute it well at the tier you were given" — the engineer body does not | **(3) missing on the receiver's side** | one clause on **O38** (execute or bounce; a child only for a bounded sub-question), landed in the engineer body's "Know your rung" paragraph; `derives-from` += F5 |
| **(d)** receipt-confirmed steers | — (proposes keeping a practice) | O5 + F8 already reach the orchestrator; the mechanism is a harness-register fact | **(1) nothing to write** | no edit — see the Item 4 section above, incl. the §5 brief pointer deliberately not taken |

**Two judgement calls a reviewer should check.** (i) (b) and (e) landed as **one** P1 clause with two named
faces, because they are one gap — the evidence standard applied to *your own work* rather than to the code
you read — and F9 says the second row has to earn itself. (ii) the clause went into P1's **`v` family + the
brief** and *not* into the ten calibrated (`c`) homes; the homes column now says so explicitly rather than
letting the copies diverge silently. Both are reversible in either direction.

### Commits (one pathspec commit per numbered item; nothing swept)

1. `ee96bb5` — item 1: ruling 9 into **O30** (`derives-from` += F6, F9) + brief §after-action-review + `agent-analyzer`.
2. `40d603f` — item 2: **O6** restated (isolation is the default for parallel work; shared tree = chained work, serially) + the brief's worktree bullet, `worktree.baseRef: "head"` kept as this reference implementation's mechanism (ruling 4).
3. `349d77b` — item 3: **T2**, **P1**, **O38** clauses + every def home (§TDD ×3, engineer body ×2, worker body ×4) + the brief's P1 copy.
4. `d79e97b` — item 4: **(d)** recorded as no-change.
5. `c3bc07d` — item 5: the placement-rule half-line (an id no longer implies a position) + the CommonMark fence tracker, red-first.
6. `b5567ea` — add-on: **rulings 10 + 11** — F1–F7 state the strongest grounded form, owner words moved to provenance notes; F4 sharpened; brief §clarifying-outcomes clause.
7. `2d2102a` — add-on: **ruling 13** — **O43** sharpened (prepare, then *instruct*; self-compact where the substrate allows) + brief §context-pressure-advisory + a dated part-supersession note on the 2026-07 context-monitor decision node.

### Measurements (re-derived in the commit that changed them, not carried)

- Chunks, final: **7,221 / 8,341 / 9,412 / 7,988 / 6,743 / 9,076** (cap 10,000; N=6 unchanged, no marker moved).
- `scripts/check-hooks.sh` green after every commit; checksum families 6/6 byte-identical; derivations **435 edges**, DAG in file order; register integrity 41/41; the boundary harness 6/6 (fixture E added).
- `CLAUDE.md` 49 lines (untouched by this task).
- Zero `Owner seed, verbatim:` leads remain in the register (measured with `grep -c` after the F-block pass).

### Flagged, not fixed (P10)

- `scripts/check-hooks.sh`'s header still says `check-hook-chunk-boundaries.sh` "replays the hook's exact
  extraction/strip logic" — false since task 89's round-1 rework made it invoke the real hook. Same class as
  finding (b), in a file this task did not otherwise touch.
- The board's Ready cards for the AAR proposals, the (f) proposal and the fence-tracker nit are now applied
  and can be closed; `KANBAN_BOARD.md` was left alone deliberately — the main agent was editing it
  concurrently in this shared tree (which is O6's new statement demonstrating itself).

## Review verdict — code-reviewer, round 1 (2026-08-21): **REWORK**

Guards re-run by the reviewer, all green: `check-shared-principle-checksums.sh` (6/6 families),
`check-inlined-copies.sh` (46/46), `check-register-derivations.sh` (246 rows, 435 edges, DAG in
file order), `check-register-integrity.sh` (41/41), `check-alignment-node.sh` (82 claims),
`check-hooks.sh` (full suite), `check-hook-output-limits.sh` (7,221 / 8,341 / 9,412 / 7,988 /
6,743 / 9,076 — matches the Outcome exactly), `CLAUDE.md` 49 lines, zero `Owner seed, verbatim:`
leads. **Red-first re-verified independently**: fixture E run against `c3bc07d~1`'s guard fails with
`marker sits inside a fenced code block (line 14)` — the real defect in the real subject (T2's new
clause, satisfied by its own commit).

**Blocking 1 — `methodology/docs/opinion-register.md:48` (P1 homes column) states something about
the corpus that is not true, which is the very defect class this commit mints.** The new
parenthetical reads "the c homes carry the row's **first sentence only**, pending the next audit
pass". Measured across the ten `c` homes: `chief-technology-officer.md`, `agent-analyzer.md`,
`chief-product-officer.md` and `senior-product-designer.md` carry **no** P1 copy at all — not the
first sentence, not any of it (`constraint-reinforcer.md`'s only occurrence is inside the
broadcast-safety bullet, naming "evidence over assumptions" as an *example* of a cross-cutting
rule, not a P1 copy). Instrument shown able to report the positive: the same grep returns CR, VER,
EM, DBG, GD. The stale `c` list itself pre-dates this task; the *claim about its contents* is new
here. Traces to **P1 (i)** as written in this commit, and to **F8**. Fix is a wording change (say
where the clause landed and that the `c` list is unaudited) — not a def sweep.

**Blocking 2 — `docs/decisions/2026-08-21-register-derivation-hierarchy.md:3` and `:7` are left
contradicting the register the same commit changed.** Both still assert F1–F7 are "the owner's
seven seeds **verbatim**" and that "the seed is quoted inside the statement, so the generalisation
is visible and reversible" — false after `b5567ea` moved every seed into a provenance note. `b5567ea`
correctly repaired the register's own Foundations intro for exactly this reason, and `2d2102a`
applied the amend-in-place convention to `docs/decisions/2026-07-context-monitor.md` ("a ratified
node is amended in place with provenance, never left contradicting the register"). Same convention,
same task, not applied here. Traces to **M3** and **K5**; also **P1 (i)**. Fix: one dated
part-supersession note on the node (`DONE.md:23` is a historical entry and correctly stays as is).

**Non-blocking (considered, stated per R5):**
- `:89` **O6** and `:126` **O43** now carry statements their slugs no longer describe
  (`worktree-isolation-conditional` is no longer conditional; `context-pressure-advisory` now
  instructs rather than advises). The corpus convention for this is an in-row "slug retained as a
  stable citable ID" note (M6, V6 — V6's even warns against re-introducing the mechanism to "match
  the slug"). Both commit messages say the slug is deliberately kept; the rows do not. Not blocking:
  the dated notes make the change legible and no citation breaks.
- **O6's note cites `docs/audits/2026-08-21-wave-aar-evidence.md` §3 as its evidence**, but §3's
  analyst reads the same two incidents the other way ("Structural fix the evidence supports: **not**
  worktree isolation... the concrete gap is that nothing *serialised* the two edits"). The incidents
  are cited accurately and owner ruling 9(c) is the authority, so the conclusion stands — but a
  reader re-deriving from the cited source meets a disagreement the note does not name. One clause
  would close it (R3/P1).
- **O38's clause landed in SE/ME only**, while the row's homes stay `ME SE CTO c; WK c; GD c`.
  Judged correct on the merits — CTO's A4 role *is* to hand execution on, so the receiver-side
  clause would be wrong there, and the worker body already carries the idea in prose — but the
  omission is undocumented, where the sibling P1 clause in the same commit documented its own. Not
  blocking; a homes-column half-clause would make it symmetric.
- The P1 homes note's "pending the next audit pass" is an open loop with no tracked home (not on
  `KANBAN_BOARD.md` §Ready, not in this doc's Flagged section).

**Judged and passed:** the two judgement calls the Outcome flags. (i) (b)+(e) as one P1 clause with
two faces — correct: they are one standard (your own work) and F9 says the second row must earn
itself. (ii) v-family-plus-brief and not the `c` homes — correct in direction, defeated only by the
false claim in Blocking 1. Established-practice attributions in F1–F7 checked one by one and all
hold: intrinsic-vs-extraneous cognitive load (F1, F4), policy/mechanism separation (F2), HATEOAS
"follow your nose" + infrastructure-as-code (F3), separation of concerns / need-to-know (F5),
expertise-reversal effect (F6), cohesion-vs-coupling + Brooks's communication paths (F7) — each
named as a concept rather than cited to a specific source, which is the honest form. Ruling scope
is correct: O48/O49/O5/F5's ruling-11 pass is deliberately deferred to task 92 and the board records
it. `(f)`'s provenance verified against `tasks/89-chunk-boundary-guard.md:17`. Dates verified against
`date '+%F'` and `git log --date=iso-strict` — every commit and every dated note is 2026-08-21.

## Rework round 1 (2026-08-21) — verdict addressed

**Blocking 1 — `68585d9`.** The P1 homes parenthetical made an unmeasured claim about the corpus
(the `c` homes "carry the row's first sentence only"), which is P1(i) as this task mints it. Measured
across all ten, with the instrument shown able to report the positive (the same grep returns five
hits): **copy present** — `code-reviewer`, `debugger`, `verifier`, `environment-manager`,
`gui-driver`; **no P1 copy at all** — `chief-technology-officer`, `senior-product-designer`,
`chief-product-officer`, `agent-analyzer`; **not a copy** — `constraint-reinforcer`, where "evidence
over assumptions" appears only as an *example* inside its broadcast-safety bullet. The note now
records exactly that, marks the `c` list itself stale-and-left-as-found (it pre-dates this task, P10),
and states that the 2026-08-21 clause landed in the `v` family and B only.

**Blocking 2 — `eaf9d71`.** `docs/decisions/2026-08-21-register-derivation-hierarchy.md` lines 3 and 7
now carry a dated part-supersession note — the same convention `2d2102a` applied to the context-monitor
node. It also records what did *not* change: the seed is still quoted verbatim in every one of F1–F7,
one cell later, so the "visible and reversible" property the superseded clause protected survives.
`DONE.md:23` left as the historical entry it is.

**Non-blocking — `797cf93`, all three taken; the fourth closed.**
1. O6 and O43 gained in-row *"slug retained as a stable citable ID"* notes (M6/V6 precedent); O43's
   carries V6's warning against softening the row back to an advisory to match its slug.
2. O6's note now names the disagreement: the cited AAR §3 draws the opposite structural conclusion
   from the same two incidents ("not worktree isolation … nothing *serialised* the two edits"). What
   the row takes from §3 is the incidents; ruling 9(c) is the authority for the remedy (R3).
3. O38's homes record that the receiver-side clause landed in the engineer body only, and why (CTO's
   A4 role is to hand execution on; the worker body already carries the idea in prose).
4. "Pending the next audit pass" is **dropped**, not re-homed — the open loop it implied is handed to
   the main agent as a Ready card line in the report rather than left untracked in a register cell.

**Guards after rework:** `check-hooks.sh` green; chunks unchanged at 7,221 / 8,341 / 9,412 / 7,988 /
6,743 / 9,076; checksum families 6/6; derivations 435 edges DAG-in-order; integrity 41/41; inlined
copies + alignment manifest rewritten in each register-touching commit; `CLAUDE.md` 49 lines.

## Review verdict — code-reviewer, round 2 (2026-08-21): **APPROVED**

Both blockers closed; all four non-blocking items taken. Re-derived from the primary sources, not
from the Outcome — every claim below was measured in this round, not carried from round 1.

**Blocking 1 closed — `68585d9`, `methodology/docs/opinion-register.md:48`.** The replacement note
is measurably true. Re-measured independently across all ten `c` homes: `code-reviewer`, `debugger`,
`verifier`, `environment-manager`, `gui-driver` return exactly 1 hit each; `chief-technology-officer`,
`senior-product-designer`, `chief-product-officer`, `agent-analyzer` return 0; `constraint-reinforcer`
returns 0 for the bullet and its one lowercase occurrence is at `constraint-reinforcer.md:56`, inside
the broadcast-safety bullet, naming "evidence over assumptions" as an *example* of a cross-cutting
rule — the note's characterisation is more precise than round 1's case-insensitive grep, and correct.
The note's last claim ("the clause landed in the `v` family and B only; no `c` home carries it") was
checked by three distinctive fragments of the clause: each returns exactly `senior-engineer`,
`mid-level-engineer` and the four workers, plus `methodology/OPINIONATE_MAIN_AGENT.md` — six defs and
the brief, no `c` home. Marking the stale `c` list as left-as-found (P10) is the right call: it
pre-dates this task and repairing it is a per-role judgement, now carded.

**Blocking 2 closed — `eaf9d71`.** Both `:3` and `:7` amended in place with provenance, original text
preserved (M3), matching `2d2102a`'s treatment of the context-monitor node. The note's own factual
claim was re-derived rather than accepted: parsing the register's F-rows, the seed string is present
**verbatim in all seven** (F1–F7), so the "visible and reversible" property the superseded clause
protected does survive. `DONE.md:23` correctly left as a historical entry.

**Non-blocking 1–3 taken — `797cf93`.** O6 and O43 carry the in-row slug-retention notes on the
M6/V6 pattern, O43's with V6's don't-soften-to-match-the-slug warning. O6's note now names the AAR §3
disagreement; the quotation was checked against `docs/audits/2026-08-21-wave-aar-evidence.md` §3 and
the elided clause is a parallel one that does not distort the sense. O38's homes record the
engineer-body-only landing with its reason; the supporting claim ("the worker body already carries
the idea in prose") verified — the sentence is present in all four worker defs. **Non-blocking 4**
genuinely closed, not just deleted: the phrase is gone from the register (0 occurrences) *and* the
open loop is homed as a `KANBAN_BOARD.md` §Ready card in `f75e79f`.

**Guards re-run at HEAD, all green:** `check-shared-principle-checksums.sh` 6/6 families,
`check-inlined-copies.sh` 46/46, `check-register-derivations.sh` 246 rows / 435 edges DAG-in-order,
`check-register-integrity.sh` 41/41, `check-alignment-node.sh` 82 claims,
`check-hooks.sh` full suite, `test-check-hook-chunk-boundaries.sh` 6/6. Chunks unchanged at
7,221 / 8,341 / 9,412 / 7,988 / 6,743 / 9,076 — consistent with the rework touching no brief text
(verified directly: zero diff on `methodology/OPINIONATE_MAIN_AGENT.md` since round 1).
`CLAUDE.md` 49 lines. **Scope clean:** the four rework commits touch only the register (+ its inlined
copy and the manifest), the decision node, and this task doc — no def changed, no foreign hunk; the
`KANBAN_BOARD.md` edit in this range is the main agent's own `f75e79f`, not a sweep.

**Residual, not blocking (R5).** The blocking-2 note and the Outcome both say the seed now sits
"one cell later". Measured: the provenance quote is in cell index 1 — the *same* statement cell, in
its trailing parenthetical — not a later cell. The load-bearing claim (seed still verbatim in all
seven, property preserved) is true and verified, so this is a spatial descriptor, not a wrong
property claim; "in the row's provenance note" would be exact. Same line: O6's rendition of §3 moves
the source's bold from the label onto "not". Both are one-word fixes for whoever next edits those
rows — flagged rather than held against the verdict, since neither changes what a reader concludes.

**Reviewer's own instrument error, recorded so it is not mistaken for drift (P1(ii)).** A first pass
comparing the inlined register to its template with a one-line offset reported a difference; the
template carries an `unstamped` banner line of its own, so the guard strips a banner from *both*
sides and the two files are byte-identical once it is removed. The guard was right and the ad-hoc
comparison was wrong — no drift exists.

## Main-agent ratification (2026-08-21)

Ratified against owner rulings 9–13 (board §Owner rulings) after the round-2 APPROVED (`3e8cd75`). Each finding's three-outcome verdict stands as reasoned: (a) T2's subject clause, (b)/(e) one P1 clause on your own work and your instruments, (f) O38's execute-or-bounce clause, (d) nothing to write. Add-ons taken: F1–F7 re-grounded in established concepts with the owner's seeds moved to provenance (ruling 11), F4 sharpened (ruling 10), O43 prepare-then-instruct (ruling 13). The two one-word residuals (the "one cell later" descriptor; O6's moved bold) are left for the next editor of those rows. Closed to DONE.
