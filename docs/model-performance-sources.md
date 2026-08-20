# Model performance & cost-performance sources

**Dated: 2026-08-20.** A knowledge-graph node (conventions: [agent-knowledge-wiki.md](../plugins/opinionate/docs/agent-knowledge-wiki.md)). This is the curated **source list** this project orients on when choosing models for agent roster rungs (O13's model+effort ladder, O44's frontier-lift, O45's per-def pinning). It is a list of *where to look*, with the rationale for each choice — **not** a register of performance facts, and not a design for one.

## The provenance rule this doc serves

Owner's decision, **2026-08-20**: this project **tracks model performance via high-profile external eval organisations, and does not run its own evaluations.** A home-grown eval would be primitive next to these orgs' harnesses and expensive to keep current, and it would decay the moment we stopped paying attention to it — the same silent-decay failure the register's harness-pinned/model-pinned/market-pinned axes exist to catch. The consequences are binding on every agent and every doc in this repo:

- **Cite, never vendor.** A performance fact enters an opinionate doc as a **dated upstream link** to one of the sources below, never as a number copied into our prose. Copied numbers rot invisibly; a dated link declares its own age.
- **Every number is the source's claim, unverified by us.** We did not run the eval, we did not audit the harness, we do not stand behind the figure. Report it as theirs, with its date. (Same stance as the register's market-pinned marketing items: mined ≠ verified.)
- **Primary sources only.** Cite the eval org's own page. Aggregator blogs, "leaderboard 2026" SEO pages, and LLM-written roundups are not sources — see the aggregator finding under [Known biases](#known-biases-of-this-source-class).
- **A prior, not a verdict.** These evals measure single agents on scoped tasks. Opinionate's rungs do orchestrated, multi-turn, long-context work inside a specific harness. External numbers narrow the candidate set; the project's own experience decides the pin.

**Re-verify trigger:** (a) any model release that could change a roster pin, and (b) the source's own updates — a methodology-version bump, an index reweighting, a leaderboard going quiet. Both triggers are cheap to check and neither is on a calendar. Re-verifying means opening the source, not re-reading this doc.

**Currency of this doc:** every entry below was read live on **2026-08-20** — what each source publishes *today*, not from memory. Facts marked **[C]** are corroborated third-party reports where the primary site could not be read directly (JS-rendered pages); everything else is from the source's own page.

## Selection criteria (the opinion)

Naming a default source is taste, so the criteria are stated and a fork can swap them:

1. **Coding-agent relevance dominates.** This project selects models for coding-agent roster rungs. A source that measures chat quality or maths olympiad ability is interesting; a source that measures an agent completing a repo task in a terminal is load-bearing.
2. **Cost must be a first-class axis, not a footnote.** O13's ladder is an *economic* opinion — deep tiers only where whole-picture judgement concentrates. A leaderboard that ranks on accuracy alone can't inform a rung decision.
3. **Third-party execution beats lab self-report.** Prefer orgs that run the models themselves on a standardised harness over leaderboards that accept vendor-submitted scores.
4. **Currency, demonstrated.** A source with a visible recent update beats a better-designed one that stopped six months ago. Two well-known candidates were dropped on this criterion alone.
5. **Shortlist, hard.** A directory of thirty leaderboards is a research task nobody performs. Nine entries, tiered, each earning its place.

---

## Tier 1 — primary, load-bearing

### Artificial Analysis

**URL:** https://artificialanalysis.ai/ · models table https://artificialanalysis.ai/models · **Coding Agent Index** https://artificialanalysis.ai/agents/coding-agents · methodologies at `/methodology/intelligence-benchmarking` and `/methodology/coding-agents-benchmarking`

