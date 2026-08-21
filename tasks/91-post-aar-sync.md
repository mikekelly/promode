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
