# Opinionate

**Strong opinions, structurally enforced.**

Opinionate turns your engineering opinions into your coding agents' operating mode — enforced structurally, session after session, so you are never the enforcement.

**The goal in one sentence:** keep the methodology you — or your organisation — stand behind in one place you can track and evolve over time, and have it built into every project you work in, so that whichever harness and whichever model runs there, the agents work in accord with your opinion register. Fork it, change the opinions, apply it to your repos again.

It is an *opinion framework for coding agents*. What you probably do today is a hand-written `CLAUDE.md`, a folder of rules files, a library of skills — per repo, per harness, unenforced. Rules files and skills are suggestions the model may or may not take. Opinionate's surfaces are non-voluntary — dispatch, a gated hook, an imported register — so the opinions arrive whether or not anything remembers to invoke them.

**The opinions are built into the repo, not carried around.** Opinionate is how a person — or an organisation setting one standard across its repos — establishes and maintains their opinions on how AI software development should work *in a project*. The opinions live in the project's own files, versioned and reviewed like the rest of it, rather than in a preference set somebody carries from machine to machine. The point of putting them there is that the project makes the most of the harnesses it uses: Claude Code, Codex and Grok Build are the popular ones today, and the graded table below says exactly how far support for each currently goes. Forkable, inspectable, and nobody pretends these particular opinions are objectively correct — that is what the fork is for.

**How the register reaches your projects.** Your opinions live once, as rows in the [opinion register](methodology/docs/opinion-register.md): a stable slug, a one-line statement, and the exact files that carry it. Those files *are* the working prompts — the main-agent brief, the agent definitions, the routed mechanics docs — so changing a row and syncing its homes is what changes how your agents behave, and the register stays a readable record of what you currently think. **Installs are project-resident and reconciled, with no packaging on any harness** (owner ruling, 2026-08-20): the audit realises each delivery goal in your project — copying opinionate's reference implementation where your harness and model match the point it was probed at, deriving one where they don't — verifies every mechanic by external evidence, and records the result in an alignment node it reconciles on re-run. *(Owner ruling 4, 2026-08-21, supersedes the earlier "the methodology text is copied into your project's own files, hashed and tracked, and `/opinionate:audit` reconciles drift" reading — copying is the cheapest rung, never the definition: [decision node](docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md).)* Enablement's one reserved human act per harness is its trust gate ([probe 19](scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md) — trust is the reserved act; the enablement-mechanics half of that record is superseded by the ruling above). **T-9a (2026-08-20) retired the Claude Code plugin form entirely — no plugin packaging on any harness, full stop.** **T-9b (2026-08-21) cut this repo over to that form: opinionate now runs on its own inlined `.claude/`, and a real session was measured delivering the whole brief, the whole roster and nothing else ([record](scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md)).** What is still **not built** is the generalisation: the one-URL install that does the same to *your* repo, on any supported harness, and reconciles it on re-run. Today that copy is a repo-local script here, not a playbook you can point at your project: see the [support table](#harness-support) below and the [honesty ledger](#whats-verified-and-what-isnt).

## Harness support

