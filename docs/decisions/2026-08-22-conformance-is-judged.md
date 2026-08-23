# Decided: conformance to the opinions is judged, not gated — F11 (2026-08-22)

A decision node (conventions: [agent-knowledge-wiki.md](../../methodology/docs/agent-knowledge-wiki.md) → decision/rejected-work capture). **Owner ruling 14**, recorded verbatim on `KANBAN_BOARD.md` §"Owner rulings" item 14 and ratified there in its strongest form ("sounds good"); minted and synced by [task 93](../../tasks/93-conformance-is-judged.md). Register rows: **F11 `conformance-is-judged`** (new foundation), **P7 `crystallise-discovery`** (narrowed), **M8 `minimum-description-length`** (effect instrument restated), and the rows this leaves standing — **M6**, **K1**, **P6**, **T26**.

## What was decided

> Conformance to the opinions — and whether they are applied appropriately for the project's harness and model — is **judged in context by a team of agents reading the repo**, never decided by a script. The split is lint versus review: a deterministic check earns a place **only for a mechanical fact with a silent failure mode an agent cannot observe** (a hook output truncated at the cap, an unregistered chunk dropped from the brief, a dispatch parameter accepted and discarded). Everything about the *opinions* — whether a def carries the ones its role needs, whether an application fits the substrate, whether a row earns its place — is **review, in the field**. Judged still means judged **on evidence** (F8).

Three consequences, all landed:

1. **F11 is a foundation**, at the end of the Foundations block, `derives-from: M0, F2, F8`. It is minted by a ruling at that altitude rather than by a family of orphaned rows — the placement rule's mint-when-rows-in-two-or-more-blocks-would-otherwise-derive-from-nothing test is *sufficient*, never necessary. The fan-out test still applies: P7 and M8 derive from it.
2. **P7 names its subject** — agents discover *facts*, and facts harden; conformance never does. Every home synced in its own voice (table below).
3. **M8's effect instrument is the audits' field findings**, not a lab ablation. The 3-arm engineer-def ablation proposed in [the MDL assessment](../audits/2026-08-21-register-mdl-assessment.md) §4 is **dropped, not deferred**.

## Why a foundation, when ruling 4 had already said it

Ruling 4 (2026-08-21, [node](2026-08-21-reference-implementations-not-compiled-defaults.md)) struck determinism as a *requirement*: "determinism is not a requirement anywhere — it is what crystallised verification looks like where a finding is replayable." True, ratified, and **scoped to the install** — it landed in M6, K1, P6 and `INSTALL.md`, all audit-side clauses.

Nothing said it at foundation altitude. P7 (`Agents discover; findings harden into maps/graphs/scripts/tests`) and root `CLAUDE.md`'s core philosophy (`discovery hardens into deterministic tests/scripts/maps`) went on stating the unscoped opposite to every agent that loads them, and the unscoped principle won every time: **19 `check-*.sh` guards**, and a proposal to settle a register question by lab ablation. The owner's ruling names the pattern directly — "I've pushed back on this several times now but the design choice doesn't seem to have been documented or carried through?"

That is the general lesson worth keeping: **a ruling absorbed only where it was argued keeps losing to the principle that states its opposite where it was not.** A scoped clause cannot beat a foundation; only a foundation can.

## What was rejected, and why

