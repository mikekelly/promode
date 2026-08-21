# Task 80 — the opinion register states opinions, never harness or model mechanics (owner finding, 2026-08-21)

## Brief
- **Orient** — owner's finding, verbatim: "The opinion register still has harness specific info eg. M2 principles-live-in-multiple-homes: 'Main agent gets principles from the hook-delivered brief...'". The design that already says where mechanics live: architecture rev 8 `docs/design/2026-08-20-multiharness-architecture.md` §2/§2a (goals layer — *register opinion → delivery goal → per-harness mechanism*; "this register stays the canonical home of the opinion — a goal is where the how, per harness, is tracked, so nothing here needs a per-harness column") and §0 (ratified: grades attach to reference implementations; reference implementations — brief, defs, hooks — are compiled for the Claude Code point and MAY name harness mechanics; the register may not), `goals/GOALS.md` (G1–G13 — each is the harness-free objective a delivery-mechanics row serves; binding cells carry the per-harness mechanism), `methodology/docs/harness-register.md` + `model-register.md` (the facts rows currently inline), the register's own preamble on `harness-pinned`/`model-pinned`/`market-pinned` markers and its Harness-pinned block. First-pass grep over the rows (re-run it — it under-counts): M0 M2 M4 M5 M6 O4 O5 O6 O7 O13 O14 O39 O43 O45 K1 K6 T13 T23 V6 — plus anything naming a hook, a settings file, a tool (`Agent`/`SendMessage`/`TaskOutput`), a slash command, a specific harness, a venue (claude.ai/design), a model name (Fable/Opus/Sonnet/Haiku), a numeric harness limit, or a script path. `runbooks/sync-a-shared-principle.md`; `scripts/check-goal-citations.sh` (goals cite register slugs — slugs must not change); `scripts/check-register-integrity.sh`; M3.
- **The process is generalisation** (owner, 2026-08-21, verbatim: "We need to go through a process of generalisation - there is a useful opinion in there - because main agent and subagents don't share prompts (by design) principles live in multiple places/prompts"). For each row, ask: *what is the opinion here that would still be true on a harness that had none of these mechanisms?* — then state that, with its why. The mechanism wording is the clue to the opinion, not the opinion. Worked example, M2 (owner-refined 2026-08-21, verbatim: "main agent and subagents have distinct prompts (overlap would be a design smell that there's not a correct separation of concerns between roles)"): the hook is how Claude Code delivers the brief; the **opinion** has two halves that must both survive — (a) *distinct prompts per role*: the main agent and each subagent get a prompt scoped to that role's concerns, and overlap of role content (orchestration rules in a worker def, TDD mechanics in the brief) is a design smell that the roles aren't separated — the same instinct as root `CLAUDE.md`'s "decide its altitude first: decision up, mechanics down"; (b) *the cross-cutting exception*: a principle every role genuinely needs (evidence over assumptions, explain the why, commit before reporting) is carried **inline in each prompt with its rationale**, because prompts don't share and a link is never read at the moment of use — duplication of a shared value, not overlap of role content; the smell test separates them: text about *what this role does* is in the wrong place if it appears twice, text about *how every role behaves* belongs in each. State both halves (M3 keeps the why with each); consider whether (a) is already the altitude rule in CM and should cite it rather than restate it. Same move for each row: O4's opinion is fire-and-forget delegation (a synchronous dispatch blocks the orchestrator and loses steering), not a parameter name; O43's is that the orchestrator is told its own context occupancy at rising bands and prepares durable state before advising, not which hook does it; O45's is that reasoning effort is a property of a *role*, pinned in its definition, because per-dispatch effort is not something the orchestrator can rely on; V6's is that verification drives the real running app from outside through whatever the harness provides for that, escalating if nothing fits; T23's is that reference screens in a real design venue are the visual truth, the venue being a pinned fact. Where the generalised opinion turns out to be a duplicate of another row, say so and propose the merge (don't perform it — slugs are cited).
- **Specify** — one reviewed restatement. For every row that embeds a harness/model/venue/tool-specific term: (1) restate the **opinion** by the generalisation process above — what the fork believes and why; (2) move the **mechanism** out: cite the goal id that tracks it (`→ G1`) and/or the harness-/model-register row that holds the fact, in the row's homes column or a short trailing "mechanism:" clause — never restate the mechanism; (3) keep the `harness-pinned`/`model-pinned` word-label where the *opinion's existence* depends on a harness/model fact (O45: effort is pinned per role definition *because* no supported harness honours a per-dispatch effort — the opinion is the consequence; the fact lives in the harness register) and drop it where only the old wording was pinned; (4) a dated supersession note per changed row quoting the old text (M3) — the Harness-pinned block's narrative paragraphs are the record of the old inline facts and stay; (5) M0's own text: task 79 is restating it for ruling 5 — coordinate by applying your pass to M0 *after* 79's wording lands, and only if it still names a harness; (6) slugs never change (goals, playbooks, defs cite them); (7) the brief, defs, hooks, playbooks are reference implementations — leave their harness terms alone (ruling 4) and say so in the Outcome so nobody "fixes" them next; (8) the register preamble gains one sentence stating the rule — opinions here, mechanisms in the goals layer and registers — with the why (a register that names one harness's mechanism can't be applied through another, M0). Inventory (O16) per changed row: old statement → new opinion text → where the mechanism now lives. Acceptance: no row's *statement* names a hook, settings file, tool name, slash command, harness, venue, model name, numeric harness limit, or script path (a residual grep proves it; homes columns and the Harness-pinned/Market-pinned narrative blocks may); all guards green (goal citations, register integrity, inlined copies — re-inline + `--write-manifest` in the same commit, playbook citations, hooks); `CLAUDE.md` ≤ 50 lines if touched.
- **Why** — M0: the register is the thing a person or organisation forks and applies through *whichever* harness and model the project uses; a row that states the Claude Code mechanism as the opinion can only be applied through Claude Code, and silently decays with it. The goals layer was built so the mechanism has a home — this task finishes moving it there.
- **Verified vs assumed** — *Verified:* rev 8 §2's rule and the goals' binding cells exist for the nineteen-plus rows. *Assumed:* every mechanics row has a goal (G1–G13) to point at — where one doesn't, point at the harness-register row and flag the goal gap in GOALS.md §Flagged for the owner (never mint a goal — ratified act).
- **Not / exit** — after task 79 lands (shared file); no slug changes; no edits to defs/brief/hooks/playbooks/records; pathspec commits; kill background processes; Outcome with the per-row inventory + residual grep. Fresh code-reviewer, then main-agent ratification (semantic lane).

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — after 79; slugs stable; reference implementations untouched
- **Established facts** — ≥19 rows affected (first-pass grep); 150 rows total
- **Pending goals / next step** — dispatch on 79 landing