**What it publishes today.** Two things that matter here. (1) The **Intelligence Index, v4.1.1** — a composite of 9 evaluations, weighted Agents 34% (GDPval-AA v2, τ³-Banking), Coding 24% (Terminal-Bench v2.1 at 16%, SciCode at 8%), Scientific Reasoning 24% (HLE, GPQA Diamond, CritPt), General 18% (AA-LCR, AA-Omniscience) — published alongside price per million tokens (blended, with cache-hit/input/output split), **output tokens consumed per task**, **total cost to run the index**, output tokens/second, and time-to-first-token, with a cost-vs-intelligence Pareto chart. (2) The **Coding Agent Index** (methodology v1.4), a composite of DeepSWE + Terminal-Bench v2.1 + SWE-Atlas-QnA scored as task-normalised average pass@1, which benchmarks **agent harness + model pairs** — the same model run under Claude Code vs Cursor CLI vs Opencode — reporting index score, **cost per task in USD**, token usage, and wall-clock seconds per task.

**Good for, in this project's terms.** The single best fit for the roster problem. The Coding Agent Index is the only source found that holds the *harness* as an explicit variable, which is exactly opinionate's situation: we pin models inside a harness (Claude Code today, one of several supported targets), and a benchmark that scores a bare model tells us less than one that scores the pair — the harness-as-variable framing is the whole point, since the register has to hold for each supported harness/model pair, not one. The models table's cost-to-run-index column is the closest published analogue of "what does one rung actually cost per unit of work". Effort coverage: see the [effort callout](#effort--reasoning-budget-coverage).

**Cadence.** Continuous — new models were being added daily across 12–20 August 2026; index and coding-agent methodologies are separately versioned (v4.1.1 / v1.4), so a version bump is the re-verify signal.

**Why this source.** It is the only one that treats cost, latency, token consumption and quality as one table rather than an accuracy ranking with pricing bolted on. That framing *is* O13's framing.

**Bias / limitation.** A commercial analyst firm, not an academic lab — index composition and weights are editorial choices it can revise, and a reweighting silently moves every model's rank (hence: cite the version). Composite indices also flatten: a model strong on agentic tasks and weak on science reads as mid-pack. Prefer the component evaluations over the headline number for a roster call. Note the Coding Agent Index is **not** listed on the `/evaluations` index page — it lives under `/agents/`, easy to miss.

### Terminal-Bench

**URL:** https://www.tbench.ai/leaderboard

**What it publishes today.** Terminal-Bench **2.1** is the live version — 89 curated tasks spanning software engineering, sysadmin, data processing, model training and security; 2.1 is a correctness revision of 2.0 that repaired environment/instruction defects in 28 of the 89 tasks so scores reflect agent capability rather than environment gaps. Submissions must run the fixed task environments, timeouts and resource settings, and must publish trajectories so maintainers can verify reported results. Terminal-Bench 3 is announced. Entries are **agent + model** pairs.

**Good for.** The closest public proxy for what opinionate's engineer and worker rungs actually do — an agent operating a terminal against a real environment, multi-step, verifiable pass/fail. Also feeds AA's Intelligence Index (16%) and Coding Agent Index, so it is worth understanding directly rather than only through a composite.

**Cadence.** Rolling submissions; versioned benchmark releases (2.0 → 2.1 → 3).

**Why this source.** Terminal work is the seam opinionate agents actually sit on. Published trajectories make a suspicious result inspectable rather than merely disputable — rare, and the reason this outranks several better-known leaderboards.

**Bias / limitation.** Submission-driven, so coverage is uneven — a model nobody submitted is absent, not bad. Scores are inseparably agent-plus-model (the scaffold confound, below). Cross-version comparison is invalid: 2.0 and 2.1 numbers are not the same measurement, and 2.1 raised some agents by double-digit points purely from environment repairs.

### SWE-bench (Verified and variants)

**URL:** https://www.swebench.com/ · leaderboard viewer https://www.swebench.com/viewer.html

**What it publishes today.** Leaderboards for **Full, Verified, Lite, Multimodal, Multilingual, and Bash Only**. Verified is the de-facto industry reference — it is what model cards quote. Entries are scaffold + model pairs (e.g. `mini-SWE-agent` paired with a named model at a named effort setting). The viewer showed active submissions through **2026-02-26** at read time.