- **Keep ruling 4 scoped, and fix the recurrence case by case.** Rejected: this *was* the status quo, and the reflex recurred anyway (19 guards, the ablation). Case-by-case correction costs a review cycle each time and leaves the contradicting text — P7, `CLAUDE.md` l.10 — in every agent's context to be re-followed tomorrow. It also fails M0's own test: an opinion you have to remember to apply is not tracked, it is re-litigated.
- **Run the ablation anyway, as one-off evidence, then adopt field findings.** Rejected: the ablation is a lab standing outside the one place this register is applied, and its cost (≈15 Sonnet dispatches + 15 Opus reviews, one working session) buys a single dated verdict on four rows. The audits produce evidence on every row continuously, as a by-product of the product, and keep producing it as the register changes. The honest cost of the choice is **patience** — field evidence accrues at the rate repos get audited — which is exactly why M8's licensed-cut bar stays narrow (duplicate index entries only) rather than loosening.
- **Gate conformance with scripts — a slug-coverage grep, a byte-match on derived prose, a lint over def text.** Rejected here and already rejected by ruling 4 for the install. A gate freezes one reading of an opinion and then goes on passing while the reading rots (F2's decay, turned on the checker), and it grades the *form* it can see over the opinion it stands for: a def that name-checks every slug scores above one that carries them in calibrated prose — F6's tutorial trap with a checker behind it. It is also blind to the register's own *conv* family (convergent opinions with no shared wording, grep-invisible by construction).
- **Delete the 19 guards now.** Rejected as out of scope and wrong by its own rule: most of them watch mechanical facts F11 explicitly licenses. The triage below is a classification, and the disposal of anything in it is a separate decision.

## What F11 does NOT abolish

- **The reference-conformance gate (T26).** It scores an implemented screen against a *design reference*, not against an opinion. Its subject is a mechanical fact (these pixels differ from the pinned render at this tolerance) and its failure mode at scale is exactly what a human eye misses. F11 leaves it standing; a later reader must not cite F11 to remove it.
- **M6's crystallised install checks** ("verifies every mechanic by external evidence … crystallised into the project's own checks where the finding is replayable"). Checked against F11 and **left as found**: every subject there is a mechanical fact whose failure class is silent — the ruling-4 rationale and F11's licensing clause are the same argument.
- **K1's derived-prose clause** ("judged for opinion coverage against this register's homes column, reviewed as a diff, never gated"). Already F11-aligned; it is one of the clauses F11 lifts. Left unchanged.
- **External evidence as a requirement** (P1/O28/R3/V1). Judged means judged on evidence. F11 removes the *gate*, never the evidence.

## P7 homes — what each one now says

| Home | Change |
|---|---|
| register P7 row | Narrowed to facts; dated supersession note quoting the old statement; `derives-from` gains F11; homes column measured and corrected |
| `methodology/OPINIONATE_MAIN_AGENT.md` §principles | "Crystallise discovered *facts* into determinism" + the facts-only clause and the silent-mechanical-fact carve-out |
| `methodology/OPINIONATE_MAIN_AGENT.md` §after-action-review | The missing-feedback-loop sentence now says a discovered *fact* not yet hardened is one; a conformance finding is not, and routes at altitude |
| `methodology/agents/code-reviewer.md` (checklist, `e`) | Item narrowed to facts; conformance is what the review *is* |
| `methodology/agents/gui-driver.md` | A fact about the app hardens; a judgement about it is reported |
| `methodology/agents/auditor.md` dimension 3 | Renamed "Discovered facts are crystallised — and only facts", plus the **inverse finding**: flag a check that gates opinion conformance |
| `methodology/docs/discovery-to-determinism.md` | Quick-start item 5 and §disciplines "Always crystallise" — the subject is load-bearing; judgement stays with the agents |
| `INSTALL.md` | The crystallise bullet watches the mechanical fact the verification observed, never the conformance |
| root `CLAUDE.md` | l.10 core philosophy re-worded; the "Not deterministically enforced" clause points at F11 |
| ME / VER / EM | **Measured 2026-08-22: no P7 copy exists in any of the three.** The homes column claimed them; their determinism prose serves T12/T15, T19/T20 and T26. Removed from the live list, recorded in a dated note (M3). Whether each earns a narrowed copy is left open |

## Follow-up decision: this repo's own 19 guards

Classification only — **nothing deleted, no script changed** (task 93's exit condition). The test is F11's: does the guard watch a *mechanical fact with a silent failure mode an agent cannot observe*, or does it gate *conformance to an opinion*? A guard in the second class is a candidate for retirement into the audit's judgement; that disposal is its own decision, per guard, and several will survive it on other grounds (a guard may also be a *test* of this repo's own tooling, which F11 does not touch).

**Disposal, 2026-08-23 (task 94).** Shown the four `mixed` guards as cards — keep the mechanical half, retire the opinion-conformance half, one recommendation each — the owner: *"Follow all your recommendations"* (board §Owner rulings item 14, guard-triage addendum). All four splits executed; the fourth column below records each. No whole script was deleted, every retired rule is quoted in its script's header as a dated supersession note (M3), and **every retired rule's convention stands** — only its enforcer moved, to review and to the audit's dimension-3 inverse finding. The 14 `mechanical-silent` guards and the runner were not touched: F11 licenses them, and re-opening them would be re-deciding this table rather than acting on it.

| Guard | Class | One line | Disposed 2026-08-23 (task 94) |
|---|---|---|---|
| `check-alignment-node.sh` | mechanical-silent | The node's claims (upstream SHA, per-artifact hashes) rot with no signal; a drifted copy is a fact | untouched — mechanical-silent |
| `check-claude-md-imports.sh` | mechanical-silent | Probed: a missing/out-of-project `@`-import drops silently — the register could vanish from every agent's context | untouched — mechanical-silent |
| `check-component-frontmatter.sh` | mechanical-silent | Malformed frontmatter = a def the harness never routes, with no error | untouched — mechanical-silent |
| `check-goal-citations.sh` | **mixed** | Citation *resolution* is mechanical and silent; the rule that every goal must cite a register slug is opinion-conformance (traceability) | **split.** Kept: every resolution rule. Retired: "every goal must cite at least one slug" (the `**Serves**`-line presence check). Kept out of scope, with the reason in the header: the GOAL-BINDINGS table presence check, whose absence makes the per-harness completeness rule (V5) vacuous |
| `check-hook-agent-gating.sh` | mechanical-silent | A brief reaching a subagent produces no error, no warning, no output | untouched — mechanical-silent |
| `check-hook-chunk-boundaries.sh` | mechanical-silent | A mid-section split is invisible to every other check and the parallel merge can reassemble it garbled | untouched — mechanical-silent |
| `check-hook-chunk-registration.sh` | mechanical-silent | An unregistered chunk drops the brief's tail while every sibling guard stays green | untouched — mechanical-silent |
| `check-hook-on-harness-guard.sh` | mechanical-silent | Off-harness execution (Grok reads `.claude/settings.json` too) with no per-project opt-out | untouched — mechanical-silent |
| `check-hook-output-limits.sh` | mechanical-silent | The canonical case: over 10k, the tail is replaced by a preview with no signal | untouched — mechanical-silent |
| `check-hooks.sh` | runner | Not a guard — the one command that runs the rest | untouched — runner; its per-guard header comment for the derivations guard was re-worded, being the only one the splits made false |
| `check-inlined-copies.sh` | mechanical-silent | `.claude/` drift from `methodology/` is a byte fact; the live session silently reads the stale copy. Ruling 4 already named this repo's byte-match guard as its own crystallised verification of a *copy* realisation | untouched — mechanical-silent |
| `check-inspect-agent.sh` | mechanical-silent (tooling test) | Smoke test of a jq-heavy script whose rendering breaks silently | untouched — mechanical-silent (tooling test) |
| `check-json-valid.sh` | mechanical-silent | A stray comma breaks hook registration at inline time, invisibly | untouched — mechanical-silent |
| `check-no-plugin-prefixed-agent-names.sh` | mechanical-silent | Probed: a prefixed dispatch name the harness cannot resolve | untouched — mechanical-silent |
| `check-playbook-citations.sh` | **mixed** | Resolution and the measured-vs-`manual-only` claim are mechanical; "every block must cite" is the traceability opinion | **split.** Kept: every resolution rule and the measured-vs-`manual-only` disclosure rule. Retired: the per-block cites>0 rule. Named consequence: that rule was also what made three classification decisions observable (a GitHub `#`-ref, a shell invocation, an opinion slug are prose, not provenance) — their fixtures survive asserting the other half. Kept out of scope: per-goal block completeness (V5) |
| `check-register-derivations.sh` | **mixed** | *Corrected 2026-08-22 from a flat `opinion-conformance`, read against the script's own six rules (task 93's review).* Rules 1 and 3 are **citation resolution** — every row carries the field; every target resolves to a live, non-retired row id in this file — and a `derives-from` left pointing at a renamed or retired slug rots exactly as silently as a goal citing a renamed slug, which is what earned the three siblings above their `mixed` label. Rules 4–6 (earlier-target ordering, foundation precedence, foundation fan-out), and rule 2 with them (M0 the sole root), enforce the **placement convention over the opinions themselves** — M8's structural half, readable rather than silent, a forward reference breaking nothing at runtime. So the retirement question here is **per rule, not per guard**: dropping the guard whole would drop a dangling-citation check this table calls mechanical everywhere else | **split, per rule as the correction predicted.** Kept: rules 1 and 3 (every row carries the field; every target resolves to a live, non-retired row) plus the duplicate-id and parser-not-vacuous checks. Retired: rules 2, 4, 5, 6. Named consequence: acyclicity followed from 4+5 and is now review's too — no replacement check added. `--report` survives (it asserts nothing) |
| `check-register-integrity.sh` | **mixed** | Citation resolution and a flipped verdict are facts; "index-integral", and the currency policy behind `verified-as-of`, are the opinion | **split.** Kept: citation resolution both branches, the verdict vocabulary (the goals and playbook guards resolve load-bearing-vs-caveat off that cell), the class vocabulary, and the column-count rule — which is what still catches a stray `|`. Retired: the `verified-as-of` presence/format rule. **"Index-integral" was corrected, not retired**: read at source, this script never walked the records to require a row per record — the phrase was the header's framing, and the direction it does check (row → record) stays |
| `check-shared-principle-checksums.sh` | mechanical-silent | Byte-identity across sibling defs: a forgotten sibling passes review unnoticed | untouched — mechanical-silent |
| `check-version-in-context.sh` | mechanical-silent | Without the banner the main agent cannot answer which revision is running, and nothing says so | untouched — mechanical-silent |

Count: 14 mechanical-silent (incl. one tooling test), **4 mixed**, 0 flatly opinion-conformance, 1 runner — every guard in this repo watches at least one mechanical fact, which is why the triage's output is a per-rule question rather than a delete list. (Recount 2026-08-22 after the `check-register-derivations.sh` correction above; the earlier line read "3 mixed, 1 opinion-conformance".) 7 of the 19 were read at source and confirmed by the review; the other 12 rest on each script's header and stated purpose.