## Outcome

**Drafted 2026-08-21 (elite-worker) — for code-review, then main-agent ratification (semantic lane).**
Guards green before and after (`scripts/check-hooks.sh` full suite, incl. register integrity, goal
citations, playbook citations, inlined copies, alignment node); `methodology/` edit re-inlined and
the manifest rewritten in the same commit; root `CLAUDE.md` untouched (49 lines). Slugs unchanged.

### Decisions a later agent must honour

1. **Reference implementations keep their harness terms.** The brief (`methodology/OPINIONATE_MAIN_AGENT.md`),
   the agent defs, the hooks, the playbooks and the probe records are compiled for the Claude Code
   point and *may* name hooks, tools, commands, models and paths (owner ruling 4, 2026-08-21;
   architecture §0). Nobody should "fix" `run_in_background`, `/verify`, `Stop`, `CLAUDE.md` or
   `model: inherit` in those files on the strength of this task. The register's new preamble
   sentence says so.
2. **The rule, now in the preamble:** opinions here, mechanisms in the goals layer and the two
   analysis registers — a row's statement must still be true on a harness with none of today's
   mechanisms; the mechanism is cited from the homes column (`mechanism: → G<n>` + fact-row slugs),
   never restated, because a register naming one harness's mechanism can only be applied through
   that harness (M0).
3. **Label rule applied:** `harness-pinned` **kept** on O13 (through O45), O39, O44, O45, K6 — the
   opinion exists *because of* a harness fact. **Dropped** from O4, O6, O14, O43, T23, V6 — only
   the old wording was pinned. `goals/GOALS.md`'s inventory cells were left as extracted, with a
   dated note under the inventory heading explaining how to read a dropped row.
4. **Supersession notes quote the removed text** (M3) inside each changed statement, so a literal
   grep over statement cells still finds harness terms — inside the quotations only. The residual
   grep below is computed over the *live* statement text (quotations excluded), which is the
   acceptance that matters.
5. **No goal minted.** O7's reference inspector is flagged as `goals/GOALS.md` §Flagged item 4;
   O35's settings write was already item 2; O14 and T23 cite their fact rows (GOALS.md's
   inventory rules both out as non-goals).

### Rows where the generalisation was a judgement call (ratify or reverse)

- **M0 — the harness roll-call moved to the homes column.** Task 79 had just landed ruling 5's
  named harnesses ("Claude Code, Codex and Grok Build are the popular ones today") in the
  statement; brief item (5) says apply the pass if M0 still names a harness, so the statement now
  says "the supported harness set and the grade of each harness's reference implementation live
  in `goals/GOALS.md`", the roll-call sits in the homes column labelled *substrate today (ruling 5,
  verbatim — a list, not an opinion)*, and the dated note inside M0 records the move. Cheap to
  revert if the owner wants the names in the statement.
- **M2 — (a) cites CM's altitude rule rather than restating it** ("the same instinct as CM's
  decide-its-altitude-first rule"), per the brief's prompt to consider exactly that; both halves
  and the smell test are stated in full.
- **M5 — "Opinionate ships no skills" generalised to "no capability through a listing-chosen
  surface"**; the skills listing is named only in the supersession quotation and the mechanism
  clause (→ G6). The crisp old slogan survives in CM and the decision node.
- **O13 — kept `harness-pinned`, through O45**, rather than dropping it: the ladder-as-definitions
  shape is a consequence of where effort can be set. Model names left the statement (rungs are
  now *inherit / deep-reasoning high / mechanical medium / bulk*); today's mapping is cited from
  the homes column (`sonnet-and-haiku-ids-live`, `haiku-no-effort-control`).
