# Task 69 — architecture rev 8: owner ruling 4 (goals, hazards, opinions + reference implementations) + its decision node

## Brief
- **Orient** — `KANBAN_BOARD.md` §"Owner rulings" item 4 (the ruling verbatim, with the owner's three prompts); the ratified draft `docs/design/2026-08-20-multiharness-architecture.md` (revs 1–7; §2/§2a goals layer, §3 alignment node, §4 playbook template, §5 INSTALL.md skeleton, §6.3 CC install steps + conduct rule, §6.4 no-plugin/`methodology/`/guard-fate, §6.5 wording per home, §7 provisional facts, §8 challenges, §9 sequencing); what landed since rev 7: `goals/GOALS.md` (task 65/68), `INSTALL.md` + `docs/opinionate/{alignment-node,ALIGNMENT}.md` + `check-alignment-node.sh` (task 67 — under review; note its author settled §3's tweakables and recorded why in `tasks/67-…`), the cutover (task 64) and bare names (task 66); register rows M0, M5, M6, K1, P1, P6, P7, O28, R3, V1 (`methodology/docs/opinion-register.md`); the positioning node `docs/design/2026-08-20-opinionate-positioning.md` (honesty ledger, banned claims); `docs/decisions/` for node style.
- **Specify** — two deliverables. (1) **Rev 8 of the architecture draft**, amended in place with dated supersession notes (M3 — never delete a superseded framing): the ruling as §0/header owner-ruling block; §4's playbook template re-shaped to *goal → known hazards (register rows) → how to verify by external evidence → reference implementation(s) for probed points, with grade*; §6.3 install steps restated as realisation of goals (copy a reference where the harness/model point matches — cheapest rung, P6 — derive otherwise; verify externally; crystallise the check into the project); §6.4 guard-fate table re-read under the ruling (which guards are reference-implementation-scoped vs this-repo-scoped); §6.5 wording per home updated; §3 noted as settled by task 67 (cite its Outcome, don't restate); §7/§8 C11/C12 re-graded (grading attaches to reference implementations); §9 sequencing: T-4b/T-5b/T-6 re-shaped (per-harness playbook = hazards + verify + references), T-7 overlay-mono unchanged, T-8 absorbs the sync. State explicitly that the register's **homes column is the per-role opinion spec** the audit derives from — no new spec artifact. (2) **A decision node** `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`: decided / rejected (the "compiled defaults" framing — copy-and-reconcile by default, adapt only at unprobed points, deterministic slug-coverage gate — and the still-earlier "pre-defined prompts as the product") / why, with the owner's prompts quoted and the one retained opinion made explicit (verification by external evidence, never self-report — P1/O28/R3/V1 — and its rationale: the silent-failure class is exactly what an agent cannot self-observe). Also list, as delegation-ready follow-ups for task 70, every home whose wording the ruling changes (at minimum: register M6 + K1 notes, brief §opinionate-audit + §agent-knowledge, `auditor.md`, `INSTALL.md` conduct section, `README.md` mechanism paragraph + honesty ledger, `.claude/README.md`, `main-agent-delivery.md`, `agent-knowledge-wiki.md` authoring section) — grep-derived, not recalled.
- **Why** — the ruling changes what the product *is* (goals + hazards + opinions + references, realised per project) from what the draft said it was (text inlined and hash-reconciled). Every downstream task (playbooks, overlay-mono reconcile) reads the draft; an unamended draft would have them build the superseded thing. The node exists because this is a one-way door that was argued in three steps and will otherwise be re-litigated (K3).
- **Verified vs assumed** — *Verified:* the ruling text on the board is the owner-ratified statement. *Assumed:* task 67's INSTALL.md shape survives under the ruling (its author wrote around the open question) — confirm by reading, and if a structural change is needed say so in the follow-ups rather than editing INSTALL.md (task 67 is under review).
- **Not / exit** — Draft for the main agent to ratify (O2): do NOT edit the register, brief, defs, INSTALL.md, README, or `.claude/`; those are task 70's after ratification. Pathspec commits only (`git commit -- <paths>`); two reviewers are read-only in this tree. Kill any background process before reporting. Exit: rev 8 + node committed, Outcome recorded with the recommendation + strongest rejected alternatives + the task-70 home inventory.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — draft-for-ratification (O2): the main agent ratifies §0's five tweakables before task 70 starts; no corpus edits made; pathspec commits only
- **Established facts** — ruling 4 verbatim on the board; tasks 64/65/66 closed; 67/68 under review (uncommitted rework in this tree — read, not touched); rev 8 `26b2da5`, node `e355dca`; `check-hooks.sh` green at exit
- **Pending goals / next step** — done; ratification → task 70 (§6.6 is its brief) → T-3b → T-4b/T-5b/T-6

