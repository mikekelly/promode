# Opinionate — operations, currency and economics: CTO review for ratification

**Status: DRAFT for the main agent to synthesise** (one of five unprimed inherit-tier reviews, owner ask 2026-08-23: "a full overview from differing perspectives"; O14 — this draft was written without sight of the other four). Author: chief-technology-officer, 2026-08-23. Lens: **what it costs to keep this thing true over time and to run it**, measured against root `CLAUDE.md`'s overriding design goal — *optimise for each supported harness and model, at its current version* — and its claim that *currency is a maintained property*. Unprimed: the brief said test, don't defend, so every number below is one I measured in this tree or this session's transcript, and each estimate names its assumptions. Costs are unsoftened.

Ordered for reaction (O42): the three tweakables, the recommendation, then the evidence in the order the brief asked for it, then the build/kill/defer calls with reversibility tags, the strongest rejected alternatives, and the not-verified line.

---

## 0. The three tweakables

These are the calls the owner is most likely to change, and the rest of the document is the evidence behind them.

**T1 — What "supported" means, operationally.** Today the word is used for three harnesses (root `CLAUDE.md` l.12 and l.16, `goals/GOALS.md`'s binding tables, M0's mechanism clause) while the evidence supports one. My proposal is a four-condition operational definition (§3) under which **Claude Code is supported, Codex is *probed*, Grok is *surveyed*** — and the word "supported" is not used for a harness that fails any condition, anywhere in the corpus. This is the one call in this review that is partly a positioning one-way door (a public claim, once made, is remembered), so it goes to the owner rather than being decided here.

**T2 — Whether the re-probe trigger is a person or a mechanism.** Right now it is a person. The installed Claude Code is `2.1.240`; every harness-register row is `verified-as-of claude-code 2.1.237`; four releases (238–241) have shipped since the record was cut on 2026-08-20, at a measured cadence of ten releases in ten days; nothing in the repo noticed, and nothing can (§2.1). My proposal (§7, B1) is a tiny version-delta currency check — a mechanical fact with a silent failure mode, exactly the class F11 licenses — plus a scheduled Claude-Code-only re-probe in the register's *currency lane*, which the register itself already defines as mechanical and ratification-free. Reversible; cheap; the only automation in this review that earns its place.

**T3 — The register's own operating cost in this repo.** `methodology/docs/opinion-register.md` is 191,762 bytes (≈48k tokens at ~4 chars/token) and is `@`-imported into **every** agent session in this repo. This session dispatched 183 unique subagents in three days; each paid the register before reading a line of its brief — ≈8.8M tokens, roughly a fifth of the 39.6M subagent context-tokens the session's notifications report (§2.2). M8's minimum-description-length principle has an economic tooth here that the MDL assessment did not price: every row costs ~48k × (dispatches per day) tokens, forever, in the one repo where the methodology is built. The owner's pending C2 decision (the marketing demotion, ≈63 rows) is therefore not only a lane-level taste call; at the register's current density it is about 25% of the per-dispatch tax. I do not decide C2 here — I price it.

---

## 1. Recommendation

**Narrow the supported set to what the evidence carries, mechanise the one currency signal that can be mechanised, and treat the audit as the expensive, human-gated instrument it is — scheduled, not reflexive.**

Concretely: (a) adopt the four-condition definition of *supported* and re-label Codex and Grok accordingly across the corpus in one sweep; (b) build the version-delta check and the scheduled currency-lane re-probe for Claude Code only; (c) stop per-ruling corpus sweeps and batch register changes on a weekly cadence with a convergence metric (§5) that says when the register has settled enough to be forked; (d) keep F11's judged-conformance audit, but cost it honestly in `INSTALL.md` (order $50–150 and 30–60 minutes per run at the inherit tier — §4) and name the single instrument that detects the failure class the audit cannot — a hook that silently stopped firing on a harness release — as the probe suite, not the audit.

What this buys: the claim "currency is a maintained property" becomes true of one harness by mechanism rather than of three by aspiration, at a running cost of roughly a dollar a day and one committed record a week. What it costs: the three-harness story in README and `CLAUDE.md` gets smaller and more honest, and Codex/Grok parity is explicitly a funded-later item rather than an implied present.

---

## 2. The real maintenance load

### 2.1 Per harness release — measured, not estimated