- **O14 — "Codex" → "a peer of a different model lineage"**, with a new clause "with no peer
  available, synthesise from the deep tier alone and say so" (already GOALS.md's stated
  degradation; promoted into the opinion because on a Codex-hosted session the peer inverts).
- **O35 — added "the store lives in the repo"** — not new doctrine (O39 and AUD already require
  the in-repo store) but newly stated in O35 itself; reviewer should confirm it is a restatement.
- **O43 — kept the band numbers (~40% floor, 10% near the ceiling)** as the opinion's calibration;
  dropped "Stop-hook", "config-array", "/compact//clear" and the label.
- **K1 — `CLAUDE.md` / `AGENTS.md` / the skill name moved to the mechanism clause**; the statement
  says "the orientation file the harness auto-loads into every agent" + "the other harnesses'
  orientation filenames aliased to the same file". The K1 `v` family in SE/ME/DBG/EM still says
  `CLAUDE.md` — reference implementations, untouched by design (decision 1).
- **M6 — statement left as is** (only a `mechanism: → G9, G1` pointer added). "The retired plugin
  form" is a dated reference to opinionate's own superseded delivery form (M3 provenance), not a
  harness mechanism; the slug `hook-only-install-hygiene` stays by rule.
- **Components tables untouched** (AG-/CMD-/DOC- entries still say `model: sonnet`,
  `/opinionate:handoff`, `/verify`). They describe the reference roster, not opinion statements;
  flagged below as a possible follow-up, not done.

### Proposed merges (not performed — slugs are cited)

- **O4 ⊂ G10 / O5:** none needed — O4 (fire-and-forget) and O5 (steer vs fresh) stay distinct
  halves of the delegation protocol.
- **M2(a) ↔ CM's altitude rule + O15 `brief-not-tutorial`:** M2(a) now *cites* the altitude rule;
  if the owner prefers one home, the altitude rule could become its own register row that M2(a),
  CM and O15 all cite. Proposed, not minted.
- **O35 ↔ O39's "record the answer in the in-repo memory store":** O39 now cites O35 for the
  store; no merge, but the in-repo-store stance could be one clause in O35 only (O39 citing it) —
  it already is, after this pass.
- **O44 ↔ O45:** both keep `harness-pinned` for the same fact family (effort-vs-model levers);
  they remain distinct opinions (a rung design vs an escape hatch) — no merge proposed.

### O16 inventory — per changed row