Opinionate is built and running on Claude Code. The other two — Codex and Grok Build — are **probed, not yet installable**: the delivery surfaces are mapped and recorded, the install path is designed and ratified but not built (see [what's designed and not yet built](#whats-verified-and-what-isnt)). The table names each one by its CLI, which is what the probe records measured (Grok Build's is `grok`).

| Harness | Status | Evidence |
|---|---|---|
| Claude Code | **Binding proven, no install path for your repo yet.** No plugin packaging (T-9a, 2026-08-20); the hook script, 19 agent definitions, 2 commands and a `settings.hooks.json` fragment are **reference implementations** under `methodology/` (grades per goal in `goals/GOALS.md`), and T-9b (2026-08-21) inlined them into **this** repo's `.claude/`, where a live session measured them working. What is missing is the playbook that does that to a consumer repo (T-4b) | [probe record, 2.1.237](scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md) — 16 confirmed · 1 diverged · 1 inconclusive · 12 manual-only; [project-resident binding, 2026-08-21](scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md) — 4 confirmed |
| Codex CLI | **Probed, no install path yet.** Orientation chain, per-role model+effort pinning, subagent injection and trust gating are recorded; no playbook written. Usable *today* as a peer engineer from a Claude Code session ([below](#optional-codex-as-a-peer-engineer)) | [probe record, 0.148.0](scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md) — 11 confirmed · 1 inconclusive · 1 manual-only |
| Grok CLI | **Provisional.** The probe run is incomplete — most probes were refused by a free-tier account limit, so most facts are unobserved, not confirmed | [probe record, 1.0.5](scripts/probes/grok/findings/2026-08-20-grok-1.0.5.md) — 2 confirmed · 1 diverged · 9 inconclusive · 3 manual-only, plus [run notes](scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md) |

A fact the probes cannot observe is recorded as `inconclusive`, never as a pass — that rule is [built into the probe libraries](scripts/probes/README.md) and negative-tested in CI.

## The problem

**Unopinionated agents drift.** A vanilla coding agent builds software however the model's defaults lean that day. Every session re-litigates taste from scratch — how much process, when to test, what counts as done, where knowledge lives.

**The available fixes make *you* the enforcement.** Rules files, skills, memory: all voluntary surfaces. The model may read them, may fire them, may not — so you remember, you prompt, you police, session after session. The methodology's orchestration gets left to the human it was supposed to relieve. (This is the documented reason opinionate ships no skills: [`2026-07-skills-elimination.md`](docs/decisions/2026-07-skills-elimination.md).)

**And your methodology forks — across projects, then across harnesses.** The `CLAUDE.md` you tuned in one repo never reaches the next one, so each project gets a re-derived, slightly different version of what you think. Then each harness adds its own dialect on top: `CLAUDE.md` here, `AGENTS.md` there, `.grok/` next. The opinions end up maintained N times, enforced zero times, with no single copy that represents your current thinking.

## What opinionate is

Opinionate makes two kinds of claim, and keeps them separate.

**The framework claims are mechanical and testable.** Your opinions live in one register, reach every agent through non-voluntary surfaces, and the delivery is guarded in CI. Every one of those is checkable in this repo, and this repo checks it.

**The opinion-pack claims are taste.** The shipped pack is how its author ships software — 230-odd registered opinions spanning engineering, product, marketing, and knowledge management. Nobody here claims these opinions make your software better. They make your agents *consistent with you*, which is the point — and where they aren't yours, the register is the surface you edit.

Two nouns worth keeping straight: **the opinion pack** is the shipped bundle of opinions; **the [opinion register](methodology/docs/opinion-register.md)** is the mechanism that carries them, and the complete index of them. Replace the pack, keep the framework. In *this* repo the register is `@`-imported into every agent session, so its slugs are shared authoring and audit vocabulary; in a consumer repo it is never ambient — agents there receive the opinions already compiled into the brief, the agent definitions, and the routed docs, and the register is a repo file to consult (no plugin, T-9a).

Mechanically it is 19 agent definitions, two slash commands, a set of routed mechanics docs, and two hooks — a `SessionStart` hook that delivers the main-agent brief in six chunks, and a `Stop` hook that surfaces the main agent's live context occupancy at rising bands, so it can commit or write a handoff before the window gets tight rather than after. No services, no MCP servers, no lock-in — every prompt it ships is in this repo, readable.

The shipped pack is the author's own methodology, unhedged: **the framework's first fork is its own upstream.**

## Install

**The entry point exists: [`INSTALL.md`](INSTALL.md).** It is the URL an agent is pointed at to install or re-audit opinionate in a project — harness-free, the same document for the first install and every reconcile after it. What it cannot do yet is finish: it routes to a per-harness playbook, and none of the three playbooks is written (it says so, and stops).

**Designed target (ratified, not yet built):** realise each delivery goal via the Claude Code playbook — a project-resident install with no plugin packaging, where each goal is met by *copying* opinionate's reference implementation when your harness/model point matches the rows it cites or by *deriving* one when it doesn't, verified by external evidence and reconciled against the pinned upstream SHA on every re-run (`docs/design/2026-08-20-multiharness-architecture.md` §6.3–§6.6). Re-running the install *is* the audit (desired-state reconciliation).

**Today, there is still no working install for *your* project.** T-9a (2026-08-20) relocated the source tree to `methodology/` and dropped every plugin manifest — the `/plugin marketplace add` / `/plugin install` flow this section used to document no longer works, because there is nothing left to marketplace-register. The *binding* those templates describe is no longer theoretical: T-9b (2026-08-21) inlined them into this repo's own `.claude/` and a real session was measured loading it. But the thing that would do that to a repo you own — the Claude Code playbook, driven from one URL — is T-4b, and it is not written. Track progress in [`docs/design/2026-08-20-multiharness-architecture.md`](docs/design/2026-08-20-multiharness-architecture.md) §9.

Maintainers working in this checkout are running the inlined install like any consumer would: the brief arrives by SessionStart hook, the 19 agents dispatch, `/opinionate:audit` resolves. Edit `methodology/`, then re-run [`scripts/inline-methodology.sh`](scripts/inline-methodology.sh) — never edit `.claude/` directly ([why](.claude/README.md)); `scripts/check-hooks.sh` gates both the templates and the copy.

### Optional: Codex as a peer engineer

If you use OpenAI's Codex CLI (install it first), add the official Codex plugin:

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
/codex:setup
```

With it installed, opinionate's main agent treats Codex (`/codex:rescue --background`) as a peer senior engineer — a different perspective at a comparable tier, a peer rather than a reviewer. For high-stakes decisions it tasks the deep tier and Codex on the same problem in parallel, without showing either the other's answer, and synthesises the best of both.

## How enforcement works

**The main agent orchestrates.** It does only what needs the whole picture: talking with you, pinning down what success looks like, planning, reviewing plans, making architectural calls, and synthesising results. Everything else is delegated.

**Subagents execute.** Each delegation is one agent, one deliverable, fresh context. They run in the background — the main agent dispatches and ends its turn, then gets woken when a result lands. Independent work runs in parallel. Subagents commit their changes before reporting, so what comes back is a summary rather than a context-bloating dump.

**Model choice is structural — a pre-baked model+effort ladder.** The main agent runs on the top frontier model (Fable 5 today; Opus where it's unavailable — set it with `/model`) and reserves it for orchestration; execution runs on named rungs a tier below, each pre-baking a fixed model+effort combination: engineers `senior-engineer` (Opus / high) and `mid-level-engineer` (Sonnet / medium); the generic worker family from `elite-worker` down to `cheap-worker`; `gui-driver` (Sonnet / medium). This is a ladder of *definitions* rather than dispatch-time advice for a measured reason: reasoning effort can only be pinned per agent definition — the Agent dispatch tool has no per-call effort parameter, and one passed anyway is accepted and silently discarded ([probe 08](scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md), [`2026-07-effort-dispatch-constraint.md`](docs/decisions/2026-07-effort-dispatch-constraint.md)). The **inherit seats** — `chief-technology-officer`, `chief-product-officer`, `chief-marketing-officer`, and `elite-worker` — run the session's top tier (Fable→Fable, Opus→Opus): the crucial drafting calls and judge-grade grunt-work that earn your top reasoning tier, at whatever tier you're paying for, honouring your chosen ceiling rather than escalating above it.

**Where the methodology lives is deliberate** — this is the part that's easy to get wrong:

- The orchestration brief is delivered to the *main agent only*, via a `SessionStart` hook. It is not written into your `CLAUDE.md`, so "delegate everything, never do the work yourself" never leaks into the subagents whose whole job is to do the work. The isolation is structural: `SessionStart` never fires for a subagent's own session ([probe 04](scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md)), and the hook's `agent_id` gate stays as belt-and-braces.
- Each subagent carries its own methodology in its own definition, so it is self-contained.
- **Your `CLAUDE.md` stays yours.** Opinionate treats it as the root of an agent-maintained knowledge graph — an LLM wiki: every agent reads it to orient, and agents add linked docs as they learn things worth keeping. The graph can be hierarchical: major subsystems get their own concise `CLAUDE.md` launchpads for local must-obey rules, with adjacent `AGENTS.md -> CLAUDE.md` symlinks for harnesses that load that filename. Opinionate never overwrites existing orientation; it creates a minimal root only if you don't have one.

The delivery machinery is itself tested. `scripts/check-hooks.sh` gates the 10,000-character hook-output cap, main-agent-only gating, and full chunk registration; a separate guard checks the register import against silent drop, and shared principles are checksummed across every file that carries them. All of it runs in [CI](.github/workflows/hook-output-limits.yml) — including negative-control tests of the checkers themselves, because a check that stops catching things fails silently.

### No skills — by design

Opinionate ships **no skills**. A skill's invocation is voluntary — the model may or may not fire it off a description competing in a listing — and that non-determinism has no place in how a methodology reaches its agents. Every capability lives on a **non-voluntary surface** instead (the full decision, with rejected alternatives: [`2026-07-skills-elimination.md`](docs/decisions/2026-07-skills-elimination.md)):

- **Dedicated agents** — big just-in-time mechanics that are one agent's whole job, reached by deterministic delegation-map dispatch: `auditor` and `constraint-reinforcer` (see the table below). Same context economics as a skill — the definition loads only when dispatched.
- **Slash commands** ([`methodology/commands/`](methodology/commands)) — user-typed flows: `/opinionate:handoff` writes the handoff doc a fresh session resumes from after a `/clear` or `/compact` (the main agent also fires it proactively — that decision is in its brief, not left to listing luck); `/opinionate:audit` dispatches the auditor.
- **Routed mechanics docs** ([`methodology/docs/`](methodology/docs)) — cross-cutting knowledge several agents need occasionally: layered acceptance testing below the UI, reference-conformance for visual work, Gherkin style, the agent-knowledge wiki convention, and ten marketing specialism docs. Each consuming agent definition carries a conditional "when the dispatch is X, first read …" — an in-system-prompt imperative instead of a listing gamble.
- **Everything else is guaranteed-loaded** — in the hook-delivered brief (e.g. the task-docs plan-persistence mechanics) or baked into the agent definitions.

### The agents

| Agent | Job |
|---|---|
| `chief-technology-officer` | Crucial, hard-to-reverse *technical* design — architecture, entity/domain model, large-refactor strategy, technology selection; drafts designs and plans the main agent ratifies (inherits the session's top tier) |
| `chief-product-officer` | Crucial, hard-to-reverse *product* one-way doors — goal hierarchy, personas, kill/build; drafts for ratification (inherits the session's top tier) |
| `chief-marketing-officer` | Crucial, hard-to-reverse *marketing* one-way doors — positioning, brand/category, channel portfolio, growth & launch strategy, the marketing plan; drafts for ratification (inherits the session's top tier) |
| `senior-engineer` | Reasoning-heavy implementation via TDD — architecture-adjacent changes, complex/multi-system work, hard-bug fixes, algorithm design (Opus / high effort) |
| `mid-level-engineer` | Well-specified implementation via TDD — the same engineer body on a lighter pin (Sonnet / medium effort) |
| `senior-product-designer` | Product/UX execution grounded in personas — cut before add, defaults over settings; owns `docs/product/` and the product side of the reference-conformance loop (Opus / high effort) |
| `senior-marketer` | Marketing execution grounded in personas — campaigns, ads, copy, email, SEO/AI-search, VOC research; owns artifacts under `docs/marketing/`, routes one-way doors up to the CMO (Opus / high effort) |
| worker family — `elite-worker` / `high-level-worker` / `fast-worker` / `cheap-worker` | Generic *non-code* execution — research, gathering, formatting non-source artifacts, file ops, running existing scripts; one shared body, four pre-baked tiers (elite inherits the top tier, high-level = Opus/high, fast = Sonnet/medium, cheap = Haiku); production-code work bounces up to an engineer |
| `gui-driver` | Browser/GUI driving off stable selectors, never coordinates (Sonnet / medium effort) |
| `code-reviewer` | Review the change (doesn't run the suite — that's the implementing agent's job) (Opus / high effort) |
| `debugger` | Find the root cause, reproduce with a test, report (doesn't fix unless asked) |
| `verifier` | Exercise the running app from the outside; PASS/FAIL with evidence |
| `environment-manager` | Docker, services, health checks, scripts |
| `agent-analyzer` | Evidence side of after-action reviews — verify an agent's self-debrief against its transcript, autopsy failed or oversized runs, cluster cross-session patterns |
| `auditor` | Run the alignment audit — opinionate's central operation: fan out parallel assessors (one per dimension), realise each delivery goal in the project (copy a reference implementation where the harness/model point matches, derive otherwise; verify externally, never by self-report), synthesise a prioritised plan, and propose the reconciling diff for the main agent to ratify |
| `constraint-reinforcer` | Hoist buried design constraints (ADRs, knowledge docs, tribal knowledge) into the nearest loaded `CLAUDE.md` orientation so agents can't miss them |

## The batteries

**Start from these opinions, or replace them.** The default pack is a working example and a usable default at once. The canonical, complete list is the [opinion register](methodology/docs/opinion-register.md) — every opinion the brief and the agent definitions instantiate, each with a stable slug, a one-line statement, and the exact homes that carry it. What follows is the map, not the list:

- **TDD is not optional.** No implementation without a failing test first. Tests are the specification; behaviour lives in tests, not in prose.
- **Evidence over assumptions.** Read the code, run it, check the output. State assumptions out loud so they can be challenged.
- **Conformance is judged, not gated.** Whether a repo actually follows these opinions — and applies them well for the harness and model it runs on — is judged in context by agents reading the repo, never decided by a script. A deterministic check earns a place only where a *mechanical* fact fails **silently** and no agent could observe it (a hook output truncated at the cap, a dropped chunk of the brief, a dispatch parameter accepted and discarded). Everything about the opinions themselves — whether a role's prompt carries the ones it needs, whether an application fits the substrate, whether an opinion earns its place — is review: a gate freezes one reading of an opinion and then keeps passing while the reading rots.
- **Discovered *facts* harden into determinism.** Agents do the open-ended discovery; worthwhile facts — a stable selector, an edge in a state graph, how the harness actually behaves — become runnable tests, scripts, maps, recognizers, or state graphs so future agents don't rediscover the same thing. A judgement is not a fact and never hardens into a check (above).
- **Acceptance coverage is layered.** Most behaviour is exercised fast and headless below the UI through an operator seam; the real GUI is a surgical state-graph tier for defects that only surface there.
- **Stay on task.** An agent fixes what it was sent to fix and flags the rest, rather than wandering into adjacent refactors and bloating the diff.
- **Work traces to a reason.** New work connects, through a hierarchy of docs (goals and risks → marketing → feature definitions → tests), up to an actual goal. If it can't, either the work is superfluous or the goals are out of date — and the main agent is told to push back, not to invent a goal to justify the work.
- **Decisions ground in who we build for.** Product and UX decisions trace to a realistic persona — grounded in real evidence, never invented or flattered to justify a feature. A feature without a clear persona is a red flag, the same way work without a goal is.
- **User needs are claims, not givens.** The workflows a feature assumes are claims about real people. Cite the signal that grounds each, or flag it as an assumption with a validation path — never a fabricated citation. This is "build something people want" enforced as engineering risk: a wrong user-need assumption propagates into the domain model and architecture, the most expensive layer to unwind.
- **Marketing is a first-class lane with an owner.** The marketing layer of the traceability hierarchy has its own inherit-tier drafting seat (`chief-marketing-officer`) and execution rung (`senior-marketer`): the offer is the thing before the copy, every generated asset traces to real source material (never invented claims or testimonials), growth scales to net cash rather than per-ad-set ROAS, and platform playbooks are dated and re-verified against the live platform because they decay silently.
- **Drain the user's unknowns, not just the code's.** Clarifying outcomes opens by finding out where the user actually is. When that reveals unfamiliar territory, the main agent runs a *blind-spot pass* — delegating exploration to surface the unknown unknowns and teaching the user enough to react — because an interview only drains unknowns someone already perceives. When words fail, it asks for a reference (source code beats a lossy description).
- **Ratification needs comprehension, not a rubber stamp.** Autonomous runs get a two-ended contract: an autonomy remit set upfront (which decisions the agent may settle, which it must surface), and — at the merge point — an *offered* explainer plus comprehension check over the unratified decision risk the run accumulated. An offer the user can decline, fired by decision risk rather than raw volume, and it never pauses the run.
- **Order plans for reaction.** A plan handed over for sign-off is a reaction surface, so it leads with the decisions the user is most likely to change — the data model, the interfaces, the user-facing flows — and buries the mechanical tail.

Costs the pack chooses deliberately, so they aren't a surprise: the top frontier tier is reserved for orchestration and the crucial drafting seats while context-heavy execution runs on cheaper rungs in fresh contexts; and the register's multi-home sync discipline is real ongoing maintenance for anyone who forks it.

## Fork it

Forking is not the escape hatch — it is the adoption model. A methodology is mostly taste: how much process, which disciplines are non-negotiable, where judgement sits. A fork belongs to whoever maintains it — one person, or an organisation setting a single standard across its repos and reviewing changes to it like any other code. This repository is the mikekelly fork; installing it as-is means adopting this fork's taste, which is a perfectly good default. Where your standards differ, fork it rather than fight it.

The [opinion register](methodology/docs/opinion-register.md) is the customisation surface. Every opinion has a register row: a stable slug, a one-line statement, and the exact homes (brief sections, agent definitions, commands, routed docs) that carry it. The register opens with a Foundations block, and every row names what it derives from ([decision node](docs/decisions/2026-08-21-register-derivation-hierarchy.md)) — so a fork that disagrees can find and change the level the disagreement actually lives at, from a root premise down to a single mechanical row, instead of hunting through the whole register for the right one to edit. Because every clause in the shipped prompts must serve a register item, there is no hidden opinion to trip over — a house rule agents follow while authoring and fix where they find it violated, not a deterministic check. Changing opinionate's mind is mechanical rather than archaeological:

1. **Change the opinion in the register** — reword it, replace it, or delete the row.
2. **Sync its homes** — the row names every file that carries it; the [sync runbook](runbooks/sync-a-shared-principle.md) walks the multi-home update.
3. **The fork is now coherently yours.** Even removing a whole component — a subagent, a command, a routed mechanics doc — is register-guided: the register's Components section maps which components exist to serve which opinions, so a component whose opinions you reject is deleted deliberately rather than discovered later.

This is also why the register is the artifact worth keeping: it outlives any one project. Your taste changes — you decide a discipline you swore by is overhead, or that a new one is now non-negotiable. Change the row, sync its homes, and every repo you open with your fork installed works to the new version, including the ones you wrote years ago. The register is the record of what you currently think; the repos are just where it gets applied.

## Who it's not for

If you use coding agents to explore, prototype, or vibe your way through unfamiliar problems — no formed methodology and no appetite for adopting someone else's — opinionate will read as friction. It's built for people who already have opinions and are tired of re-asserting them.

Concretely, it is a poor fit if you won't read the prompts it ships, won't maintain a fork, or work mostly where TDD is genuinely awkward (notebooks, one-off scripts, research spikes).

## What's verified, and what isn't

Opinionate holds its own claims to the standard it enforces on the projects it builds, so the ledger is public.

**Verified in this repo, and re-checkable by you:**

- Every mechanism claim above links to the file that implements it, the CI guard that gates it, or the dated probe record that measured it.
- The harness facts the design rests on are live-probed, dated, and version-stamped, with a re-runnable suite per harness ([`scripts/probes/`](scripts/probes)). Facts that cannot be driven headlessly are recorded as `manual-only` with the procedure named, never dropped.
- Probed facts have stable identity and currency: the [harness register](methodology/docs/harness-register.md) and [model register](methodology/docs/model-register.md) index the findings records — slug, one-line claim, citation, version stamp, verdict — and never restate them. An [integrity checker](scripts/check-register-integrity.sh) asserts that every row's citation resolves — the named record exists and contains the probe id — and that its currency stamp and verdict are present and drawn from the records' own vocabulary. It is wired into `check-hooks.sh` with its own negative-control test, because an index can rot quietly against the records beneath it.
- Decisions carry their rejected alternatives ([`docs/decisions/`](docs/decisions)), and superseded ideas are struck through with their record rather than silently deleted.
- This repo's own install is a **verbatim copy** of its reference implementations, because it sits at the point those references were probed at. The byte-match guard ([`scripts/check-inlined-copies.sh`](scripts/check-inlined-copies.sh)) is *this repo's* check on *its own* realisation — not a rule for yours. A project whose harness or model differs derives instead, and writes its own check.

**Designed and ratified, but not yet built** — do not read these as shipped:

- The one-URL, any-harness install: an entry runbook where re-running the same URL *is* the audit (desired-state reconciliation), harness-free design goals, per-harness playbooks, and an alignment node recording per-goal status. Design: [`2026-08-20-multiharness-architecture.md`](docs/design/2026-08-20-multiharness-architecture.md). Ratified: per-harness playbooks of **hazards + how to verify + reference implementations**, one block per goal — the audit copies a reference where your point matches and derives where it doesn't; no plugin packaging on any harness. T-9a dropped the plugin form and T-9b (2026-08-21) proved the inlined binding on this repo itself — but the runbook, the goals doc, the playbooks and the alignment node are not written, so there is still no install path for a repo you own; see [Install](#install).
- Codex and Grok playbooks. The Grok probe run is itself incomplete (account-limited).

**Unvalidated hypotheses, stated as hypotheses:**

- **The core efficacy thesis** — that an enforced, orchestrate-don't-implement methodology beats a competent hand-written `CLAUDE.md` — is **not validated**. No head-to-head has been run. Evidence grade: n=1, self-referential (opinionate's main project is opinionate). The full self-critique, including the cheap A/B that would settle it, is committed: [`2026-07-07-product-framing-self-assessment.md`](docs/audits/2026-07-07-product-framing-self-assessment.md).
- **The tier-ladder economics** — reserving the frontier tier for orchestration — is reasoning, not a measurement. No cost or quality saving has been measured.
- **The fork-and-maintain adoption model** is an assumption — and the assumption is about *maintenance*, not headcount: that whoever owns a fork, a person or an organisation, keeps its register and the homes it names in sync over time. That is real recurring labour, and nobody outside this repo has been observed paying it.
- Opinionate has **no documented persona of its own** yet — a gap by its own `PD3` rule, tracked on the board rather than papered over.

**Not present, and not faked:** adoption numbers, testimonials, benchmarks, "trusted by" claims. There is no evidence for any of them, so there is nothing to state.

## Recommended settings

Optional, but they unlock two opinionate behaviours. **Since 2026-08-21 (task 78) the Claude Code install writes them for you**, from the `recommended` block of `methodology/hooks/settings.hooks.json` — filled in only where your `.claude/settings.json` says nothing, never overwriting a value you chose (an opinion you have to remember to paste in is not tracked, it is re-litigated every session — M0; an install that flipped a setting you had deliberately set would be the ownership violation the rev-6 conduct rule forbids, pointed the other way). Add them by hand if you are not running the install (settings take effect after you accept the workspace-trust prompt — relevant for unattended runs):

```jsonc
{
  // Parallel worktree isolation that includes your in-progress branch.
  // Default worktrees fork from the repo's DEFAULT branch (origin/HEAD) — a stale
  // tree missing your work. "head" forks from your current branch HEAD (committed
  // work included), making independent parallel subagents safe. Commit before you
  // fan out; worktrees prevent live collisions, not semantic merge conflicts.
  "worktree": { "baseRef": "head" },

  // Keep project memory IN the repo (versioned, synced) instead of the out-of-repo
  // default (~/.claude/projects/<project>/memory/). Treat this dir as a capture
  // BUFFER — opinionate promotes worthwhile entries into the CLAUDE.md knowledge graph
  // and prunes the rest during after-action review. Commit it; do NOT gitignore it.
  "autoMemoryEnabled": true,
  "autoMemoryDirectory": "./.opinionate/memory"
}
```

Currency note: both keys exist on Claude Code 2.1.x and are used by this repo. `worktree.baseRef: "head"` is recorded as a `manual-only` probe — asserting on it needs a real repo with divergent history plus a full isolated agent run, beyond a probe's budget — so the record names the manual procedure rather than claiming a headless pass. It carries committed, unpushed commits into the worktree, not uncommitted edits, so commit first.

## Requirements

- Claude Code (a vanilla install is fine)
- `git` — subagents commit their work
- `jq` — used by both hooks

## Provenance

Opinionate was developed as **promode** and renamed on 2026-08-20; the git history is unbroken. Dated records — decision nodes, audits, probe findings, task docs — deliberately keep the old name, because renaming inside a historical record falsifies it. Living surfaces carry the new one.

MIT licensed.