| fact | measured value | where |
|---|---|---|
| Claude Code release cadence | **10 releases in 10 days** (v2.1.232 on Aug 13 → v2.1.241 on Aug 23), ≈1/day | community changelog releases page, fetched 2026-08-23 |
| installed Claude Code in this environment | **2.1.240** | `claude --version`, 2026-08-23 |
| `verified-as-of` on every Claude Code harness-register row | **2.1.237** (23 rows), or older — 8 `manual-only` rows stand on **2.1.201/2.1.202, 2026-07-07/08/10** evidence, one `inconclusive` on 2.1.201 | `methodology/docs/harness-register.md` |
| releases since the record | **4** (238, 239, 240, 241) in 3 days | same two sources |
| repo artifacts that mention any version past 2.1.237 | **0** | `grep -rn '2\.1\.23[89]\|2\.1\.24' --include='*.md'` |
| scripts that compare an installed version to a `verified-as-of` | **0** (`check-register-integrity.sh` checked the cell was *well-formed*, not *current*, until task 94 retired that rule under F11 — `5319d9a`, 35 s before this line was written; the `verified-as-of` cell is now unchecked by any script) | `scripts/check-register-integrity.sh` l.23, l.182 |
| full probe-suite run cost, Claude Code | 36 probes, cap `$0.35` each (`CC_BUDGET_USD`), README's "roughly $0.02 a probe" → **≈$1–13 per full pass**, plus ≈20–40 min wall clock | `scripts/probes/claude-code/lib/cc.sh:236`, `scripts/probes/README.md` |

The arithmetic the corpus does not do for itself: at one release a day, a fact verified on Tuesday is standing on a superseded binary by Wednesday, and the framework's own currency doctrine (the harness-register preamble: *laundering the newer date onto a fact never re-verified is the exact failure this register exists to prevent*) means the only honest states are "re-probed on the installed version" or "stale". Today every Claude Code row is in the second state, three days after the most thorough probe pass the repo has ever made. **Currency is not currently a maintained property; it is a property that was established once, on 2026-08-20, and has been decaying at the harness's release rate since.** That is not a criticism of the probe suite — it is the best-engineered thing in the repo — it is a statement about the trigger, which is a human remembering to run `runbooks/re-probe-the-harness.md`.

What a re-probe actually costs is not the $1–13. It is the **routing of each `diverged`**: the runbook's step 2 says a divergence is a ratified register change that "drags agent definitions, guards and decision nodes along with it". Task 52 (one divergence, `cc-brief-gating-not-on-agent-id`) re-worded **ten homes**. So the unit cost of a harness release is: ~$5 of probes (mechanical, automatable) + zero if nothing diverged + one CTO-tier sync task per divergence (≈5–15 dispatches, §2.2's rates, a working day of orchestrator attention). The suite cannot tell you in advance which days are the expensive ones; that is what makes a scheduled run worth more than an on-demand one — it moves the discovery of the expensive day from "when something breaks in a consumer" to "the morning after the release".

### 2.2 What a dispatch costs — this session's own numbers

The brief asked for order-of-magnitude; the session transcript gives real ones. From the 449 task notifications (183 unique task ids) in this session's main transcript, 2026-08-20 → 2026-08-23:

| measure | value |
|---|---|
| unique dispatches | 183 |
| `subagent_tokens` per dispatch: mean / median / p90 / max | **216k / 200k / 314k / 450k** |
| tool uses per dispatch, mean | 38.6 |
| wall clock per dispatch: mean / median / p90 / max | **9.2 / 6.6 / 16.2 / 79 min** |
| total subagent context-tokens reported | 39.6M; ≈28 subagent-hours of wall clock |
| dispatch mix (where the type was recorded) | code-reviewer 55 · senior-engineer 31 · mid-level-engineer 18 · high-level-worker 11 · CTO 8 · CPO/CMO/senior-marketer 2 each · verifier 1 · elite-worker 1 |

Two readings of `subagent_tokens` are possible and I could not settle which the harness reports (see Not verified): the context size at completion, or the cumulative billed total. With ~39 tool calls per dispatch, a cumulative figure would be several million, so the number is almost certainly **context-at-completion — a lower bound on billing**. Under that reading, a dispatch that ends at ~200k context after ~39 turns has billed roughly 39 × ~110k ≈ **4M input tokens, ~90% of them cache reads**, plus 20–50k output.

Priced on the first-party API table (cached 2026-06-24 in the `claude-api` skill — Fable 5 $10/$50, Opus 5 $5/$25, Sonnet 5 $3/$15 per M in/out; cache reads assumed at 10% of input, the usual ratio, **not re-verified**): one Opus-tier dispatch ≈ $1.8 (cache) + $2 (fresh input) + $1 (output) ≈ **$5**; Fable-tier ≈ $10; Sonnet ≈ $3. The three-day corpus session therefore cost on the order of **$1–2k of inference** if paid per token. If the owner is on a subscription plan the marginal cost is quota rather than dollars, but the *ratio* between instruments (below) is unchanged.

