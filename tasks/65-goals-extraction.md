# Task 65 — Goals extraction: `goals/GOALS.md` (T-2)

## Brief

- **Orient** — Spec: architecture draft rev 7 `docs/design/2026-08-20-multiharness-architecture.md` **§2** (goals = a new layer in the traceability spine: register opinion → goal → install step → verify step → alignment status; the ~11-row seed inventory with per-harness bindings; the §2 citation rule — bindings cite **harness-register slugs** wherever one exists, raw probe ids only slug-less with a second-consumer minting trigger; provisional grades per §7) and §6.5's G-row updates (G1/G6/G9 after the inlining rulings). Paths after task 63: register + analysis registers under `methodology/docs/`. Precondition: task 63 landed (paths final); task 64 may run in parallel (disjoint surface).
- **Specify** — Author `goals/GOALS.md`: harness-free goal rows (slug, statement, the register rows it serves, **why**), each with a per-harness binding table (Claude Code / Codex / Grok) whose cells carry binding grade (`verified` / `provisional` / `degraded` / `unbound`) and cite harness-register slugs (or model-register slugs, or a findings-record probe id where no slug exists — then add a TODO-mint note); Grok cells cite the provisional rows honestly; **the CC project-form cells are `provisional` until task 64's live-render record lands (C12)** — say so per cell, never upgrade from the plugin-form evidence. Only delivery-mechanics opinions decompose into goals; pure-opinion rows travel in the role prompts unchanged — the inventory must state, for every harness-pinned/model-pinned register row, whether it decomposed or was ruled out and why. Add the register's pointer paragraph to the goals layer (one idea, one home — the register cites, never forks). Extend `scripts/check-register-integrity.sh` (or a sibling, TDD) to verify goal-binding citations resolve to existing register slugs — red fixture first. Success: every goal cites real slugs; checker green; `check-hooks.sh` green; Outcome inventory of decomposed vs ruled-out rows.
- **Why** — Goals are what the runbook and playbooks cite; a playbook step with no goal is superfluous or the goals are stale (PD5 applied to the framework itself) — and the slug-citation rule is what keeps every binding currency-checked rather than silently rotting.
- **Verified vs assumed** — Verified: §2's seed table (CTO, ratified); analysis registers live with integrity checking. Assumed: §2's seed inventory is complete — audit every harness-pinned/model-pinned row, don't trust the seed.
- **Not / exit** — NOT the playbooks or `INSTALL.md` (T-4b/5b/T-3 consume this); NOT new register opinions (a goal needing a missing opinion → flag for the owner); no prose forked from the register or findings. Exit: committed with **explicit pathspecs**, checkers green, Outcome recorded. CR review follows (the reviewer checks loss/fork/citation discipline).

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — blocked on task 63; pathspec commits; C12 provisional discipline
- **Established facts** — rev 7 §2 is the spec; 36 harness/model-register rows exist with per-fact dates
- **Pending goals / next step** — high-level-worker (authoring) + mid-level-engineer (checker) or one senior-engineer; then CR; T-3 + playbooks follow

## Outcome

**Landed 2026-08-21.** `goals/GOALS.md` (13 goals), the citation guard
`scripts/check-goal-citations.sh` + its guard's-guard `scripts/test-check-goal-citations.sh`
(both wired into `check-hooks.sh` and CI), and the opinion register's goals-layer pointer
paragraph. Full suite green (21 checks); the guard resolves 113 citations in the shipped doc (92 at round 1, before the guard was fixed to read wrapped Serves blocks and goal slugs — round 2).

