# Task 61 — Root-goal restatement (M0) + repo-wide coherence sweep

## Brief

- **Orient** — Owner ruling (2026-08-20, verbatim): "the overall goal is to ensure that a methodology is inlined into a given project so that various harnesses (and models) are applied to accord with the opinion register — i.e. it's a way for people to track their opinions on methodology and ensure that they are applied across projects … It should be designed to be forked and modified in terms of opinions and then (re)applied to repos. It's essential that this is through the whole repo and nothing conflicts with this goal." Provenance homes already carrying it: the positioning node's owner-refinement block (`docs/design/2026-08-20-opinionate-positioning.md` header) and the README (task 59, second pass). Canonical opinion home: register row **M0** (`owner-preferences-root`).
- **Specify** — (1) **Restate M0** in the opinion register to the ruling above (fork→modify-opinions→(re)apply-to-repos as the intended lifecycle; register = tracked opinions; projects = unit of application; harnesses+models = varying substrate applied in accord), updating M0's homes column and syncing every listed home (CM, README refs, register preamble, CMO's M0 edition) per the sync runbook — rationale travels (M3). (2) **Root `CLAUDE.md`**: rewrite the identity framing — line 1's "This is a plugin repository" and the "What is Opinionate?" paragraph — to the ruling (the plugin is the Claude Code *binding*, not the identity); generalise the "optimise for the *current* harness" overriding-goal paragraph to *each supported harness and model, at its current version, per the harness/model registers* (cite them — they exist now); keep the 50-line cap; `AGENTS.md` is a symlink, no separate edit. (3) **Conflict sweep**: grep living surfaces for framings that contradict the goal — single-harness identity claims, component-first "is a plugin" statements, any fork story not shaped fork→modify→reapply — fix mechanically where the fix is name/framing-level, and **flag (never silently rewrite) anything where the fix would change a ratified decision's substance**. Dated historical records untouched (kept-rule). Success: `check-hooks.sh` green (M0 edits touch checksummed/guarded surfaces — verify the guards), sweep findings listed in the Outcome with fixed-vs-flagged split.
- **Why** — The root goal is the trace-target for every other clause (PD5 applied to the repo itself); a corpus whose root file contradicts its ratified goal trains every future session on the wrong thesis.
- **Verified vs assumed** — Verified: the ruling is the owner's words; positioning + architecture both ratified. Assumed: task 60's register migration has landed before this dispatches (checked at dispatch time — do not run concurrently with a register-editing sibling).
- **Not / exit** — NOT new positioning prose beyond the ruling (the ratified positioning + owner refinement are the wording sources); NOT the register decay-axis work (task 60's); dated records untouched. Exit: committed, suites green, Outcome carries the sweep inventory.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — **blocked on task 60 landing** (same-file collision on the register); explicit-path staging vs tasks 57/58
- **Established facts** — owner ruling recorded here + positioning node; README second pass in flight carries it
- **Pending goals / next step** — dispatch after task 60 + its review land

## Outcome

**DONE — 2026-08-20.** Commits `cbc8c25` (moves 1+2) and `a57ca20` (move 3). All suites green:
`check-hooks.sh` plus `check-{claude-md-imports,json-valid,component-frontmatter,register-integrity,shared-principle-checksums,version-in-context}.sh`.

### Move 1 — M0 restated + homes synced

M0 now states: a methodology **inlined into a project** so whichever **harness and model** works
there operates **in accord with this register**; the register is how a person **tracks their
opinions on methodology** and ensures they are **applied across projects**; the lifecycle is
**fork → modify the opinions → (re)apply to repos**; harnesses and models are the varying
*substrate*, never the identity; **nothing anywhere in the repo may conflict with this goal**.
The structural-delivery clause (the enforcement wedge the ratified positioning hangs on) is kept,
with its why now explicit — *an opinion you must remember to apply is not tracked, it is
re-litigated*. Dated as `ratified 2026-07-07; restated to the owner's ruling 2026-08-20`, plus a
`w:` pointer to the positioning node's owner-refinement block where the ruling lives verbatim.

Homes, synced together per `runbooks/sync-a-shared-principle.md` (rationale travelling, M3):

| home | action |
|---|---|
| register row M0 | restated (above) |
| register preamble | names the register as the fork surface + the change-row → sync-homes → re-apply loop |
| CM (root `CLAUDE.md`) | move 2 below |
| CMO `c` | **deliberately unchanged** — its M0 edition is a lane-specific *extension* (the agentic-stack thesis and its can't-claim-it-unwired tooth), not a copy of the root statement, so it carried no framing to sync |
| README | **not edited** — owned by the in-flight task-59 lane (see Flagged) |

### Move 2 — root `CLAUDE.md` re-identified

Line 1 now reads "the opinionate framework repo — the Claude Code plugin … is one harness
*binding*, not the product". The What-is paragraph states the ruling directly and cites M0 with
its no-conflict tooth. The fork story gains its re-apply half. The overriding design goal
generalises from "optimise for the *current* harness" to "**each supported harness and model, at
its current version**", citing both analysis registers (`harness-register.md`, `model-register.md`)
and naming currency as a maintained property. §How-the-methodology-reaches-agents now marks the
main-agent/subagent split as cross-harness doctrine and the SessionStart hook as the Claude Code
binding's mechanism. **49 lines** (cap holds). `AGENTS.md` is a symlink — no separate edit.

### Move 3 — conflict sweep (fixed vs flagged)

Swept living surfaces for four conflict classes: single-harness identity claims, component-first
"is a plugin" definitions, truncated fork stories, single-project framings. Dated records
(`docs/decisions/`, `docs/design/`, `docs/audits/`, `docs/research/`, `scripts/probes/`, `DONE.md`,
`tasks/`) untouched per the kept-rule.

**FIXED — 9 files, all mechanical (no ratified decision changed substance):**

| # | surface | conflict | fix |
|---|---|---|---|
| 1 | `plugins/opinionate/.claude-plugin/plugin.json` | "Opinionate enhances **Claude Code** so it builds software more intelligently" — the sharpest surviving single-harness identity claim, and user-visible; it also **contradicted root `marketplace.json`**, which already carries the ratified line | aligned to `marketplace.json` |
| 2 | `opinion-register.md` (Markers legend + 2 headings) | harness decay axis spelled "any **Claude Code** change" while `harness-register.md` already said "a harness release" — the register disagreed with its own sibling | generalised; legend citation repointed at CM's restated goal |
| 3 | `opinion-register.md` §Components | fork story truncated at "deletes or replaces the component" | completed to M0's full lifecycle |
| 4 | `opinion-register.md` M6 | "installs nothing per-project", defined by one binding's mechanics, in apparent tension with M0's "inlined into a project" one row above | scoped to the Claude Code binding + explicit reconciliation note (see **Interpretation** below) |
| 5 | `agents/auditor.md` (×3) | the audit's setup premise stated as one binding's hook mechanics with no qualifier — a fork governing a repo through another harness inherits a check that **cannot** be true there | scoped, with that failure mode named so the auditor says so instead of reporting an absent hook as a finding |
| 6 | `docs/main-agent-delivery.md` | reasons entirely from Claude Code primitives; unqualified it reads as "opinionate can only work this way" | scope header: the split is cross-harness doctrine, the hook is one binding's realisation |
| 7 | `hooks/opinionate-main-context.sh` | same, in the comment header; "no per-project install" reads as a framework-wide property | binding qualifier + narrowed to "no per-project install of **delivery machinery**" |
| 8 | `docs/model-performance-sources.md` | "we pin models inside **Claude Code**" (line 12 of the same file already said "inside a specific harness") | generalised — which also sharpens *why* that source was selected: the register must hold for each supported harness/model **pair** |
| 9 | `runbooks/re-probe-the-harness.md` | stated a **competing overriding design goal** ("optimise for the *current* harness") — the strongest surviving rival root-goal statement | synced to CM's restated goal; re-probing reframed as how currency is maintained *in service of* M0, not a goal of its own. **Principle-sync of a home that cites CM, not a new decision** — move 2 carried the ratified generalisation |
| 10 | `runbooks/add-a-subagent.md` | defined a subagent purely by its **files** (def + brief + README), never requiring an opinion-register row — opinion-last, in a repo whose register says every component *is* an opinion | `AG-` row added as checklist **step 1**, before the def, with a matching verify line. Aligns the runbook to an **existing** ratified rule (register §Components + "every clause serves the register"), does not mint one |
| 11 | `runbooks/cut-a-release.md` | "ship a new version of the opinionate **plugin**" — the framework's only version number framed as a CC-plugin release | versioned artifact named as the **opinion corpus**; version-location fact accurate and unchanged |

**FLAGGED — not fixed:**

1. **`agents/constraint-reinforcer.md:55` — SUBSTANTIVE, needs an owner ruling.**
   > "**The project's `CLAUDE.md` is the project's own file.** Don't import opinionate's methodology into it — that's the hook's job."

   As written this forbids precisely what the ruling's words name ("a methodology is **inlined into
   a given project**") and delegates the job to a Claude-Code hook as if that were the only channel.
   **Provenance of the rule it would reverse:** ratified and recorded in
   `plugins/opinionate/docs/main-agent-delivery.md` ("Why the brief can't just go in CLAUDE.md") and
   `docs/decisions/2026-07-activate-command-rejection.md` (maintainer-ratified 2026-07-10, which
   names **M0's structural-delivery clause** as the clause that proposal would have amended). The
   open question is what "inlined" means — register-inlined (the methodology's *effect* reaches the
   project) vs brief-inlined (text copied into `CLAUDE.md`). Not editable without that ruling.

2. **The same nothing-copied-in rule underlying `main-agent-delivery.md` and M6.** Both were scoped
   mechanically (fixes 4, 6); *reversing* "never copied into the project" is the same one-way door
   as item 1 and was not touched.

3. **`README.md` — M0 home, owned by the in-flight task-59 lane.** Not edited. For that lane:
   README **already carries the ruling** — line 7 states it near-verbatim ("keep your methodology in
   one place you can track and evolve over time, and have it applied to every project you work in —
   so that whichever harness and whichever model runs there … Fork it, change the opinions, apply it
   to your repos again"). So this is coherent, not a conflict. Two optional touch-ups for that lane
   only: line 141's `## Fork it` section states the fork half without the **re-apply** half; and
   M0's homes column still reads "README (intro + problem + Fork-it)" — worth confirming those three
   anchors still name the right sections after the task-59 rewrite.

4. **`plugins/opinionate/docs/managing-promode-retirement.md` — no edit.** A dated *decided* record
   ("Status: decided", old `plugins/promode/` + `PROMODE_MAIN_AGENT.md` paths) that happens to live
   in the living docs tree rather than under `docs/decisions/`. Kept-rule applies to its text;
   whether to **relocate** it (and sweep its stale `promode` paths) is a separate call, not this
   task's.

5. **`agents/agent-analyzer.md:3` — no edit.** "analyzes Claude Code agent transcripts" is accurate
   harness *mechanics* (`inspect-agent.sh` parses Claude Code JSONL), not an identity claim.

**Clean, for the record:** the brief (`OPINIONATE_MAIN_AGENT.md`), all other agent defs, the
commands, the marketing / `discovery-to-determinism` / `reference-conformance` / `gherkin-style` /
`agent-knowledge-wiki` docs, both new registers, `RUNBOOKS.md`, `IDEAS.md`,
`runbooks/verify-hook-delivery.md`, `runbooks/sync-a-shared-principle.md`, and `scripts/**` comments
— Claude Code appears there only as harness mechanics.

### Interpretation stated (confirm at review)

Fix 4 added to M6: *"This is not in tension with M0's 'inlined into a project': what gets inlined is
the methodology's **effect** (and the knowledge graph the project owns), never a copied brief."*
This is entailed jointly by two already-ratified decisions (the brief-out-of-`CLAUDE.md` delivery
decision, and the architecture's "alignment state lives in the repo's knowledge graph"), so it is
recorded as reconciliation rather than a new call — but it **is** an interpretation of the same
"inlined" question flagged in item 1, so it should be confirmed (or overruled) at review.

### Not verified / assumptions

- No behavioural test exists for prose coherence; verification was the deterministic guard suite
  (which covers hook sizes, chunk registration, agent gating, checksummed families, frontmatter,
  JSON validity, `@`-imports, register integrity) plus the read-and-judge sweep. Coherence itself is
  reviewer-judged, not machine-checked.
- The sweep's breadth came from a delegated read-only pass over the living surfaces; I re-read and
  adjudicated each finding before acting, but a framing conflict phrased in wording neither of us
  grepped for could remain.
- README's state is a **snapshot** taken mid-edit while the task-59 lane was in flight; its line
  numbers and exact wording may have moved since.
- `playbooks/`, `goals/`, and `INSTALL.md` do **not** exist in this worktree yet, so `CLAUDE.md`'s
  new cross-harness sentence cites the ratified architecture doc rather than a playbook path, and
  says the playbook tree is not built yet.
- Assumed task 60's register migration had landed: confirmed on disk (word-label decay axes present,
  both new registers present, `check-register-integrity.sh` green).
