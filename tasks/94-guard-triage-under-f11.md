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

## Review verdict — APPROVED (code-reviewer, 2026-08-23)

**Spec axis: passes.** Each of the four splits retires exactly the rules the owner accepted
(`docs/decisions/2026-08-22-conformance-is-judged.md` §Follow-up decision, board §Owner rulings
item 14 + guard-triage addendum) and nothing else. Verified against the parent commits, not the
narration:

- **derivations** (`c4b80e6`) — rules 2/4/5/6 gone, rules 1 and 3 plus duplicate-id and
  parser-not-vacuous kept; `--report` survives and still prints each foundation's fan-out,
  including `<- 0 direct:` for an orphan (run live against a planted orphan F10).
- **goals** (`c75ad07`) — only the `**Serves**`-presence branch cut; slug resolution in both the
  Serves line and the binding cells still fails on a renamed slug (planted live: `owner-preferences-root`
  → `owner-preferences-rooot`, `cc-hook-output-10k-truncation` → `…X`, both FAIL).
- **playbooks** (`57cbc04`) — only the per-block `cites>0` assertion cut; 122 → 96 assertions is
  exactly the 26 blocks (re-derived by running the parent script against the live tree: 122).
- **integrity** (`5319d9a`) — only `check_verified_as_of` cut. The "index-integral" challenge is
  **verified true**: the parent script (`5319d9a^`) contains no walk over the findings records —
  every path it opens comes from a row's own citation — so nothing was cut for it and the header
  correction is the right disposal.

**Every kept rule fires on a planted live-tree defect; every retired rule now passes.** Planted
against a copy of the real tree (not fixtures): unresolvable `derives-from` target, a target that
is a retired row, a stripped `derives-from` field, a duplicate id, a missing GOAL-BINDINGS table,
a missing playbook block, a mistyped playbook slug, a stripped `manual-only` marker, a citation to
a non-existent record, an absent probe id, an out-of-vocabulary verdict, a stray `|` — all FAIL.
Forward reference, cycle, second root, foundation-from-non-foundation, orphan foundation, missing
Serves line, a block with every citation stripped, blank `verified-as-of` — all PASS.

**TDD / RED evidence: reconstructed, not taken on trust.** Running each new test harness against
its own parent-commit script reproduces exactly the claimed red and nothing more —
derivations 9 `expected to pass` failures, goals 1, playbooks 3, integrity 1 (14 flipped fixtures
total). Every flipped fixture is a live assertion, so a silent re-introduction turns it red.

**M3: every retired rule is quoted verbatim.** Diffed the quotes against the parent text —
derivations rules 2/4/5/6 and the acyclicity sentence, the goals FAIL string, the playbook FAIL
string, and `"verified-as-of is present and well-formed (non-empty, no stray `|`)"` all match
byte-for-byte. The prose sweep's two supersession quotes likewise
(`"scripts/check-goal-citations.sh` fails the build on the latter"`, `"and
`scripts/check-register-derivations.sh` enforces it"`).

**Sweep: no stale "enforced by" prose found** in the register (both copies), `goals/GOALS.md`, the
two playbooks, `scripts/README.md` (measured: it carries no row for any of the four — its table is
the eight consumer-runnable guards), the runner header, `harness-register.md`,
`runbooks/re-probe-the-harness.md`, `INSTALL.md` or the architecture doc. Re-inlining and the
manifest are consistent (`check-inlined-copies.sh` 46/46, `check-alignment-node.sh` 82 claims, the
register's new sha256 in `ALIGNMENT.md`). Full suite green. Dates match `date '+%F'` = 2026-08-23
and `git log --date=iso-strict`.

**One not-verified line can be closed.** "The register's own conformance to the now-unenforced
placement rule" — running the *parent* guard against today's register exits 0 (`248 rows,
12 foundations, 439 edges — a DAG in file order`), so the register still satisfies all four retired
conventions, and the retired guard is itself a cheap re-runnable instrument for the audit.

### Findings — none blocking

1. **A citation sitting in a retired row is no longer resolved by anything, and the guard's own
   success line overclaims** (`scripts/check-register-derivations.sh:104`, and the strings at
   `:2` and `:120`). Retiring rule 2 made retired rows skip as *sources*, so a retired row carrying
   `| T99, NOPE |` passes silently (planted live: exit 0; the parent guard caught it). The header's
   rule 3 is worded accurately ("every target **of a live row** resolves"), but line 2's one-line
   purpose and line 120's `ok` line both say "every citation resolves to a live row", which is now
   false of that one case — a self-claim P1's second clause covers. The acyclicity residual was
   named in the header; this one was not. Today's register has no such row (all five retired rows
   carry `—`), so it is a wording fix plus a named residual, not a defect in the tree.
2. **The V5-keep argument is not quite symmetric, and the task doc already offers it to the owner.**
   "A missing block makes another check vacuous, a missing `**Serves**` line only leaves a goal
   unstated" — but a goal with no Serves line also makes the slug-resolution rule vacuous *for that
   goal*, in the same shape. The accepted card governs the Serves rule either way, and the Outcome
   flags both keeps as a two-line cut if the owner reads the cards wider; recording the asymmetry
   so the ratification is made on it, not around it. (R5: considered, not blocking — the owner's
   card is the authority and the agent disclosed the open question.)
3. **Nit — `scripts/check-hooks.sh:20` still says "index-integral"**, the framing `5319d9a`
   corrected in the integrity script's own header (`check-register-integrity.sh:43`) and whose
   output line now reads "resolve to the record they cite". No false enforcement claim, just a
   term the correction left behind in the runner.
4. **Out of scope, for the main agent, not this task:**
   `docs/design/2026-08-23-review-operations-currency.md:42` claims "`check-register-integrity.sh`
   checks the cell is *well-formed*, not *current*" — written at 11:50 by the parallel review bench,
   35 seconds after `5319d9a` retired exactly that rule. Task 94's brief scoped the sweep to the
   register / goals / playbooks, so this is a cross-workstream stale claim to fix where it lives.
   Adjacent and softer: `goals/GOALS.md:91` ("every goal binding inherits currency-checking for
   free") names no script, so it is not a false enforcement claim, but the currency half of it is
   now judged rather than gated.

**Not re-verified:** the suite's greenness at each intermediate commit (HEAD verified; the
review-bench commits interleave, so the intermediate state is not cleanly reproducible), and
anything outside this repo depending on a retired rule's exit code.

## Main-agent ratification (2026-08-23)

Ratified after the round-1 APPROVED (`afc968d`). The owner's four accepted splits are executed exactly; the agent's two challenges (rule 2 is convention; "index-integral" never existed in code) both verified by the reviewer against the parent commits. The two V5 completeness rules and the table-presence check stay kept — the reviewer's asymmetry point (a missing `**Serves**` line also makes resolution vacuous for that goal) is recorded on the board as an owner call, not decided here. The reviewer's three wording findings were fixed by the main agent (`1183434`, then `d119551` after the first edit broke the awk string — the suite was not green between the two, one commit apart; committing before the suite result was read is the orchestrator's error, noted). Closed to DONE.