**Inventory — harness-pinned / model-pinned rows, decomposed vs ruled out.** Decomposed (12):
O4→G10 · O6→**G12 (new)** · O13→G3+G11 · O39→G11 · O43→G8 · O44→G11 · O45→G3 · K6→G4 ·
V6→**G13 (new)** · and the three model-register rows (`haiku-no-effort-control`,
`sonnet-and-haiku-ids-live`, `per-model-context-windows-manual`) as *evidence inside* G3/G8/G11
bindings rather than goals of their own. Ruled out with why (in the doc's own inventory):
**O14** (the pinned fact is a peer CLI on the operator's machine — an environment property no
playbook step can install), **T23** (an ecosystem *venue*, re-verified on a product change not a
harness release; its doctrine is already delivered by G5/G6), plus the M-block authoring rows
(M0 as the trace target, M1/M3/M7 as authoring conventions) and the `mk-*` market-pinned block.

**Two extensions to §2's ratified seed, both citing existing opinions (no opinion minted).**
G12 `isolated-parallel-work` (O6 — the `baseRef: head` recommended-settings write is a real
install step) and G13 `outside-in-verification-surface` (V6/V1 — the verifier's escalation clause
is only honest if the per-harness binding is stated). Flagged for the owner in the doc.

**Decisions the next agent must honour.**
1. **Citation shape is enforced, not conventional.** A goal's `**Serves (opinion register):**`
   line cites opinion-register slugs; a binding's *evidence column* cites harness/model-register
   slugs, or a raw record id via the doc's own `RECORD-SHORTHANDS` table **plus a `TODO-mint`
   note**. Prose belongs in the binding column — the evidence column is citations only, which is
   what lets the guard parse it without tripping on backticked code.
2. **Grades are §3/§7's four, and only `unbound` may cite nothing.** Any other grade with an
   empty evidence cell fails the build.
3. **A binding table must carry all three harnesses** — an omitted row reads as
   "not applicable"; `unbound` is the honest answer (V5).
4. **CC project-form cells stay `provisional`** (C12) until a live-render *record* lands. Task
   64's cutover commit (`b65fa1f`) landed the install but **no findings record**, so nothing was
   upgraded. Exception, stated in the doc: G3's CC cell grades `verified` because probe 10 wrote
   project-resident `.claude/agents/` defs — direct project-form evidence, not a plugin-form
   inheritance. C12 understates this in one direction; its commands/def-directed-reads half
   stands and G6 is graded on it.
5. **TODO-mint queue is a proposal, never a mint** — new register rows are semantic-lane,
   ratified (architecture §2a). Fifteen entries, the multiply-cited Codex/Grok facts first.

**Knock-on taken deliberately:** editing `methodology/docs/opinion-register.md` (the pointer
paragraph) drifts this repo's own inlined copy — §8-C11's dev loop, now enforced by task 64's
`check-inlined-copies.sh`. Rather than re-running `inline-methodology.sh` (which re-stamps all 46
copies with a dirty-SHA banner, task 64's surface), only
`.claude/opinionate/docs/opinion-register.md` was re-copied, keeping its committed banner line.

**Not verified:** no playbook consumes these goals yet (T-4b/T-5b/T-6 are the first readers); the
`goals/` doc is reachable from the graph only via the register's pointer — a root `CLAUDE.md`
link belongs to T-8's corpus sync.

## Review — code-reviewer, round 1 (2026-08-21): **REWORK**

Reviewed commit `f532006` on both axes. The goals doc itself is sound and unusually honest; the
**guard shipped with it checks only 73% of the surface it claims to check**, and that is the
blocking issue.

### Blocking

1. **`check-goal-citations.sh` parses only the FIRST physical line of each
   `**Serves (opinion register):**` block.** Eight of the shipped doc's thirty opinion-slug
   citations sit on wrapped continuation lines and are never checked. Measured: substituting
   `bogus-first-line` on a marker line (G3) goes red; substituting `bogus-continuation` for
   `principle-complete-brief` (G1, continuation line) leaves the guard green, still reporting
   "92 citations". Unchecked: `principle-complete-brief`, `delegate-by-default`,
   `hook-only-install-hygiene` (G1) · `orient-before-acting` (G4) ·
   `principles-live-in-multiple-homes`, `owner-preferences-root` (G9) ·
   `steer-resume-vs-fresh-spawn` (G10) · `model-effort-ladder` (G11). **All eight resolve
   today** — the doc is correct, the guard is not. This is the load-bearing direction of the
   whole layer ("a goal tracing to no register slug is a new opinion smuggled in"), now asserted
   in the commit message, in GOALS.md, and — canonically — in the opinion register's own new
   pointer paragraph, which tells every reader the checker fails the build on it.
   **Fix:** accumulate the Serves block to the next blank line, and add a wrapped-Serves fixture
   to `test-check-goal-citations.sh` — all ten existing fixtures use a single-line Serves, which
   is precisely why nothing caught this.

### Should-fix (not blocking)

2. **The §2 hard rule has two halves; the guard checks one.** It rejects a raw probe id with no
   `TODO-mint` note, but accepts a raw probe id *even where a slug already covers the fact* —
   swapping `cc-hook-output-10k-truncation` for `cc#07-hook-output-10k-cap` (TODO-mint) stays
   green. Audited all 23 shipped raw ids against both registers' citation columns: **none is
   slug-covered**, so this is guard coverage, not a doc defect. ~8 lines to close.
3. **Three `verified` cells carry a `manual-only` citation** beside their confirmed ones — G3 CC
   (`haiku-no-effort-control`), G7 CC (`cc-fanout-notification-bubbling-manual`), G10 CC
   (`cc-sendmessage-queued-to-running-agent-lost-manual`). The treatment is *consistent* (G12 is
   `provisional` precisely because its manual row IS the mechanism, whereas these three are
   caveats), but nothing marks which citation is load-bearing, and §7 rule 2 forbids a playbook
   step's `provenance:` line from resting on a `manual-only` verdict. A playbook author pulling a
   `verified` cell's citations forward wholesale would violate it. Mark caveat citations.
4. **Slug collisions across layers:** goal `G7 audit-fan-out` vs opinion `O36 audit-fan-out`;
   goal `G8 context-pressure-advisory` vs opinion `O43 context-pressure-advisory`. Playbooks cite
   both layers by slug; a bare citation is ambiguous. Prefix goal slugs, or make `G<n>` mandatory.
5. **Narration nit:** commit message and Outcome say "20 checks"; `check-hooks.sh` runs **21**
   (19 before, +2).

### Verified clean

- **(a) goals, not opinions.** Spot-checked G1/G3/G4/G9/G13 Serves lines against their register
  rows: each goal is the delivery *objective*, not a restatement. M6's parenthetical "(restated:
  installs are project-resident and reconciled)" matches the register's own current M6 text
  (restated 2026-08-20 per the rev-5/7 rulings) — an echo, not an unflagged amendment.
- **(b) inventory.** The register carries exactly 11 `harness-pinned` rows: 9 decomposed +
  O14/T23 ruled out = 11, complete. All 3 model-register rows accounted for as in-binding
  evidence. Both rulings-out are sound (O14's pinned fact is a per-machine environment property
  no install step can satisfy; T23's is an ecosystem venue whose doctrine already rides G5/G6).
  Reverse trace complete too: all 23 distinct Serves slugs appear in one of the three inventory
  tables. G12/G13 cite existing opinions (O6; V6/V1) — **no opinion minted**, both flagged.
- **(c) grading.** G3's stated exception verified at the source:
  `scripts/probes/claude-code/probes/10-agent-frontmatter-model-and-effort.sh` writes
  `$proj/.claude/agents/*.md` and both defs spawn and resolve frontmatter — genuine project-form
  evidence, not a plugin-form inheritance. The corollary honesty holds: G1 correctly notes its
  settings arrived via `--settings`, not a project-resident `.claude/settings.json`. G6 (the pair
  C12 names) stays `provisional` citing plugin-form rows explicitly un-upgraded. **No cell
  upgraded from plugin-form evidence.** The §7-rule-2 → `provisional` mapping is faithful: rule 2
  admits only committed-record `confirmed`/`diverged`, so `manual-only`/`inconclusive` landing at
  `provisional` is that rule restated at the binding layer, and the doc cites rules 2–3 where it
  says so. Grok cells honest — the committed record does carry exactly three real verdicts (01
  confirmed, 02 diverged, 03 confirmed), everything else inconclusive/dev-run and graded so; G11's
  Grok `unbound` refuses a tautological verdict on a single-model account rather than inventing
  one. Every Codex raw id resolves `confirmed` except cx#07, cited only under a `degraded` cell
  that explicitly refuses to build on the lean.
- **(d) checker.** Green (92 citations). Each mutation class injected into the *real* doc goes
  red: bad opinion slug (marker line), bad harness-register slug, unmapped shorthand, probe id
  absent from record, TODO-mint stripped, invalid grade, dropped harness row, `verified` with
  empty evidence. The test suite is red-capable on all 11 fixtures, and its baseline-passes +
  real-doc-passes cases guard both failure directions.
- **(e) register pointer** describes the layer, forks no opinion text, added identically to
  source and inlined copy.
- **(f) C11.** `.claude/opinionate/docs/opinion-register.md` is byte-identical to its
  `methodology/` template modulo line 1's banner; it is the only `.claude/` path in the commit;
  `check-inlined-copies.sh` green across all 46 files.
- **Standards.** Full suite green at `f532006` in a clean archive checkout (21 checks); CI runs
  `check-hooks.sh` plus the new guard's-guard explicitly; no file outside the stated surface.

**TDD:** guard + guard's-guard landed in one commit with no separate RED commit — this repo's
convention for its other guards. Judged by reading: the ten failure fixtures are spec-shaped
(mutate a valid fixture, assert non-zero exit), not back-fitted, and each class was independently
confirmed red against the real doc. The one place the fixtures are unrepresentative is the
single-line Serves block — which is finding 1.

**Not verified:** did not re-run the probe suites (no live harness calls); did not assess whether
task 64's now-landed `cc-project-*` rows would upgrade the CC `provisional` cells — that is task
64's promotion path, correctly out of scope here.

### Round 2 (2026-08-21) — REWORK addressed, commit `0b1ac96`

Blocking item and all four ruled-in should-fixes closed. Guard grew from 10 fixtures to 21, and
from 92 to 113 checked citations on the shipped doc.

1. **BLOCKING — wrapped `Serves` blocks.** The guard read only the marker line, so 8 of 30
   opinion citations were unchecked. It now accumulates from the marker line to the next blank
   line (which is where the block ends — the binding table below is always blank-separated, and
   its backticked prose must not be read as slugs). Two fixtures added red-first: a bogus slug on
   a continuation line (was green, now flagged) and a wrapped block whose slugs all resolve
   (guards against the accumulator swallowing the table). Verified against the reviewer's exact
   reproduction: `principle-complete-brief` → `bogus-continuation` on G1's continuation line now
   fails. All 8 previously-unchecked slugs resolve — the doc was correct, the guard was not.
2. **§2's second half.** A raw probe id naming a fact some register row already cites now fails,
   whatever note sits beside it. The guard builds a `file#frag → slug` map from both analysis
   registers' citation columns; the reviewer's case (`cc-hook-output-10k-truncation` →
   `cc#07-hook-output-10k-cap` with a TODO-mint note) is caught. None of the 23 shipped raw ids
   is slug-covered, so no doc change was needed.
3. **Load-bearing vs caveat — enforced, not just documented.** In a `verified` cell every
   citation reads as provenance unless marked `(caveat)`; a below-record verdict must carry the
   marker, and a `verified` cell must keep at least one unmarked citation. Verdicts are read
   from the register row for a slug and from the record's own `### <id>` / `- **verdict:**`
   section for a raw id — deliberately, a run-notes table row has no such section, so a
   `[DEV-RUN]` "confirmed" can never be read as record grade. Marked in the doc: G3, G7, G10
   Claude Code (`haiku-no-effort-control`, `cc-fanout-notification-bubbling-manual`,
   `cc-sendmessage-queued-to-running-agent-lost-manual`). Convention stated in the reading rules.
4. **Goal slugs are citable IDs.** Collision check added red-first — it flagged exactly the two
   the reviewer named on the live tree before the rename. `G7 audit-fan-out` →
   **`audit-runs-off-main-context`**, `G8 context-pressure-advisory` →
   **`occupancy-surfaces-at-bands`**: a goal slug names the *objective*, never the opinion it
   serves. The guard also rejects a repeated goal slug and a heading with no slug, and checks
   goal slugs against all three registers (playbooks cite all three layers by slug). Convention
   minted before any playbook cites a goal (O22).
5. **"20 checks" → 21** in the Outcome above (the commit message is history, left alone).

**Constraint honoured, and one near-miss worth recording:** `scripts/check-hooks.sh` and
`.github/workflows/hook-output-limits.yml` both show working-tree diffs right now, but those
diffs are **task 66's** (their `check-no-plugin-prefixed-agent-names.sh` line) — my lines landed
at `f532006`. Neither file is in this round's pathspec. For the same reason the live suite is red
on three checks (`check-inlined-copies`, its guard's-guard, and task 66's new check) — task 66 is
mid-sweep with `methodology/OPINIONATE_MAIN_AGENT.md` edited and `.claude/` not yet re-inlined.
Green was therefore verified on a **clean clone of HEAD + only this round's files**: exit 0, 21
checks, 113 citations.

### Code-reviewer round 2 (2026-08-21) — **APPROVED**

Reviewed `0b1ac96` + `c13f152` from a clean archive checkout of `c13f152` (the live tree is
mid-sweep for task 66). Every round-1 finding independently re-tested, not taken on the author's
word (R3). Round 2 touched exactly four files, none of them task 66's surfaces.

**Blocking finding closed, verified by re-running the round-1 reproduction.** All eight
previously-unchecked continuation-line slugs were mutated one at a time; all eight now go red,
with the right message (`Serves block cites 'X', which is not an opinion-register slug`). The
accumulator's twin risk — swallowing the binding table's backticked prose — is guarded by
fixture 13 and by the shipped doc staying green.

**The blank-line terminator is not a hole.** Tested both degenerate layouts: a Serves block with
the blank line removed before its table produces 12 loud FAILs (the table's backticked code reads
as bogus slugs), and one removed before the next `### G` heading likewise fails. Crucially, a
bogus slug hidden on a continuation line is **still caught** with the terminator absent. The
assumption fails closed in both directions, which is the correct direction for a guard.

**Should-fixes 2–5 closed.** (2) The slug-covered raw-id mutation
(`cc-hook-output-10k-truncation` → `cc#07-hook-output-10k-cap` + TODO-mint) now fails, naming the
covering slug. The `file#frag → slug` map is **not vacuous** — it resolves 39 entries covering all
36 harness rows + 3 model rows, so both column heuristics land correctly. (3) Stripping
`(caveat)` from a marked cell fails with the §7-rule-2 message; the load-bearing floor is
enforced separately. (4) Renaming G7 back to `audit-fan-out` fails on collision; all 13 goal
slugs check clean against all three registers, so the check cannot misfire on the shipped doc.
(5) 21 checks, corrected.

**The new fixtures are red-first-capable, not back-fitted** — the strongest available proxy run
directly: the round-2 test file against the **round-1 checker** fails all seven new failure
fixtures (12, 14, 15, 17, 19, 20, 21) and passes the three new pass-fixtures. Those three (13,
16, 18) are the anti-over-reach half of the spec, and fixture 18's rationale is the load-bearing
design call — raw ids must be *able* to be load-bearing, or every verified Codex/Grok cell in the
shipped doc would fail.

**Consensus audit — attacked the caveat convention as a possible grade-laundering channel, and
it holds.** All three marked citations are caveats in the *safe* direction: G7's bubbling row and
G10's lost-steer row each make the binding **more** conservative (foreground batch; confirm
receipt), so if the manual-only observation were wrong the binding would merely be
over-cautious, never over-claimed; G3's `haiku-no-effort-control` is a per-rung hazard, not the
mechanism. No grade moved and no citation was removed in round 2 — the doc diff is additive
(two convention paragraphs, three markers, two renames), so nothing was weakened to make a new
check pass. `diverged` counting as load-bearing is faithful to §7 rule 1.

**Non-blocking notes, none requiring action here.**
- `docs/design/2026-08-20-multiharness-architecture.md` §2's seed table still names
  `G7 audit-fan-out` / `G8 context-pressure-advisory`. Nothing breaks (the draft cites goals by
  G-number), but the slug names there are now stale — for whoever next touches the draft (T-3),
  outside this task's remit.
- `register_citations()`'s column choice keys off each row's `NF`, though its comment says it
  keys off the header. A claim cell containing a literal `|` would shift `NF` and silently drop
  that row from the covering map (fail-open for that row). All 39 map correctly today; cheap
  hardening if the register format ever loosens.
- The covering-slug map matches exact `file#frag`, so a fact re-probed into a new record under a
  new id would not be recognised as slug-covered. Inherent to the heuristic, worth knowing.
- One inserted GOALS.md line runs to 125 columns against the doc's 100-column wrap (cosmetic).

**Not verified:** did not run the probe suites or make any live harness call; did not re-review
round 1's clean findings (inventory completeness, grading discipline, C11 copy, register
pointer) — unchanged by this round's diff; did not assess whether task 64's landed `cc-project-*`
rows would now upgrade the CC `provisional` cells, which is task 64's promotion path; judged the
suite from a clean archive checkout only, since the live tree is red on three unrelated checks
while task 66 is mid-sweep.
