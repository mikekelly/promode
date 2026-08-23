# Task 94 — Guard triage under F11: retire the opinion-conformance halves of the four mixed guards

## Brief
- **Orient** — `KANBAN_BOARD.md` §Owner rulings item 14 (F11 `conformance-is-judged`) and its guard-triage addendum (2026-08-23: owner accepted all four recommended splits); the per-guard classification table in `docs/decisions/2026-08-22-conformance-is-judged.md` §Follow-up decision; the four scripts and their test harnesses (`scripts/check-register-derivations.sh` + `test-check-register-derivations.sh`, `check-goal-citations.sh` + test, `check-playbook-citations.sh` + test, `check-register-integrity.sh` + test), `scripts/check-hooks.sh` (runner + its header comments describing each guard), `scripts/README.md`, `.github/workflows/hook-output-limits.yml`; the register's Foundations intro (its placement-rule paragraph names `check-register-derivations.sh` as the enforcer — that sentence changes); `methodology/docs/auditor.md` dimension 3's inverse finding (what the audit now owns). Run `date '+%F'` before writing any date.
- **Specify** — one deliverable per guard, one pathspec commit each (tests + script + README row + runner header together), TDD on the script's own harness (red first: a fixture that the retired rule used to catch must now pass; a fixture the kept rule catches must still fail):
  1. `check-register-derivations.sh` — **keep** rule 1 (every row carries the field) and rule 3 (every target resolves to a live, non-retired row); **retire** rules 2 (M0 sole root), 4 (earlier-target ordering), 5 (foundation precedence), 6 (foundation fan-out). `--report` may stay as a reading surface if it needs none of the retired rules; otherwise drop it and say so.
  2. `check-goal-citations.sh` — keep slug resolution; retire "every goal must cite at least one slug".
  3. `check-playbook-citations.sh` — keep resolution and the measured-vs-`manual-only` claim check; retire "every block must cite a goal".
  4. `check-register-integrity.sh` — keep citation resolution and the flipped-verdict check; retire index-integral (every record must have a row) and the `verified-as-of` currency rule.
  Then: the register's Foundations intro and preamble sentences that say the placement rule / must-cite / currency is *enforced by* a script get a dated note (M3) saying the convention stands and is now **review-judged** (F11), with the audit's inverse finding as the carrier; `goals/GOALS.md` and the playbooks' own "guarded by" sentences likewise; `scripts/README.md` rows and `check-hooks.sh` header comments re-worded; the F11 node's table gains a "disposed 2026-08-23" column. Every retired rule is quoted in the script's header as a dated supersession note, never silently deleted.
