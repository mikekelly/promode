# Task 80 — the opinion register states opinions, never harness or model mechanics (owner finding, 2026-08-22)

## Brief
- **Orient** — owner's finding, verbatim: "The opinion register still has harness specific info eg. M2 principles-live-in-multiple-homes: 'Main agent gets principles from the hook-delivered brief...'". The design that already says where mechanics live: architecture rev 8 `docs/design/2026-08-20-multiharness-architecture.md` §2/§2a (goals layer — *register opinion → delivery goal → per-harness mechanism*; "this register stays the canonical home of the opinion — a goal is where the how, per harness, is tracked, so nothing here needs a per-harness column") and §0 (ratified: grades attach to reference implementations; reference implementations — brief, defs, hooks — are compiled for the Claude Code point and MAY name harness mechanics; the register may not), `goals/GOALS.md` (G1–G13 — each is the harness-free objective a delivery-mechanics row serves; binding cells carry the per-harness mechanism), `methodology/docs/harness-register.md` + `model-register.md` (the facts rows currently inline), the register's own preamble on `harness-pinned`/`model-pinned`/`market-pinned` markers and its Harness-pinned block. First-pass grep over the rows (re-run it — it under-counts): M0 M2 M4 M5 M6 O4 O5 O6 O7 O13 O14 O39 O43 O45 K1 K6 T13 T23 V6 — plus anything naming a hook, a settings file, a tool (`Agent`/`SendMessage`/`TaskOutput`), a slash command, a specific harness, a venue (claude.ai/design), a model name (Fable/Opus/Sonnet/Haiku), a numeric harness limit, or a script path. `runbooks/sync-a-shared-principle.md`; `scripts/check-goal-citations.sh` (goals cite register slugs — slugs must not change); `scripts/check-register-integrity.sh`; M3.
- **The process is generalisation** (owner, 2026-08-22, verbatim: "We need to go through a process of generalisation - there is a useful opinion in there - because main agent and subagents don't share prompts (by design) principles live in multiple places/prompts"). For each row, ask: *what is the opinion here that would still be true on a harness that had none of these mechanisms?* — then state that, with its why. The mechanism wording is the clue to the opinion, not the opinion. Worked example, M2 (owner-refined 2026-08-22, verbatim: "main agent and subagents have distinct prompts (overlap would be a design smell that there's not a correct separation of concerns between roles)"): the hook is how Claude Code delivers the brief; the **opinion** has two halves that must both survive — (a) *distinct prompts per role*: the main agent and each subagent get a prompt scoped to that role's concerns, and overlap of role content (orchestration rules in a worker def, TDD mechanics in the brief) is a design smell that the roles aren't separated — the same instinct as root `CLAUDE.md`'s "decide its altitude first: decision up, mechanics down"; (b) *the cross-cutting exception*: a principle every role genuinely needs (evidence over assumptions, explain the why, commit before reporting) is carried **inline in each prompt with its rationale**, because prompts don't share and a link is never read at the moment of use — duplication of a shared value, not overlap of role content; the smell test separates them: text about *what this role does* is in the wrong place if it appears twice, text about *how every role behaves* belongs in each. State both halves (M3 keeps the why with each); consider whether (a) is already the altitude rule in CM and should cite it rather than restate it. Same move for each row: O4's opinion is fire-and-forget delegation (a synchronous dispatch blocks the orchestrator and loses steering), not a parameter name; O43's is that the orchestrator is told its own context occupancy at rising bands and prepares durable state before advising, not which hook does it; O45's is that reasoning effort is a property of a *role*, pinned in its definition, because per-dispatch effort is not something the orchestrator can rely on; V6's is that verification drives the real running app from outside through whatever the harness provides for that, escalating if nothing fits; T23's is that reference screens in a real design venue are the visual truth, the venue being a pinned fact. Where the generalised opinion turns out to be a duplicate of another row, say so and propose the merge (don't perform it — slugs are cited).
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

**Drafted 2026-08-22 (elite-worker) — for code-review, then main-agent ratification (semantic lane).**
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
over every row's statement cell with the text from "(Generalised 2026-08-22" / M0's dated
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