**Good for.** Lingua franca. When a lab announces a model, the SWE-bench Verified figure is what it publishes, so this is where a vendor claim gets checked against a comparable third-party entry. Useful as a first-cut screen, not a decision.

**Cadence.** Rolling submissions; visibly slower in 2026 than in 2025.

**Why this source.** Not because it is the best-designed eval — it is included because it is the one number the whole market quotes, and a source list for orienting on model performance that omits the market's shared vocabulary is incomplete. Read it to translate vendor claims, not to rank rungs.

**Bias / limitation.** The most contamination-exposed benchmark here: Verified draws on public repositories that plausibly sit in training corpora, and it is approaching saturation at the frontier, which compresses exactly the distinctions a rung decision needs. No cost dimension at all. Submissions are self-reported against a published harness.

### Epoch AI

**URL:** https://epoch.ai/benchmarks · dashboard https://epoch.ai/data/ai-benchmarking-dashboard · analysis https://epoch.ai/gradient-updates

**What it publishes today.** A Benchmarking Hub of evaluations Epoch **runs itself** — FrontierMath (Tier 4 v2, Tiers 1–3 v2), SWE-bench Verified, MirrorCode, Chess Puzzles, SimpleQA Verified, GPQA Diamond, OTIS Mock AIME, MATH Level 5 — alongside tracked external benchmarks (LiveBench, MMLU and others). Each benchmark carries a methodology page with a **changelog** (the SWE-bench Verified page documents its scaffold and a 2M uncached-token cap; latest changelog entry seen 2026-02-13). The dashboard page itself was stamped **Updated Aug. 20, 2026**. Separately, Epoch's *Gradient Updates* essays publish the cost-per-unit-of-performance analysis — including reasoning-token comparisons across effort settings and the falling price of a fixed benchmark score over time.

**Good for.** Two distinct jobs. As a **leaderboard**: an independent re-run of scores labs also self-report, with the harness documented and versioned — the honest check on a vendor number. As **analysis**: the only source in this list that reasons publicly about *cost trajectories* — how many output tokens it takes to reach a given score and how that falls over time. That is the input to "should this rung move down a tier this quarter", which is a recurring roster question.

**Cadence.** Active — benchmark updates through early August 2026; essays roughly weekly.

**Why this source.** Methodological transparency is the differentiator: harnesses documented, changelogs kept, scores re-run rather than accepted. When two sources disagree, Epoch is the one whose method can be read.

**Bias / limitation.** Maths and reasoning-heavy by centre of gravity; coding coverage is real but narrower than the coding-specialist sources. The benchmark pages surface scores rather than per-model token/cost detail — the cost reasoning lives in the essays, which are dated analysis, not a live dashboard. A research organisation with its own theses about AI progress; the framing of the essays carries those theses.

---

## Tier 2 — situational, read for a specific question

### SWE-bench Pro (Scale AI)

**URL:** https://labs.scale.com/leaderboard/swe_bench_pro_public

**What it publishes today.** 1,865 tasks across 41 professional repositories, split into a **public set of 731 instances from strong-copyleft (GPL) repositories** — the licence acting as a legal deterrent against inclusion in training corpora — a **private set of 276 instances from proprietary startup codebases**, and a held-out set of 858. Solutions average ~107 lines across ~4.1 files, i.e. materially harder than Verified. Reports Resolve Rate for 25+ models.

**Good for.** The contamination question. When a Verified score looks implausibly high, Pro is where to check whether the capability survives on code the model cannot have memorised. The private-set/public-set gap is itself the signal.

**Why this source.** It is the only entry whose contamination resistance is *structural* — licence and access, not a monthly question refresh that a determined training pipeline outruns.

**Bias / limitation.** **No per-model cost published**, and run configurations are not uniform — some entries ran uncapped cost with a 250-turn limit, others capped cost with a 50-turn limit, which is not a like-for-like comparison and is not surfaced in the ranking. No visible last-updated date on the leaderboard, so currency must be inferred from which models appear. Vendor-operated (Scale sells evaluation services).

