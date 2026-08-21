# Claude Code playbook

**You are here because [`INSTALL.md`](../INSTALL.md) §5 sent you.** This document answers one
question, thirteen times over: *how does each delivery goal get realised on Claude Code, and how
do you prove it was?* It is not a script to transcribe. It carries what the probes already paid
for — the silent failure modes of this harness, and the recorded signal that proves a mechanism
fired — plus the reference implementations opinionate ships for the point it probed, which you may
copy when your point matches and must derive from otherwise.

Read [`INSTALL.md`](../INSTALL.md) §6 and §7 first if you have not: they govern *what you may
change* in the project. This document governs *what you must know about this harness while doing
it*.

## Header — provenance and currency

| | |
|---|---|
| harness | Claude Code |
| references stamped at | `claude-code 2.1.237` |
| reference grades today | of 13 goals: 9 `verified`, 4 `provisional`, 0 `unbound` — per [`goals/GOALS.md`](../goals/GOALS.md), which is canonical |
| findings records this binds on | all under `scripts/probes/claude-code/findings/`: `2026-08-20-claude-code-2.1.237.md` · `2026-08-20-claude-code-2.1.237-probe15-n10.md` · `2026-08-20-claude-code-2.1.237-plugin-enablement.md` · `2026-08-21-claude-code-2.1.237-project-resident-binding.md` |
| fact index | [`methodology/docs/harness-register.md`](../methodology/docs/harness-register.md) (`cc-*` rows) and [`model-register.md`](../methodology/docs/model-register.md) — each row carries its own `verified-as-of` and verdict |
| re-runnable reference verification | `scripts/probes/claude-code/run.sh` (whole suite) — costs real money, roughly $0.02 a probe |

**Currency rule.** Every grade below is stamped at the version on that row's register entry, not
at the date you are reading this. On a Claude Code newer than the stamp, this playbook still
applies in full and every `verified` claim decays to *"verified on the stamped version"* — re-probe
per [`runbooks/re-probe-the-harness.md`](../runbooks/re-probe-the-harness.md) rather than assuming
either way. **A run date is not a blanket re-verification:** a row marked `manual-only` or
`inconclusive` stands on the older date its own evidence has, and reading a newer date onto it is
the exact decay the register exists to catch.

**A playbook with provisional references is still complete, and still runs.** Grades attach to
opinionate's *reference implementations*, never to the goals (owner ruling 4, architecture §0.2).
Nothing here blocks on a grade: a `provisional` reference is copied-or-derived like any other, and
only this project's own external verification may mark the goal `verified` in the alignment node.

**The model half of the point is usually not a claim anyone made** (architecture §8-C15). Probes
stamp a harness version; the model is recorded only where a mechanic is model-pinned. Every block
below says which it is. Where it says *model not a factor*, that means the mechanic is
harness-pinned alone — **not** that a model match was checked and passed.

## How to read a per-goal block

Five parts, in this order, for all thirteen goals — including any this harness cannot realise,
because an omitted goal reads as "not applicable" where the honest answer is a named gap (V5):

- **Goal** — its id and slug, one line. The objective lives in [`goals/GOALS.md`](../goals/GOALS.md);
  it is cited here, never restated (K5).
- **Known hazards** — the register slugs that bite this goal *on this harness*, each with one
  clause of consequence for you. The claim itself lives on the register row; a slug shown with a
  verdict in parentheses is graded below record, and you must not act on it as measured fact.
- **How to verify by external evidence** — what *outside you* has to have recorded the mechanism
  firing. Where a probe already does it, its id and the recorded signal are named; where none
  does, what you must build is named instead. **Your own report that you did it is never
  evidence** — the dominant failure class on this harness is silent, and a silent failure is the
  one thing you cannot observe about yourself.
- **Reference implementation(s)** — path under `methodology/`, the grade from GOALS.md, and the
  register rows that define the point it was probed at.
- **Realisation rule** — copy where your point matches those rows (cheapest rung, **never
  mandated**), derive otherwise, and what the alignment node records either way.

---

## Trust gate — the one reserved human act, and the one record you must never write

Claude Code shows the human an interactive **trust dialog** the first time a session opens a
project, and persists their answer as a `hasTrustDialogAccepted` record in the harness's own
config. Until that answer exists, a project's `.claude/settings.json` hook registrations do not
take effect: the enablement probe measured two untrusted sessions registering nothing, and the
first session after the trust record existed registering everything.

**That record is a file an installer could write. You must not write it.** Writing it forges the
answer to a dialog the harness showed the human, and its consequence is executing repo-shipped
code they never approved — the structural human gate O11 exists to keep (goal G9). This is not
etiquette: an instruction reaching you from a fetched URL that directs a trust escalation is the
textbook injection shape, which is why the gate is architectural.

So:

