# Kanban board

Flow view only — one-line cards (title + link to the task's doc where one exists); the column owns
status. Detail lives in task docs (the brief's §task-docs mechanics), raw ideas in [IDEAS.md](IDEAS.md), completed
work in [DONE.md](DONE.md).

## Doing
- T-4b Claude Code playbook — [task 72](tasks/72-claude-code-playbook.md)
- T-5b Codex playbook — [task 73](tasks/73-codex-playbook.md)
- T-3b alignment-node `realised: copied|derived` + retire `blocked-provisional` + banner wording — [task 71](tasks/71-alignment-node-realised-tag.md) — REWORK round 1 (`43c0e5e`: `derived` rows rejected at unmapped paths; `--write-manifest` downgrades derived→copied) — rework in flight

## Ratified 2026-08-20 (owner: "just go") — remaining §9 queue from the [architecture draft](docs/design/2026-08-20-multiharness-architecture.md)
- Create + seed `opinionate` repo (T-0a) — **blocked: needs empty private repo or gh CLI** (owner)
- T-9a relayout + packaging removal — [task 63](tasks/63-relayout-packaging-removal.md) — after 62 · T-9b this-repo cutover as first consumer — [task 64](tasks/64-this-repo-cutover.md) — after 63 (gates T-4b)
- Grok playbook (T-6) — after the Grok record re-run (user-gated) · playbooks T-4b/5b → tasks 72/73 (Doing)
- Promode archive pointer (T-0d) — after 59 + repo seeded
- Real-consumer reconcile (T-7) — **owner-designated target: `~/code/overlay-mono`** (existing CLAUDE.md/AGENTS.md/.claude — exercises the judgement-driven reconcile conduct rule against real project content + real goals; this repo's self-dogfood secondary) · corpus sync + decision node (T-8) — tail (ruling-4 sync DONE as task 70; remaining carry-forwards only) · carries: `main-agent-delivery.md:54` link broken from the inlined home (70's reviewer); README harness table "2 confirmed" for the 2026-08-21 record (now 4) + the record's C12 paragraph reading the hook count as subagent-isolation corroboration (68's reviewer); `promode:auditor` at `managing-promode-retirement.md:36` (66's reviewer); architecture §2 seed table's stale G7/G8 slug names (65's reviewer); `main-agent-delivery.md` §How-it's-delivered still says "the plugin ships the hook… nothing is copied" (flagged by 66); brief chunk 1 at 9885/10000 — next chunk-1 edit needs a 7th `<!-- CHUNK -->` + registration


## Owner rulings 2026-08-20 — binding; being absorbed into the architecture draft (rev 5–7) and task 62
1. **Text-inlined everywhere** — methodology text (brief, defs, delivery machinery) is copied into project files on every harness, Claude Code included; supersedes the 2026-07-10 never-copy rule (dated supersession notes required, never deletion). Absorbed: rev 5 (`975e4e9`).
2. **Never-clobber → judgement-driven alignment** — "there won't always be a clear delineation about what is opinionate vs what is project … the purpose of the opinion register and the audit is for agents to proactively align the current state of the repo against the principles, using its judgement." Replaces the file-ownership fence with a conduct rule: change anything that conflicts; provenance-preserving; reviewable as a diff; non-destructive of non-conflicting knowledge; narrowed by the register diff between audited-up-to SHA and HEAD. Amends K1. Absorbed: rev 6 (in flight).
3. **No plugin at all** — "it can simply be a repo with an entry point for the audit instructions (and links to relevant other docs in the repo expanding on various areas)." No plugin packaging; hook/defs/commands become inlining templates; this repo is its own first consumer (T-9 grows: retirement + packaging removal + relayout + cutover). Absorbed: rev 7 (`8d0c4a3`) — T-9 split into T-9a relayout (`plugins/opinionate/` → `methodology/`, packaging removal — LANDED) and T-9b this-repo cutover.

4. **Goals, hazards, opinions + reference implementations — nothing copied by necessity** (2026-08-21). Owner's prompts, verbatim: "one could argue that it being non-deterministic and applied in the broader context of a project is a feature not a bug" · "you've asserted 'what must be deterministic' but it's not clear why it must be deterministic?" · "even the harness mechanics could be left as prompting explaining how to verify that a given mechanic is achieving its intended outcome after implementation?" — and ratified statement ("yep that's me giving the word"): *opinionate ships goals, hazards (the harness/model registers), and opinions (the register), plus reference implementations (defs, brief, hooks, probes) for the points it has probed. The audit realises each goal in the project's context — copying a reference where the harness/model point matches (cheapest rung of the constraint ladder, never mandated), deriving where it doesn't — and verifies every mechanic by external evidence (harness-recorded, sentinel-based — never the agent's self-report), crystallised into the project's own checks. Grading (verified/provisional/unbound) attaches to reference implementations, not to goals. Opinion coverage of derived prose is judged by the audit and reviewed as a diff; determinism is not a requirement anywhere — it is what crystallised verification looks like where a finding is replayable.* Rejected, dated: "compiled defaults" (copy-and-reconcile by default, adapt only at unprobed points, deterministic slug-coverage gate) — see the decision node (task 69). Absorbed: rev 8 + node RATIFIED (`26b2da5`, `e355dca`; task 69) → task 70 (corpus sync) — rev 8 §6.6's home inventory landed (register M6/K1/P6/P7 + Components + AG-auditor + the M5-surfaces evidence transfer; brief §opinionate-audit + §agent-knowledge; `auditor.md`, `commands/audit.md`, `main-agent-delivery.md`, `agent-knowledge-wiki.md`, `managing-promode-retirement.md`; root `CLAUDE.md`, `README.md`, `.claude/README.md`, three runbooks + `RUNBOOKS.md`, `check-inlined-copies.sh` header, and one-clause rev-8 notes on the two 2026-07 decision nodes) — **`INSTALL.md` / `goals/GOALS.md` / `ALIGNMENT.md`'s prose still pending, gated on 67** → task 71 (T-3b node `realised:` tag).

## Ready
- Grok record completion — **user-gated**: owner is arranging a paid Grok account; then run `scripts/probes/grok/run.sh` (lands the nine account-refused rows + probes 12/13; converts task 51's [DEV-RUN]/[NO PASS] claims) — see [run notes](scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md)
- Probe 23/24 `claim:` strings → match `observed:` (one line each, in the probe scripts; regenerate the record) · orphan-hook-*event* check to complete `check-inlined-copies.sh` (64's reviewer)
- CI workflow: `command -v X || apt install … && …` precedence runs the jq/ruby installs unconditionally — `if ! command -v …; then …; fi` (67's reviewer)
- Add worktree.baseRef: "head" to .claude/settings.json (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Fix M6 phantom home — drop "(migration note)" at opinion-register.md:18 (M6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Remove 2 stale worktrees: lucid-agnesi (safe), amazing-dirac (--force, needs confirm) (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Write opinionate's own docs/product/PERSONAS.md (PD3 on itself) — **routes to CPO** (positioning F2; README currently names the gap in its honesty ledger)
- Positioning follow-ups: seed docs/marketing/ from the ratified node (F3) · name-collision sweep (F4)
- Run external A/B of the core efficacy thesis (O32 outward)
- Harden engineer-def commit/report discipline (P12/P17 AAR finding)
- Runtime-verify CTO inherit + sub-Fable consent check in a fresh session