### METR — task-completion time horizons

**URL:** https://metr.org/time-horizons (evaluation reports at https://evaluations.metr.org/)

**What it publishes today.** The **Time Horizon 1.1** dashboard: for each frontier model, the length of task — measured in *human* completion time — that the model finishes with 50% (and 80%) success, fitted from logistic curves over a suite of multi-step software tasks. Described by METR as their most up-to-date measurements, updated periodically. The most recent entry at read time was **Claude Mythos Preview (early), 2026-05-08**.

**Good for.** The one axis no other source measures: **how long a task can be before the model stops finishing it.** That maps directly onto task sizing (O22) and the slice-by-verifiability discipline (O23) — a rung's time horizon is a prior on how large a dispatch it can absorb before the failure rate makes the delegation uneconomic.

**Cadence.** Irregular and explicitly best-effort — METR states it may not measure a model for some time after release, or may skip releases entirely.

**Why this source.** Nothing else quantifies horizon. Also the only entry whose evaluations are conducted for autonomy-risk assessment rather than marketing, which changes what gets measured and what gets published.

**Bias / limitation.** Small model coverage and irregular updates mean a current model may simply be absent — **absence is not a low score.** No cost dimension. The methodology involves substantial estimation (human baselining, curve fitting), so the confidence intervals are wide and the headline number carries more precision than the method supports. Safety-org framing selects for autonomy-relevant tasks over everyday engineering.

### LiveBench

**URL:** https://livebench.ai/ · repo https://github.com/LiveBench/LiveBench

**What it publishes today.** A contamination-resistant benchmark whose questions are refreshed monthly — roughly one-sixth replaced each month, fully rotating in about six months — drawn from recently-released datasets, arXiv papers, news and other post-cutoff material, with objective ground-truth scoring rather than LLM judging. **[C]** As of the 2026-06-25 release it covers **seven categories including a distinct agentic-coding category** (alongside reasoning, coding, maths, data analysis, language, instruction following) across ~23 tasks; the agentic-coding tasks require per-task Docker images.

**Good for.** A contamination-controlled cross-check on coding and reasoning claims, and the only shortlisted source using scheduled question rotation as its mechanism.

**Cadence.** Monthly question refresh.

**Why this source.** Objective scoring — no LLM judge in the loop — makes it a clean tiebreaker when preference-based and judge-based sources disagree.

**Bias / limitation.** **The GitHub README lags the live site substantially** (it still described the 2025-04-25 release and six categories at read time), so the repo is not a safe proxy for current state — read the site. The live site is JS-rendered and resisted direct fetch, which is why the seven-category detail above is marked **[C]** rather than first-hand. Academic project cadence: refresh depends on maintainer capacity.

### Arena (formerly LMArena)

**URL:** https://arena.ai/leaderboard — **note the rebrand:** LMArena became Arena on 2026-01-28; `lmarena.ai` URLs 301-redirect to `arena.ai`, and older citations in this repo or elsewhere will point at the old domain.

**What it publishes today.** Human blind pairwise-preference rankings across categories including **Agent**, Text, WebDev, Image-to-WebDev, Vision, Document, Search, and the image/video generation families. **[C]** Millions of votes across several hundred models, continuously updated.

**Good for.** Detecting the gap between benchmark competence and how a model actually feels to work with — and the WebDev and Agent categories are the two with real relevance here. Treat as a sanity check on the benchmark tiers, never as a rung input.

**Cadence.** Continuous.

**Why this source.** It is the only human-preference signal in the list, and it catches failure modes benchmarks miss (unpleasant verbosity, instruction drift, tone). Tier 2 because preference is not competence.

**Bias / limitation.** Well-documented style confound — length, formatting and sycophancy shift votes independently of correctness. Voters are self-selected. No cost dimension of any kind. Short prompts and single turns are structurally unrepresentative of an orchestrated agent workload. Now a venture-funded company (Arena Intelligence) rather than a university project, which is worth knowing when reading its framing.