| row | old statement (gist) | new opinion (gist) | mechanism now lives | label |
|---|---|---|---|---|
| preamble | "the owner's preferences"; "a person forks"; no placement rule | opinions of a person *or an organisation*; a person or an organisation forks; **opinions here, mechanisms in goals + registers** with the M0 why; reference implementations keep harness terms | — | — |
| M0 | "(Claude Code, Codex and Grok Build are the popular ones today; per-harness reference grades live in `goals/GOALS.md` …)" | "the supported harness set and the grade of each harness's reference implementation live in `goals/GOALS.md`, and nothing may claim past them" | homes: substrate today (ruling 5, verbatim) → `goals/GOALS.md` G1–G13 | — |
| M2 | "Main agent gets principles from the hook-delivered brief; each subagent carries its own inline; a doc link never substitutes" | (a) distinct prompts per role — overlap of role content is a separation-of-concerns smell (cites CM's altitude rule); (b) cross-cutting principles inline in each prompt with rationale — a link is never read at the moment of use; the smell test | → G1, G5 | — |
| M4 | "If the brief exceeds the 10k hook cap, split at section boundaries — never demote a principle to a pointer" | the brief is principle-complete; a channel cap is met by splitting at self-contained section boundaries, never by demoting a principle (a pointer may not be read; an absent principle is re-litigated — M0) | → G1 (`cc-hook-output-10k-truncation`) | — |
| M5 | "Opinionate ships no skills: skill invocation is voluntary … dedicated agent, def prompting, def-directed doc read, or user-typed command" | no capability through a surface the agent may choose from a listing — voluntary is non-determinate; every capability rides dispatch / role prompt / prompt-directed read / user-typed flow | → G5, G6 (the skills listing per harness) | — |
| M6 | unchanged | unchanged | → G9, G1 (pointer added) | — |
| O4 | "never pass `run_in_background: false` … never TaskOutput, never poll, never foreground" | fire-and-forget: dispatch, end the turn, notification wakes you; never synchronous (blocks, kills parallelism, loses steering), never poll or pull output early | → G10 (`cc-dispatch-defaults-to-background`) | harness-pinned **dropped** |
| O5 | "SendMessage-resume an agent …" | resume (steer) when the follow-up builds on held context; spawn fresh for an uncontaminated perspective | → G10 (`cc-sendmessage-queued-to-running-agent-lost-manual`) | — |
| O6 | "Worktrees forbidden for chained work; with `baseRef: head`, right for independent parallel tasks" | isolated checkouts for independent parallel work only; start from current head; commit first, merge back deliberately | → G12 (`cc-worktree-baseref-head-manual`) | harness-pinned **dropped** |
| O7 | "inspect compactly via the inspector tooling (`methodology/scripts/inspect-agent.sh`)" | never read a transcript whole (re-spends the context delegation saved); inspect through tooling that extracts only what the question needs; notification first (AN1) | AA def (reference inspector); GOALS.md §Flagged item 4 (no goal) | — |
| O13 | rungs named "opus/high", "sonnet/medium", "haiku … no effort control"; "expensive relative to Opus/Sonnet/Haiku" | rungs as *inherit / deep-reasoning high / mechanical medium / bulk*; ladder of named definitions because effort is a role property (O45); economics unchanged | → G3, G11; `sonnet-and-haiku-ids-live`, `haiku-no-effort-control` | harness-pinned **kept** (through O45) |
| O14 | "task the deep tier and Codex in parallel … Codex is a peer" | two independent answers — deep tier + a peer of a different model lineage — neither shown the other's; peer not reviewer; no peer → deep tier alone, said so | `cc-peer-cli-codex-manual` (per-machine; no goal by inventory) | harness-pinned **dropped** |
| O35 | "Auto-memory is a capture buffer …" | whatever the harness persists automatically across sessions is a capture buffer, not the graph; promote with provenance / prune / supersede with a pointer; store lives in the repo | install's memory-store settings — GOALS.md §Flagged item 2 | — |
| O39 | "switch via `/model`"; "in-repo auto-memory (`.opinionate/memory`)" | proceed or switch models; record the answer in the project's in-repo memory store (O35); don't fire if own-model undeterminable | → G11 (`cc-model-override-honoured`) | harness-pinned **kept** (don't-fire clause rests on an undocumented signal) |
| O43 | "A Stop-hook surfaces … config-array bands … advises on /compact//clear" | the orchestrator is told its live occupancy at rising bands (~40% floor → 10%) at the yield boundary; prepare durable state, then advise on compaction or a fresh session; advisory, not a gate | → G8 (`cc-stop-main-agent-only`, `cc-stop-injection-forces-continuation`, `per-model-context-windows-manual`); reference `context-monitor.sh` in homes | harness-pinned **dropped** |
| O44 | "per-dispatch `model` override … system-context preamble signal … `model` is honoured where `effort` is not" | lift the deep-reasoning engineer to the orchestrator's tier for one dispatch, tier read from a real self-signal, never fabricated; not a standing frontier rung; sparingly | → G11 (`cc-model-override-honoured`) | harness-pinned **kept** |
| O45 | "never per Agent/Task dispatch … accepted and silently discarded (non-strict schema) … `Workflow` tool's `agent()` exception" | effort is a role property pinned in its definition because no supported harness gives a reliable per-dispatch effort; hence pre-baked rungs; the model override is the one working dispatch lever | → G3 (`cc-effort-param-silently-discarded`, `cc-frontmatter-model-and-effort-live`, `cc-workflow-percall-effort-manual`, `codex-role-pins-model-and-effort`) | harness-pinned **kept** (the opinion is the consequence) |
| K1 | "rooted at `CLAUDE.md`; subtree launchpads with `AGENTS.md` symlinks … defer to the harness's `managing-agent-knowledge` skill" | rooted at the orientation file the harness auto-loads into every agent; other harnesses' orientation filenames aliased to it; defer to the harness's purpose-built knowledge tooling; integrate-don't-fence unchanged | → G4 (`cc-claude-md-reaches-subagent`, `cc-subtree-claude-md-transclusion`), G2; filenames + skill named in the mechanism clause | — |
| K6 | "nearest *loaded* `CLAUDE.md` … measured 13/13, harness-register row …, re-probe on upgrade" | mirrored into the nearest orientation file actually loaded in that subtree — a link is not a load; "loaded" is measured harness behaviour | → G4 (`cc-subtree-claude-md-transclusion`) | harness-pinned **kept** |
| T23 | "(claude.ai/design today — venue harness-pinned, re-verify on any Anthropic product/ecosystem change)" | reference artboards in a real design venue are the truth …; rest unchanged | `cc-reference-venue-manual` (ecosystem-pinned; no goal by inventory) | harness-pinned **dropped** |
| V6 | "VER drives the app through the harness's built-in `/verify` skill, escalating if unavailable or unfit" | the verifier drives the real running app from outside through whatever the harness provides, escalating when nothing fits; never a code read or a green suite (V1) | → G13 (`cc-verify-skill-bundling-inconclusive`) | harness-pinned **dropped** |

### Residual grep — live statement text, supersession quotations excluded

Pattern: `hook|settings.json|Agent|SendMessage|TaskOutput|slash|/compact|/clear|/model|/verify|Claude Code|Codex|Grok|claude.ai|Fable|Opus|Sonnet|Haiku|10k|10,000|.sh|baseRef|run_in_background|SessionStart|SubagentStart|Stop-hook|frontmatter|skill|auto-memory|CLAUDE.md|AGENTS.md|inspect-agent|Workflow|MCP|worktree|plugin|venue|config-array`
over every row's statement cell with the text from "(Generalised 2026-08-21" / M0's dated
parenthetical onward removed. Survivors, each justified:

| row | hit | why it stays |
|---|---|---|
| M6 | `plugin` ("the retired plugin form") | dated reference to opinionate's own superseded delivery form — M3 provenance, not a harness mechanism; `/model` is a false positive on "harness/model point" |
| O6 | `worktree` | git's own term for an isolated checkout, not a harness feature name |
| O12 | `MCP` | the heaviest rung of the capability ladder — a cross-harness protocol, the opinion is the ordering |
| T23, T30, `mk-budget-from-goal-math`, `mk-optimize-revenue-not-proxy` | `venue` | the generic word (a design venue / revenue) |
| `mk-creative-is-the-targeting`, `mk-hook-is-three-components`, `mk-first-marketing-hire`, `mk-loop-anatomy-or-liability` | `hook`, `skill` | marketing senses (an ad hook; skill sets; a loop's skills) |

The Components tables (AG-/CMD-/DOC-) and the Harness-pinned / Market-pinned / Documented-
calibrations blocks were out of scope by the brief and still carry harness terms by design.

### Flagged, not done

- **Components tables** name `model: sonnet`, `/opinionate:handoff`, `/opinionate:audit`, `/verify`,
  `${CLAUDE_PLUGIN_ROOT}`-era notes. They describe the reference roster; whether their "why it
  exists / coordination" columns should get the same pass is the owner's call.
- **Task 79 rework overlap:** the board shows 79 in REWORK round 1 naming "register preamble";
  this task folded 79's two preamble leftovers (per its brief) — the 79 rework agent should not
  re-apply them. INSTALL.md and `tasks/79-…md` carried uncommitted edits in the shared tree that
  are not this task's and were left out of its pathspec commit.
- **Pre-existing:** T26's statement cell contains escaped pipes (`strict\|dev\|lenient`), so a
  naive column count reads 7; no guard parses that row, left alone.

**Not verified / assumptions:** the generalised wordings were not read back against every def's
inline copy (reference implementations are untouched by design, so no checksum family moved —
`check-shared-principle-checksums.sh` green confirms that much); the O35 "store lives in the repo"
clause is assumed to be a restatement of existing O39/AUD doctrine, not new doctrine; GOALS.md's
inventory axis cells were annotated, not rewritten, on the assumption that the extraction record
should stay as written.

### Code-reviewer round 1 — 2026-08-21 — REWORK

Reviewed at `db63ed3` from a clean detached worktree. All 21 changed rows re-derived
independently against the owner's generalisation test ("what is the opinion here that would
still be true on a harness with none of these mechanisms?").

**The generalisation work itself is sound and is not what this REWORK is about.** Every row
re-derived clean: the opinion survives harness-free, the why travels, and none drifted weaker or
stronger. Two rows that *gained* a clause were checked against the claim that they restate
existing doctrine, and both verified:

- **O14's promoted no-peer clause is not minted.** `goals/GOALS.md`'s ruled-out inventory already
  states it: "the opinion degrades gracefully (synthesise from the deep tier alone) when it is
  absent". Promotion of existing doctrine, correctly done. "A peer of a different model lineage"
  supplies the criterion the bare word "peer" would otherwise lack — a faithful generalisation of
  why the peer was Codex, not a narrowing.
- **O35's "the store lives in the repo" is not minted** — the author's flagged assumption resolves
  in their favour. `methodology/agents/auditor.md` §Frame already requires "an **in-repo**
  `autoMemoryDirectory` … committed, **not gitignored** — without it … the after-action review's
  promote-and-prune loop operates on the wrong store", and O35's own pre-existing homes cell said
  "checks in-repo auto-memory settings". Restatement, confirmed.

**O13** survives without model names — rungs, seats, the never-inherit-by-accident rule,
prefer-the-higher-rung, and the economics are all intact; only the mapping left, correctly cited.
**O43's bands are opinion, not mechanism** — ~40%/10% is the fork's own calibration, not a harness
fact; keeping them is right, dropping "config-array" is right. **K1** and **V6** re-derive clean.

Mechanically verified: all 13 goal ids exist; all 19 cited fact-row slugs resolve as real rows in
`harness-register.md` / `model-register.md`; G1/G10/G12/G13 spot-checked and each genuinely carries
the mechanism its citing row removed (10k chunking, `run_in_background` + the SendMessage steer
caveat, `baseRef: head`, `/verify`). M3 complete — every changed row quotes its old text in a dated
note, nothing deleted (M6 correctly carries none: statement unchanged). Residual grep re-run
independently over all 258 rows: survivors are exactly as claimed and each justification holds.
Guards green (full `check-hooks.sh`: register integrity 41 rows, goal citations 119, playbook
citations, inlined copies 46, alignment node 82 claims, shared-principle checksums); `CLAUDE.md`
49 lines, untouched; inlined copy byte-identical modulo banner, manifest hash updated; pathspec
clean — 5 files, no `INSTALL.md`, no task-79 files.

#### Blocking

1. **The `Markers:` legend was not updated to the narrowed `harness-pinned` rule, so the register
   now defines the label one way and applies it another.** The preamble still reads
   "`harness-pinned` — re-verify on a change to any *supported* harness", but this task applied
   "keep only where the opinion's *existence* depends on the fact" and dropped the label from six
   rows (O4 O6 O14 O43 T23 V6). A reader using the legend will read the absence of a label as "no
   re-verification needed" — wrong for at least T23, whose venue the Harness-pinned block below
   still says to "re-verify … on any Anthropic product/ecosystem change", and V6, whose probe is
   `inconclusive`. Currency does survive on the cited fact rows, so this is a self-description
   defect rather than a lost trigger — but it is in the exact paragraph a currency audit consults.
   One sentence in the `Markers:` paragraph: state that the label marks existence-dependency, and
   that a row without it may still carry a re-verify trigger on its cited fact row. (M3, M7)

2. **M2 half (a) is asserted in the register but instantiated in no home.** The statement now
   claims "distinct prompts per role … overlap of *role* content is a design smell that the roles
   are not correctly separated", and the homes cell still reads "CM, RB, B-header v". None of the
   three carries it: `runbooks/sync-a-shared-principle.md` §M2 carries only half (b) plus the old
   delivery mechanism, and CM's altitude rule is capability placement (decision up, mechanics
   down) — which M2(a) *cites* as "the same instinct", but a cited instinct is not a home carrying
   M2(a)'s own claim that overlap diagnoses incorrect role separation. Register-first is the
   sanctioned order (M0: "Change a row here, sync its homes, re-apply"), and ruling 4 plus this
   task's own Not/exit correctly barred touching the reference implementations here — so the fix
   is **not** to edit them in this commit, but to make the outstanding sync visible: add it to
   §"Flagged, not done" and raise a board item to sync M2's homes (RB at minimum; the brief header
   and CM per the owner's ratification). Left untracked, the register indexes an opinion the
   corpus does not instantiate — the inverse of its own stated relationship to the corpus.

   On the brief's explicit question — **citing CM's altitude rule rather than restating it does
   leave the register self-contained.** M2(a) states its own rule in full first; the citation is a
   cross-reference for a shared instinct, not a load-bearing omission. The register is `@`-imported
   in-repo where CM is also loaded, and a fork clones both. Good call; keep it.

#### Non-blocking — for the owner at ratification

3. **M0's substrate list: substance right, placement inconsistent.** Ruling 5 verbatim says
   "popular harnesses **such as** claude code, codex, and grok build" — an illustrative list, and
   its load-bearing clause ("the project makes the most of the harnesses it uses") survives in the
   statement. So moving the roll-call out is faithful to the ruling and correct under this task's
   rule: a list of today's popular harnesses is not an opinion. **But the homes column means
   "where this opinion lives in the corpus"**, and a bare substrate list is not a home — every
   other row in this commit uses a trailing `· mechanism: →` clause. Recommend the same shape for
   consistency (`· substrate today (ruling 5, verbatim): Claude Code, Codex, Grok Build →
   goals/GOALS.md G1–G13`) rather than embedding it mid-column between the corpus homes and CMO.
   My view: keep the move, fix the placement. Cheap either way.

4. **V6's slug now names a mechanism its statement does not.** `verify-via-verify-skill` survives
   by the slug-stability rule, but unlike PD9 — which carries an inline "*slug retains its `pde-`
   prefix as a stable citable ID*" — V6 has no legacy-slug note, so a future reader may reintroduce
   the skill wording to "match the slug". Same exposure on M6 `hook-only-install-hygiene` (the task
   doc notes it; the register row does not). A short parenthetical on both would close it.

5. **V6 forked V1's prose into the register.** The new "never substituting a code read or a green
   suite (V1)" restates V1 inside V6, against the preamble's "never fork prose into here" (K5). It
   is cited, so harm is low — flagging rather than blocking.

6. **The Components-table inconsistency is now created, not merely inherited.** O13's statement
   dropped "sonnet/medium", but `AG-mid-level-engineer` still opens "The **sonnet/medium** engineer
   rung". Deferring was the correct scope call — the brief's acceptance scopes *statement* cells and
   Components rows have none — but the preamble calls those entries "existence-as-opinion", so the
   divergence is real. It is flagged in the Outcome; it should also be a board item so it is not
   carried only in a closed task doc.

#### Considered, not blocking (R5)

- **K6 keeps the label while O6 drops it** — borderline under the existence-dependency rule, and I
  land on the author's side. K6's rule collapses to "put it in the root" (a behavioural change) if
  subtree files do not load, so its worth genuinely depends on the fact; O6's forbid-and-shape rule
  holds whether or not the isolation feature exists, as G12's Codex cell already says.
- **Elided quotations** in the O13/O43/O45/M5 supersession notes: the elided material survives in
  generalised form in the new statement, so M3 is satisfied.
- **O12's `MCP`, O6's `worktree`, M6's `plugin`** — all correctly justified in the Outcome; MCP and
  worktree are cross-vendor/tool-generic terms, M6's is dated provenance for opinionate's own
  superseded form.

**Not verified:** I did not re-derive the ~60 unchanged marketing rows or the Harness-pinned /
Market-pinned narrative blocks beyond the residual grep; I did not run the guards against any
consumer tree, only this repo at `db63ed3`; and I did not assess whether the owner prefers the
harness names in M0's statement — item 3 is my recommendation, not a finding of fact.

**Round 2 (2026-08-21, elite-worker) — REWORK `0bee74a` addressed; re-inlined + manifest in the
same pathspec commit; `check-hooks.sh` green.**

- **Blocking 1 — `Markers:` legend narrowed (M7, dated).** New sentence after the three axis
  definitions: the label marks an opinion that *exists because of* a harness/model fact (O45 as
  the example); currency for every cited fact rides on that fact's register row regardless of
  label; a label-less row with a `mechanism: →` citation (T23's venue, V6's inconclusive probe) is
  still re-verified through the cited row's `verified-as-of`; a missing label never means "no
  re-verification needed".
- **Blocking 2 — M2 half (a) tracked, not synced** (ruling 4 bars editing reference
  implementations here): see *Flagged, not done* below; the board card for the
  reference-implementation sync carries it.
- **(3) M0 roll-call placement** — removed from mid-homes; now the same trailing
  `· mechanism: → goals/GOALS.md G1–G13 …` clause the other rows use, quoting ruling 5's "popular
  harnesses *such as* claude code, codex, and grok build" as illustrative, not exhaustive. M0's
  dated note updated to say so.
- **(4) Legacy-slug notes** added in PD9's style to V6 (`verify-via-verify-skill`) and M6
  (`hook-only-install-hygiene`).
- **(5) V6 no longer forks V1's prose** — "V1 says why a code read or a green suite is not a
  substitute" (K5).
- **(6) Components divergence inventoried** below.

### Flagged, not done (round 2 — for the reference-implementation sync board item)

1. **M2 half (a) has no instantiating home.** The register now asserts *distinct prompts per
   role; overlap of role content is a separation-of-concerns smell*, but the homes column still
   reads "CM, RB, B-header v; CRF c": the brief header carries only the old mechanism sentence,
   `runbooks/sync-a-shared-principle.md` §M2 carries half (b) + the hook wording, and CM's altitude
   rule is *cited* by (a), not a home of it. Sync needed (reference implementations, ruling 4):
   `methodology/OPINIONATE_MAIN_AGENT.md` header; `runbooks/sync-a-shared-principle.md` §M2 (both
   halves + the smell test); the defs that carry M2 homes per the register (CRF c); then re-inline.
   Until then M2(a) is asserted-but-unhomed — the exact two-way-fix condition CM names.
2. **Components-table lines that now diverge from the generalised statements** (O13's rung names
   left the statement; mechanism names remain here). Register line numbers at this commit:
   - 321 `AG-senior-engineer` — opens "The **opus/high** engineer rung"
   - 322 `AG-mid-level-engineer` — opens "The **sonnet/medium** engineer rung"
   - 323 `AG-worker-family` — "`model:`/`effort:` frontmatter", "HW=opus/high, FW=sonnet/medium"
   - 324 `AG-gui-driver` — "(sonnet/medium)"
   - 325 `AG-code-reviewer` — "pinned **opus/high**"; "pass `model: sonnet` for simple mechanical diffs"
   - 327 `AG-verifier` — "drives the app via `/verify`"
   - 330 `AG-senior-product-designer` — "the opus/high execution rung"
   - 332 `AG-senior-marketer` — "the opus/high execution rung"
   - 342 `CMD-handoff` — "`/opinionate:handoff`"
   - 343 `CMD-audit` — "`/opinionate:audit`"
   - 345 `### Docs` heading — "def-directed conditional reads from `.claude/opinionate/docs/`"
   - 349, 350, 352, 353 `DOC-d2d`, `DOC-refcon`, `DOC-gherkin`, `DOC-marketing` — "conditional `.claude/opinionate/`-relative reads"
   Also the **Home keys** line (preamble) — "CMO = chief-marketing-officer (inherit), SM = senior-marketer (opus/high)", "`model:`/`effort:` frontmatter" — and the **Documented calibrations** block's `model:`/`effort:` mentions; all out of the statement-cell scope, listed so the sync card can decide the same pass for them.

**Not verified / assumptions (round 2):** the legend sentence was not checked against any
consumer's reading of the register beyond this repo; the Components line numbers are as of this
commit and shift with any row edit above them (cite the ids, not the numbers, on the board card);
the M2(a) home list assumes the register's homes column (CM, RB, B-header, CRF) is the complete
set of M2 homes — the sync task should re-derive it from the runbook's §M2.

### Code-reviewer round 2 — 2026-08-21 — APPROVED

Reviewed `dab57a0` from a clean detached worktree. Both round-1 blocking items are genuinely
closed, all six non-blocking items addressed, and nothing else moved. One new defect found, below
the blocking bar but correct before ratification.

**Scope confirmed.** `dab57a0` itself touches exactly four files — register, inlined copy,
manifest, task doc. (A `db63ed3..dab57a0` range diff also shows `DONE.md`, `KANBAN_BOARD.md`,
`tasks/79`, `tasks/81`; those are the intervening commits `08163cf`, `d2bf8ef`, `0bee74a`,
`d3abe68`, not this one.) Within the register, exactly four locations changed: the `Markers:`
legend, M0, M6, V6. No other row moved.

**Blocking 1 — legend: closed, and the claim is not hollow.** The new dated sentence (M7-cited)
says the label marks an opinion that *exists because of* a harness/model fact, with O45 as the
example, and closes the misreading explicitly: "a missing label never means 'no re-verification
needed'". Read against the two rows I named in round 1:

- **T23** — named in the legend; its row carries `· mechanism: venue today →
  `cc-reference-venue-manual``, and that harness-register row carries a real `verified-as-of`
  (`2026-07-10 designsync-probe-no-cc-version`, verdict `manual-only`). Currency genuinely rides
  there.
- **V6** — named in the legend; its row carries `· mechanism: → G13
  (`cc-verify-skill-bundling-inconclusive`)`, and that row carries `verified-as-of`
  `claude-code 2.1.201 2026-07-07`, verdict `inconclusive`.

The sentence also composes coherently with the retained trigger clause rather than contradicting
it: label present → re-verify on a supported-harness change; label absent → currency still rides
on the cited fact row. The one nit is cosmetic — the legend describes the shape as "a `mechanism:
→` citation" while T23's is `mechanism: venue today →`; it names T23 explicitly, so no reader is
misled.

**Blocking 2 — M2(a): correctly tracked, not silently synced.** Flagged item 1 names the condition
in the right terms ("asserted-but-unhomed — the exact two-way-fix condition CM names"), lists the
sync targets (brief header; `runbooks/sync-a-shared-principle.md` §M2 with both halves and the
smell test; the CRF-c defs; then re-inline), and the board carries the reference-implementation
sync card (`d2bf8ef`). Correctly *not* edited here per ruling 4 — that was the right call, and the
round-2 not-verified line honestly flags that the home list assumes the register's homes column is
complete and should be re-derived from the runbook. Exactly what I asked for.

**Non-blocking items, all applied.** (3) M0's roll-call is now a trailing `· mechanism: →
`goals/GOALS.md` G1–G13 …` clause matching the shape of the other 19, quoting ruling 5's "popular
harnesses *such as* claude code, codex, and grok build" and labelling it illustrative-not-
exhaustive; the homes column is clean, and M0's own dated note was updated to record the round-2
move (M3 kept for the move itself, not just the original). (4) Legacy-slug notes on V6 and M6 in
PD9's style. (5) V6 now cites V1 rather than restating it (K5). (6) The Components inventory is
more thorough than I asked — every divergent line by id, plus the **Home keys** line and the
**Documented calibrations** block, which I had not named, and a correct warning that the board card
should cite ids rather than the line numbers.

**Re-verified mechanically:** full `check-hooks.sh` green (register integrity 41 rows, goal
citations 119, inlined copies 46, alignment node 82 claims); `CLAUDE.md` 49 lines; inlined copy
byte-identical modulo banner; manifest sha256 matches the file
(`e1e425fc92acfceae154fe5a2cf98c321e0c6e957cd565099389b327caaa3f03`). Residual grep re-run over all
258 rows: **identical survivor set to `db63ed3`** — no harness term reintroduced by the round-2
edits.

#### Correct before ratification (not blocking)

- **M6's legacy-slug note misattributes the row's history.** It reads "generalised out of the
  statement — task 62's restatement and task 80's pass". Neither is right. Tracing every commit
  that touched the M6 row: `1260fa1` (task 63, T-9a relayout, dropped plugin packaging) and
  `83aaece` / `8618e86` (the ruling-4 corpus sync) are what took the hook wording out of M6's
  statement. **Task 62 was the rulings *wording sweep* and never touched this row**, and **task 80
  explicitly left M6's statement alone** — round 1's own Outcome says "statement left as is (only a
  `mechanism: → G9, G1` pointer added)". So the note credits two tasks that did not do the thing
  and omits the two that did. The note's *substance* is correct and does its job (slug retained as
  a citable ID; do not re-introduce the hook to "match the slug"), and the accurate supersession
  chain sits two clauses earlier in the same cell, so the error is self-correcting on inspection —
  which is why it is not blocking. But provenance accuracy is the point of M3, and R3 cuts both
  ways: I checked the narration against the history and they disagree. Fix the attribution to task
  63 + the ruling-4 sync, or drop the task list and keep the substance.

#### Considered, not blocking (R5)

- The legend sentence sits between the `model-pinned` and `market-pinned` definitions, interrupting
  the "three word-labels" enumeration. It governs exactly the two labels it follows, so the
  placement is defensible; purely stylistic.
- V6's revised clause still names "a code read or a green suite" while attributing the rule to V1.
  That is the right middle — it keeps the concrete tells without asserting V1's rule a second time.

**Not verified:** I did not re-derive the 21 round-1 generalisations again (unchanged at this
commit, and round 1 cleared them); I did not check the legend against a consumer tree, only this
repo at `dab57a0`; and I did not verify the board card's wording, only that the commit `d2bf8ef`
creating it exists.

### Main-agent ratification — 2026-08-21
Ratified at `dab57a0` + the provenance correction below (semantic lane). Judged against the draft's ten judgement calls and the reviewer's rounds: M0's roll-call as a trailing mechanism clause (ruling 5's "such as" illustrative) — ratified, and surfaced to the owner as a one-line revert candidate; M2's two halves with (a) citing CM's altitude rule — ratified, the reference-implementation sync is the board card; label calls (kept O13/O39/O44/O45/K6, dropped O4/O6/O14/O43/T23/V6) under the narrowed legend — ratified; O14's no-peer clause and O35's in-repo store — restatements, ratified; Components tables deferred to the sync card — ratified. Correction applied by the main agent: M6's legacy-slug note now credits task 63 + the ruling-4 sync (not tasks 62/80), per the reviewer's history trace. Re-inlined + manifest in the same commit.
