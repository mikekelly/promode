# Task 68 — upgrade the Claude Code binding cells in `goals/GOALS.md` on task 64's project-form evidence

## Brief
- **Orient** — `goals/GOALS.md` (reading rules, RECORD-SHORTHANDS, the `(caveat)` convention, the per-goal binding tables; the CC cells held `provisional` because the evidence was plugin-form — G1/G5/G6/G8/G9 were named, check all thirteen); `methodology/docs/harness-register.md` rows landed by task 64 — `cc-project-*` (five rows, probes 21–24, all `confirmed`) — and the record `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`; `docs/design/2026-08-20-multiharness-architecture.md` §7 rule 2 (what `verified` requires) and C12; `scripts/check-goal-citations.sh` (must stay green — it rejects a raw probe id where a slug covers the fact, and a `verified` cell resting on a `manual-only` citation without `(caveat)`).
- **Specify** — one pass over every CC cell: where a `cc-project-*` row now evidences the project-resident mechanism the cell binds, upgrade the grade to `verified` and cite the row (slug, not raw id); where the new rows do *not* cover the cell's mechanism, leave the grade and say in the cell's note why not (which fact is still plugin-form or manual-only). Add one dated line to the doc's change log / inventory naming the upgrade and its evidence. Acceptance: `scripts/check-goal-citations.sh` green; `scripts/check-hooks.sh` green; every changed cell cites a row whose `observed:` text actually covers the mechanism named in the goal (quote the covering clause in your Outcome per cell — this is the check the reviewer will redo).
- **Why** — the goals layer is the middle of the traceability spine; a cell graded below its evidence understates what the CC binding can claim (the README's harness table and the playbooks read from here), and a cell graded above it is the laundering this layer exists to prevent. Task 64 earned the upgrade; the judgement per cell is whether the row's *observed* fact is the goal's mechanism, not a neighbour of it.
- **Verified vs assumed** — *Verified:* probes 21–24 confirmed on 2.1.237 (record + rows, reviewer-approved `c61eaf7`). *Assumed:* none of the thirteen CC cells binds a mechanism that needs a Stop-hook or context-monitor probe in project form — check `cc-stop-*` rows' form before upgrading G8's kin.
- **Not / exit** — touch only `goals/GOALS.md` (and nothing under `methodology/`, `.claude/`, registers, records). Pathspec commit. Another agent is building `INSTALL.md` + `docs/opinionate/ALIGNMENT.md` + `scripts/check-alignment-node.sh` — not yours. Kill any background process before reporting. Exit: acceptance met, Outcome recorded with the per-cell evidence quotes.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — guard-green; slug not raw id; `(caveat)` rule
- **Established facts** — five `cc-project-*` rows, all confirmed; 13 goals
- **Pending goals / next step** — per-cell pass → Outcome

## Outcome
**Done 2026-08-21.** One pass over all thirteen Claude Code cells in `goals/GOALS.md`. Three
upgraded to `verified` on task 64's `cc-project-*` rows, four left below `verified` with the
reason now stated in the cell, six already `verified` on mechanisms that never depended on the
carrier form (G2, G3, G4, G7, G10, G11 — untouched). Scope amendment mid-task (task 67 landed
`57e34a1`): the three upgrades are mirrored in `docs/opinionate/ALIGNMENT.md`'s goal rows with a
dated log entry, since `check-alignment-node.sh` fails on a grade that differs from GOALS.md.

**Per-cell, with the covering `observed:` clause quoted (the reviewer's re-check):**

| cell | before → after | covering row + quoted clause, or reason left as-is |
|---|---|---|
| G1 `main-brief-delivery` | provisional → **verified** | `cc-project-resident-binding-delivers` — "a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all 6 brief chunk(s) as SessionStart hook output (longest 9758 chars, under the 10k cap) … with exactly the 7 hook(s) .claude/settings.json registers and no others". The cell's mechanism is the project-resident `SessionStart` hook emitting the brief in registered chunks; the clause is that mechanism, in that form, including the isolation control |
| G2 `register-availability` | verified (unchanged) | mechanism is the root `CLAUDE.md` `@`-import, not a `.claude/` carrier — no `cc-project-*` row bears on it, and none was needed |
| G3 `pre-baked-tier-ladder` | verified (unchanged) | already graded on project-form evidence (the frontmatter probe wrote `.claude/agents/`) |
| G4 `knowledge-graph-root-loads` | verified (unchanged) | orientation-file loading, not a carrier-form question |
| G5 `subagent-methodology-delivery` | provisional → **verified** | `cc-project-resident-binding-delivers` — "made all 19 agent definition(s) dispatchable by name" (the roster-scale render the cell was explicitly waiting on). Two hazards added, both `confirmed`: `cc-project-agent-names-unnamespaced` — "Project .claude/agents/ defs are exposed for dispatch under their bare frontmatter name, in one flat list with the harness's own built-ins — no project namespace prefix"; `cc-project-agent-name-colon-not-exposed` — "did NOT expose the colon-named def under any name — the colon in a project def's name: makes it undispatchable" |
| G6 `non-voluntary-capability-surfaces` | provisional → **verified** | `cc-project-command-namespace-from-path` — "the nested fixture was exposed as 'probens:nested24' and the flat one as plain 'flat24' with no prefix — a project command's namespace comes from its directory"; `cc-project-def-directed-relative-read` — "a project-resident .claude/agents/ def directed a read of `.claude/opinionate/docs/probe-routed-doc.md` and the subagent echoed the sentinel that exists only inside that file". Those are the cell's two halves. The retired `cc-plugin-root-expands-in-agent-def` citation was dropped (its own register row says it is no longer load-bearing, and the project row is its named replacement); `cc-plugin-commands-args-and-root` stays cited as the `$ARGUMENTS` residual (plugin-form; `/opinionate:audit` does use `$ARGUMENTS`), `cc-commands-model-invocable-manual` now carries `(caveat)` |
| G7 `audit-runs-off-main-context` | verified (unchanged) | nested fan-out, not a carrier-form question |
| G8 `occupancy-surfaces-at-bands` | provisional (unchanged) | **carrier half discharged, tail not.** `cc-project-resident-binding-delivers` added for the carrier — "with exactly the 7 hook(s) .claude/settings.json registers and no others" (this repo's settings register 6 `SessionStart:startup` + 1 `Stop`). Still provisional because the band arithmetic and debounce tail — `cc-stop-injection-attachment-type-manual`, `cc-compact-boundary-entry-manual`, `cc-genuine-prompt-discriminator-manual`, `per-model-context-windows-manual` — is `manual-only`/docs-read, which §7 rule 2 puts below `verified`, and no `cc-project-*` row touches it |
| G9 `install-hygiene-and-trust` | provisional (unchanged) | **partial coverage.** `cc-project-resident-binding-delivers` added for the repo-scoping half — "a real session loaded this repository's project-resident .claude/ binding — no plugin involved". Held down by the two things the record does not touch: the trust act still cites only `cc-enable#19-settings-declared-plugin-enablement` (retired plugin-enablement form, no `cc-project-*` replacement), and idempotence is unmeasured on any form |
| G10 `background-delegation-protocol` | verified (unchanged) | dispatch defaults, not a carrier-form question |
| G11 `frontier-tier-routing` | verified (unchanged) | model resolution, not a carrier-form question |
| G12 `isolated-parallel-work` | provisional (unchanged) | no `cc-project-*` row bears on worktree isolation — a dispatch-time feature; `cc-worktree-baseref-head-manual` stays `manual-only`. Reason now in the cell |
| G13 `outside-in-verification-surface` | provisional (unchanged) | no `cc-project-*` row bears on skill bundling — a harness-provisioning question; `cc-verify-skill-bundling-inconclusive` stays `inconclusive`. Reason now in the cell |

**Also changed in `goals/GOALS.md`, for coherence:** standing reading rule 1 carries the dated
line naming the three upgrades and their evidence (the doc has no separate change log); the
caveat-marker count "Three cells … G3, G7 and G10" → "Four … G3, G6, G7 and G10"; "Flagged for
the owner" item 2 restated — §8-C12 now survives only where no `cc-project-*` row reaches.

**Decisions the next agent must honour:** (a) a carrier-form record discharges only carrier-form
provisionality — G8/G12/G13 are held by facts that no re-render can move, so a future project-form
probe is not a reason to revisit them; (b) G6's `verified` covers commands being *reached* under
their cited names, not argument expansion at execution — that residual is named in the cell and
must survive any rewrite of it.

**Guards:** `scripts/check-goal-citations.sh` green (120 citations), `scripts/check-hooks.sh`
green, `scripts/check-alignment-node.sh` green (73 claims).

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Re-derived from the primary sources (register rows, the 2026-08-21 record's `observed:` clauses,
probe scripts), not from the Outcome table. Reviewed from a clean clone at `9e7d972`; all three
guards re-run green there (`check-goal-citations` 120 citations · `check-alignment-node` 73 claims
· `check-hooks`).

**Sound, re-derived independently:** G1 and G5 upgrades (probe 21's clause *is* each cell's named
mechanism; G5's `cc-frontmatter-model-and-effort-live` confirmed project-form — probe 10 writes
`$proj/.claude/agents/`). The four held cells are correctly held, and **none is an under-grade**:
G8's tail (band arithmetic, per-model window) is load-bearing to the objective, not a hazard, so
it cannot ride a `(caveat)`; G9's trust half has no `cc-project-*` replacement; no row bears on
G12's worktree setting or G13's skill bundling. G8's new carrier sentence is accurate — the `Stop`
hook is among the 7 that fired. The `cc-plugin-root-expands-in-agent-def` drop is right (its own
row says no longer load-bearing; `cc-project-def-directed-relative-read` is its named
replacement). The `(caveat)` on `cc-commands-model-invocable-manual` is the right direction and
G6 keeps unmarked citations, so the one-unmarked rule holds. Caveat count "Four … G3, G6, G7 and
G10" checked: exactly four markers, in exactly those cells.

**1. G6's cell states things that are not true (blocking).** The command half is measured in the
shipped form for *exposure/namespacing only* (probe 24: "the nested fixture was exposed as
'probens:nested24'"); command **execution** — and `$ARGUMENTS` expansion with it — is measured
only in plugin form, which reading rule 1 forbids transferring. Five specifics:
(a) "both halves are now measured in the shipped form" overstates the command half;
(b) "neither load-bearing here" is false — `$ARGUMENTS` is live in the shipped
`.claude/commands/opinionate/audit.md`; the Outcome's own aside says so and the cell says the
opposite (P1);
(c) `cc-plugin-commands-args-and-root` is left **unmarked**, which by this doc's own rule means
load-bearing provenance a playbook step may cite — contradicting the same sentence;
(d) that row carries *verbatim* the currency note ("no longer load-bearing for opinionate") for
which its twin `cc-plugin-root-expands-in-agent-def` was dropped — the same rule applied two ways
in one cell;
(e) it contradicts this commit's own reading-rule-1 sentence, "§8-C12 is discharged for exactly
the four legs the record covers", whose fourth leg is command *namespacing*.
Fix the prose and the marking, then re-state the grade honestly (it may well survive on
namespacing + def-directed reads — say why). The "Flagged for the owner" restatement inherits the
same overstatement and needs the same pass.

**2. `ALIGNMENT.md` honesty note 3 now describes no row that exists (blocking).** "G8, G9, G12 and
G13 read that way today" — none does. Per `alignment-node.md` the `install` axis is *this
project's* state, not a rung above `binding`: G8/G12 are `installed-unverified` (nothing exercised
them here, so the note's own gloss — "less evidenced upstream than this tree's copy of it is here"
— is false), G9 is `blocked-user-step` (not installed), and G13 is `blocked-provisional`, which is
the install blocked *because* the binding is provisional — the coupling opposite to the note's
pattern. After this change **no** row is binding-below-install; say that. Same block: the log
entry's "none of them a carrier-form question" is false for G8 and G9 — both cells say the carrier
half *was* the question and is now discharged. Decision (a) in the Outcome words this correctly
("held by facts that no re-render can move"); the node should too.

**3. `INSTALL.md` line 73 is now false and was not checked (blocking — record it, need not fix
here).** "of 13 goals: 6 `verified`, 7 `provisional`" is 9/4 after this commit. Its stale-summary
disclaimer does not save it: the summary is dated **2026-08-21**, the same day as the change, so a
reader cannot tell which side is newer. `INSTALL.md` is being rewritten in the working tree by the
69/70 lane and that diff does not touch line 73 — hand it over explicitly rather than leaving it.

**Considered, not blocking (R5):** G1's cell says §8-C12's carrier caveat is "discharged for this
cell", but probe 21's `[ISOLATION CONTROL]` is a *config-scope* control (no outside settings
leaked — the script's own comment), not a subagent-isolation control; no subagent ran in that
session. G1's grade stands because the cell retains `cc-brief-gating-not-on-agent-id` for the
gating fact and does not claim a re-measurement. Adjacent, pre-existing, **not** this commit's:
the record's C12 paragraph reads probe 21's hook count as corroborating *subagent* isolation, and
`README.md`'s harness table still cites that record as "2 confirmed" where it now carries 4
(probes 23–24 added in review round 2). Both belong to the task 64 lane.

**Not verified:** did not re-run the probe suite or any live session — probe verdicts are taken
from the committed record (R2). Did not audit the six already-`verified` cells or the Codex/Grok
rows (out of scope). Guard runs were in a clean clone of `9e7d972`, not the working tree.

### Round 2 — 2026-08-21 — rework against the round-1 verdict

All three findings were false statements in prose; no grade changed, and the reviewer's
re-derivation of G1/G5 and of the four held cells stands unamended.

**1. G6's cell (P1/R3) — rewritten.** The overstatement is gone in all five places the review
named. The cell now says the upgrade rests on **two project-form legs and no more** — a command
*exposed* under its cited name, and a def-directed read resolving — and states that command
**execution**, `$ARGUMENTS` with it, is plugin-form only, that reading rule 1 forbids
transferring it, and that it is live in the shipped `.claude/commands/opinionate/audit.md`, so it
is a named open gap. `cc-plugin-commands-args-and-root` is **dropped from the evidence cell**
rather than marked: the review's point (d) is the deciding one — it carries verbatim the same
currency note ("no longer load-bearing for opinionate") for which its twin
`cc-plugin-root-expands-in-agent-def` was dropped, so keeping one and dropping the other applied
one rule two ways. Dropping it also avoids stretching `(caveat)`, which this doc defines as a
marker for a *verdict* below record grade; that row's problem is its **form**, not its verdict.
The `$ARGUMENTS` residual is therefore named in the binding prose with no citation standing as
provenance for it.
**Why the grade survives** (stated in the cell, not just here): G6's claim is that these surfaces
are *reached* rather than chosen — an exposed command is one the human can type, a def-directed
read is one the def already executes. Argument expansion is payload of an already-reached command
and fails loudly on first use, which is not the silent non-determinacy M5 exists to prevent. Two
consumers of the same overstatement were corrected to match: reading rule 1's dated line now reads
"G6 (command *exposure* + repo-relative def-directed reads — not command execution)", and
"Flagged for the owner" item 2 now lists command execution among the places §8-C12 still stands —
distinguishing it from G8/G12/G13's tails, since a probe *could* close it.

**2. `ALIGNMENT.md` honesty note 3 (V5) — rewritten to describe rows that exist.** Rebase first,
as instructed: task 67 round 2 (`2198095`) was already in history above my commit, and all of it
is kept (G3 `install: installed-unverified`, quoted `note:` values, re-stamped `audited_up_to`,
its log entry) — I added no `note:` values, so nothing new needed quoting. The note no longer
claims a binding-below-install row: it states that the two axes are not one ladder, that G1/G5/G6
were the sharpest form of that disagreement until this re-grade, that **after it no row is graded
below its install state**, and what each of the four `binding: provisional` rows actually reads —
G8/G12 `installed-unverified` (nothing exercised the carrier *here*), G9 `blocked-user-step` (not
installed; the trust act is machine-scoped), G13 `blocked-provisional` (the one genuinely coupled
row, install blocked *because* the binding is provisional). The log entry's "none of them a
carrier-form question" is replaced with decision (a)'s wording: G8's and G9's carrier halves were
the question and are discharged, but each is held by a further fact no re-render can move, while
G12 and G13 were never carrier-form questions at all.

**3. `INSTALL.md:73` — handed over, not touched.** Task 67 round 2 fixed it: the summary is now
guard-derived from `GOALS.md`, and `check-alignment-node.sh` checks 82 claims (up from 73)
including the INSTALL.md summary rows — green here against the re-graded doc, so the 9/4 split is
what it now reports.

**Guards (working tree, post-rework):** `check-goal-citations.sh` green (119 citations — one
fewer than round 1, the dropped plugin-form citation) · `check-alignment-node.sh` green (82
claims) · `check-hooks.sh` green.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed from a clean checkout of `da4a0fb`; guards re-run there independently:
`check-goal-citations` **119**, `check-alignment-node` **82 claims**, `check-hooks` green — the
counts the Outcome claims. All three round-1 findings are closed, and closed on their merits
rather than by softening the prose.

**Finding 1 (G6) — closed.** Pressed the survival argument rather than accepting it. *Drop vs
`(caveat)` vs keep-unmarked* compared head-to-head: keep-unmarked is what round 1 rejected (this
doc defines an unmarked citation as provenance a playbook step's `provenance:` line may cite,
which would rest a project-form step on plugin-form evidence — reading rule 1's exact
prohibition); `(caveat)` is defined here for a **verdict** below record grade, and
`cc-plugin-commands-args-and-root` is `confirmed`, so marking it would assert something false
about its verdict *and* silently give the marker a second, undocumented meaning no reader or
checker separates; dropping is what the twin got for the identical currency note. **Dropping is
the honest handling**, and V5 is satisfied because the gap moved into prose, which is where the
binding column belongs (the evidence column's own rule is "citations only — no prose claims"):
it is now named in the cell *and* in "Flagged for the owner" item 2 as a gap a probe could close.
Re-checked the cell clause by clause — every factual claim is measured: exposure by directory
(probe 24), `/opinionate:audit`+`/opinionate:handoff` in the session inventory (probe 21), the
def-directed read (probe 22), `$ARGUMENTS` still live in `.claude/commands/opinionate/audit.md`
(verified in the tree), the dropped row's currency note verbatim. The grade itself is defensible
under §7 rule 2 because the cell narrows the *binding* to what was measured instead of narrowing
the evidence to fit the grade — the reverse of the laundering this layer exists to catch. Two
unmarked citations remain, so the one-unmarked rule holds; four `(caveat)` cells still, count
sentence correct; the row is now cited nowhere in `GOALS.md`, matching its twin.

**Finding 2 (note 3) — closed, re-checked against the actual row values,** not against the prose:
G8 `installed-unverified`, G12 `installed-unverified`, G9 `blocked-user-step`, G13
`blocked-provisional` — each stated as it reads, and G13 correctly identified as the one genuinely
coupled row. Swept all thirteen rows for a binding-below-install case: none, so "after it, no row
is graded below its install state" is true. The log entry now carries decision (a)'s wording and
is accurate for G8/G9. Task 67 round 2 (`2198095`) survived intact — diffed `2198095..da4a0fb` on
the node: it touches note 3 and task 68's own log entry and nothing else, so G3's
`installed-unverified`, the quoted `note:` values, the re-stamped `audited_up_to` and 67's log
entry are all untouched, and the log's newest-first order is right.

**Finding 3 — closed better than asked.** Not only is `INSTALL.md:73` now 9/4: `check-alignment-node.sh`
**derives** the summary from `GOALS.md` and fails on a mismatch, with a message naming this
incident ("a dated summary nobody re-derives is a summary that lies"). A finding hardened into a
deterministic check is the outcome P7 wants; it retires the whole class, not the instance.

**Non-blocking, considered (R5):**
- "**fails loudly on first use**" is the one unmeasured claim left in the G6 cell — a prediction
  about behaviour no probe has run. The likelier shape is quieter: an unexpanded `$ARGUMENTS`
  still runs the audit and loses only the user's focus string. Not blocking, because the grade
  rests on the reach-vs-payload distinction and not on this clause, and it is offered as argument
  rather than measurement — but "fails at the point of use rather than silently" would say only
  what is defensible.
- "Flagged for the owner" item 2 still lists C12's stronghold and three never-carrier-form tails
  in one series; the distinguishing clause is present in the same sentence, so it no longer
  misleads. A one-word fix ("those three tails") would remove the residual ambiguity.
- Round 2 edited task 68's existing log entry in place rather than appending a correction. Within
  norms: "supersede, don't overwrite" protects the record of a past *act*, and the act did not
  change — only its description became accurate, in-flight.
- **Hand-off, pre-existing, not this commit's:** `methodology/docs/opinion-register.md:391` (and
  its inlined copy) still reads "The M5 delivery surfaces rest on ... `cc-plugin-commands-args-and-root`
  (probe P3 — plugin `commands/` execute as user-typed flows) ... `cc-plugin-root-expands-in-agent-def`
  (probe P5)". That is now the last surface asserting the plugin→project transfer `GOALS.md` has
  twice refused, and the register outranks the goals layer. Belongs to the T-9a knock-on list /
  task 70 corpus sync; flagging it so it is not lost.

**Not verified:** no probes or live sessions run — probe verdicts taken from the committed record
(R2). The six already-`verified` cells, the Codex/Grok rows, and task 67's own round-2 scope were
not re-audited. Guards were run in a clean clone of `da4a0fb`, not the working tree (which carries
the CTO's rev-8 draft and 67's round-3 work, neither reviewed here).