### HAL — Holistic Agent Leaderboard (Princeton)

**URL:** https://hal.cs.princeton.edu/ · harness https://github.com/princeton-pli/hal-harness · paper (ICLR 2026) https://arxiv.org/abs/2510.11977

**Status: frozen — read for method, not for currency.** HAL states it has **paused updating the leaderboard with new models**, pivoting to agent-reliability measurement. Models on the board top out around **August–September 2025**.

**What it publishes.** Standardised agent scaffolds run across nine benchmarks (AssistantBench, CORE-Bench Hard, GAIA, Online Mind2Web, SciCode, ScienceAgentBench, SWE-bench Verified Mini, τ-bench Airline, USACO) with **centralised cost tracking**, reporting **accuracy-vs-cost Pareto frontiers** rather than a one-dimensional ranking.

**Good for.** The argument, not the numbers. HAL is the clearest published demonstration that agent evaluation without cost is misleading — its headline findings (a 9× cost spread across a two-point accuracy difference; agents 100× more expensive for 1% more accuracy) are the empirical case for O13's ladder, and its Pareto-frontier presentation is the model any internal cost-performance view should copy.

**Why this source.** Retained deliberately despite being frozen: it is the methodological reference for cost-aware agent evaluation, and its scores are still a valid historical data point about *shape* — that cheap models sit on the frontier far more often than intuition suggests. Cite it for method and for the frozen snapshot; never as current standings.

**Bias / limitation.** Stale by roughly a year on models — do not use it to compare anything current. Academic budget constraints bounded the run (~$40k for ~21,700 rollouts across 9 models × 9 benchmarks), so coverage is a slice, not a survey.

---

## Effort / reasoning-budget coverage

The owner asked specifically for effort coverage, because O45 pins effort per definition and O13's ladder is a model **and** effort ladder. The honest finding, as of 2026-08-20:

> **No source in this list publishes a proper effort-vs-quality-vs-cost curve.** Nobody sweeps a single model across its effort settings on a fixed benchmark and publishes the resulting curve. What exists is sibling data points that can be *read* as a curve, with caveats.

Ranked by usefulness:

1. **Artificial Analysis models table — the best available proxy.** It lists reasoning-effort variants of one model as **separate rows** (e.g. `(max)`, `(xhigh)`, `(high)` for one model family), each with its own index score, **output tokens per task**, and **cost to run the index**. Reading the sibling rows of one model *is* an effort curve across quality, token consumption and cost — the closest published thing to what O45's rungs need. **Caveat from their own methodology:** the Index does not sweep effort as an experimental variable; it runs reasoning models at maximum output tokens or lab-recommended settings, so variants appear only where the lab exposes them as distinct endpoints. The curve is a by-product of endpoint availability, not a designed measurement — and where a lab does not expose effort as separate endpoints, there is no curve at all.
2. **Epoch AI's Gradient Updates** — the analytical treatment. Publishes comparisons of *output tokens required to reach a given accuracy* across models and effort settings, and how that requirement falls over time. This is the right shape of argument for a rung-retier decision, though it is periodic essay analysis, not a queryable dashboard.
3. **HAL (frozen)** — its Pareto frontiers include effort-tiered entries as distinct agents, and the finding that low-effort configurations sit on the frontier more often than expected is directly relevant to the ladder's economics. Historical only.
4. **SWE-bench / SWE-bench Pro / Terminal-Bench** — effort is *visible* but *uncontrolled*: submitters embed it in the entry name (`(high)`, `(xHigh)`). Two entries for the same model at different efforts may differ in scaffold, date and run configuration too, so the difference is not attributable to effort. Read as anecdote.
5. **Arena, METR, LiveBench** — no effort dimension published.

**Consequence for this project.** Effort pins cannot be justified from external sources alone. External data narrows the plausible range; the actual pin is a project judgement, and should be recorded as such rather than dressed in a citation that does not support it.

## Known biases of this source class