## Outcome

**Status: complete (draft for ratification, 2026-08-21).** Two commits, pathspec-only:
`26b2da5` rev 8 of `docs/design/2026-08-20-multiharness-architecture.md` (amended in place, every
superseded framing kept under a dated note — M3); `e355dca` the decision node
`docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`. Nothing under
`methodology/`, `.claude/`, `INSTALL.md`, `README.md`, the registers, or task 67/68's files was
touched. `scripts/check-hooks.sh`: green at exit (the baseline run was red on one
`test-check-alignment-node.sh` case belonging to task 67's uncommitted rework in this tree, which
cleared between runs — not this task's files; none of this task's files is guard-scanned).

**Recommendation (one line).** Opinionate ships goals + hazards + opinions + evidence-graded
reference implementations; the audit realises each goal per project (copy where the point matches —
cheapest rung, never mandated — derive otherwise from goal + hazards + the register's homes column),
verifies every mechanic by external evidence, and crystallises the check into the project; grades
attach to references, not goals; **the homes column is the per-role opinion spec — no new spec
artifact.**

**The five tweakables for ratification (rev 8 §0), each with the strongest rejected alternative:**

1. **What "the point matches" means** — *recommend:* the point is the set of register rows a
   reference cites (harness rows carry the version, model rows the model); the model half enters
   only for model-pinned mechanics. *Rejected:* a per-reference harness × version × model matrix —
   almost every cell would be `unbound` by construction, a fabricated gap.
2. **Where the grade lives** — *recommend:* keep `verified/provisional/degraded/unbound` in
   GOALS.md's binding cells, restated as grading the **reference named in the cell**, never the goal;
   no restructure. *Rejected:* a fourth "references register" — duplicates the cells one-for-one
   and gives index-drift (C6) a fourth surface.
3. **Alignment-node consequences (follow-up T-3b, task 67 untouched)** — *recommend:*
   `realised: copied|derived` per manifest entry (derived artifacts are re-judged against the
   register delta, never hash-compared — without the tag every derivation reads as `drifted` and
   gets clobbered), and retire `install: blocked-provisional` (nothing blocks on a reference's
   grade). *Rejected:* log-only provenance — the drift comparison runs before a human reads the log.
4. **Playbook shape** — *recommend:* one per-goal block (goal → hazards → external-evidence
   verification → reference(s) + grade → realisation rule); hazards + verification are the durable
   core, the reference the optional accelerator; no stubs, no refusal. *Rejected:* separate
   install/verify sections with a copy-or-derive flag — verify steps would stay written against the
   reference's mechanics, so a derived project gets checks for a mechanism it did not build.
5. **What stays deterministic in this repo** — *recommend:* `check-inlined-copies.sh`'s byte-match
   stays, re-read as *this repo's* crystallised verification of its own copy-realisation (we are the
   probed point); it is never a consumer rule and the playbook must not present it as one.
   *Rejected:* dropping it because "determinism is not a requirement" — that lifts the requirement
   on consumers and in the same sentence names crystallised verification as what replayable evidence
   looks like; this guard is that.

