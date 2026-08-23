# Opinionate delivery goals

The harness-free layer of the traceability spine: **register opinion → delivery goal → playbook
install step → verify step → alignment-node status**. Spec:
[`docs/design/2026-08-20-multiharness-architecture.md`](../docs/design/2026-08-20-multiharness-architecture.md)
§2 (ratified 2026-08-20), with §7's provisional-fact doctrine and §6.5's post-inlining G-row
restatements.

## What a goal is — and what it is not

A goal is the harness-free **objective** behind a delivery mechanism: the *what* and the *why*
with the *how* stripped out. A goal **does not duplicate an opinion**. The opinion register
(`methodology/docs/opinion-register.md`) stays the canonical home of every opinion; the harness
and model registers (`methodology/docs/harness-register.md`, `model-register.md`) stay the
canonical index of every fact; the probe findings records stay the sole home of evidence. **The
goal names, the register states, the record proves** (K5).

So a goal row carries only: a one-line objective, the **why**, **citations** to the register
slugs it serves, and a per-harness **binding table**. Any sentence here that restates an
opinion's content, or quotes a probe's observation, is a fork and a defect.

Two directions of the same trace (PD5 applied to opinionate's own delivery):

- a **playbook step tracing to no goal** is superfluous work — cut it, or the goals are stale;
- a **goal tracing to no register slug** is a new opinion smuggled in — the two-way fix from the
  root `CLAUDE.md` applies: cut the goal, or the register earns the opinion **by ratification**
  (never minted here; see [Flagged for the owner](#flagged-for-the-owner)).

Both directions are **judged, not gated** (2026-08-23, task 94, under F11 `conformance-is-judged`):
`scripts/check-goal-citations.sh` used to fail the build on a goal section with no `**Serves**`
line, and `scripts/check-playbook-citations.sh` on a block citing no recorded fact. Neither rule
changed — both are still defects — but a must-cite is conformance to this traceability opinion and
its violation is readable, so the audit finds it in context (`methodology/agents/auditor.md`
dimension 3). What both guards keep is **resolution**: a slug, shorthand or probe id that does not
resolve still fails the build, because a renamed row rots with no signal at all.

**Goal slugs are citable IDs, and they never repeat a slug from another layer.** A playbook step
cites a goal, the opinions it serves, and the facts its binding rests on — three layers, one
citation syntax — so a goal named after the opinion it serves (`audit-fan-out` for both O36 and
its goal) would make a bare citation ambiguous. A goal slug names the *objective*
(`audit-runs-off-main-context`), and the guard fails the build on a collision or a repeat.

**Which register rows decompose:** only delivery-mechanics rows. Pure-opinion rows (TDD, product,
marketing, review doctrine) are already harness-free — they travel *inside* the role prompts and
routed docs and need no goal row. The full audit of that boundary is
[the inventory](#inventory--every-harness-pinned--model-pinned-row) below: every harness-pinned
and model-pinned row is accounted for as decomposed or ruled out, with its why.

## How to read a binding table

Each goal carries one table, three rows — Claude Code, Codex, Grok — with four columns:

| column | meaning |
|---|---|
| harness | the supported harness this row binds the goal on |
| grade | the grade of the **reference implementation** named in `binding`, at the point `evidence` stamps — never a grade on the goal (below) |
| binding | the mechanism that carries the objective on that harness |
| evidence | citations only — **no prose claims** |

**What a grade attaches to** (restated 2026-08-21, owner ruling 4 — [decision
node](../docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md), architecture
§0.2). A grade grades the **reference implementation** in the `binding` cell, at the point the
`evidence` cell stamps — **never the goal**. A goal is an objective: it is met in a project or it is
not, and objectives are not "verified" upstream. So read every cell below as a statement about
opinionate's reference for that harness, and read the *project's* side of it from that project's
alignment node. *(This supersedes the pre-2026-08-21 reading of this table as per-goal binding
status; the table itself is unchanged — no cell, citation or grade moved — only what it claims.)*

**Grades** (§3/§7 — the architecture's own vocabulary, not re-invented):

| grade | means |
|---|---|
| `verified` | the binding rests on a committed-record `confirmed`/`diverged` verdict |
| `provisional` | a reference below record grade (`[DEV-RUN]`/`[NO PASS]`, `manual-only`, `inconclusive`, or a form not yet live-rendered): **copy or derive at the project's discretion, then verify externally in the project — never copy-and-trust.** *(Supersedes "a playbook step resting on this exists as a provisional stub: marked, inert, skipped by the runbook and reported `blocked-provisional`" — nothing blocks on a reference's grade any more. The `blocked-provisional` install-status token is retired, task 71: `check-alignment-node.sh` rejects it.)* |
| `degraded` | the reference at this point realises the goal through a **weaker mechanism than the best-known one** — the playbook says so at the step |
| `unbound` | no reference exists at this point: **→ derive** (from the goal, its hazards, and the opinion register's homes column). A named gap (V5), never a silent omission. Only this grade may leave the evidence cell empty (`—`) — an empty cell under any other grade is a claim with no provenance, and the checker fails it |

**Load-bearing provenance vs caveats.** In a `verified` cell every citation reads as provenance
unless it says otherwise — so a citation whose verdict is below record grade (`manual-only`,
`inconclusive`, a dev-run record) carries a **`(caveat)`** marker directly after it. The unmarked
citations are the load-bearing ones: a playbook step's `provenance:` line may cite only those,
because §7 rule 2 permits only a committed-record `confirmed`/`diverged` verdict behind an
executable step. A `verified` cell must keep at least one unmarked citation — caveats alone
verify nothing — and both halves are checked (`scripts/check-goal-citations.sh` reads each
verdict from the register row for a slug, and from the record section's own `- **verdict:**`
line for a raw id). Four cells use the marker today: G3, G6, G7 and G10's Claude Code rows, each
resting on confirmed facts with one `manual-only` hazard cited alongside.

**Citation rule (§2, hard rule).** An evidence cell cites **harness-register or model-register
slugs wherever a slug exists** — the slug carries both the pointer to the record row *and* the
currency stamp, so every goal binding inherits currency-checking for free; a raw probe-id
citation silently opts out of it. Raw probe-id citations are legal **only** for facts no slug
covers yet, and such a cell must carry a `TODO-mint` note. Both halves are enforced: a raw id
naming a fact some register row already cites fails the build, whatever note sits beside it. A fact cited from two places has
earned a slug (the second-consumer rule) — minting one is a **semantic-lane, ratified** act
(architecture §2a), so this doc proposes rather than mints: see
[the TODO-mint queue](#todo-mint-queue).

Raw probe ids use the record shorthands below (resolved by
`scripts/check-goal-citations.sh`, which fails the build if a shorthand, a probe id, or a slug
does not resolve):

<!-- RECORD-SHORTHANDS:START -->
| key | record |
|---|---|
| cc | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md` |
| cc-enable | `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md` |
| cx | `scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md` |
| gk | `scripts/probes/grok/findings/2026-08-20-grok-1.0.5.md` |
| gk-notes | `scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md` |
<!-- RECORD-SHORTHANDS:END -->

**Two standing reading rules for the tables below.**

1. **Claude Code's project-resident form is younger than its evidence.** The owner's 2026-08-20
   inlining ruling moved every CC carrier from the plugin form into project-resident `.claude/`
   files. Facts measured on the *plugin* form do not transfer (§8-C12), so a cell whose carrier
   is the project form was `provisional` until that form's own live render landed as record —
   **never upgraded from plugin-form evidence**. Where a fact was measured on the project form
   directly, the cell says so and grades on that.
   **2026-08-21 — the render landed, and three cells moved.** Task 64's record (probes 21–24,
   all `confirmed`, indexed as the `cc-project-*` rows) measured the shipped project-resident
   form directly, so G1 (hook-delivered brief), G5 (the agent-def roster) and G6 (command
   *exposure* + repo-relative def-directed reads — not command execution) upgrade from
   `provisional` to `verified` on those rows —
   task 68's pass over all thirteen CC cells. The other ten are unchanged: six were already
   `verified` on mechanisms that never depended on the carrier form, and four stay below it for
   reasons each cell now names (G8, G9, G12, G13). §8-C12 is discharged for exactly the four
   legs the record covers, and for nothing else.
2. **Grok's rows are honest about their floor.** Grok's committed record carries three real
   verdicts; everything else was refused by the *account*, not the harness. Dev-run evidence
   (`gk-notes`) is `provisional` by construction and stays that way until T-1 re-runs the suite.

## The goals

### G1 `main-brief-delivery` — the orchestration brief reaches the main agent only, complete

**Why:** the brief tells its reader to delegate everything and do no work itself; a subagent that
reads it stops executing, and a truncated one runs the orchestrator on a principle-incomplete
methodology. Isolation and completeness are therefore delivery properties, not authoring advice.

**Serves (opinion register):** `principles-live-in-multiple-homes` (M2) ·
`principle-complete-brief` (M4) · `delegate-by-default` (O1) · `hook-only-install-hygiene` (M6)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | Project-resident `SessionStart` hook declared in `.claude/settings.json`, running a repo-local script that emits the inlined brief in registered chunks. Isolation is structural — `SessionStart` never fires for a subagent's own session — and the chunking exists because oversized hook output loses its tail silently. **Upgraded 2026-08-21** (was `provisional` on the carrier only): the two mechanism facts were measured through a `--settings` file, and the shipped project-resident form has now been rendered live and indexed as its own row, so §8-C12's carrier caveat is discharged for this cell | `cc-project-resident-binding-delivers`, `cc-brief-gating-not-on-agent-id`, `cc-hook-output-10k-truncation` |
| Codex | verified | `SessionStart` hook, main-session-only without needing an `agent_id` filter; the brief must additionally carry `additionalContextLimit: 0` on its handler, because default truncation elides the **middle** — quieter than a dropped tail, and opt-out-able per handler | `cx#03-sessionstart-fires-for-subagent`, `cx#09-additional-context-threshold` (TODO-mint: both) |
| Grok | provisional | A primary-session agent definition is the only candidate carrier: `SessionStart` stdout is ignored entirely, so there is no injection channel to chunk into. Dev-run evidence only | `grok-primary-def-main-only-provisional`, `gk-notes#05-sessionstart-stdout-ignored` (TODO-mint: the stdout-ignored fact) |
<!-- GOAL-BINDINGS:END -->

### G2 `register-availability` — the opinion register is available to audit and authoring flows

**Why:** the audit reconciles a repo against the register by slug, so the register must be
fetchable at the pinned upstream SHA and citable — but **ambience is a framework-dev property,
not a consumer goal**: consumers receive the opinions already compiled into their brief, defs and
routed docs, and the reconcile fetches register + goals from upstream at audit time by
construction. A consumer binding that made the register ambient would pay ~115 KB of context per
session for something no consumer agent reads.

**Serves (opinion register):** `owner-preferences-root` (M0) · `llm-wiki-graph` (K1)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | Consumers: none needed beyond the runbook's fetch lane. Framework-dev repo only: the root `CLAUDE.md` `@`-import transcludes the register into every agent, in-repo paths only, and a missing target drops silently — which is why `check-claude-md-imports.sh` guards it | `cc-import-transcluded-into-subagent`, `cc-import-in-repo-only`, `cc-import-silent-drop-missing-target` |
| Codex | degraded | Consumers: none — no register digest belongs in any Codex brief. Framework-dev-on-Codex: an **instructed work-time read** from the `AGENTS.md` chain (which is broadcast, so it reaches subagents too). Degraded because an instruction is a weaker carrier than transclusion — it can be skipped | `cx#01-agents-md-chain-merge-and-override`, `cx#02-agents-md-reaches-subagent` (TODO-mint: both) |
| Grok | degraded | Consumers: none. Framework-dev-on-Grok: the same instructed work-time read, and never import-dependent — `@`-imports appear not to be followed | `grok-claude-import-not-followed-provisional`, `gk#01-orientation-files-discovered` (TODO-mint: the orientation-discovery fact) |
<!-- GOAL-BINDINGS:END -->

### G3 `pre-baked-tier-ladder` — model+effort rungs are structural, never per-dispatch advice

**Why:** a tier recommendation the orchestrator must remember to apply is re-litigated every
dispatch (M0). The rungs are pre-baked as named definitions precisely because the dispatch-time
effort lever does not work on the reference harness — the ladder's shape is a consequence of a
harness fact, which is why it needs a goal rather than a paragraph.

**Serves (opinion register):** `model-effort-ladder` (O13) · `effort-pinned-per-def` (O45)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | Per-definition `model:` + `effort:` frontmatter; a per-dispatch `effort` is accepted and silently discarded, so rungs must be defs. Two live hazards the playbook inherits: `CLAUDE_CODE_SUBAGENT_MODEL` outranks def frontmatter (a stray env var collapses the whole roster onto one tier), and the Haiku rung has no effort control at all. **Measured on the project-resident form**: the frontmatter probe wrote `.claude/agents/` defs, not a plugin — so this cell is not one of §8-C12's plugin-form inheritances | `cc-frontmatter-model-and-effort-live`, `cc-effort-param-silently-discarded`, `cc-env-override-outranks-frontmatter`, `haiku-no-effort-control` (caveat) |
| Codex | verified | Better than the reference: a role file resolves **both** model and effort per role, and repo-local `.codex/agents/` roles are honoured in a trusted project — so the ladder ships inside the repo with no silent-discard hazard | `codex-role-pins-model-and-effort`, `cx#05-project-local-agent-roles` (TODO-mint: the repo-local-roles fact) |
| Grok | provisional | `.grok/agents/*.md` definitions are the candidate carrier, but neither `reasoning_effort` nor `reasoningEffort` in a definition changed a child's effort in the dev run, and the model half is unmeasurable on a single-model account. If the dev run holds, this binding is `degraded`, not merely unproven — the effort half of the ladder would have no carrier | `gk-notes#08-effort-resolution`, `gk#50-manual-model-resolution` (TODO-mint: both) |
<!-- GOAL-BINDINGS:END -->

### G4 `knowledge-graph-root-loads` — the graph root auto-loads into every agent, subtree launchpads work

**Why:** every agent orients on the graph before working, and a critical rule is mirrored into the
nearest *loaded* orientation file rather than merely linked — both rest on the harness actually
loading the root (and subtree) file into **every** agent, main and sub. Where that load is
broadcast, the same fact is a hazard: nothing main-agent-only may live in an orientation file.

**Serves (opinion register):** `llm-wiki-graph` (K1) · `mirror-critical-rules-inline` (K6) ·
`orient-before-acting` (K7)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | `CLAUDE.md` loads into every agent including subagents; a subtree `CLAUDE.md` loads on interaction and its `@`-imports transclude like the root's. Read the subtree row as a measured rate on one version, not a harness guarantee | `cc-claude-md-reaches-subagent`, `cc-subtree-claude-md-transclusion`, `cc-import-transcluded-into-subagent` |
| Codex | verified | The `AGENTS.md` chain, root-down, broadcast into subagents. Two install hazards the playbook must handle: a directory's `AGENTS.override.md` silently **replaces** its sibling `AGENTS.md` (so writing one into such a directory is a no-op with no error), and a documented per-chain size cap — the cap is docs-derived, not probed here, so the playbook re-checks it rather than citing this row for it | `cx#01-agents-md-chain-merge-and-override`, `cx#02-agents-md-reaches-subagent` (TODO-mint: both) |
| Grok | verified | Every matching orientation filename loads together (a matcher, not a first-match), and orientation reaches subagents. The shared-surface hazard is double-loading: a repo carrying both `AGENTS.md` and `CLAUDE.md` gives a Grok session both, and Grok additionally reads much of the `.claude/` tree — which is why CC-shaped artifacts must be authored Grok-safe even in repos that never target Grok (§8-C3) | `gk#01-orientation-files-discovered`, `gk#03-orientation-reaches-subagent`, `gk#02-claude-compat-bleed` (TODO-mint: all three) |
<!-- GOAL-BINDINGS:END -->

### G5 `subagent-methodology-delivery` — each role's methodology rides a non-voluntary per-role carrier

**Why:** subagents get their methodology from their own definition, not from the brief and not from
a doc they might read — a carrier the agent must choose to load is a carrier that sometimes does
not load, and a role executing without its opinions is the failure the split exists to prevent.

**Serves (opinion register):** `opinions-not-tutorials` (M1) · `no-voluntary-invocation` (M5) ·
`principles-live-in-multiple-homes` (M2)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | Project-resident `.claude/agents/*.md` definitions, each resolving its own `model:`/`effort:` frontmatter. **Upgraded 2026-08-21** (was `provisional` pending the roster-scale render): the whole shipped roster now loads and dispatches from `.claude/` alone, which is what §8-C12 was waiting on for this cell. Two naming hazards the playbook inherits: project defs are exposed **bare**, in one flat list beside the harness's own built-ins, and a def whose `name:` carries a colon is not exposed at all and says nothing about it — so no plugin-style prefix can be restored on this roster | `cc-project-resident-binding-delivers`, `cc-project-agent-names-unnamespaced`, `cc-project-agent-name-colon-not-exposed`, `cc-frontmatter-model-and-effort-live` |
| Codex | verified | Role `developer_instructions` carry the methodology, and a `SubagentStart` hook matched on `agent_type` gives Codex a genuine per-subagent injection channel with no Claude Code counterpart | `cx#05-project-local-agent-roles`, `cx#04-subagentstart-injection-is-subagent-only` (TODO-mint: both) |
| Grok | provisional | `.grok/agents/*.md` definitions. Two install hazards from the dev run: frontmatter keys are camelCase and an unknown or misspelled key loads **without warning** (a silently inert def), and a definition parked under an orientation filename would be broadcast instead of scoped | `gk-notes#07-agent-frontmatter-schema` (TODO-mint) |
<!-- GOAL-BINDINGS:END -->

### G6 `non-voluntary-capability-surfaces` — commands and routed docs reach agents by dispatch, not listing luck

**Why:** M5's whole point — a capability offered in a listing is invoked at the model's discretion,
which is non-determinate; determinism outranks listing convenience. So the goal is not "ship
capabilities", it is "ship them on surfaces that are *reached*": def-directed reads (the agent is
already executing the def) and user-typed commands (the human fired it).

**Serves (opinion register):** `no-voluntary-invocation` (M5) · `one-idea-one-home` (K5)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | Project-resident `.claude/commands/`, whose namespace comes from the directory the file sits in — which is what keeps `/opinionate:audit` and `/opinionate:handoff` reachable under the names the corpus cites — plus repo-relative def-directed doc reads, the replacement for the retired plugin-root token. **Upgraded 2026-08-21 on two project-form legs and no more:** a command *exposed* under its cited name, and a def-directed read resolving. Command **execution** is not one of them — `$ARGUMENTS` expansion is measured on the retired plugin form only, reading rule 1 forbids transferring it, and it is live in the shipped audit command, so it is a named open gap, not a footnote (its plugin-form row is dropped from the evidence for the same reason its plugin-root twin was: that row's own currency note records it as no longer load-bearing for opinionate). The grade rests on the two measured legs because this goal's claim is that these surfaces are *reached* rather than chosen — an exposed command is one the human can type, a def-directed read is one the def already executes — whereas argument expansion is payload of an already-reached command, and it fails loudly on first use rather than silently, which is the failure mode M5 exists to prevent. Model-invocability, the proactive-firing half of CMD-handoff, stays `manual-only` | `cc-project-command-namespace-from-path`, `cc-project-def-directed-relative-read`, `cc-commands-model-invocable-manual` (caveat) |
| Codex | degraded | The def-directed half binds cleanly (a routed-doc read instructed from the role's `developer_instructions`). The command half has no non-voluntary analogue: Codex's shipped surface is **skills**, which register from user- and two repo-level paths and surface headless — a listing, i.e. precisely the voluntary invocation M5 rejects, and standing context every session pays for. Repo skills register while the project is still untrusted | `cx#05-project-local-agent-roles`, `cx#15-skills-surface-headless` (TODO-mint: both) |
| Grok | degraded | Same split, weaker floor: the def-directed half rides `.grok/agents/*.md` (provisional, see G5), and the skills surface — including a compat read of `.claude/skills/` and `.claude/commands/` — is again a listing, not a dispatch | `gk#02-claude-compat-bleed`, `gk-notes#07-agent-frontmatter-schema` (TODO-mint: both) |
<!-- GOAL-BINDINGS:END -->

### G7 `audit-runs-off-main-context` — the audit runs as parallel assessors out of the main context

**Why:** the audit is opinionate's central operation and it reads widely; running its assessors in
the main context spends the orchestrator's window on material only the synthesis needs. Whether the
fan-out can nest *inside* the auditor, or must run as a foreground batch in the main session, is a
harness fact — and it changes the auditor's own design, not just its speed.

**Serves (opinion register):** `audit-fan-out` (O36) · `delegate-by-default` (O1)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | A subagent can dispatch its own subagent, so the auditor fans out itself — but as a **foreground** batch: background fan-out inside a subagent bubbles duplicate task notifications to the root session | `cc-nested-fanout-works`, `cc-fanout-notification-bubbling-manual` (caveat) |
| Codex | degraded | Nesting is inconclusive-leaning-unavailable and the harness's own orchestration prompt says the opposite of what the probe observed — a live docs-vs-behaviour gap. Do not build on the lean: degrade to a main-session foreground batch | `cx#07-subagent-nesting-depth` (TODO-mint) |
| Grok | provisional | Depth-1 is documented and the mechanism was seen in a scratch recon run (the parent's rendered prompt names the spawn tool, the child's does not), but the probe has never completed. Same degradation as Codex if it holds | `gk-notes#12-subagent-nesting-depth` (TODO-mint) |
<!-- GOAL-BINDINGS:END -->

### G8 `occupancy-surfaces-at-bands` — live context occupancy surfaces to the main agent at bands

**Why:** context exhaustion arrives without warning and destroys in-flight state; the advisory
exists so the main agent prepares durable state at a yield boundary rather than being cut off
mid-request. It is advisory, never a gate — so a harness where the channel cannot reach the model
does not lose the opinion, it loses the *automation* of it.

**Serves (opinion register):** `context-pressure-advisory` (O43)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | provisional | A `Stop` hook (main-agent-only; subagents fire `SubagentStop`) whose `additionalContext` forces a continuation turn and sets `stop_hook_active` on the following call — the loop-guard the monitor debounces against. Band arithmetic needs the per-model window, and the transcript-derived debounce needs the injection's persisted shape, the compaction boundary entry, and the genuine-prompt discriminator — all `manual-only` or docs-read, and the window row's own model labels predate this corpus's naming. **Not upgraded 2026-08-21:** the carrier half is no longer the blocker — hooks declared in the project's own `.claude/settings.json` demonstrably fire, and exactly those — but the supporting tail is untouched by that record and still sits below record grade, which §7 rule 2 puts below `verified` | `cc-project-resident-binding-delivers`, `cc-stop-main-agent-only`, `cc-stop-injection-forces-continuation`, `cc-stop-injection-attachment-type-manual`, `cc-compact-boundary-entry-manual`, `cc-genuine-prompt-discriminator-manual`, `per-model-context-windows-manual` |
| Codex | degraded | `Stop` fires, and main-session-only — but its stdout is **not** a model-visible injection channel, unlike `SessionStart`/`SubagentStart`, and nothing forces a continuation. The advisory can fire once per session as intended; it must reach the user by some route other than injected context | `cx#14-stop-hook-injection-semantics` (TODO-mint) |
| Grok | unbound | `Stop`/`SubagentStop` are documented as the stdout-consuming events, but no probe has run, and the one adjacent measured fact points the wrong way: `SessionStart` stdout is ignored outright in the dev run. No mechanism claimed | `gk-notes#05-sessionstart-stdout-ignored` (TODO-mint) |
<!-- GOAL-BINDINGS:END -->

### G9 `install-hygiene-and-trust` — installs are repo-scoped, idempotent, and every trust act is an explicit user step

**Why:** the install writes methodology text into someone's repo. Repo-scoping keeps it reviewable
as a diff and reconcilable against the pinned upstream SHA; idempotence keeps re-running the audit
safe; and the harness's trust gate is the one act an installer must **never** forge — a record an
installer *could* write but must not, because forging it would execute repo-shipped code the human
never approved (O11's structural human gate).

**Serves (opinion register):** `hook-only-install-hygiene` (M6) · `rule-of-two` (O11) ·
`owner-preferences-root` (M0)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | provisional | File-written, project-resident install; the interactive trust dialog is the one reserved human act. The enablement probe established that the dialog's record is a file an installer *could* write — which is exactly why the playbook must not, and why the check is "did it fire", not "is the file there". **Not upgraded 2026-08-21:** the record covers a file-written project-resident tree *taking effect* — the repo-scoping half — but neither of the two things that hold this cell down: the trust act's only citation is still the retired plugin-enablement form, which no `cc-project-*` row replaces, and idempotence is unmeasured on any form | `cc-project-resident-binding-delivers`, `cc-enable#19-settings-declared-plugin-enablement` (TODO-mint) |
| Codex | verified | Two gates, both file-written: project-scoped `.codex/config.toml` and `.codex/hooks.json` are inert until `trust_level = "trusted"`, and hook trust is separately persistable — so an install can finish headless without the per-invocation bypass flag. Two scope caveats the playbook inherits: the hook-trust act is two-step and its hash must be **read back** from the harness (not derived by hashing the file), and it was measured for a user-level `hooks.json` only — the composition with the project gate is unmeasured | `codex-hook-trust-is-separate-act`, `cx#10-project-config-is-trust-gated`, `cx#11-project-hooks-are-trust-gated`, `cx#13-hook-trust-persisted-act` (TODO-mint: the three raw ids) |
| Grok | provisional | `--trust` / `trusted_folders.toml`, with a canonical-path hazard the installer must resolve before writing. Dev-run evidence only | `gk-notes#09-project-hooks-trust-gated` (TODO-mint) |
<!-- GOAL-BINDINGS:END -->

### G10 `background-delegation-protocol` — fire-and-forget delegation with notification wake

**Why:** a synchronous dispatch blocks the orchestrator, kills parallelism, and loses the steering
channel. The protocol only holds if the harness really does run dispatches asynchronously and wake
the caller on completion; where it does not, the orchestration section's advice inverts.

**Serves (opinion register):** `fire-and-forget-background-delegation` (O4) ·
`steer-resume-vs-fresh-spawn` (O5)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | A dispatch that does not specify `run_in_background` runs asynchronously and notifies on completion — the default *is* the protocol, so the brief's rule is "never opt out" rather than "remember to opt in". The steer half is weaker than the dispatch half: a message queued to a mid-turn agent is not reliably acted on, so a steer needs receipt confirmation | `cc-dispatch-defaults-to-background`, `cc-sendmessage-queued-to-running-agent-lost-manual` (caveat) |
| Codex | unbound | No probe covers dispatch asynchrony or a notification wake on Codex. Named gap, not a workaround — the evidence cell is empty because nothing here is evidence *for* a binding | — |
| Grok | unbound | A `background` spawn parameter is documented; nothing is probed, and the account-refused suite never reached it | — |
<!-- GOAL-BINDINGS:END -->

### G11 `frontier-tier-routing` — inherit seats ride the session's top model; consent surfaces below frontier

**Why:** the C-suite seats exist to run at whatever tier the user is already paying for — never
hardcoded above their ceiling — and the consent check exists so a user below the frontier tier is
told once, at the point where frontier reasoning actually pays off. Both need the harness to
resolve `inherit` and to let a running agent read its own model; where it cannot, the check must
degrade to silence rather than fabricate a model.

**Serves (opinion register):** `informed-tier-consent` (O39) · `frontier-lift-execution` (O44) ·
`model-effort-ladder` (O13)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | `model: inherit` frontmatter resolves to the session model; a per-dispatch `model` override is honoured and the subagent's own-model preamble still reflects it — which is both O44's frontier-lift lever and the readback O39's consent check reads. The env override outranks def frontmatter, so the same stray variable that collapses the ladder also collapses the seats. Current session-model id strings are confirmed live for two of the four rungs; the other two ids remain uncited and are flagged in the model register | `cc-frontmatter-model-and-effort-live`, `cc-model-override-honoured`, `cc-env-override-outranks-frontmatter`, `sonnet-and-haiku-ids-live` |
| Codex | verified | A role pins model and effort; omitting the model key is documented to take the parent's value (docs-only — the probed half is the explicit pin) | `codex-role-pins-model-and-effort` |
| Grok | unbound | Unmeasurable on a single-model account: an override and a default produce identical evidence, so any verdict would be a tautology. Not "no mechanism" — *no measurement possible here* | `gk#50-manual-model-resolution` (TODO-mint) |
<!-- GOAL-BINDINGS:END -->

### G12 `isolated-parallel-work` — independent parallel tasks can run in isolated checkouts from current head

**Why:** parallel delegation is only safe when independent tasks cannot collide in one working
tree, and isolation is only *useful* when the isolated agent starts from current head rather than
a stale base — an isolated run based on the wrong commit produces a merge the orchestrator must
untangle. Where the harness offers no isolation, the opinion inverts from "prefer worktrees for
independents" to "serialise or accept collision risk", which is a playbook-visible difference.

**Serves (opinion register):** `worktree-isolation-conditional` (O6)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | provisional | Per-dispatch worktree isolation honouring a `baseRef: head` setting, recommended into the project's `.claude/settings.json` by the install. Provisional: the supporting row is `manual-only`, which §7's authoring rule puts below the bar for a `verified` step. **Not upgraded 2026-08-21:** no `cc-project-*` row bears on this cell — isolation is a dispatch-time feature, not a carrier-form question, so the project-form record leaves the `manual-only` row exactly where it was | `cc-worktree-baseref-head-manual` |
| Codex | unbound | No isolation feature probed or recorded. The playbook step is a named gap; the opinion's "forbidden for chained work" half still applies unchanged, since it forbids rather than requires a mechanism | — |
| Grok | unbound | Same: nothing probed, nothing documented in the record | — |
<!-- GOAL-BINDINGS:END -->

### G13 `outside-in-verification-surface` — the verifier can drive the real running app from outside it

**Why:** "tests pass" is not verification; a change is proven by exercising the running app from
the outside. The verifier role therefore depends on the harness offering *some* app-driving
surface — and V6 already names the failure mode: if the surface is unavailable or unfit, the
verifier escalates rather than substituting a self-report. That escalation clause is only
honest if this goal's binding is stated per harness rather than assumed.

**Serves (opinion register):** `verify-via-verify-skill` (V6) · `running-app-is-the-proof` (V1)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | provisional | The harness's built-in `/verify` skill. The probe is `inconclusive` and settles nothing either way — the binary's string is equally consistent with a bundled skill and with a project-level one a project may override — so the verifier's "escalate if unavailable" clause is load-bearing today, not a fallback. **Not upgraded 2026-08-21:** no `cc-project-*` row bears on skill bundling — it is a harness-provisioning question, not a carrier-form one — and the probe stays `inconclusive` until its named manual procedure runs | `cc-verify-skill-bundling-inconclusive` |
| Codex | unbound | No verify-equivalent identified. The skills surface is the candidate carrier a future probe would test, not a binding | `cx#15-skills-surface-headless` (TODO-mint: candidate carrier only) |
| Grok | unbound | Same, with the compat read of `.claude/skills/` as the candidate carrier | `gk#02-claude-compat-bleed` (TODO-mint: candidate carrier only) |
<!-- GOAL-BINDINGS:END -->

## Inventory — every harness-pinned / model-pinned row

The audit §2's seed table did not do: every row carrying a decay-axis label that decays on a
**harness** or **model** change, accounted for. `market-pinned` rows are out of scope by
construction — they decay against platforms, not harnesses, and carry no delivery mechanism.

*2026-08-21 (task 80, register harness-neutrality — a dated note, the cells below are left as the
extraction recorded them):* the register's statements were generalised to opinions, mechanisms
cited from the homes column. The `harness-pinned` label was **dropped** from O4, O6, O14, O43, T23
and V6 — only their wording was pinned; the opinion stands on any harness and the goal (or, for the
ruled-out rows, the cited fact row) carries the currency. It is **kept** on O13, O39, O44, O45 and
K6, whose opinions exist *because of* a harness fact. Read an "axis" cell below for a dropped row as
"was harness-pinned at extraction; now cited from its goal".

### Decomposed

| register row | axis | goal(s) | why it decomposes |
|---|---|---|---|
| O4 `fire-and-forget-background-delegation` | harness-pinned | G10 | the protocol *is* a harness capability claim: default asynchrony plus a notification wake |
| O6 `worktree-isolation-conditional` | harness-pinned | G12 | the recommended `baseRef: head` setting is a real install step, and the isolation feature itself exists on one harness only |
| O13 `model-effort-ladder` | harness-pinned | G3, G11 | the ladder's *shape* (named defs, not dispatch advice) is a consequence of where the harness lets effort be set; the inherit seats are the routing half |
| O39 `informed-tier-consent` | harness-pinned | G11 | rests on an undocumented own-model signal; where it cannot be read the check must not fire |
| O43 `context-pressure-advisory` | harness-pinned | G8 | a hook-carried mechanism whose channel differs per harness |
| O44 `frontier-lift-execution` | harness-pinned | G11 | rests on the per-dispatch `model` override being honoured |
| O45 `effort-pinned-per-def` | harness-pinned | G3 | the silently-discarded dispatch parameter is the fact the whole roster design absorbs |
| K6 `mirror-critical-rules-inline` | harness-pinned | G4 | "loaded" is undocumented harness behaviour — the mirror is only worth doing where subtree files actually load |
| V6 `verify-via-verify-skill` | harness-pinned | G13 | names a harness-provided surface by name; its availability differs per harness and is unsettled even on the reference one |
| `haiku-no-effort-control` | model-pinned | G3 (evidence) | a fact the ladder's bottom rung is shaped by — cited inside a binding, not a goal of its own |
| `sonnet-and-haiku-ids-live` | model-pinned | G11 (evidence) | same: the id strings the routing and consent checks read back |
| `per-model-context-windows-manual` | model-pinned | G8 (evidence) | same: the denominator of the occupancy bands |

### Ruled out — with why

| register row | axis | why it is not a goal |
|---|---|---|
| O14 `parallel-peer-answers` | harness-pinned | the pinned fact is that a **peer CLI is installed and drivable on this machine** — a per-machine environment property, not a per-harness delivery binding. No playbook step can install a third-party CLI, and the opinion degrades gracefully (synthesise from the deep tier alone) when it is absent. A goal here would be three cells of "depends on the operator's laptop" |
| T23 `reference-screens-are-truth` | harness-pinned (venue) | the pinned thing is a **reference venue** in the wider product ecosystem, re-verified on an ecosystem change rather than a harness release. The doctrine itself is harness-free and already travels in the routed conformance doc and the roles that read it — i.e. it is delivered by G5/G6, and needs no binding of its own |
| M0 `owner-preferences-root` | — (root goal) | the trace target every goal serves, not a delivery mechanism. Decomposing it would make it a peer of the things that serve it |
| M1 `opinions-not-tutorials` | — | an authoring rule about what defs may contain; delivered by G5 as content |
| M3 `rationale-travels-with-the-rule` | — | authoring/sync discipline for the corpus, harness-free |
| M5 `no-voluntary-invocation` | — | decomposed *into* G6 (and G5) rather than ruled out — listed here only because it is an M-block row that is not itself a mechanism: it is the constraint the surfaces in G5/G6 must satisfy |
| M7 `sections-are-headings` | — | a corpus formatting convention; nothing installs it |
| `mk-*` rows | market-pinned | out of scope by construction: they decay against advertising platforms and answer engines, carry no delivery mechanism, and travel inside the marketing role prompts and routed docs |
| F1–F10 (Foundations block) | — | *2026-08-21 (task 84):* premises the other rows derive from (`docs/decisions/2026-08-21-register-derivation-hierarchy.md`), not delivery mechanics of their own — a foundation is what a dependant row's justification stacks on, and its delivery already lands wherever that dependant lands. F2 `substrate-varies-and-decays` is the *reason* the harness-pinned/model-pinned labels exist, not itself a pinned row |

### Delivery-surface rows that are not decay-labelled but land in a goal

Named so the trace is complete in both directions (a playbook step citing G1/G2/G4/G7/G9 must find
its opinion here):

| register row | goal(s) |
|---|---|
| M2 `principles-live-in-multiple-homes` | G1, G5 |
| M4 `principle-complete-brief` | G1 |
| M6 `hook-only-install-hygiene` (restated 2026-08-21: project-resident realisations of the goals) | G9, G1 |
| O1 `delegate-by-default` | G1, G7 |
| O5 `steer-resume-vs-fresh-spawn` | G10 |
| O11 `rule-of-two` | G9 |
| O36 `audit-fan-out` | G7 |
| K1 `llm-wiki-graph` | G2, G4 |
| K5 `one-idea-one-home` | G6 |
| K7 `orient-before-acting` | G4 |
| V1 `running-app-is-the-proof` | G13 |

## TODO-mint queue

Facts cited above by raw probe id because no register slug covers them yet. Minting a row is a
**semantic-lane, ratified** act (architecture §2a) and is deliberately *not* done here; each entry
below is a proposal for the next register sweep. The second-consumer rule makes the multiply-cited
ones the strongest candidates:

| fact (record id) | cited by | note |
|---|---|---|
| `cx#01-agents-md-chain-merge-and-override` | G2, G4 | second-consumer rule already satisfied — mint |
| `cx#02-agents-md-reaches-subagent` | G2, G4 | second-consumer rule already satisfied — mint |
| `cx#05-project-local-agent-roles` | G3, G5, G6 | three consumers — mint |
| `cx#03-sessionstart-fires-for-subagent` | G1 | the Codex brief-isolation fact |
| `cx#09-additional-context-threshold` | G1 | middle-elision truncation + the per-handler opt-out |
| `cx#04-subagentstart-injection-is-subagent-only` | G5 | no Claude Code counterpart |
| `cx#07-subagent-nesting-depth` | G7 | `inconclusive`; a row must carry that verdict, not the lean |
| `cx#10-project-config-is-trust-gated`, `cx#11-project-hooks-are-trust-gated`, `cx#13-hook-trust-persisted-act` | G9 | the three trust facts; 13 carries a scope caveat a one-line claim must not lose |
| `cx#14-stop-hook-injection-semantics` | G8 | answers the seed table's "unbound-pending-probe" |
| `cx#15-skills-surface-headless` | G6, G13 | second consumer satisfied — mint |
| `gk#01-orientation-files-discovered`, `gk#02-claude-compat-bleed`, `gk#03-orientation-reaches-subagent` | G2, G4, G6, G13 | Grok's three committed verdicts — the only Grok facts that would mint as non-provisional |
| `gk#50-manual-model-resolution` | G3, G11 | `manual-only` — mint with that verdict, not upgraded |
| `gk-notes#05`, `#07`, `#08`, `#09`, `#12` | G1, G3, G5, G6, G7, G8, G9 | all `[DEV-RUN]`/`[NO PASS]`: a row would land `provisional`, and T-1 is the promotion path |
| `cc-enable#19-settings-declared-plugin-enablement` | G9 | the trust-record fact; the retired plugin-enablement framing must not travel into the claim |

## Flagged for the owner

None of these items is decided here — a goal needing an opinion the register does not carry is a flag,
never a mint (root `CLAUDE.md`'s two-way fix); the mirror case is a flag on the same terms — a ratified opinion whose
mechanism no goal here binds (item 6), where naming the gap is this section's job and minting the
goal is a ratified act elsewhere.

1. **No goal below required a missing opinion.** G12 and G13 extend §2's ratified seed table with
   two rows, but both cite opinions that already exist (O6; V6/V1). They are additions to the
   *goal* layer only, made because the inventory found two harness-pinned rows the seed left
   unaccounted for and both imply real playbook steps: a recommended-settings write (G12) and a
   capability check with a named escalation (G13).
2. **An install step that traces to an opinion and to no goal: the auto-memory settings** (raised
   2026-08-21, task 77, from task 74's finding P-6). The Claude Code install writes
   `autoMemoryEnabled: true` and an in-repo `autoMemoryDirectory` — the `auditor` definition checks
   for both, and the after-action loop's promote-and-prune operates on that store — but O35
   `memory-as-capture-buffer` has **no goal row here**, so the step traces to an opinion and to
   nothing in this layer. By the two-way rule that is either a superfluous step or an incomplete
   goals layer, and it is not a playbook's call: minting a goal is ratified, never smuggled. The
   step is named in the playbook (§"The other settings this install writes") with that status
   stated, and its write is recorded in the alignment node's log rather than as a goal row. What is
   *not* in question is the opinion — only whether the settings write is a delivery goal in its own
   right or an implementation detail of one that already exists. **2026-08-21 (task 78) — carrier
   changed, status unchanged:** the write moved out of README's paste-this-in section and into the
   settings fragment's `recommended` block, so the install performs it instead of asking a human to
   remember (M0). That is a change of mechanism, not of trace: the step still cites O35 and still
   cites no goal, and it is still flagged here.
3. **§8-C12 understated the project-form evidence, and is now largely discharged.** C12 said the
   project form "rests on task 49's guide research (docs-derived) for agents". It did not: the
   frontmatter probe wrote project-resident `.claude/agents/` defs and spawned them, and G3's
   Claude Code cell has always graded on that directly rather than inheriting a plugin-form fact.
   As of 2026-08-21 most of the rest has landed — the roster-scale render (G5), and, of the pair
   C12 called least-evidenced, def-directed repo-relative reads whole and commands as far as
   *exposure* (G6). C12 stands where the record does not reach: command **execution** and its
   `$ARGUMENTS` expansion, still plugin-form only though the shipped audit command depends on
   them; the trust half of G9; and the tails of G8, G12 and G13 — those three never were
   carrier-form questions, so no re-render will move them, while the command-execution gap is one
   a probe could close.
4. **A mechanics row with no goal to point at: O7's reference inspector** (raised 2026-08-21, task
   80). O7 `transcript-recovery-via-inspector` is now stated harness-free (never read a transcript
   whole; inspect it through tooling that extracts only what the question needs), but its reference
   implementation — `methodology/scripts/inspect-agent.sh`, carried by the `agent-analyzer`
   definition — reads the reference harness's transcript format and nothing else; on another harness
   the transcript shape, location and the tool that compacts it all differ. That is a per-harness
   mechanism with **no goal row** here, so it sits in the same position as item 2: the opinion is not
   in question, only whether "an agent's transcript is inspectable compactly" is a delivery goal of
   its own or an implementation detail of the analyzer's role prompt (G5). Not minted here; the
   register row cites this item instead of a goal.
5. **O5's re-use mechanisms beyond steer/resume have no harness-register row on any harness**
   (raised 2026-08-21, task 88, with O5's restatement to owner ruling 7). The ruling names the
   family — wake a completed agent, steer a running one, fork a new agent from another's prebuilt
   context, "all the mechanisms a given harness affords for efficient re-use of already-established
   context" — and G10's Claude Code cell has evidence for the dispatch half plus a manual-only
   caveat on the steer half (`cc-dispatch-defaults-to-background`,
   `cc-sendmessage-queued-to-running-agent-lost-manual`). Nothing in `harness-register.md` covers
   waking a *completed* agent as a path in its own right — the SendMessage row mentions the idle
   "Resuming agent" path only in passing, as the contrast case for the steer failure it measured —
   and nothing at all, on any harness, covers forking an agent from another's prebuilt context. The
   gap is named, not filled: no row is invented here and G10's bindings are unchanged, so the
   restated opinion currently rides a goal whose evidence covers one of its three named mechanisms.
   What would close it is a probe pass per supported harness on the re-use mechanisms it affords,
   minting rows G10's cells can then cite.
6. **An opinion whose mechanism is a user-interaction surface, and no goal binds one** (raised
   2026-08-21, task 90, from owner ruling 8). O49 `choices-arrive-decidable` asks that options be
   *demonstrated* on a surface sized to the choice — a short reply in the conversation for a
   binary, a rendered page for anything multi-dimensional — and which surfaces exist at all (a
   published page, an inline rendered widget, a structured-question prompt with a description per
   option) is substrate, differing per harness and moving per release (F2). But **no goal here
   binds user-interaction surfaces, and no `harness-register.md` / `model-register.md` row records
   one on any harness**, so the row cites this flag instead of a `→ G<n>`. Not in question: the
   opinion (ratified, ruling 8) or the reference implementation's naming of this harness's forms
   (ruling 4). Open: whether "the orchestrator can put a rendered, decidable choice in front of the
   user" is a delivery goal in its own right — which would want probe-grade rows per harness before
   a goal could grade anything, since the owner's own 2026-08-21 verdict was that this harness's
   structured-question form was too dense for a six-way ratification — or a property of the
   conversation surface that no install step touches, in which case it belongs in the Ruled-out
   inventory with a why. Minting either is ratified, never smuggled (the two-way fix).