- **Why** — F11: deterministic checks earn a place only for mechanical facts with a silent failure mode; a must-cite, a placement order, or a currency policy is an opinion whose violation is readable — review's job, and the audit's inverse finding now flags a check that gates opinion conformance. Owner, 2026-08-23: "Follow all your recommendations."
- **Verified vs assumed** — *Verified:* the owner's acceptance of all four splits; the four scripts' rule inventories as read by task 93 (7 of 19 guards at source). *Assumed, challengeable:* that rule 2 of the derivations guard is convention, not resolution (task 93's reviewer and agent agreed; re-read the awk before cutting); that nothing in CI depends on a retired rule's exit code beyond the runner.
- **Not / exit** — delete no whole script; touch no def prose beyond the register/goals/playbook "enforced by" sentences; no other guard; `KANBAN_BOARD.md`/`DONE.md` are the main agent's; full guard suite green; Outcome with a per-rule disposition table (kept / retired, fixture that proves each) and a not-verified line.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — above · **Established facts** — owner accepted all four splits 2026-08-23; executed in five pathspec commits · **Pending goals / next step** — main agent: board + `DONE.md`, then review

## Outcome

Done, 2026-08-23. Five pathspec commits: `c4b80e6` (derivations), `c75ad07` (goals),
`57cbc04` (playbooks), `5319d9a` (register integrity), `9dcc7a7` (the "enforced by" sweep +
the node's disposal column). Full guard suite green at each. TDD on every script's own
harness, red confirmed for the expected reason each time (the fixtures that proved a retired
rule were flipped to `expect_pass` **before** the rule was cut, and each red message was the
retired rule firing).

### Per-rule disposition

| Guard | Rule | Disposition | The fixture that proves it |
|---|---|---|---|
| derivations | 1 — field on every row + header column | **kept** | "a row with no derives-from field"; "a header without the column" (fail) |
| derivations | 3 — every target resolves to a live, non-retired row | **kept** | "a target that is not the id of any row"; "a row deriving from itself"; "a row deriving from a retired row" (fail) |
| derivations | duplicate id (unnumbered; an ambiguous citation key) | **kept** | "two rows carrying the same id" (fail) |
| derivations | parser-not-vacuous | **kept** | "a file with no opinion rows at all" (fail) |
| derivations | 2 — M0 first, M0 the only live `—`, retired rows carry `—` | **retired** | three `expect_pass`: "first opinion row is not M0"; "a second root"; "a retired row carrying a live derivation" |
| derivations | 4 — non-foundation targets appear earlier | **retired** | `expect_pass` "forward reference" |
| derivations | 4's consequence — acyclicity | **gone with it, named, not replaced** | `expect_pass` "two rows deriving from each other (a cycle)" |
| derivations | 5 — foundation precedence + foundations-cite-foundations | **retired** | three `expect_pass`: "foundation deriving from a non-foundation"; "…from a later foundation"; "a foundation placed after a non-foundation row" |
| derivations | 6 — every foundation has a dependant | **retired** | `expect_pass` "a foundation nothing derives from" |
| derivations | `--report` | **kept** (asserts nothing; reads the edge map resolution already builds) | run live: 12 foundations' fan-out printed |
| goals | Serves-line slug resolution | **kept** | "Serves line cites an opinion slug the register does not carry" (fail) |
| goals | binding-cell resolution, TODO-mint, grade vocabulary, `(caveat)` disclosure, load-bearing rule, harness-row completeness, goal-slug collision/repeat | **kept** (untouched) | fixtures 1, 3–7, 9–10, 12–17 (fail) |
| goals | "every goal must cite at least one slug" (`**Serves**` presence) | **retired** | `expect_pass` "goal section carries no Serves line" |
| goals | GOAL-BINDINGS table presence | **kept, out of the accepted split's scope** — its absence makes the V5 per-harness completeness rule vacuous, not merely unstated (reason recorded in the script header) | no fixture existed before and none added |
| playbooks | heading→goal resolution (cut/renumbered id, slug disagreement, missing slug, duplicate block) | **kept** | four fixtures (fail) |
| playbooks | citation resolution (renamed/mistyped slug, family glob, probe id absent from record, wrap-split forms) | **kept** | eight fixtures (fail) |
| playbooks | measured-vs-`manual-only` disclosure | **kept** | five fixtures (fail) |
| playbooks | per-block cites>0 | **retired** | three `expect_pass`: the GitHub `#`-ref, the shell invocation, the opinion slug — each now asserting the surviving half (not mis-flagged as a broken citation) |
| playbooks | per-goal block completeness (V5) | **kept, out of scope** — a missing block makes every per-block rule vacuous for that goal | "a goal with no block at all" (fail) |
| integrity | citation resolution — record exists, probe id present; performance rows resolve to a heading in the sources node | **kept** | five fixtures (fail/pass) |
| integrity | verdict vocabulary | **kept** — the goals and playbook guards resolve load-bearing-vs-caveat off that cell | "verdict outside allowed vocabulary" (fail); "provisional is allowed" (pass) |
| integrity | class vocabulary; column count | **kept** | "a stray pipe inside a field" (fail — relabelled to the rule it now proves) |
| integrity | `verified-as-of` present and well-formed | **retired** | `expect_pass` "empty verified-as-of" |
| integrity | "index-integral — every record must have a row" | **does not exist in code; corrected, not retired** | none — nothing in the script walks the records; the phrase was the header's framing, now re-worded to the direction it does check (row → record) |

**Counts after.** derivations 248 rows / 439 edges; goals 119 citations; playbooks 2/26/**96**
assertions (was 122 — exactly the 26 retired per-block assertions); integrity 41 rows.

### Two challenges to the brief, both resolved by reading the source

1. **The brief's "assumed, challengeable" on rule 2 holds.** Re-read before cutting: in the awk,
   rule 2 is three assertions — `order[1] != "M0"`, M0's own field must be `—`, a retired row's
   field must be `—` — plus the "derives from nothing — a second root" failure on any other live
   row carrying `—`. All four are the placement convention (M0 is the sole root), none is
   resolution: a row citing nothing has no citation to dangle. Retired as specified. Retired rows
   are now skipped as *sources* (they are outside the DAG) and still rejected as *targets*.
2. **"Index-integral (every record must have a row)" is not a rule this script carries.** The
   brief named it as one of two retirements for `check-register-integrity.sh`. Read at source,
   nothing in the file opens a findings record except to resolve a citation *from* a row; there is
   no reverse walk. No code was cut for it; the header's "index-integral" framing was corrected
   instead, and the direction that does exist (row → record) is stated. Flagged here rather than
   silently satisfied.

### One rule kept that the brief left implicit, in each of two guards

The V5 completeness rules — every goal gets a GOAL-BINDINGS table, every goal gets a playbook
block — read like the retired must-cites and were deliberately kept, consistently in both guards,
with the reason in each header: their subject is not "did the author trace this", it is *another
check's input*. A goal with no binding table silently skips the per-harness row rule; a goal with
no block silently skips every per-block rule. That is a vacuous-check failure (the class P1's
second clause names), not a readable omission. If the owner reads the accepted cards as covering
these too, both are a two-line cut and a fixture flip.

### Not verified / assumptions

- **Not verified: that no consumer or CI path depends on a retired rule's exit code beyond the
  runner.** Checked what is greppable — `check-hooks.sh`, `.github/workflows/hook-output-limits.yml`,
  `scripts/README.md`'s consumer table (none of the four guards has a row there),
  `test-guards-consumer-interface.sh` (covers eight other guards, none of these four) — and the
  playbooks, which name no retired rule. Anything outside this repo is unchecked.
- **Not verified: the three retired classification observables in the playbook guard.** With
  cites>0 gone, "a GitHub `#`-ref / shell invocation / opinion slug is prose, not provenance" is no
  longer observable through an exit code; the fixtures now assert only that none of the three is
  *mis*-flagged. Named in the script header as a consequence, not measured away.
- **Assumption acted on: the brief's "every block must cite a goal" (playbooks) means the per-block
  cites>0 rule**, by parallel with the goals guard's must-cite and with the F11 node's wording
  ("'every block must cite' is the traceability opinion"). The heading→goal citation is
  *resolution* and was kept. If the intent was the heading rule, that is the opposite call.
- **Assumption acted on: `scripts/README.md` needed no row change** — measured, it carries no row
  for any of the four (its table is consumer-runnable guards only, and none of these is one). Only
  `check-hooks.sh`'s derivations paragraph was factually false after the split; the goals,
  playbook and integrity paragraphs there remain true as written and were left alone.
- **Not verified: the register's own conformance to the now-unenforced placement rule.** The guard
  no longer reports it and I did not hand-audit 248 rows; it was green under the old rules at
  `81b8fde`, and nothing in this task moved a row.
- The suite was run in the shared worktree while other work was landing; every commit here is
  pathspec-scoped and `git show --stat` on all five confirms no foreign file was swept in.