The dispatch mix carries its own finding: **55 of ~140 typed dispatches were code-reviewer**, pinned Opus/high — review outnumbered senior-engineer runs 1.8:1. That is the cost of judged-conformance made visible before ruling 14 formalised it: roughly 40% of inference in this repo's own development is spent on the judgement seat, not the work.

### 2.3 Per model release

The model register has **3 rows**: one `manual-only` (Haiku effort control, probe 51), one `confirmed` (Sonnet 5 / Haiku 4.5 ids), one `docs-read` (context windows, 2026-07-08, whose own claim warns its label set is stale). There are **0 performance rows** — `docs/model-performance-sources.md` is a curated list of nine orgs to open, and O13's ladder ("never inherit the top tier by accident", "unsure → prefer the higher rung") rests on the owner's experience, not on a cited figure. The Fable 5 / Opus 5 ids in B§model-tiers are flagged *unmigrated — no probe-grade citation* by the register's own Harness-pinned block.

So a model release costs: (1) a human opening nine source pages (the doc's own instruction: "re-verifying means opening the source, not re-reading this doc") — cheap, an hour; (2) a decision on each of 19 defs' `model:`/`effort:` pins; (3) **O34's tier-upgrade re-audit** — "audit in reverse: guardrails tuned for a weaker model can degrade a stronger one" — which is an agent-team pass over the whole corpus at §2.2's rates, i.e. the same order as a full audit run, **per model release**. The Anthropic release cadence in the corpus's own record is Opus 4.6 → 4.7 → 4.8 → 5 plus Fable 5 within the model register's lifetime; at roughly one tier-relevant release a quarter, the re-audit is the dominant model-axis cost and it has never been run — the last rung reshuffle (the roster restructure, 2026-07) was a design task, not a reverse audit.

The honest statement: the model axis has no probe suite, no currency check, and one load-bearing decision (the pinned rung mapping) that is defended by taste plus a reading list. That may be the right economic choice — the doc argues convincingly that home-grown evals would rot faster than the register — but it means "optimise for each model at its current version" is, for models, *a process the owner runs by hand when a release catches their eye*.

### 2.4 Per market shift

25 `market-pinned` rows, every one `verified-as-of 2026-07-15` where "verified" is defined in the block itself as *mined from the source repo that day, unverified by us*. The re-verify trigger is **at use**: an agent about to act on a load-bearing platform claim web-checks it first. Economically this is the cheapest possible contract — zero standing cost, paid only when a claim is acted on — and I would not change it. But it means the market block is never *current*, only *checked-when-used*, and the corpus should say so in the one place a reader compares axes: the harness axis promises maintained currency; the market axis promises checked-at-use. Those are different products and the register's preamble currently presents them as siblings.

### 2.5 Who does what — the load table, honestly

| trigger | who notices today | what runs | cost per event | automatable? |
|---|---|---|---|---|
| Claude Code release (~daily) | nobody (no detector) | nothing, until a human runs the suite | $1–13 + 0–1 CTO sync task | detection yes; probes yes (currency lane); routing no |
| Codex release | nobody | `scripts/probes/codex/run.sh` (16 probes) | similar; plus the two-step hook-trust act per scratch home | partly — trust acts are file writes (probe 13) |
| Grok release | nobody; and the suite has **never fully run** (§3) | blocked on a paid account | unknown — 9/15 rows are account refusals | no, until the account exists |
| model release (~quarterly) | the owner, by attention | nine-source read + pin review + O34 reverse audit | an hour + one audit-scale pass | the read no; the audit is the audit |
| market shift | nobody, by design | nothing until a claim is used | per-use web check | n/a — the design is correct |
| corpus edit | CI (`check-hooks.sh`, 19 guards) | byte/citation/chunk guards, seconds | $0 | already is |

The asymmetry the table shows: the only axis with a mechanised detector is the one that decays slowest (the corpus's own internals). The axis that decays fastest (the harness) has the best instrument and no trigger.

---

## 3. What the Grok and Codex records mean for "supported"

**Grok.** The committed record is 15 rows for 16 probes; **2 confirmed · 1 diverged · 9 inconclusive · 3 manual-only**, and the run notes disclose that the nine inconclusives are *"refused by the ACCOUNT, not the harness"* — a free-tier limit hit partway through. The `goals/GOALS.md` grade column for Grok reads: 1 verified, 2 degraded, 5 provisional, 5 unbound. The one `verified` (G4, orientation loads) rests on probes 01/03 which did run. The Grok playbook (T-6) is correctly gated on the re-run; `INSTALL.md` §Grok tells an installer to stop. So the repo is already honest in the detail — and still says "supported harness" at the top (`CLAUDE.md` l.12, l.16; M0's mechanism clause; the GOALS binding-table column header "the supported harness this row binds the goal on"). A harness on which 9 of 15 facts were never observed and 10 of 13 goals are provisional or unbound is not supported by any operational reading of the word; it is **surveyed**.

**Codex.** 16 probes, **14 confirmed · 1 inconclusive · 1 manual-only** — a better record than Claude Code's by confirmed-rate — and a playbook (`playbooks/codex.md`, 721 lines). GOALS grades it 6 verified, 4 degraded, 3 unbound. Degraded where it matters for delivery: G2 (register reach — an instructed read, not transclusion), G6 (non-voluntary surfaces — Codex skills register on file write, untrusted, which is the surface M5 rules out), G7 (audit fan-out — probe 07 leans toward no nested spawn), G8 (occupancy — Stop stdout is not model-visible). And **no consumer has ever installed on Codex**; the only real-consumer reconcile (T-7, overlay-mono) was Claude Code. README calls Codex "probed, no install path yet" — which is accurate — while `GOALS.md` and `CLAUDE.md` count it as supported. *Degraded* in this corpus means "realised through a weaker mechanism than the best-known one"; four of thirteen goals degraded plus three unbound means the orchestration brief on Codex would run with no occupancy signal, no fire-and-forget protocol, no worktree isolation and no verify surface. That is a different methodology, not the same one on a second substrate.

**What "supported" should require** (the operational minimum, T1):

1. **A committed full-pass findings record on the currently-installed version**, with zero account-refused rows and every `manual-only` procedure either run or dated as standing on older evidence (the harness register's existing rule) — *Claude Code: yes, at 2.1.237, four releases stale; Codex: yes at 0.148.0; Grok: no.*
2. **A playbook with a verify lane** that an agent has executed at least once against a real project, producing an alignment node — *Claude Code: yes (overlay-mono, task 74); Codex: playbook exists, never executed; Grok: no playbook.*
3. **No goal graded `unbound`** for the harness, and every `degraded` goal named in the playbook at the step — *Claude Code: 0 unbound, 4 provisional; Codex: 3 unbound; Grok: 5 unbound.*
4. **A named owner of the re-probe trigger** for that harness — a person or a mechanism — *none of the three today.*

By those four: **Claude Code is supported** (with condition 4 open — the subject of T2); **Codex is probed** (1 and partly 2 hold; 3 fails); **Grok is surveyed** (only a partial 1). I recommend the corpus use exactly those three words and that M0's mechanism clause ("substrate today, illustrative not exhaustive") be read by a consumer as what it is: a list of harnesses the owner would *like* to support, not a list the methodology runs on.

The cost of not doing this is not reputational abstraction. The audit (`auditor.md` step 1) and `INSTALL.md` route by detected harness; an organisation that adopts opinionate for its Codex-using teams on the strength of "supported" gets an install with no occupancy signal, no background-delegation protocol and no verify lane, and `INSTALL.md` is where they find out. That is the consumer-adoption reviewer's lens, so I stop here — but the economic point is mine: **every harness named as supported is a standing commitment to §2.1's per-release load, and the repo currently carries three such commitments and services one.**

---

## 4. The economics of the audit as the enforcement mechanism (after ruling 14)

Ruling 14 makes the agent-team audit the instrument for *everything about the opinions* — coverage, fit, whether a row earns its place — and confines scripts to mechanical facts with silent failure modes. I agree with the split as a design (the decision node's argument that a slug-coverage grep grades form over opinion is right). This section prices it, because the ruling was made on design grounds and the economics were not on the table.

### 4.1 Per run, order of magnitude

| instrument | cost per run | latency | reproducibility | detects |
|---|---|---|---|---|
| full audit (9 dimensions, auditor + 9 assessors + synthesis + reconcile + reviewer on the reconcile diff ≈ 12–15 dispatches at §2.2 rates) | **≈$50–150 at Opus tier, ≈$100–300 at Fable** on a mid-size repo; more on a large one (assessors read the repo) | **30–60 min** wall clock (assessors in a foreground parallel batch ≈ 10–16 min, then synthesis, reconcile, review) | **low** — two runs on the same tree produce different findings; the auditor def itself prescribes majority-of-three for contested ratings, tripling the contested dimension's cost | opinion fit, coverage, traceability, judgement-class findings; **cannot** detect a hook that silently stopped firing (the auditor def says so: "a silent failure is by construction the one thing you cannot observe about yourself") |
| light check (one owning agent, one dimension) | ≈$5–10 | ≈10 min | low | one dimension |
| probe suite (Claude Code) | ≈$1–13 | 20–40 min | **high** — sentinel-based, harness-recorded; stochastic probes run N trials by rule 7 | harness mechanics, incl. silent failures |
| deterministic guard (`check-hooks.sh` family) | $0 | seconds | byte-exact | corpus-internal mechanical facts only |

Two orders of magnitude separate the audit from the guards on cost, three on latency, and the reproducibility gap is qualitative. None of that argues against ruling 14 — a script genuinely cannot judge whether a def carries an opinion in calibrated prose. It argues for three consequences the ruling did not state:

1. **The audit is a scheduled instrument, not a reflex.** At $50–150 and an hour, an audit per commit is absurd and an audit per ruling is expensive; an audit per *register release* (after the weekly batch in §5) or per *consumer reconcile* is the cadence the cost supports. `INSTALL.md` should say the price so a consumer can budget it.
2. **The probe suite is the only instrument that covers the failure class the audit is blind to**, so the "fewer deterministic checks" consequence of F11 must not be read as "fewer probes". The decision node is explicit that M6's crystallised install checks stand; the triage table classifies 14 of 19 guards as mechanical-silent. Task 94 is retiring the opinion-conformance *rules* of four mixed guards — correct — and the count of deterministic checks after it is ~15 + the probe suites. That is the floor, and §7 adds one.
3. **Reproducibility has to be bought back somewhere**, because an audit finding that a second run does not reproduce is not evidence a consumer can act on (F8). The auditor def's majority-of-three is the existing mechanism; the cheaper one is R8 — findings cite a register slug, so recurrence across *runs* is visible under a stable name. Neither is free: the first triples cost on contested dimensions, the second needs someone to diff two audit reports. I would accept the second and name it in the audit output format.

### 4.2 The effect test after the ablation was dropped

M8 says a row earns its place by the behaviour that changes without it; ruling 14 makes the audits' field findings the effect instrument and drops the lab ablation. The economics: the ablation was priced at ≈15 Sonnet + 15 Opus dispatches (≈$150, one session) for a dated verdict on four rows. Field evidence "accrues at the rate repos get audited" — and the rate repos get audited is **one real consumer reconcile so far (overlay-mono, 2026-08-21), on one harness, with no recorded opinion-effect findings**. At that rate the effect instrument has produced zero measurements and will produce its first when the second consumer is audited. The decision node calls this cost "patience"; priced, it is **an effect test whose first data point is a funded-consumer-adoption event away**, while the register keeps growing on derivation arguments. This is not a case for reinstating the ablation (the owner chose, and the argument that a lab stands outside the place the register is applied is sound). It is a case for saying plainly that M8's effect clause is currently un-instrumented, and for §5's convergence metric to carry the register's size in the meantime, since effect cannot.

---

## 5. The churn signal — convergence or instability?

### 5.1 Measured

| measure | value | source |
|---|---|---|
| commits to the opinion register, 2026-08-20 / 21 / 22 | **6 / 38 / 6** (50 in three days; the file's entire prior history is 34 commits, 2026-07-07 → 07-29, then nothing until 08-20) | `git log --follow` |
| register line churn, three days | **+580 / −546** on a ~290-row file | `git log --numstat` |
| repo commits, 08-20 / 21 / 22 / 23 | 73 / 328 / 25 / 3 (429 total); 1,678 file-touches; +42k / −7.9k lines | `git log` |
| owner rulings absorbed | **14 in three days** (1–3 on 08-20; 4–13 on 08-21; 14 on 08-22) | `KANBAN_BOARD.md` |
| structural restructures of the register | **5**: T-2b decay-axis migration (task 60) · harness-neutrality generalisation of 21 rows (80) · the Foundations block + `derives-from` DAG (81) · identity retirements under M8 (92) · F11 minted + P7/M8 restated (93) | `DONE.md` |
| rows restated more than once inside the window | M6 (three readings in three days, per its own note); O5 (twice: task 80, then 88); O6 (twice: 80, then 91); M8 (minted 08-21, effect clause superseded 08-22); O43 (80, then 91); M2 (80, then 82's half (a)) | the rows' own dated notes |
| register size | 191,762 bytes; 250 row lines; longest statements now carry two or three nested "supersedes … which was itself the task-80 generalisation of …" notes | `wc`, reading |

### 5.2 Reading it

Three signals say **convergence**: the direction of every restructure is the same (toward harness-free statements, an explicit hierarchy, fewer rows), the rulings are arriving from one owner and each lands at altitude rather than as a patch, and the last two days (6 + 6 commits) are an order of magnitude quieter than the middle one (38).

Three signals say **instability**: (1) the *same rows* are being restated within 24–48 hours of their previous restatement — a row restated twice in two days was not settled the first time, and the nested supersession notes are the scar tissue; (2) the **rate of new foundations** — F8, F9, F10 minted 08-21 by the hierarchy task, F11 minted 08-22 by a ruling — means the base of the DAG moved twice in two days, and everything above a moved foundation is, by the register's own placement rule, re-derivable; (3) **the rulings themselves are generated by the process** — rulings 9, 12, 13, 14 each arose from the owner watching the corpus do something (spoon-feeding a def, growing guards, running at a full context, proposing an ablation) and correcting at altitude. A corpus whose principles are still being discovered by watching it misbehave has not converged; it is in the productive part of an oscillation.

The cost lens makes one thing sharper than the design lens does: **every register restructure is a consumer-visible diff.** The reconcile is "narrowed by the register diff between audited-up-to SHA and HEAD" (ruling 2). A consumer who installed on 2026-08-20 and reconciles today absorbs five restructures, ~50 register commits and +580/−546 lines of a file their defs were compiled from — at §4.1's audit price — and gets, for that, mostly *wording* changes to opinions they already had. The fork lifecycle (fork → modify → re-apply) assumes a register stable enough to fork; nobody should fork a file that changed 50 times in three days, and the corpus should not invite them to until it has been still for longer than it has been moving.

### 5.3 What would tell you — a convergence metric, cheap

Four numbers, computed from `git log` on the register, reported weekly on the board:

1. **Foundation edits per week** — any commit touching a row in the Foundations block. Converged when this is zero for three consecutive weeks. (Measured: 08-21: ≥4 rows; 08-22: 1.)
2. **Restatement ratio** — commits that supersede an existing statement ÷ commits that add a row or a home. Converging when the ratio falls; the last three days are dominated by restatements.
3. **Re-restatement count** — rows restated twice within 14 days. Converged at zero. (Measured: ≥6 in the window.)
4. **Consumer-diff size** — lines of register change a reconcile would have to absorb since the last tagged release. This is the number to put in front of a prospective fork.

None of these needs an agent; all four are mechanical facts about a file's history and therefore F11-licensed as a script if the owner wants one, though a weekly `git log` by the main agent is enough. What I would *not* do is freeze the register by rule: the rulings are the product working. I would batch them — one absorption sweep a week rather than one per ruling — because a ruling absorbed on the day it lands is re-absorbed when the next day's ruling moves the foundation under it (O5, O6, M8 and O43 are the evidence), and each absorption costs §2.2's rates across 10–27 homes.

---

## 6. Six months unmaintained — what decays, and what would notice

Assume nobody touches the repo from 2026-08-23 to 2027-02-23, and a consumer installed on 2026-08-21.

| class | expected state in six months | what notices today | what notices after §7 |
|---|---|---|---|
| **Claude Code mechanics** (23 rows, all at 2.1.237) | ~180 releases behind at the measured cadence. By the corpus's own July→August experience (the `agent_id` gating divergence, the verify-skill bundling change, the plugin→project-form move) at least one load-bearing fact — hook output cap, SessionStart scope, frontmatter `model:`/`effort:` semantics, dispatch defaults — will have moved. The hook will either still work or will have silently stopped delivering the brief; the subagent roster will either still resolve or will not. **Nothing fails loudly in either case.** | **Nothing.** CI's 19 guards run the hook scripts against the repo's own simulation and stay green; `check-register-integrity.sh` confirms every citation still resolves to a record that is six months stale. Green-while-stale is the exact state the register preamble warns against, and the guards cannot distinguish it from current. | B1's version-delta check fails the build on day one of the first release; B2's scheduled re-probe produces a `diverged` row within a week of the behaviour moving, if the scheduler survives |
| **Codex / Grok** | Codex 0.148 → several minors; Grok 1.0.5 → whatever; the records describe binaries nobody runs. Grok's remains the same 9-refusal record. | nothing | nothing (B1 covers Codex/Grok only if the binaries are installed where it runs) |
| **Models** | At least one tier-relevant release by the corpus's own cadence. Defs pin floating aliases (`opus`, `sonnet`, `haiku`, `inherit`) so they keep *resolving*, but resolve to a model the effort pins were not calibrated for (O34's hazard); B§model-tiers' id table is wrong; `per-model-context-windows-manual` already warns its labels are stale. | nothing | nothing — the model axis has no detector and I do not propose one (§7, D3) |
| **Market rows** | unchanged, checked-at-use by design | by design, nothing until use | same |
| **Consumer install** | internally consistent (alignment node hashes match the copies it made) and six months behind an upstream that has also stopped moving; the project's own checks (M6's crystallised verification) keep passing against the binary *they* were written for | the consumer's next reconcile — which nobody triggers | B1 inlined into the consumer's checks, which `INSTALL.md`'s crystallise bullet already licenses |
| **Corpus internals** (citations, chunk registration, byte-identical families) | intact — this is the one class the guards genuinely protect | CI | CI |

The shape: **the deterministic checks guard the axis that does not decay, and the axes that decay have no checks.** F11's narrowing of deterministic checks to mechanical-silent facts is consistent with fixing this, not against it — a harness version delta is the purest mechanical-silent fact in the repo.

---

## 7. Build / kill / defer — with reversibility tags

Reversibility classes per A2: **two-way** (a day to undo, no external memory), **sticky** (undoable but leaves consumer-visible or public-claim residue), **one-way** (a public commitment or an entity-model change).

### Build

- **B1 — Installed-version currency check.** A script that reads `claude --version` / `codex --version` / the Grok binary name where present, compares each to the max `verified-as-of` for that harness in `harness-register.md`, and fails (CI) or advises (SessionStart, one line, main agent only) with the delta. Mechanical fact, silent failure mode, no opinion judged — F11-licensed by its own clause. Cost: one `mid-level-engineer` task, an hour. **Two-way.** *Why first: it converts "currency is maintained" from a claim into a signal, and it is the only item here that costs nothing to run.*
- **B2 — Scheduled currency-lane re-probe, Claude Code only.** A weekly (or on-B1-delta) run of `scripts/probes/claude-code/run.sh` under the existing budget cap, committing a record and updating `verified-as-of` only on unchanged slug/claim/verdict — exactly the currency lane the harness register defines as ratification-free — and opening a board card on any `diverged`/`inconclusive`. Cost: ≈$1–13 per run, ≈$50–700 a year; the scheduler is the harness's own (`/schedule`, or a cron on the owner's machine). **Two-way.** Risk named: a scheduled run that silently stops is the same failure class it exists to catch — so B1 must also assert the newest record's date is within the cadence.
- **B3 — Price the audit in `INSTALL.md` and `auditor.md`'s output.** One paragraph: order of cost, latency, that two runs differ, that the probe suite (not the audit) is the instrument for harness mechanics. **Two-way.**
- **B4 — The convergence metric (§5.3), reported weekly on the board** by the main agent from `git log`; a script only if the owner wants CI to carry it. **Two-way.**

### Re-label (sticky — these change public claims)

- **R1 — Adopt the three words: supported / probed / surveyed** (§3), and sweep `CLAUDE.md` l.12/l.16, M0's mechanism clause, the GOALS binding-table header, README's harness table, `INSTALL.md` §summary. Claude Code *supported*, Codex *probed*, Grok *surveyed*. **Sticky** — a public claim narrowed is remembered, but a public claim later proven wrong is remembered longer. Goes to the owner (T1).
- **R2 — State the axis contracts side by side** in the register preamble: harness = maintained currency (by B1/B2); model = owner-run on release; market = checked-at-use. **Two-way**, but it is a wording change to a ratified preamble, so it wants the dated-note treatment.

### Kill

- **K1 — Per-ruling corpus sweeps.** Replace with a weekly absorption batch (§5.3). This kills a *habit*, not an artifact; the owner's rulings continue to land on the board the day they are made. **Two-way.**
- **K2 — The implicit promise of three-harness parity in the near term.** The corpus keeps every Codex/Grok artifact (records, suites, playbook, GOALS rows) — they are the honest evidence of where each stands — but stops counting the harnesses as serviced commitments until each passes §3's four conditions. **Sticky** (same residue as R1).

### Defer

- **D1 — Grok record completion and the T-6 playbook.** Already user-gated on a paid account; agree. Add: do not build T-6 until the record passes condition 1 with zero account refusals, because a playbook written against a 9-refusal record is derived prose dressed as a reference. **Two-way.**
- **D2 — Codex promotion to *supported*.** Gate on one real consumer install executing `playbooks/codex.md`'s verify lane and writing an alignment node, plus the three `unbound` goals either bound or explicitly ruled out for Codex. **Sticky once promoted.**
- **D3 — A model-axis detector.** Not worth building: model releases are quarterly and announced, the owner notices them, and the expensive part (O34's reverse audit) is an audit anyway. Record the cadence honestly (R2) and leave it manual. **Two-way.**
- **D4 — C2, the marketing demotion** — not my lens, but priced (T3): ≈25% of the per-dispatch register tax in this repo, zero maintenance cost (market rows are checked-at-use). The economics favour demotion to routed-doc sections for the 63 tactic rows; the taste call stays the owner's. **Sticky** (consumer-visible register diff, once).

### Checkpoints and routing

B1 → B2 are chained (B2's liveness assertion depends on B1); B3, B4, R2 are independent and parallel; R1/K2 are one owner decision then one `fast-worker` sweep with a `code-reviewer` pass; D1–D4 are decisions, not tasks. Verification for B1/B2: plant a stale `verified-as-of` on a copy of the register and confirm the check goes red on the real tree, per T2's subject clause — a guard shown red only on a fixture proves the fixture.

---

## 8. Strongest rejected alternatives

1. **Automate re-probing nightly on all three harnesses.** Rejected. Grok has no paid account and its hook trust is an interactive act; Codex's project-hook trust is a persisted file write (probe 13) but the composition of its two gates was never run; and the expensive half of a re-probe is not the run, it is the routing of a divergence through 10–27 homes by a CTO-tier task, which no schedule can do. Nightly on one harness with the currency lane only (B2) keeps the cheap half and leaves the expensive half human-gated, which is where O11 and O33 want it anyway.
2. **Drop the registers and let the audit discover harness facts in the field.** Rejected on the auditor's own words: a silent mechanic failure is the one thing an agent cannot observe about itself; an audit that "verifies every mechanic by external evidence" is running the probe suite under another name at $50–150 instead of $5. The register is the cheaper instrument for exactly the class the audit is blind to.
3. **Pin the harness version — tell consumers to run 2.1.237.** Rejected: contradicts the design goal's "at its current version", Claude Code auto-updates, and a consumer will not hold a CLI back for a methodology. The probe suite's whole point is that the substrate moves.
4. **Keep "supported" for all three and add caveats.** Rejected because the caveats already exist (README's table, `INSTALL.md` §Grok, the GOALS grades) and the headline claim still reads as three supported harnesses in the two files every agent loads. A caveat a reader has to find does not change what the word commits the maintainer to (§2.5's load table), and it fails M0's own test — a limit you have to remember to read is re-litigated.
5. **Reinstate the ablation as the effect instrument.** Rejected; the owner chose field evidence, and the lab-outside-the-field argument is sound. What survives of the objection is §4.2's note that the field instrument has produced zero measurements and will not produce one until the second consumer audit — so the register's size has to be governed by §5.3's convergence metric in the meantime, not by an effect test that is not yet running.
6. **Freeze the register by rule for N weeks.** Rejected: the rulings are the product working, and the oscillation is productive. Batching (K1) captures the saving without suppressing the signal.

---

## 9. Not verified — assumptions this review acts on

- `subagent_tokens` in a task notification is read as **context-at-completion, a lower bound on billed tokens**; if it is the cumulative total instead, §2.2's per-dispatch dollar estimates fall by roughly 10× and the audit-vs-script ratio in §4.1 narrows by the same factor while remaining one to two orders of magnitude.
- Prices are the `claude-api` skill's table **cached 2026-06-24**, not fetched live; the cache-read discount (10% of input) is an assumption from memory, not a verified rate. If the owner runs on a subscription, dollar figures become quota and the ratios stand.
- The release cadence is the community changelog's releases page as fetched today (ten tags, Aug 13–23); I did not verify the tags against the binary's own changelog.
- The "$0.02 a probe" figure is the suite README's own estimate; the per-invocation cap (`$0.35`) is read from `cc.sh`. I did not run the suite.
- The Grok and Codex findings counts are the records' own `Totals` lines; the Grok run notes say the committed record predates three suite changes and omits probe 13, so "15 rows for 16 probes" is their disclosure, not my measurement.
- The dispatch-type mix counts only notifications where the type string was grep-able (~140 of 183); bare-named dispatches after task 66's rename sweep are under-counted, so the reviewer share may be lower than 40% of the total while still exceeding the senior-engineer count.
- I did not read the other four reviews (O14), `tasks/94-*` in progress, or any file under `scripts/` beyond `grep` for version-comparison logic; the four-mixed-guard triage was taken from the F11 decision node, not re-derived.