**Decisions the next agent must honour (rev 8, as constraints):** a `provisional`/`unbound`
reference never blocks a goal — the project realises and externally verifies; a consumer's
verification is evidence for that repo only, never a register row or GOALS.md grade (C13 — promotion
rides the semantic lane: probe → record → row → reference); opinion coverage of derived prose is
judged and diff-reviewed, never gated (C14 — the slug-coverage gate is the rejected alternative, do
not reintroduce it "as a helper"); playbooks must say "model not a factor for this mechanic" rather
than imply a model match was checked (C15); M0's structural-delivery clause is unchanged
(structural ≠ deterministic — the audit is the structure).

**Task-70 home inventory** — grep-derived 2026-08-21 over living surfaces (pattern recorded in rev 8
§6.6), with the restatement text for each load-bearing home (M6, K1 note, audit-purpose addendum,
auditor pre-flight, `INSTALL.md` conduct rules 6–7, README mechanism + honesty ledger, GOALS.md
reading rules): **§6.6 of the draft is the delegation-ready list** — 27 rows, file · line(s) ·
change. Headline homes: register M6 row + K1 note + P6/P7 homes + Components heading/AG-auditor row;
brief §opinionate-audit (**M4: new chunk, ~107 chars headroom**) + §agent-knowledge; `auditor.md`
lines 3/12/14/103; `commands/audit.md`; `main-agent-delivery.md`; `agent-knowledge-wiki.md`
§Authoring agent definitions; `managing-promode-retirement.md`; root `CLAUDE.md` lines 1 + 43
(≤ 50 lines); `README.md` 13/21/53/55/57/114/158–167; `INSTALL.md` (rebase on task 67's landed
form); `.claude/README.md`; `goals/GOALS.md` reading rules + M6 label; `alignment-node.md` +
`ALIGNMENT.md` + `check-alignment-node.sh` (T-3b, TDD); runbooks `cut-a-release`,
`verify-hook-delivery`, `add-a-subagent`, `RUNBOOKS.md`; `check-inlined-copies.sh` header comment;
`KANBAN_BOARD.md` item 4 "Absorbed:"; optional one-clause addenda to the two 2026-07 decision
nodes whose rev-5/7 notes say "templates the CC playbook copies" (main agent's call — task 70's
brief excludes decision nodes).

**Task-67 shape under the ruling (the brief's assumption, confirmed by reading):** `INSTALL.md`'s
structure survives — the open-question paragraph closes, the conduct section gains two rules, steps
7/8 gain clauses; no restructure. The alignment node survives with two schema-level follow-ups
(tweakable 3), deliberately routed to T-3b rather than edited while 67 is under review.

**Not verified / assumptions.** The ruling text was taken from the board, not witnessed; §0.1's
definition of "point" is my binding of the owner's phrase (C15 names the consequence); the §6.3
reference table's grades were transcribed from task 68's Outcome, not re-derived from the records;
`INSTALL.md` line numbers in §6.6 are against the committed form `57e34a1` while the tree carries
uncommitted rework; the inventory is grep-derived and would miss a *conv*-family phrasing that uses
none of the pattern's terms — task 70's O16 inventory is the catch. No background processes were
started.

### Main-agent ratification — 2026-08-21
Ratified as drafted (`26b2da5`, `e355dca`), judged against the rejected alternatives: (1) "point" = the register rows a reference cites, model half only for model-pinned mechanics — the matrix alternative fabricates `unbound` cells; (2) grade stays in GOALS.md's binding cells, re-read as grading the named reference — a fourth register would be a fourth drift surface; (3) `realised: copied|derived` per manifest entry + retire `install: blocked-provisional` → **task 71 (T-3b)**, after task 67 closes; (4) per-goal playbook block (goal → hazards → external-evidence verification → reference(s) + grade → realisation rule); (5) `check-inlined-copies.sh` stays as this repo's own crystallised verification, never a consumer rule. C13–C15 accepted. The open call: task 70 **does** add a one-clause dated rev-8 note to the two 2026-07 decision nodes whose rev-5/7 notes say "templates the CC playbook copies" (rev 5/7 precedent). §6.6 is task 70's inventory; §9 sequencing (T-8 = task 70, not waiting on T-7; playbooks gate on 70) accepted.
