# Review bench synthesis — where opinionate is and where it is going (2026-08-23)

Five unprimed inherit-tier reviews, run in parallel, none shown another (O14), synthesised by the main agent. Owner ask: "a full overview from differing perspectives", prompted by "this idea of just moving away from determinate checks for enforcement almost entirely".

| lens | draft |
|---|---|
| CTO — target outcome | [`2026-08-23-target-outcome-review.md`](2026-08-23-target-outcome-review.md) |
| CTO — consumer adoption | [`2026-08-23-review-consumer-adoption.md`](2026-08-23-review-consumer-adoption.md) |
| CPO — product | [`2026-08-23-review-product.md`](2026-08-23-review-product.md) |
| CPO — organisation | [`2026-08-23-review-organisation.md`](2026-08-23-review-organisation.md) |
| CTO — operations & currency | [`2026-08-23-review-operations-currency.md`](2026-08-23-review-operations-currency.md) |

## 1. Where all five agree

**The direction holds.** Every lens keeps F11 (conformance is judged, not gated). None argues for scripts as the enforcement mechanism. The disagreement is about what has to exist *around* judgement for it to be a product.

## 2. Convergent findings (raised independently by three or more lenses)

| # | finding | lenses | the fact behind it |
|---|---|---|---|
| C1 | **No upstream exists, and the corpus churns faster than a consumer can follow** | adoption, organisation, operations, product | `main` is the July plugin form; opinionate is ~430 unpushed commits on a feature branch; zero tags; overlay-mono's node cites a repo that does not exist. 231 commits / ~100 register rows changed in the 48 h since it pinned. Six rows restated twice in 48 h; foundations moved twice — oscillation, not convergence |
| C2 | **The audit cannot carry the load as written** | target outcome, adoption, organisation | `auditor.md` has zero references to `INSTALL.md`, `GOALS.md`, the alignment node or an upstream SHA — it assesses the register frozen at install and cannot reconcile; no dimension reads a role's prompt against the homes column; no step reads a prior audit |
| C3 | **Nothing stores a finding** | target outcome, organisation, operations, product | M8 names field findings as the effect instrument; findings exist only as the auditor's final message. Zero measurements to date; inter-rater agreement between two unprimed audits — the only trust evidence a judged audit can have — has never been tried |
| C4 | **Staleness is invisible, and the one signal that could be mechanical is not** | target outcome, adoption, operations | `check-alignment-node.sh` returns `✓ verified (87 claims)` on overlay-mono while 21 of 46 copied artifacts differ from upstream; Claude Code is 2.1.240, every register row says 2.1.237 (four releases, ten in ten days); no script compares versions. All three propose an F11-licensed mechanical-silent check: installed version vs `verified-as-of`, and pin-behind-upstream — surfaced as a flag in the session banner, never a gate |
| C5 | **The register's per-session cost** | target outcome, organisation, operations, product | 192 KB ≈ 48k tokens `@`-imported into every agent session in this repo; each audit assessor re-reads it (~390k tokens per 8-assessor run before a project file is opened); ≈ a fifth of this session's subagent tokens. Product adds: 29 statements carry supersession history inside the cell a fork would edit |
| C6 | **No sanctioned dissent** | product, organisation (adoption implicitly) | A project must fork the whole pack or comply — no override node, no `waivers:`, no lane applicability. Product: one-way once a consumer carries overrides — settle before the first external install |
| C7 | **The marketing lane should leave the default pack** | product, organisation, operations | 83 rows (34%), 2 agents, 10 docs, 0/83 evidence of bearing, ≈25% of the per-dispatch register tax; the register's own justification is "full-lane symmetry" (PD6's fourth guise applied to itself). Organisation: off by default via lane applicability, still shipped; product: freeze it out |
| C8 | **"Supported" overclaims** | operations, adoption, product | Operations' four conditions: Claude Code passes 3/4 (no named re-probe owner); Codex fails (3 goals unbound, no reference implementation — 19 roles derived per project, trust-gate deadlock unprobed); Grok fails all (9/15 rows are account refusals). Honest labels: Claude Code *supported*, Codex *probed*, Grok *surveyed* |

## 3. Where they disagree

| tension | side A | side B | main agent's read |
|---|---|---|---|
| Cut marketing now vs evidence first | product: freeze the lane (two-way) | M8 as re-worded: no cut without field findings; operations prices it but does not decide | Organisation's lane-applicability is the middle: shipped, off by default — a fork switch, not a cut. Consistent with M8 and with C7 |
| Build org governance vs don't build ahead of demand | organisation: council, tagged releases, propagation split, findings roll-up | product: 784/786 commits are the owner's; "organisation" is unobserved — label, don't build | Tagged releases + a changelog serve both (C1); council/roll-up wait for a second human |
| Audit as trigger-flagged reflex vs scheduled instrument | target outcome: staleness flag → main agent proposes the audit when overdue | operations: scheduled, priced ($50–150, 30–60 min, non-reproducible per run) | Not exclusive: the flag is the signal, the cadence is the policy; both need C4's mechanical check first |
| Unify assess+reconcile under one command vs keep two | adoption: one auditor that starts from the node, resolves upstream, runs INSTALL §6–9, degrades honestly | (no lens argued for two; the status quo is the silent alternative) | Unify — M0 forbids making reconcile a menu item |

## 4. The sequence the five reviews imply (dependency order)

1. **Make an upstream exist and stop the churn** — push the branch to the seeded `opinionate` repo (owner-gated), tag a first release, write a per-tag *opinion changelog* (statement-changed rows vs wording moves), and batch further ruling absorption under a convergence metric. Everything downstream depends on a pin that resolves.
2. **Mechanical staleness signals (F11-licensed)** — installed harness version vs `verified-as-of`; alignment-node pin behind upstream; copied-artifact drift — all as session-banner flags the main agent acts on, never gates.
3. **The audit carries the load** — one auditor: starts from the alignment node, resolves upstream, reconciles; a methodology-realisation dimension reading each role's prompt against the homes column; a prior-audit read with new/recurring/resolved; findings persisted as slug-indexed records in the project (`docs/opinionate/audits/`); a generated statement-only register projection for assessors.
4. **Dissent vocabulary** — per-project override / `waivers:` node + lane applicability; joint CPO+CTO draft, unprimed (one-way door).
5. **Register shape** — statement cells split from their history; marketing lane off by default (via 4).
6. **Honest "supported"** — README/INSTALL labels per operations' four conditions; a named re-probe owner for Claude Code; Codex/Grok work deferred until a consumer asks.
7. **One unowned repo** — the cheapest evidence for every claim above; inter-rater check: two unprimed audits of the same repo.

## 5. Not verified
The synthesis rests on the five reports' own measurements (each names what it did not verify); no report was cross-checked against another's source except where two measured the same fact (2.1.240 vs 2.1.237; the register size; the unpushed commits — all agree). Task 94 was in flight during all five; none read its edits.

*See also (added 2026-08-25):* an external architecture the owner shared lands on the same gaps and two of our deliberate differences — [`docs/research/2026-08-25-repo-centric-agent-stack-comparison.md`](../research/2026-08-25-repo-centric-agent-stack-comparison.md).