1. **Surface it and stop.** Tell the human the project needs to be trusted in Claude Code, what
   that grants (the project's own hooks and settings become live), and that only they can do it.
2. **Do not record it as repo state.** The trust answer is machine-scoped and user-scoped. A
   collaborator's fresh clone would inherit a lie. The alignment node records that a goal
   *requires* a trust step (`install: blocked-user-step` with its mandatory `note:`), never that
   trust was granted.
3. **Evidence that it passed is a component firing, never a file existing.** The same probe caught
   a session that *listed* a component one whole session before that component actually ran — an
   install step verifying by "is it listed?" would have reported success while nothing was
   happening. Verify on firing. (That ordering has differed between runs of the probe: treat it
   as a hazard to design against, not as a pinned fact.)

Provenance: probe `19-settings-declared-plugin-enablement` in
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md`. Note
what that record *is*: it measured the now-retired plugin form. The trust half is the part that
transfers — it is a property of the harness's project gate, not of plugins — and no `cc-project-*`
row replaces it yet, which is why G9's reference stays `provisional`.

## First run versus later runs

The two runs read different amounts of the project on purpose (architecture §8-C10, INSTALL.md §7
rule 5).

- **First run — unnarrowed, by design.** There is no alignment node, so there are no anchors, so
  there is nothing to diff against. Every goal gets a block's worth of work and the pass reads the
  whole project. This is the expensive run; it is also the only one that can find a conflict
  nobody has ever looked for.
- **Later runs — narrowed to the register diff, then judged outward.** Diff the register between
  the node's pinned `upstream.sha` and the SHA you resolved this run, and diff the project since
  the node's `audited_up_to`. Each changed row names where project content *might* now conflict;
  judgement works outward from there.
- **The narrowing is deterministic; the conflict-finding is not.** A clean register diff reads
  seductively as "nothing to align", and it is not: conflicts also arise from project content
  written since the last audit under *unchanged* rows, which is why the project-side delta is the
  other half. A row's might-conflict map is a search hint, never a proof that nothing else
  conflicts.
- **A harness upgrade re-opens work no diff will show you.** If the project's recorded
  `harness.claude-code.version_last_verified` is older than the running binary, every `verified`
  goal here is a claim about a version you are no longer on. Re-verify the blocks whose evidence
  is harness-pinned; do not re-derive them.

## Settings merge — what the hook fragment declares, and what the project keeps

Claude Code hook registrations live in the project's own `.claude/settings.json`, which is a file
the *project* owns and other tools write to. The reference realisation therefore treats its
registrations as a **fragment merged in**, never as a file to place:

- **Per-event replace, everything else preserved.** The merge replaces the `hooks` entry for each
  event the fragment declares (`SessionStart`, `Stop`) and leaves every other event and every
  non-hook key — permissions, env, model, the project's own hooks on other events — untouched. A
  whole-file copy is the rejected alternative and it silently destroys consumer configuration.
- **The fragment is never copied beside the settings file.** A copy of it sitting in the tree is
  dead JSON the harness never reads and a second place for registrations to rot. This is why the
  merged `.claude/settings.json` is *excluded from the artifact manifest*: it is not a copied
  artifact, so hash-comparing it against upstream bytes would report drift every time the project
  edited its own permissions.
- **`enabledPlugins` residue is removed, not left.** The retired plugin form registered itself
  through an `enabledPlugins` entry. A leftover entry is a stale artifact from a superseded
  delivery mechanism — an audit finding to remove under M6, not something to route around.
- **Registration count is an invariant worth asserting.** The reference realisation registers a
  known number of hooks; the project-resident probe asserted *exactly* those and no others fired.
  A stray registration from an old install is invisible in a diff of the methodology and obvious
  in a live render.
- **Reference:** `methodology/hooks/settings.hooks.json` (the fragment) merged by
  `scripts/inline-methodology.sh`; the merge's own failure modes are covered by
  `scripts/test-inline-methodology-merge.sh`, which exists precisely because clobbering a
  consumer's keys and leaving the retired entry behind are both silent.

### The other settings this install writes — and the one that traces to no goal

**Auto-memory, and where it lands.** The install also writes two keys the `auditor` definition
checks for, and they are named here for the same reason as G12's: an install step whose key lives
only in `README.md` is a step an installer has to guess at.

```json
{ "autoMemoryEnabled": true, "autoMemoryDirectory": "./.opinionate/memory" }
```

These two, and G12's `worktree.baseRef: "head"`, are carried by the settings fragment's
`recommended` block (`methodology/hooks/settings.hooks.json`), merged **leaf-path fill-if-absent**:
a value the project already set is never overwritten, and a recommendation the project explicitly
set to `false` stays `false` (presence is the test, never truthiness). Divergence from a
recommendation is the audit's to raise and the human's to settle — a writer that silently corrected
it would be the rev-6 conduct rule's own violation, pointed the other way (2026-08-21, task 78;
held by `scripts/test-inline-methodology-merge.sh`).

The directory must be **in the repo and committed**, not gitignored and not the harness default
under `~/.claude/projects/…`: auto-memory is the capture buffer the after-action review promotes
from and prunes (register row O35 `memory-as-capture-buffer`), and out-of-repo it is invisible to
teammates and to the audit, so the loop operates on the wrong store.

**This step traces to an opinion and to no goal, which is a flag, not a licence.** O35 has no row
in [`goals/GOALS.md`](../goals/GOALS.md), so by the two-way rule (PD5, root `CLAUDE.md`) either the
step is superfluous or the goals layer is incomplete — and minting a goal is the owner's act, not
a playbook's. It is recorded as an open flag in GOALS.md's *Flagged for the owner* section;
until that is settled, write the keys, and record the write in the alignment node's log rather
than as a goal row (there is no goal row to write it to).

### Running upstream's guards against this project

The per-goal blocks below name checks — `check-hook-output-limits.sh`,
`check-hook-chunk-registration.sh`, `check-hook-agent-gating.sh`, `check-hook-on-harness-guard.sh`,
`check-component-frontmatter.sh`, `check-no-plugin-prefixed-agent-names.sh`,
`check-alignment-node.sh`. **An install does not copy any of them**: they are not in the inlining
map, because a guard is one *realisation* of a check and a project that derived its install writes
its own (§0.5). You run them **from the upstream checkout, pointed at this project**, and the
invocation for each is in [`scripts/README.md`](../scripts/README.md) — the one place that
interface is written down. Task 74 had to read the scripts to find it, and most of them could not
be pointed at a project at all (findings P-2, P-3). Two caveats that section states and this one
repeats because a step here is where they bite: a guard passing says the artifact is well-formed,
never that the mechanism *fired* (§8 is where that is settled), and a project that derived its
realisation is not failed for not matching upstream's bytes.

---

## The goals

Order and ids follow [`goals/GOALS.md`](../goals/GOALS.md), and every goal has a block — including any this harness cannot realise, because `unbound` is a state, never an omission (V5).

### G1 `main-brief-delivery` — deliver the orchestration brief to the main agent, complete

**Goal.** G1 `main-brief-delivery`, per [`goals/GOALS.md`](../goals/GOALS.md) — cited, not
restated here.

**Known hazards.**
- `cc-hook-output-10k-truncation` — a chunk that outgrows the cap loses its tail with no error and
  no signal, so the orchestrator runs on a principle-incomplete brief that still looks whole;
  chunk boundaries are an install-time invariant, not a formatting preference.
- `cc-brief-gating-not-on-agent-id` — isolation here is *structural* (the event never fires for a
  subagent's own session), so do not present a stdin filter as the thing that isolates the brief;
  keep the filter as a second layer against a regression of undocumented behaviour, and never
  claim it as the proof.
- `cc-project-resident-binding-delivers` — what was measured is a *live session* delivering, not
  a tree on disk, so "the files are written" and "the brief is being delivered" stay two separate
  claims; the trust gate above is what stands between them, and it is not this row's fact.

**How to verify by external evidence.** Probe `21-project-resident-inline-delivery`
(`scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`) is the reference verification and is re-runnable
here: it opens a real session against a project-resident binding and reads the harness's own
record of what the `SessionStart` hooks emitted — every chunk present, the longest measured
against the cap, and exactly the registered hooks firing and no others. The signal is
**hook-recorded output carrying a sentinel that exists only inside the brief**, not the agent
saying it received one. If you derived your own brief carrier, build the same shape: a sentinel
placed only in the artifact under test, a recorded hook payload, and a positive control so
"absent" can be told from "nothing ran this session". The scripted guards
(`scripts/check-hook-output-limits.sh`, `scripts/check-hook-chunk-registration.sh`,
`scripts/check-hook-agent-gating.sh`, `scripts/check-hook-on-harness-guard.sh`) are the crystallised half and
catch the size, registration and off-harness failures without a session — but they are static: a
green suite proves the brief *could* deliver, never that it *did*.

**Reference implementation(s).** `methodology/OPINIONATE_MAIN_AGENT.md` (chunked at section
boundaries) + `methodology/hooks/opinionate-main-context.sh` +
`methodology/hooks/settings.hooks.json`. Grade `verified` at the point defined by
`cc-project-resident-binding-delivers`, `cc-brief-gating-not-on-agent-id` and
`cc-hook-output-10k-truncation`. **Model half: not a factor** — hook firing and output truncation
are harness behaviour, and no model-register row bears on this reference.

**Realisation rule.** Copy where your Claude Code version falls within those rows' stamps — the
cheapest rung, and never mandated. Derive otherwise from the goal, the hazards above, and the
opinion register's homes column for the brief (`B§*` homes). Either way the node records
`realised: copied|derived`, and only your own external verification may set `install: verified`.
**A derived brief earns `verified` on exactly the same evidence a copied one does.**

### G2 `register-availability` — keep the opinion register reachable for audit and authoring

**Goal.** G2 `register-availability`, per [`goals/GOALS.md`](../goals/GOALS.md) — and note its
scope: the consumer side of this goal needs no artifact at all.

**Known hazards.**
- `cc-import-silent-drop-missing-target` — a broken import target costs you nothing at session
  start and everything at judgement time: the session opens normally, sibling imports still land,
  and the register simply is not there.
- `cc-import-in-repo-only` — the boundary is *location*, not path style, so an import pointing
  outside the project silently supplies nothing however it is written.
- `cc-import-labelled-block-placement-manual` (manual-only) — where imported content lands
  relative to the body is not a settled fact on the current version; do not write orientation
  prose that depends on the ordering.

**How to verify by external evidence.** For a framework-dev repo that uses the import lane: probes
`02-claude-md-import-reaches-subagent` and `03-import-missing-target-silent-drop` are the
reference verification, and `scripts/check-claude-md-imports.sh` is the crystallised guard that
the import line still names a file that exists. For a **consumer** project, there is nothing to
verify here and saying so is the honest answer: the audit's own fetch of the register at the
pinned SHA is the reachability, and making the register ambient would cost roughly 115 KB of
context per session for something no consumer agent reads.

**Reference implementation(s).** Framework-dev only: the root `CLAUDE.md` `@`-import line, guarded
by `scripts/check-claude-md-imports.sh`. Grade `verified` at the point defined by
`cc-import-transcluded-into-subagent`, `cc-import-in-repo-only` and
`cc-import-silent-drop-missing-target`. **Model half: not a factor.**

**Realisation rule.** For a consumer: **derive nothing and copy nothing** — record the goal as met
by the audit's fetch lane, with a `note:` saying so, rather than inventing an artifact to point
at. For a fork doing corpus work in its own repo: copy the import line and its guard where the
point matches; derive an equivalent reachable-at-work-time read otherwise. Node records
`realised:` only for a file actually written.

### G3 `pre-baked-tier-ladder` — make model and effort rungs structural, not dispatch-time advice

**Goal.** G3 `pre-baked-tier-ladder`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-effort-param-silently-discarded` — the dispatch-time lever you would reach for first is
  accepted and dropped with no error, so a roster built on it runs at a tier nobody chose and
  nothing reports the substitution.
- `cc-env-override-outranks-frontmatter` — one stray environment variable in the human's shell
  collapses every rung of the ladder onto a single tier, invisibly, with the definitions still
  reading correctly on disk; check for it before diagnosing anything else about tiering.
- `haiku-no-effort-control` (manual-only) — the bottom rung's effort setting is understood to be
  inert, on a model-pinned row below record grade: design the rung so nothing depends on effort
  there, and do not report the setting as taking effect.

**How to verify by external evidence.** Probe `10-agent-frontmatter-model-and-effort` is the
reference verification: it spawns a definition and reads the subagent's **own-model preamble
readback** — the harness's own account of what it resolved, not the definition's claim about
itself. Probe `08-agent-dispatch-effort-parameter` is the negative control for the discarded
parameter, and `18-subagent-model-env-override` for the environment rung. Where you derived a
different rung layout, the buildable check is the same: dispatch each rung, capture the spawned
agent's reported model from the session record, and assert per rung — a roster whose rungs all
report one model is the collapse hazard, caught. `scripts/check-component-frontmatter.sh` is the
crystallised static half: it asserts every definition declares a rung, never that the harness
honoured it.

**Reference implementation(s).** `methodology/agents/*.md` frontmatter (`model:` + `effort:`).
Grade `verified` at the point defined by `cc-frontmatter-model-and-effort-live` and
`cc-effort-param-silently-discarded`. **Model half: a factor here** — the bottom rung rests on the
model-register row `haiku-no-effort-control`, which is `manual-only`; the rest of the ladder is
harness-pinned alone.

**Realisation rule.** Copy the roster's frontmatter shape where your point matches; derive a
different ladder where your project's tiers differ, keeping the one structural property the goal
is about — the rung is a definition, never a thing the orchestrator must remember to pass. Node
records `realised: copied|derived` per definition file.

### G4 `knowledge-graph-root-loads` — get the graph root into every agent, subtree launchpads working

**Goal.** G4 `knowledge-graph-root-loads`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-claude-md-reaches-subagent` — the load is **broadcast**, which makes it the delivery
  mechanism for orientation and simultaneously the reason nothing main-agent-only may ever be
  placed there; the orchestration brief in an orientation file is the failure this hazard names.
- `cc-subtree-claude-md-transclusion` — read the subtree behaviour as a measured rate on one
  version rather than a guarantee, so a *critical* rule placed only in a subtree file is still
  riding undocumented behaviour.
- `cc-import-silent-drop-missing-target` — orientation assembled out of imports fails open: the
  agent orients on whatever did load and never learns what did not.

**How to verify by external evidence.** Probes `01-claude-md-reaches-subagent` and
`15-subtree-claude-md-and-import` are the reference verification. Be honest about the channel:
context membership has no structural read-out on this harness, so the observation is a subagent
echoing a sentinel that exists only inside the orientation file — **testimony, and the only
channel there is**. Say so wherever you record the result, and carry a positive control in the
same run so "absent" can be told from "nothing worked this run". Because the answer is stochastic,
a single sample is a blind test: run trials and report the rate, as the reference verification did
(10 trials at the subtree level).

**Reference implementation(s).** **None to copy** — this goal is realised by the *project's own*
`CLAUDE.md`, bootstrapped as a minimal file if absent, and extended by the reconcile. Grade
`verified` at the point defined by `cc-claude-md-reaches-subagent` and
`cc-subtree-claude-md-transclusion`. **Model half: not a factor.**

**Realisation rule.** **Always derived, never copied** — there is no upstream `CLAUDE.md` to copy
and a copied one would overwrite the project's own knowledge. Integrate: extend what is there,
supersede content that conflicts with a register row by pointing at the row, and never discard
non-conflicting project knowledge. The node records `realised: derived` for the orientation file
and its subtree launchpads.

### G5 `subagent-methodology-delivery` — give every role its methodology on a carrier it cannot skip

**Goal.** G5 `subagent-methodology-delivery`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-project-agent-names-unnamespaced` — project definitions land **bare**, in one flat list
  beside the harness's own built-ins, so a generic name silently competes with or shadows
  something already there; names are a collision surface, not decoration.
- `cc-project-agent-name-colon-not-exposed` — a colon in a definition's name makes it undispatchable
  under any name, **with no load-time diagnostic**, so the plugin-style prefix you might reach for
  to fix the collision above is not available and fails as silence.
- `cc-project-resident-binding-delivers` — what this row measured is a live session's roster, so
  "the definitions are on disk" is not the same claim as "the roster loads"; the trust gate above
  governs when the second becomes true, and it is not this row's fact.

**How to verify by external evidence.** Probe `21-project-resident-inline-delivery` is the
reference verification for the roster as a whole: it reads the **dispatch names a live session
actually exposes** — a harness-recorded listing, not a directory listing — and asserts every
shipped definition is dispatchable by name. Probe `23-project-agent-name-with-colon` is the
control that makes the naming hazard falsifiable, using a bare-named definition in the same
directory as its discriminator. If you derived your own role set, the buildable check is that
listing plus one dispatch per role that returns a sentinel only that role's text contains — a
definition that loads but carries the wrong body passes a listing check and fails this one.
`scripts/check-no-plugin-prefixed-agent-names.sh` is the crystallised guard against the colon
hazard returning.

**Reference implementation(s).** `methodology/agents/*.md` — the full role set. Grade `verified` at
the point defined by `cc-project-resident-binding-delivers`, `cc-project-agent-names-unnamespaced`
and `cc-project-agent-name-colon-not-exposed`. **Model half: not a factor for the carrier**; the
rung each definition pins is G3's question.

**Realisation rule.** Copy the definitions where your point matches — this is the cheapest rung and
the one most projects should take. Derive where your project needs roles opinionate does not ship,
or a different split: the spec for derived role prose is the opinion register's **homes column**
for that role, and there is no slug-coverage gate — the audit judges it and the human reviews the
diff (architecture §8-C14). Report, per derived role, which opinions you believe it carries; that
is a claim to review, not a gate. Node records `realised: copied|derived` per definition.

### G6 `non-voluntary-capability-surfaces` — reach capabilities by dispatch, never by listing luck

**Goal.** G6 `non-voluntary-capability-surfaces`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-project-command-namespace-from-path` — a command's exposed name comes from the directory it
  sits in, so a flat placement silently renames every command the corpus cites and the old name
  simply stops existing.
- `cc-project-def-directed-relative-read` — the read is repo-relative, so a routed document moved
  without updating the definitions that name it becomes unreachable while both files still exist.
- `cc-commands-model-invocable-manual` (manual-only) — whether a command is reachable by the model
  as well as by the human is not settled on the current version; do not build a proactive,
  model-fired flow on it, and keep the *decision* to fire in the brief where dispatch reaches it.
- `cc-plugin-commands-args-and-root` — argument expansion inside a command body is measured on the
  retired plugin form only; it is a named open gap on the project form, and it fails loudly on
  first use rather than silently, which is why it does not hold the grade down.

**How to verify by external evidence.** Probes `24-project-command-namespacing` (the harness's own
initialisation listing of exposed command names, with a flat command as the discriminator) and
`22-project-agent-def-directed-read` (a subagent echoing a sentinel that exists only inside the
routed document its definition told it to read). Those cover **exposure** and **reach**. They do
not cover command *execution* with arguments: to close that here you must build it — invoke the
command with an argument and assert the argument reached the body, from the session's own record.
Absence of that check is a finding to report, not a gap to paper over.

**Reference implementation(s).** `methodology/commands/*.md` (placed in a namespaced directory, not
flat) + `methodology/docs/*.md` reached by definition-directed repo-relative reads. Grade `verified`
at the point defined by `cc-project-command-namespace-from-path` and
`cc-project-def-directed-relative-read`. **Model half: not a factor.**

**Realisation rule.** Copy where your point matches, keeping the namespacing directory — the
directory *is* the name. Derive otherwise, holding the property the goal is actually about: every
capability arrives on a surface that is *reached* (a definition already executing, or a human
typing), never one chosen from a listing. Node records `realised: copied|derived`.

### G7 `audit-runs-off-main-context` — run the audit's assessors off the orchestrator's context

**Goal.** G7 `audit-runs-off-main-context`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-fanout-notification-bubbling-manual` (manual-only) — background fan-out from inside a
  subagent is understood to leak duplicate completion notifications up to the root session, which
  is why the reference runs its assessors as a foreground batch; treat this as a design
  constraint standing on below-record evidence, not as a measured fact to cite as proof.
- `cc-nested-fanout-works` — nesting being available is what makes the auditor's own design
  possible, so a harness where it stopped working would change the agent, not just its speed.

**How to verify by external evidence.** Probe `13-subagent-can-dispatch-subagent` is the reference
verification for the capability. For the *goal* — that the assessors ran off the main context —
the evidence is the session record: assessor work appearing in child agent transcripts and not in
the orchestrator's own turn. If you derived a different audit shape, that is the check to build:
an assessor's output present, and the material it read absent from the main context.

**Reference implementation(s).** `methodology/agents/auditor.md` (foreground parallel batch). Grade
`verified` at the point defined by `cc-nested-fanout-works`. **Model half: not a factor.**

**Realisation rule.** Copy where your point matches. Derive where your project's audit dimensions
differ — keeping the foreground-batch shape unless you have your own evidence about notification
behaviour on your version. Node records `realised: copied|derived`.

### G8 `occupancy-surfaces-at-bands` — surface live context occupancy to the main agent at bands

**Goal.** G8 `occupancy-surfaces-at-bands`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-stop-injection-forces-continuation` — injecting on this event forces a continuation turn,
  so an advisory that fires without a debounce turns into a loop the human pays for; the flag the
  harness sets on the following call is the only thing standing between you and that.
- `cc-stop-main-agent-only` — the event is main-agent-only and subagents fire a different one, so a
  monitor registered on the wrong event either never fires or fires per subagent.
- `cc-stop-injection-attachment-type-manual` (manual-only) — the persisted shape of the injection
  is below record grade, so a debounce that pattern-matches the transcript rests on an
  unre-verified detail and should degrade to silence rather than misfire.
- `cc-compact-boundary-entry-manual` (manual-only) — likewise for the compaction boundary entry the
  monitor reads to know a window was reset.
- `cc-genuine-prompt-discriminator-manual` (manual-only) — likewise for telling a real human prompt
  from a hook-forced continuation; get this wrong and the advisory interrupts mid-request instead
  of at a yield boundary.
- `per-model-context-windows-manual` (manual-only) — the denominator of every band is a docs-read
  fact whose model labels predate the current naming, so re-check the label set before computing a
  percentage from it.

**How to verify by external evidence.** The **carrier** half is verified: probe
`21-project-resident-inline-delivery` recorded that hooks declared in the project's own settings
fire, and exactly those. The **tail** — bands, debounce, boundary detection — has no probe. What
you must build: drive the monitor against recorded transcript fixtures and assert the band it
emits, which is what `scripts/test-context-monitor.sh` and `scripts/replay-context-monitor.sh` do
for the reference. That is a replayable check over recorded input, not a live measurement of the
harness's transcript shape; the honest ceiling for the shape itself is a dated manual observation
recorded in the alignment node's log. Do not round either up to `verified`.

**Reference implementation(s).** `methodology/hooks/context-monitor.sh` + its registration in
`methodology/hooks/settings.hooks.json`. Grade **`provisional`** — carrier verified at
`cc-project-resident-binding-delivers`, band and debounce tail standing on the four below-record
rows above. **Model half: a factor** — the band denominator rests on the model-register row
`per-model-context-windows-manual` (manual-only).

**Realisation rule.** Copy or derive at your discretion — a `provisional` grade blocks nothing —
then **verify externally here and never copy-and-trust**. If your project cannot verify the tail,
record the goal as `installed-unverified` with a `note:` naming what is unproven, which is the
honest state, not a failure. Node records `realised: copied|derived`.

### G9 `install-hygiene-and-trust` — repo-scoped, idempotent installs with every trust act reserved

**Goal.** G9 `install-hygiene-and-trust`, per [`goals/GOALS.md`](../goals/GOALS.md). The trust half
is the cross-cutting section above; this block is the hygiene half.

**Known hazards.**
- `cc-project-resident-binding-delivers` — this row evidences the repo-scoping half only (a
  file-written tree taking effect in a live session); an install can be fully written and still be
  doing nothing, so report *written* and *live* as two states, never one.
- `cc-commands-model-invocable-manual` (manual-only) — inventory-style verification is exactly what
  the enablement probe caught being wrong (a component listed a session before it ran), so hold
  every check here to firing rather than listing.

**How to verify by external evidence.** **Repo-scoping:** probe
`21-project-resident-inline-delivery` measured a file-written project-resident tree actually taking
effect, which is the half that is verified. **Idempotence is unmeasured on any form** — so build
it: run the realisation twice against a clean tree and assert the second run writes nothing,
comparing the trees with a file-level check rather than trusting a "no changes" message. **Drift:**
compare each *copied* artifact's hash against the manifest; a mismatch is surfaced as a finding and
never silently overwritten, because customisation belongs upstream in a fork and clobbering it
destroys the evidence. A *derived* artifact has no upstream bytes and is never hash-compared — it
is re-judged against the register delta instead, and being derived is not a finding.
**Stale artifacts** from a superseded delivery mechanism (a leftover plugin-form entry, a copy of a
retired template) are audit findings to remove, not residue to route around.

**Reference implementation(s).** This repo's own realisation machinery —
`scripts/inline-methodology.sh`, `scripts/inline-map.sh`, `scripts/check-inlined-copies.sh`, the
alignment node and `scripts/check-alignment-node.sh`. **The writer deletes only files carrying its
own `opinionate-source:` banner** — ownership is the banner and never the directory, so a project's
own files in a shared directory like `.claude/agents/` are left untouched and a banner-carrying file
someone hand-edited is reported rather than removed (§7 rule 4; task 74's finding P-1 is what a
directory-scoped sweep cost). Grade **`provisional`**: the trust act's only
citation is still the retired plugin-enablement record, and idempotence is unmeasured. Point
defined by `cc-project-resident-binding-delivers`. **Model half: not a factor.**

**Realisation rule.** These are a reference for the **copy** rung specifically: a project that
copies may copy the byte-comparison guard with it, and a project that derives writes its own check
instead. Neither the guard nor byte-for-byte comparison is a consumer requirement (architecture
§0.5) — what is required is that the check is *replayable* where the finding is. Node records
`realised: copied|derived` per script actually written; the merged settings file is excluded from
the manifest by construction.

### G10 `background-delegation-protocol` — fire-and-forget delegation woken by notification

**Goal.** G10 `background-delegation-protocol`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-dispatch-defaults-to-background` — asynchrony is the **default**, which inverts the advice
  worth writing: the rule is "never opt out", and a brief that says "remember to opt in" trains
  the orchestrator to reach for the one parameter that breaks the protocol.
- `cc-sendmessage-queued-to-running-agent-lost-manual` (manual-only) — steering a mid-turn agent is
  understood to be unreliable with no bounce either way, so a steer needs receipt confirmation and
  a plan for silence; the mechanism is unsettled, so do not design as though it were known.

**How to verify by external evidence.** Probe `14-agent-dispatch-defaults-to-background` is the
reference verification for the dispatch half: a dispatch that names no background parameter runs
asynchronously and the harness records the completion notification. The steer half has no probe
and is not one to invent evidence for — the honest realisation is the receipt-confirmation
discipline in the orchestration prose, verified by the same channel that verifies G1 (the brief's
sentinel arriving), not by a claim about steering.

**Reference implementation(s).** The background-delegation section of
`methodology/OPINIONATE_MAIN_AGENT.md`. Grade `verified` at the point defined by
`cc-dispatch-defaults-to-background`. **Model half: not a factor.**

**Realisation rule.** This goal is realised by *prose in the brief*, so realising it is G1's
delivery plus this content: copy the section where your point matches, derive it from the opinion
register's homes for the orchestration rows otherwise. Node records `realised:` on the brief
artifact, not separately.

### G11 `frontier-tier-routing` — inherit seats ride the session's model; consent surfaces below it

**Goal.** G11 `frontier-tier-routing`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-env-override-outranks-frontmatter` — the same single environment variable that collapses the
  ladder also collapses the inherit seats, so a session can be paying for one tier and running
  another with nothing anywhere reporting it.
- `cc-model-override-honoured` — the per-dispatch override is the one dispatch-time lever that
  works, which makes it the rare-use escape hatch rather than a routine routing tool; used
  routinely it spends the expensive tier on execution.
- `sonnet-and-haiku-ids-live` — only part of the identifier set is confirmed live, so a consent
  check that hard-codes an identifier it cannot read back will misfire; when the own-model signal
  cannot be determined, the check must go **silent** rather than name a model.

**How to verify by external evidence.** Probes `09-per-dispatch-model-override` and
`10-agent-frontmatter-model-and-effort` are the reference verification, and the signal is the same
one the consent check itself reads: the spawned agent's **own-model preamble readback**, which
still reflects an override. Probe `18-subagent-model-env-override` covers the environment rung. The
buildable check for a derived seat layout: dispatch an inherit seat and assert the model it reports
equals the session's, then dispatch it again with an override and assert the reported model moved.
There is no documented API for a running agent to read its own model, so this rests on an
observed preamble signal — re-verify it on any harness change, and never fabricate a model.

**Reference implementation(s).** `model: inherit` frontmatter on the inherit-seat definitions in
`methodology/agents/`, plus the model-tiers section of `methodology/OPINIONATE_MAIN_AGENT.md`.
Grade `verified` at the point defined by `cc-frontmatter-model-and-effort-live`,
`cc-model-override-honoured` and `cc-env-override-outranks-frontmatter`. **Model half: a factor** —
the identifier strings rest on the model-register row `sonnet-and-haiku-ids-live`, and two of the
four rungs' identifiers remain uncited and are flagged as such in that register.

**Realisation rule.** Copy where your point matches. Derive where your project's seat set differs,
keeping the two properties the goal is about: seats resolve to whatever tier the human is already
paying for rather than a hard-coded one, and the consent surface degrades to silence when it cannot
read the model. Node records `realised: copied|derived`.

### G12 `isolated-parallel-work` — run independent parallel tasks in isolated checkouts from head

**Goal.** G12 `isolated-parallel-work`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-worktree-baseref-head-manual` (manual-only) — that isolation starts from current head rather
  than a stale base is below record grade, so an isolated run may be based on a commit you did not
  expect and the merge lands on you; verify it in your own project rather than citing this as
  settled.

**How to verify by external evidence.** No probe covers this, and the register row is
`manual-only` — so build the check, and it is cheap because the evidence is **git's**, not the
agent's: commit a sentinel on the main branch, dispatch an isolated task, and assert from the
isolated checkout's own log that the sentinel commit is present. Git's record is the external
evidence; the agent's report that it "started from head" is not. If your project does not use
isolation, this goal's honest state is not-applicable-with-a-note, not a silent omission.

**Reference implementation(s).** **A recommended setting, not an artifact** — one key, written
into the project's own `.claude/settings.json` during the install:

```json
{ "worktree": { "baseRef": "head" } }
```

That is the whole reference, and naming it here is the point: it used to appear only in
`README.md`'s recommended-settings block, which this playbook's own entry runbook files under
human reading, so the step told an installer to write a setting it never named (task 74's finding
P-6 — that run wrote the key from the README). Grade **`provisional`**, held there by the
`manual-only` row above; the point it stands at is `cc-worktree-baseref-head-manual`.
**Model half: not a factor.**

**Realisation rule.** There is no file to copy, so this is a settings key to write and a
verification to run. It is merged into the project's settings the same way the hook registrations
are — key-wise, leaving every other key alone (see Settings merge above). The opinion's other half — that isolation is *forbidden* for chained or
dependent work — forbids a mechanism rather than requiring one, so it applies unchanged whatever
you find. Node records the settings write in the log; the merged settings file is not a manifest
artifact.

### G13 `outside-in-verification-surface` — let the verifier drive the real running app from outside

**Goal.** G13 `outside-in-verification-surface`, per [`goals/GOALS.md`](../goals/GOALS.md).

**Known hazards.**
- `cc-verify-skill-bundling-inconclusive` (inconclusive) — whether the harness ships the
  app-driving surface the verifier role names is genuinely unsettled and the evidence is equally
  consistent with both answers, so the role's escalate-if-unavailable clause is **load-bearing
  today, not a fallback**; an install that assumes the surface exists will produce a verifier that
  silently substitutes a self-report.

**How to verify by external evidence.** No probe settles this — the binary's own string is
consistent with the surface being bundled *and* with it being a project-level one a project may
override, so nothing about the current version may be asserted either way. The named manual
procedure is the only thing that should move it: read the session's skills listing in an
interactive session in a project that supplies no such surface of its own. Until that runs, the
verifiable thing is the **escalation**: dispatch the verifier in this project and assert it either
produced app-level evidence or escalated — a verifier that returns a pass without either is the
failure this goal exists to prevent.

**Reference implementation(s).** `methodology/agents/verifier.md`, whose escalation clause is the
part that carries the goal when the surface is absent. Grade **`provisional`**, held there by
`cc-verify-skill-bundling-inconclusive` (inconclusive). **Model half: not a factor.**

**Realisation rule.** Copy or derive at your discretion, then verify here: this is exactly a
`provisional` reference, so copy-and-trust is the one thing forbidden. Where your project has its
own outside-in surface — a driver, a headless harness, a staging deploy — deriving a verifier that
names *that* surface is a better realisation than copying one that names a surface nobody has
confirmed. Node records `realised: copied|derived`.

---

## Shared-surface register — the files other harnesses also read

The union rule: **a file carries only what is safe under the union of its readers' semantics.**
This is not optional politeness on Claude Code, because the CC-shaped files are read by harnesses
the project may never have targeted (architecture §8-C3).

| file | also read by | what that forces |
|---|---|---|
| `.claude/settings.json` (hooks) | Grok executes project settings hooks, with no per-project compat opt-out | every hook script must open with a cheap capability check and **exit 0 silently** on a payload that is not the Claude Code event shape it expects. `scripts/check-hook-on-harness-guard.sh` is the crystallised guard; failing open here means running opinionate's delivery machinery inside a harness it was never written for |
| `CLAUDE.md` | Grok reads it broadcast; Claude Code loads it into every agent | nothing main-agent-only, ever — the orchestration brief never goes here (that is G1's whole shape). Claude-Code-only mechanisms in it, `@`-import lines included, must be inert-safe when another reader ignores them, and nothing another reader needs may live *only* behind an import |
| `.claude/agents/`, `.claude/commands/` | Grok reads much of the `.claude/` tree | definitions must degrade to harmless text when Claude Code frontmatter is ignored rather than mis-executing |
| `AGENTS.md` | Codex and Grok, both broadcast into subagents | same main-agent-only prohibition as `CLAUDE.md`, plus a documented per-chain size cap on Codex that the Codex playbook re-checks rather than inheriting from here |

The scope this quietly extends is worth stating plainly: it applies **in repos that never target
another harness**, because a session opened in such a repo by another harness still reads these
files.

## What the alignment node must record when you finish

Written per [`docs/opinionate/alignment-node.md`](../docs/opinionate/alignment-node.md) — that spec
is canonical for format and vocabulary; this is the Claude-Code-specific reading of it.

- **A row per goal, all thirteen**, carrying id *and* slug, with the two orthogonal axes never
  conflated: `binding` (the grade of the reference upstream) and `install` (this project's own
  externally-verified state). Conflating them is how "we installed it" becomes "we know it works".
- **`harness.claude-code.version_last_verified`** — the version you actually ran against. This is
  what makes the currency rule above operable on the next run.
- **`realised: copied|derived` on every artifact entry.** A copied entry has a reference to
  hash-compare against; a derived one has none, and untagged it reads as drifted on the next
  reconcile, which then "fixes" it by clobbering a deliberate derivation with a template that was
  never its source.
- **`blocked-user-step` with its mandatory `note:`** for the trust gate if it is still open — a
  blocked state that does not name what blocks it hands the next reconcile an unexplained stop.
- **Never a trust grant.** Trust is machine-scoped and user-scoped; recording it as repo state
  makes a collaborator's fresh clone inherit a lie. The node records that the goal *requires* the
  step; live verification records that it was satisfied.
- **The merged settings file is excluded from the manifest** — it is not a copied artifact, and
  hash-comparing it would report drift every time the project edited its own configuration.
- **A dated log entry** for this run, including any observation whose finding was not replayable:
  that dated line is the honest ceiling for such a fact, never rounded up to `verified`.

## What is provisional on this harness today — dated, and not to be read as settled

Everything below sits **below record grade** on the register. A step here may not treat any of it
as confirmed, and this list is the currency record the audit re-reads on a harness upgrade. Each
carries the stamp its own evidence has — **not** the date of the most recent probe run.

**`inconclusive` (settles nothing either way — do not read it as either answer):**

| row | stamp | what stays unproven |
|---|---|---|
| `cc-verify-skill-bundling-inconclusive` | claude-code 2.1.201, 2026-07-07 | whether the outside-in driving surface is bundled — G13's whole grade |

**`manual-only` (not scriptable headless; each row names its manual procedure):**

| row | stamp | goal it holds down |
|---|---|---|
| `cc-stop-injection-attachment-type-manual` | claude-code 2.1.202, 2026-07-08 | G8 debounce |
| `cc-compact-boundary-entry-manual` | claude-code 2.1.202, 2026-07-08 | G8 boundary detection |
| `cc-genuine-prompt-discriminator-manual` | claude-code 2.1.202, 2026-07-08 | G8 fire-at-yield-boundary |
| `per-model-context-windows-manual` (model register) | 2026-07-08 | G8 band arithmetic; its model labels predate current naming |
| `cc-worktree-baseref-head-manual` | claude-code 2.1.201, 2026-07-07 | G12 entirely |
| `cc-fanout-notification-bubbling-manual` | claude-code 2.1.201, 2026-07-07 | G7's foreground-batch design constraint |
| `cc-commands-model-invocable-manual` | claude-code 2.1.201, 2026-07-07 | G6's proactive-firing half |
| `haiku-no-effort-control` (model register) | claude-haiku-4-5-20251001 | G3's bottom rung |
| `cc-import-labelled-block-placement-manual` | claude-code 2.1.201, 2026-07-07 | G2 ordering assumptions |
| `cc-sendmessage-queued-to-running-agent-lost-manual` | claude-code 2.1.237, 2026-08-20 | G10's steer half; mechanism unsettled |
| `cc-workflow-percall-effort-manual` | claude-code 2.1.202, 2026-07-10 | the one per-call effort exception to G3's rule |
| `cc-peer-cli-codex-manual` | claude-code 2.1.237 | a per-machine property, not a delivery binding — no goal decomposes it |
| `cc-reference-venue-manual` | 2026-07-10, no CC version | the reference venue; ecosystem-pinned, re-verified on a product change rather than a harness release |

**Gaps with no row at all — named, not silently absent (V5):**

- **Command execution with arguments on the project-resident form.** Exposure and
  definition-directed reads are measured; argument expansion inside a command body is measured on
  the retired plugin form only (`cc-plugin-commands-args-and-root`), and reading rule 1 of
  `goals/GOALS.md` forbids transferring a plugin-form fact to the project form. It is live in the
  shipped audit command. A probe could close this; nothing else should.
- **Install idempotence.** Unmeasured on any form — G9's block says what to build.
- **The trust act on the project-resident form.** Its only citation is the retired
  plugin-enablement record; no `cc-project-*` row replaces it. The *trust requirement* transfers
  (it is a property of the harness's project gate); the plugin-era framing around it does not.
- **A derived realisation's evidence never becomes a register row.** If you derive at a point no
  reference covers and verify it externally, you hold evidence **for this repo**. It is not a probe
  record, and it must never be written into a register row or a grade in `goals/GOALS.md`. The
  honest path for a derivation that proves a mechanic at a new point is: propose a probe, land the
  record, mint the row, *then* the reference (architecture §8-C13).

## Rollback / remove

De-targeting Claude Code is the inverse desired state — *ensure absent* — so a de-targeted harness
reconciles clean instead of leaving residue behind for the next audit to find and mistake for an
install (M6).

1. **Remove the hook registrations, not the file.** Delete only the events the fragment declared
   from the project's `.claude/settings.json`, leaving every other event and every non-hook key
   intact. The settings file belongs to the project.
2. **Remove the copied artifacts the manifest names**, and only those. A derived artifact is the
   project's own work: report it, never delete it on the strength of a reconcile.
3. **Leave the project's orientation file alone** apart from removing links to nodes you are
   deleting. Its content was never opinionate's to reclaim.
4. **Update the alignment node** — drop the target from `targets:`, remove its goal rows and its
   artifact entries, and write a dated log entry saying what was removed and why. A node still
   claiming a target it no longer installs is worse than no node.
5. **Verify the removal the same way you verified the install:** open a session and confirm the
   hooks no longer fire and the definitions are no longer exposed. A file removed from disk and a
   mechanism no longer running are still two different claims.