Cross-cutting limitations that apply to reading *any* of the above, and that any citation of them should carry:

- **The scaffold confound.** Every agentic score is a **model + harness** result, never a model result. Swapping the scaffold moves scores by more than the gap between adjacent models. Artificial Analysis's Coding Agent Index is the only source that makes this variable explicit rather than a hidden constant; everywhere else, a model's rank is partly a statement about somebody's agent framework.
- **Self-report vs third-party execution.** Epoch AI and Artificial Analysis run models themselves. SWE-bench, SWE-bench Pro and Terminal-Bench accept submissions against a published harness (Terminal-Bench mitigates this by requiring public trajectories). Vendor-submitted entries are optimised submissions, not typical performance.
- **Contamination and saturation.** Public-repository benchmarks are exposed to training-set inclusion, and the ones the market quotes most are the ones nearest saturation — precisely where the frontier distinctions a rung decision needs get compressed to noise.
- **Cost figures are list-price arithmetic.** Published cost-per-task is (observed tokens × list price). It does not model prompt-cache economics, batch discounts, subscription-plan pricing, retries, or the orchestration overhead a real opinionate session adds. Useful for **relative** ordering between rungs; wrong in absolute terms for our workload.
- **Preference ≠ competence.** Elo-style human rankings measure what raters prefer in short exchanges. Verbosity, formatting and agreeableness move those votes independently of correctness.
- **Aggregator blogs are actively unreliable — this was observed, not assumed.** While compiling this list, three separate third-party "leaderboard 2026" pages reported three mutually incompatible leaders for the *same* benchmark, silently mixing public and private sets, different harnesses, and in at least one case models that do not correspond to anything on the primary leaderboard. Some are LLM-written and hallucinate model names outright. **Never cite an aggregator; open the primary source.**
- **Single-agent, single-task.** Everything here measures one agent on one scoped task. Opinionate dispatches orchestrated fleets doing long-horizon work under a specific harness. These evals are a prior on tier selection, never a verdict on it.
- **Benchmark identity is not stable across versions.** Terminal-Bench 2.0 → 2.1 moved scores through environment repairs alone; Artificial Analysis reweights its index under a version number; Epoch changelogs scaffold upgrades. **A cited number is only meaningful with its version and date attached** — which is exactly why this doc mandates dated upstream links rather than vendored figures.

## Candidates evaluated and dropped

Recorded so they are not re-proposed (the rejected-work discipline, K3):

- **Aider polyglot leaderboard** (`aider.chat/docs/leaderboards/`) — **dropped: stale.** The page was last updated 2025-11-20 and its newest model entries date from August 2025, roughly a year behind the frontier at time of writing. It carries no deprecation notice, which makes the staleness easy to miss — the specific hazard this entry exists to warn about. It was a good source: real cost-per-run data, effort variants as separate entries, a genuinely diagnostic edit-format dimension. If it resumes updating it earns Tier 2 back on merit; until then, citing it would violate the currency criterion.
- **Aggregator and "leaderboard 2026" sites** (`benchlm.ai`, `pricepertoken.com`, `llm-stats`-style vendor aggregates, SEO leaderboard blogs) — **dropped: unreliable**, per the finding above. They restate primary sources with errors and without version or date discipline.
- **Vendor model cards and launch benchmarks** — not a source class this doc curates. They are the *claim* being checked, not the check.

## How this list gets used

- Choosing or re-tiering a roster rung → **Artificial Analysis Coding Agent Index** first (harness held as a variable), then **Terminal-Bench** for the underlying agentic signal, then **Epoch AI** to sanity-check a suspicious figure against an independent re-run.
- Sizing what a rung can absorb in one dispatch → **METR** time horizons.
- Checking whether a headline coding score survives contamination control → **SWE-bench Pro**, then **LiveBench**.
- Arguing about cost-performance shape → **HAL**'s method and frozen Pareto data, plus **Epoch AI**'s cost-trajectory essays.
- Translating a vendor's launch claim into something comparable → **SWE-bench Verified**.
