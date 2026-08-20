# Multi-harness architecture — CTO draft for ratification

**Status: RATIFIED 2026-08-20** (owner: "just go"; rev 4 + the post-ratification marker-labels ruling and register-count correction — see `DONE.md`). Task: `tasks/53-multiharness-cto-draft.md`. Author: chief-technology-officer, 2026-08-20. The T-8 corpus-sync task spawns the `docs/decisions/` node; until then this doc is the binding record.

**Rev 4 (2026-08-20, owner addition at ratification review) — analysis registers for harnesses and models.** Opinionate maintains a **harness register** and a **model register** as first-class framework surfaces, siblings of the opinion register — the register pattern applied sideways (stable slug + one-line claim + citation + currency + verdict grade). One rule binds hard: **indexes, never forks** — the findings records remain the sole home of evidence ("probe findings ARE the constraint cache" stands); the registers add identity, currency, and cross-harness comparability on top. Net effect: the decay taxonomy becomes three clean axes — **harness-pinned / model-pinned / market-pinned** — replacing the overloaded ⚙. Owner refinement folded in: the model register carries **two fact classes** — first-party probe-fed *mechanism* facts, and third-party *performance/cost-performance* facts cited from named external eval orgs on the ⌛ pattern — under the boundary doctrine **probe mechanisms, cite performance, never the reverse**; the eval-org selection opinion lives in its own node, `docs/model-performance-sources.md` (owner-directed, in-flight at this revision) — the register cites it, never lists sources itself (§2a). Changes: §1 layout (where they live), new §2a (format, fact classes, who writes rows, the ⚙-block migration), §2 (goal bindings cite harness-register slugs — hard rule with a minting trigger), §8 C6/C7, §9 T-2a/T-2b (registers minted **before** goals/playbooks cite them — convention-before-content, O22, again).

**Rev 3 (2026-08-20, owner pivot superseding the pending ratification) — the project becomes `opinionate`.** Three ratified decisions bound here, not relitigated: (1) a **new public repo named `opinionate`** — "a framework others can follow to make their projects opinionated" — this is a re-scope of what the product *is*, not the distribution-split §1 rejected; (2) **batteries included** — opinionate ships the full framework *with* the owner's opinion pack (register, brief, agent defs) as the default; adopters fork and edit the register; **no opinion-agnostic template authoring**; (3) the promode repo **archives with a README pointer**; opinionate is **seeded from this branch, git history preserved**. Changes: §1 is now opinionate's layout; §6 gains the seeding + rename-sweep story (rename before any new authoring — convention-before-content, O22); fork-story wording re-identified ("fork opinionate / edit the register" — adoption model unchanged in substance); §9 gains T-0a–T-0d with dependencies. A **parallel CMO positioning draft (task 54) runs unprimed** — this draft deliberately attempts no positioning or README identity, and only marks where that output slots in (T-0c).

**Rev 2 (2026-08-20, owner correction at ratification review):** the register's ambience is a **this-repo property, not a portable goal** — consumers receive the opinions already compiled into the brief/defs/routed docs and never import the register; the audit/reconcile fetches it from upstream at audit time by construction. G2 re-scoped to *availability* (§2), C4 collapsed from a per-harness policy call to a narrow framework-dev-on-Codex convenience question (§8), T-5b and the closing assumptions swept to match. Everything else stands as drafted.

**The ratified frame this draft binds, not relitigates** (converged with the owner in-session, 2026-08-20): distribution collapses to a **URL** — the entry runbook, pasted into any harness; the agent reads harness-free **design goals**, determines the repo's **target-harness set** (inferred, asked once, recorded), applies each target's **playbook** (install steps executable from any harness; verify steps on-harness only; statuses `installed-unverified` → `verified`), and records upstream URL + SHA + targets + per-target status. Re-running the URL **is** the audit (desired-state reconciliation). No compiler, no identity detection — **capabilities are ground truth**; per-harness constraint knowledge is a **cache of probe results**. Mid-draft owner addition, treated as ratified: **the alignment state lives in the repo's knowledge graph** (CLAUDE.md-rooted node), never as a bespoke config/state file beside it.

**Evidence, cited not restated:** `docs/research/2026-08-20-harness-surfaces-survey.md` (docs baseline) · `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md` (+ probe15-n10 companion) · `scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md` (+ run-notes) · `scripts/probes/grok/findings/2026-08-20-grok-1.0.5.md` (+ run-notes — **read the record as incomplete; the run-notes are the signal**) · the register's Harness-pinned block (currency 2026-08-20 / CC 2.1.237) · tasks 49–52 Outcomes.

**The provisional rule, honoured throughout:** the three Grok `[DEV-RUN]`/`[NO PASS]` claims — primary-session agent def as main-only carrier (probe 04), effort-unpinnable-per-def (probe 08), `@`-imports-not-followed (probe 13) — are cited below **only as provisional**. §7 makes provisionality a first-class state of the architecture, because it will recur with every newly probed harness.

---

Ordered for reaction (O42): the four tweakables first — repo layout, goals-doc shape, the alignment node, the playbook template — then the runbook skeleton, migration story, doctrine, challenges, and the task breakdown.

## 1. Upstream repo layout (tweakable)

**Recommendation** — this is **opinionate's** repo layout (rev 3: opinionate is seeded from this branch, history preserved — §6): three new harness-neutral surfaces above the existing tree; nothing else moves except the rename sweep (§6):

```
/                                  (the opinionate repo = the upstream; adopters fork it
│                                   and edit the register — batteries included)
├── INSTALL.md                     ← the entry runbook. THE distribution URL:
│                                    raw.githubusercontent.com/<owner>/opinionate/<ref>/INSTALL.md
├── goals/
│   └── GOALS.md                   ← harness-free design goals (§2): objective + register
│                                    citations + per-harness binding table. One file while
│                                    it fits; split per-goal only when it doesn't (K5, P15).
├── playbooks/
│   ├── claude-code.md             ← per-harness playbook (§4 template)
│   ├── codex.md
│   └── grok.md                    ← header-marked PROVISIONAL until the re-run lands
├── plugins/opinionate/            ← renamed from plugins/promode/ in the sweep (§6):
│   └── docs/                        canonical source tree + the Claude Code delivery binding
│       ├── opinion-register.md    ← the owner's opinion pack (the fork surface)
│       ├── harness-register.md    ← NEW (rev 4, §2a): per-harness behavioural facts as an
│       │                            index — slug + claim + citation + currency + verdict
│       └── model-register.md      ← NEW (rev 4, §2a): per-model facts, decaying on MODEL
│                                    releases — the third decay axis
├── scripts/probes/<harness>/      ← UNCHANGED: the constraint cache. findings/ records are
│                                    the ONLY home of evidence; the registers index them,
│                                    never restate them (§2a)
└── docs/, runbooks/, tasks/, …    ← unchanged
```

Two load-bearing properties:

- **The constraint cache is the probe findings, verbatim.** No separate `constraints.md` per harness: a second prose home for probe facts would fork the record (K5) and drift from it. Playbook steps cite `scripts/probes/<harness>/findings/<date>-<harness>-<version>.md` by probe id — the record's verdict vocabulary (`confirmed`/`diverged`/`inconclusive`/`manual-only`, plus the run-notes' `[DEV-RUN]`/`[NO PASS]`) is the provenance vocabulary of the whole architecture. **Rev 4 adds an index layer on top, not a replacement:** the harness/model registers (§2a) give facts stable identity, currency, and cross-harness comparability — rows are slug + claim + *pointer into a record* + currency + verdict, never restated observation prose. Where a slug exists, citations go through it (§2a's citation rule); the record stays the evidence.
- **Adoption story re-identified, unchanged in substance (M0, rev 3):** "fork promode" becomes **"fork opinionate, edit the register"** — batteries included means the owner's opinion pack ships as the default and the register is the customisation surface. A fork's entry URL is its own `INSTALL.md`; the fetched-relative-to-itself rule in §5 means a fork never rewrites internal URLs.

**Strongest rejected alternatives:**

- *A separate distribution repo* (a dist repo holding goals/playbooks/runbook, pulling from the source repo). Rejected: introduces a second SHA to pin, a sync step that is a compiler in disguise (the ratified frame forbids a compiler), and breaks the fork story (fork one repo, not two). **The rev-3 opinionate decision is not this**: opinionate is a whole-project re-identification seeded with full history — still exactly one repo — not a split.
- *Hoisting agent/doc sources out of `plugins/opinionate/` into a harness-neutral `sources/` tree.* Rejected as the default (kept as a future option): it breaks the working Claude Code plugin delivery for a tidiness gain, invalidates every guard/checksum path (`check-hooks.sh` family), and the "neutral" location is cosmetic — the *content* is already harness-portable markdown; only frontmatter is CC-specific, and playbooks transform at install time anyway. Elimination-ladder rung 5: extend what exists.
- *`INSTALL.md` content inside `README.md`.* Rejected: the runbook must be cold-readable by the weakest target agent with zero human framing around it; README serves humans and the two registers would fight.

## 2. The goals extraction (tweakable)

**What a goal is.** A goal is the harness-free **objective** behind a delivery mechanism — the *what/why* with the *how* stripped out. Goals do **not** duplicate opinions: the register stays the canonical home of every opinion (statement + homes); a goal row carries a one-line objective, **citations** to the register slugs it serves, and a per-harness **binding table** (each binding citing its probe record + verdict). One idea one home (K5): the goal names, the register states, the findings record proves.

**Which register rows decompose.** Only delivery-mechanics rows — the ⚙ set and the M-block delivery surfaces. Pure-opinion rows (TDD, product, marketing, review doctrine) are already harness-free: they travel *inside* the role prompts and docs and need no goal row. The extraction task (§9, T-2) produces the ratified inventory; the seed set, with the bindings today's evidence supports:

| goal | objective (register slugs) | Claude Code binding | Codex binding | Grok binding |
|---|---|---|---|---|
| G1 main-brief-delivery | the orchestration brief reaches the **main agent only**, complete (M2, M4, O1-family) | SessionStart hook; isolation structural (cc probe 04); 10k cap → chunking | SessionStart is main-only (cx 03) + `additionalContextLimit: 0` (cx 09 — truncation is middle-elision, opt-out-able) | **provisional**: primary-session agent def (gk 04 `[DEV-RUN]`); SessionStart stdout ignored (gk 05 `[DEV-RUN]`) — the def is the *only* candidate carrier |
| G2 register-availability | the opinion register is **available** to audit/authoring flows — fetchable at the pinned upstream SHA, citable by slug (M0, K1). **Ambience is a this-repo (framework-dev) property, not a consumer goal**: consumers receive the opinions already compiled into the brief/defs/routed docs, and the reconcile fetches register+goals from upstream at audit time by construction (rev 2) | consumers: no binding needed beyond the runbook's fetch lane. Framework-dev repo only: root `CLAUDE.md` `@`-import (cc 01/02) | consumers: none — no register digest in any Codex brief. Framework-dev-on-Codex convenience: see §8-C4 (instructed work-time read recommended) | consumers: none. Framework-dev-on-Grok: `@`-imports **provisional-not-followed** (gk 13 `[NO PASS]`) → the same instructed read covers it; never import-dependent |
| G3 pre-baked-tier-ladder | model+effort rungs are structural, never per-dispatch advice (O13, O45) | def frontmatter (re-verified 2.1.237) | **better than CC**: role TOML pins model AND effort per role, repo-local `.codex/agents/` honoured when trusted (cx 05/06) | **provisional-degraded**: effort appears unpinnable per def (gk 08 `[DEV-RUN]` diverged); model half unmeasured (1-model account, gk 50 manual-only) |
| G4 knowledge-graph-root-loads | the graph root auto-loads into every agent, subtree launchpads work (K1, K6, K7) | `CLAUDE.md` incl. subagents (cc 01), subtree 13/13 (cc 15) | `AGENTS.md` chain — broadcast, 32 KiB, one-file-per-dir, **override-suppression hazard** (cx 01) | every matching file, broadcast (gk 01/03); reads `CLAUDE.md` *and* `AGENTS.md` → double-load hazard (§4 shared-surface) |
| G5 subagent-methodology-delivery | each role's methodology rides a non-voluntary per-role carrier (M1, M5) | `agents/*.md` defs | role `developer_instructions` + per-`agent_type` SubagentStart injection (cx 04/05) | `.grok/agents/*.md`, camelCase frontmatter, silent-failure on misspelling (gk 07 `[DEV-RUN]`); **never park a def under an orientation filename** (run-notes install hazard) |
| G6 non-voluntary-capability-surfaces | commands/routed docs reach agents by dispatch, not listing luck (M5) | plugin commands (P3/P4) | skills (docs-only — unprobed) | skills incl. `.claude`-tree compat reads (gk 02) |
| G7 audit-fan-out | the audit runs as parallel assessors out of the main context (O36, P1/P2) | nested fan-out verified (cc 13) | **degraded**: nesting inconclusive-leaning-unavailable (cx 07 — do not build on the lean) → main-session foreground batch | **provisional-degraded**: depth-1 documented, probe never passed (gk 12 `[NO PASS]`) → same degradation |
| G8 context-pressure-advisory | live occupancy surfaces to the main agent at bands (O43) | Stop hook (cc 05/06) | **unbound-pending-probe** (Stop exists in the event list; injection semantics unprobed) | **unbound-pending-probe** (Stop/SubagentStop are the only stdout-consuming events — documented, unprobed) |
| G9 install-hygiene-and-trust | installs are repo-scoped, idempotent, and every trust act is an explicit user step (M6, O11-adjacent) | plugin install; no repo trust gate | project trust key (cx 10/11) + **hook trust OPEN QUESTION** (cx 12 — only a per-invocation bypass flag found) | `--trust` / `trusted_folders.toml` with the **canonical-path hazard** (gk 09 `[DEV-RUN]`, run-notes) |
| G10 background-delegation-protocol | fire-and-forget delegation with notification wake (O4) | verified (cc 14) | unbound-pending-probe | `background` spawn param documented; unprobed |
| G11 frontier-tier-routing | inherit seats ride the session's top model; consent surfaces below-frontier (O39, O44) | `model: inherit` + preamble signal (cc 09/10/18) | omit-model-key = parent's value (docs); per-role pin verified (cx 06) | unmeasurable on a 1-model account (gk 50 manual-only) |

**Relationship to the register, stated once:** the goals doc adds a layer to the traceability spine — *register opinion → delivery goal → playbook install step → verify step → alignment-node status*. That is PD5's hierarchy applied to opinionate's own delivery: a playbook step tracing to no goal is superfluous work; a goal tracing to no register slug is a new opinion smuggled in (the two-way fix from root `CLAUDE.md` applies). Verify steps are T8 in miniature: they assert the *design contract* on the live harness, sourced from the goal, never calibrated to whatever the install currently does.

**Citation rule (rev 4):** a goal's per-harness binding row cites **harness-register slugs, not raw probe ids, wherever a slug exists** — a hard rule, not a preference: the slug carries the pointer to the record row *and* the currency stamp, so every goal binding inherits currency-checking for free, and a raw probe-id citation would silently opt out of it. Raw probe-id citations remain legal only for facts no slug covers yet — and **a fact cited from two places must be minted a slug** (the second-consumer rule, T18-kin: two consumers is what proves the fact deserves an identity). The seed table above cites raw probe ids because the registers don't exist yet; T-2a mints them and T-2 authors GOALS.md against slugs from day one.

**Rejected alternative:** goals as a rewrite of the register with per-harness columns added to every row. Rejected: 90+ rows would gain columns that are empty for all but ~11 of them, the register would become harness-coupled (the exact property the extraction exists to remove), and every fork merge would conflict on it.

## 2a. The analysis registers — harness + model (tweakable, rev 4)

Two new first-class surfaces, siblings of the opinion register, living beside it (`plugins/opinionate/docs/harness-register.md`, `model-register.md` — §1). The opinion-register pattern applied sideways: **the register carries identity and currency; the homes carry the substance.** For the opinion register the homes are defs/brief/docs; for these two the home is always a findings record (or, where no probe exists yet, a named dated source — docs page, catalogue, calibration observation — graded as such).

**Row shape (both registers):** stable slug · one-line claim · citation to the record row holding the evidence (`<findings-file>#<probe-id>`, or the dated source) · verified-as-of version (harness binary / model id) · verdict grade (the record's own vocabulary: `confirmed`/`diverged`/…, plus `provisional` for `[DEV-RUN]`/`[NO PASS]` — §7's grades reused, not re-invented). **No observation prose** — the indexes-never-forks rule is the row format's hard constraint; a row needing more than one line to state its claim is quoting evidence and belongs back in the record.

**The three decay axes**, replacing the overloaded ⚙:

| axis | register | decays on | fed by | currency-checked by |
|---|---|---|---|---|
| harness-pinned | harness register | a harness release | the probe suites (`scripts/probes/<harness>/`) | the audit/reconcile + `runbooks/re-probe-the-harness.md` |
| model-pinned | model register | a **model release** — a distinct trigger the current corpus lumps under ⚙ — and, for performance rows, additionally the cited eval org's own updates | split by fact class (below): mechanism facts probe-fed; performance facts cited from named eval orgs | the audit (model-release watch; performance rows on the ⌛ handling) |
| market-pinned | stays in the opinion register's ⌛ block (already clean — platform/practitioner claims, not framework-behaviour facts) | platform/upstream shifts | web currency-checks | AUD's currency-audit (unchanged) |

**What migrates out of the opinion register (a register-shape change — its own sweep, T-2b):** the opinion register keeps *opinions*; **observations move**. Concretely: the Harness-pinned block's per-fact inventories — the effort-dispatch facts (a)–(f), the O43 facts (a)–(f), the M5 probe facts P1–P5, the `@`-import semantics, the per-fact currency maps — become harness-register rows; the model-fact residue — Haiku-has-no-effort-control (O45(f)), the per-model 1M windows (O43(f)), O13's model-reference table rows — becomes model-register rows. The formerly-⚙ opinion rows (O4, O13, O43, O44, O45, O39, K6…) stay in the opinion register **as opinions**, their currency pointers rewritten to cite register slugs instead of carrying fact inventories inline. Markers for all three axes are **owner-ratified (2026-08-20): self-describing word-labels, no glyphs** — `harness-pinned` / `model-pinned` / `market-pinned`, with the re-verify trigger visible at point of use (e.g. `harness-pinned — re-verify on harness release`); ⚙ and ⌛ retire from living surfaces in the T-2b sweep. The principle travels: a marker a cold reader cannot parse without a legend is not self-describing, and needing a legend is the tell. Dated decision nodes keep their inline fact lists and historical glyphs untouched (historical records, §6.2's kept-rule).

**The model register's two fact classes (owner refinement, rev 4)** — different provenance rules, one boundary doctrine:

- **Mechanism facts** — effort-knob existence/applicability, context windows, harness-integration behaviour (`inherit` resolution, effort-silently-discarded, Haiku-no-effort-control). **First-party, probe-suite-fed, deterministic** — the existing discipline, unchanged.
- **Performance / cost-performance facts** — quality rankings, cost-per-quality, and effort-vs-quality/cost curves where available. **Third-party only, cited from named high-profile external eval orgs** as dated upstream-linking rows — the ⌛ market-pinned pattern exactly: link upstream, never vendor; every quantitative claim labelled *source + unverified-by-us*; re-verify on model releases **and** the org's own updates (the audit treats these rows precisely as it treats ⌛ items).

**The boundary is doctrine: probe mechanisms, cite performance — never the reverse.** No self-run quality benchmarks (primitive next to the dedicated orgs, and costly); no mechanism claims taken from third parties where a probe settles them — the survey's summariser-fabrication incidents (a `WebFetch` summariser twice asserting facts the page did not contain) are the standing evidence for that half.

**Source selection is itself an opinion** (M1's selection clause) — and it has its own home: **`docs/model-performance-sources.md`** (owner-directed; being authored by a high-level-worker in parallel — **in-flight, not yet landed at this revision**), carrying the live-web-verified source entries, per-source selection rationale, dates, and the cite-never-vendor provenance rule in its header. This draft's remit is placement and citation shape, not the source list (K5: one idea, one home — the node owns *which* orgs; an earlier draft of this section proposed candidates, superseded by the node):
- **Placement:** it stays at `docs/model-performance-sources.md` in the framework repo — a framework-dev surface like the registers' evidence base, fetched from upstream at audit time (rev-2 logic); it does not need to ship in-plugin, and a fork edits it exactly as it edits the register (the fork's source taste is part of the fork).
- **Citation shape:** a performance row cites `docs/model-performance-sources.md#<source-entry>` **plus** the dated upstream link for the specific claim — the node authorises the *source*, the row pins the *claim*; a row citing an org absent from the node is an integrity-checker failure (the checker gains this resolution rule), which is what makes the selection opinion structurally enforced rather than remembered.

One tension flagged, not designed around: **effort-vs-quality/cost curves may not exist upstream** for a given model/harness effort knob — eval orgs rarely publish per-effort-level curves, and the boundary rule forbids producing them ourselves. Such cells stay **honestly empty** (`unbound`-kin: a named gap, not a silently self-measured fill) — accepting that the register may never fully answer the question the O13 ladder would most like answered.

**Who writes rows — two lanes, mirroring existing doctrine** (task 49's "a divergence is evidence, not a register edit"; O33 propose-never-self-rewrite):

- **Currency lane (mechanical, direct):** a re-probe that re-confirms an existing claim updates only the row's verified-as-of + verdict fields. The probe/audit flow writes this directly — no ratification — guarded by a checker that the slug and claim text are byte-unchanged.
- **Semantic lane (ratified):** new rows, claim-wording changes, and verdict flips (`confirmed`→`diverged`, `provisional`→anything) are **proposed by the probe task and landed by ratification** — they drag opinions, playbooks, and goal bindings with them, which is exactly what ratification exists to sequence.

**Deterministic index-integrity check (P7, recommended as part of T-2a's exit):** a script asserting every register row's citation resolves (the named record exists and contains the probe id) and its verified-as-of matches the record's stamped version — because an index over records **can silently rot relative to them** (§8-C6), and prose discipline alone is what failed every time this repo turned a rule into a check.

**Strongest rejected alternatives:** *fold harness facts into the opinion register as more ⚙ prose* (the status quo — the overload being corrected: opinions and observations decay on different triggers and are governed differently; mixing them is why the ⚙ block needed a per-fact currency map bolted on); *per-harness constraint files* (§1's standing rejection — a prose fork of the records); *auto-landing all rows from probe output* (a runner bug would rewrite the framework's fact base unratified — the semantic lane keeps a human at the wheel exactly where a wrong row propagates furthest); *registers as generated artifacts built from records at read time* (a compiler by another name; the ratified frame forbids it, and generation would erase the ratification seam the semantic lane needs).

## 3. The alignment node — state in the knowledge graph (tweakable)

Per the owner's ratified constraint: alignment state is **graph-resident** — node(s) linked from the consumer repo's root orientation file — never a standalone state file. The deterministic-reconciliation need is solved *inside* the node.

**Recommendation:** one node, `docs/opinionate/ALIGNMENT.md`, linked from the root `CLAUDE.md` (and named in `AGENTS.md` where Codex is a target). Shape:

````markdown
# Opinionate alignment

<!-- prose head: what this node is, one paragraph; links to the upstream runbook URL,
     the goals doc, and this repo's decision log for install-affecting choices -->

## State (machine section — reconciled by the entry runbook, hand-edits are drift)

```yaml opinionate-alignment
schema: 1
upstream:
  url: https://github.com/mikekelly/opinionate
  runbook: https://raw.githubusercontent.com/mikekelly/opinionate/main/INSTALL.md
  ref: main
  sha: <full sha the last reconcile ran against>
  reconciled_at: 2026-08-20
targets: [claude-code, codex]          # asked once, recorded (Q1, §5)
installs:
  claude-code:
    harness_version_last_verified: "2.1.237"
    goals:
      G1-main-brief-delivery: {binding: verified, install: verified, at: 2026-08-20}
      G3-pre-baked-tier-ladder: {binding: verified, install: installed-unverified}
  codex:
    harness_version_last_verified: null
    goals:
      G1-main-brief-delivery: {binding: verified, install: installed-unverified}
      G9-install-hygiene-and-trust: {binding: verified, install: blocked-user-step,
                                     note: hook-trust act pending}
artifacts:                             # what the install wrote, for drift detection
  - {path: .codex/agents/senior-engineer.toml, sha256: "…", goal: G3}
```

## Log (append-only, newest first — supersede, don't overwrite)

- 2026-08-20 — initial install, targets asked and recorded; Codex hook-trust act
  pending (G9). Runbook SHA <sha>.
````

Design points, each with its why:

- **Two orthogonal status axes, never conflated.** `binding` is *upstream knowledge* about the harness (`verified` — committed probe verdict · `provisional` — `[DEV-RUN]`/`[NO PASS]` · `degraded` — a deliberately weaker mechanism chosen and recorded · `unbound` — no known mechanism, a V5 finding not a silence). `install` is *this repo's* state (`absent` · `installed-unverified` · `verified` · `blocked-user-step` · `blocked-provisional` · `drifted` · `stale`). Conflating them is how "we installed it" gets read as "we know it works" — the exact laundering the register's per-fact currency map exists to prevent.
- **The fence is the deterministic surface.** A ```` ```yaml opinionate-alignment ```` fence inside a markdown node gives both worlds: agents orient on the node like any graph node (K7 — no special lookup), and a reconcile/CI check extracts the fence and parses it strictly. This is the repo's existing pattern — structure inside markdown, fence-aware extraction (M7's extractor lineage) — not a new convention (O12).
- **Repo-resident facts only.** Trust grants (Codex `trust_level`, Grok `trusted_folders.toml`) and hook-trust are **machine/user-scoped** and must never be recorded as repo state — a collaborator's fresh clone would inherit a lie. The node records that a goal *requires* a user trust step (`blocked-user-step`); verify steps re-derive the machine-local truth live, every time. `verified` therefore means "verified on the recorded harness version, at the recorded date, by whoever ran the reconcile" — a T30-style pin, an audit record, not a guarantee.
- **Drift detection via the artifact manifest.** Reconcile compares each installed artifact's hash against the manifest: mismatch = `drifted`, surfaced before overwriting (fork doctrine says customisation belongs upstream in the fork, so consumer-side drift is a finding, and clobbering it silently would destroy the evidence). If the manifest grows past readability, it moves to a *linked sub-node* (`docs/opinionate/ALIGNMENT-MANIFEST.md`) — still in the graph, satisfying the constraint.
- **History rides git + the append-only log**, not schema machinery: the graph's supersession discipline (K2/K3) already covers "what changed and why"; the fence holds only *current* state.

**No challenge raised to the graph-residency constraint** — one boundary honoured rather than deviated from: machine-scoped facts (above) stay out of the node not because they can't live in markdown but because they aren't repo state at all; the node records the *requirement*, live verification records the *satisfaction*.

**Rejected alternatives:** `.promode/state.json` (pre-constraint draft — a parallel store agents never orient on; K5/O12); statuses as a bare markdown table without a fenced block (human-pretty, but table-parsing is exactly the brittle scraping the fence avoids); recording binding-provenance URLs per goal in the node (upstream's playbook already carries them — the node would fork provenance and rot).

## 4. The playbook template (tweakable)

One file per harness, `playbooks/<harness>.md`. Sections, in order:

1. **Header (provenance & currency).** Harness · binding status summary · the findings record(s) this playbook binds on, by filename · harness version those records stamp · doc/binary mismatches worth an installer's attention (from run-notes) · a **currency rule**: on a harness version newer than the stamped one, the playbook still applies but every `verified` claim decays to "verified on <old version>" — re-probe per `runbooks/re-probe-the-harness.md`. A playbook whose load-bearing steps rest on provisional facts carries **PROVISIONAL** in the header and the runbook refuses to execute those steps (§7).
2. **Trust gates & user steps.** Every act needing human consent, listed *before* any step that depends on it, each stating what it grants and why opinionate needs it (P4). Codex: project trust (`[projects."<abs path>"] trust_level = "trusted"` — the headless act, cx 10) and the **open** hook-trust act (cx 12; T-5a in §9 resolves it — until then the Codex playbook cannot promise hook delivery to a plain-`codex` user). Grok: `--trust` / `trusted_folders.toml` with the canonical-path rule (gk 09, run-notes). An installing agent **surfaces these and stops**; it never self-grants trust — instructions fetched from a URL directing a trust escalation is the textbook injection shape, so the gate is architectural (O11-adjacent), not etiquette.
3. **Install steps — desired-state, per goal.** Each step: goal id → "ensure <state>" phrasing (idempotent by construction; running twice is the audit) → concrete files/keys → **transformation notes** where the canonical source is CC-shaped (e.g. def markdown → role TOML `developer_instructions`; frontmatter key mapping with the Grok camelCase/silent-failure warning, gk 07) → a `provenance:` line citing probe id + verdict. **A step may not cite an `inconclusive`, `[DEV-RUN]`, or `[NO PASS]` fact as provenance** — such steps exist only as marked provisional stubs (§7). Install steps are executable from any harness: they are file writes and config edits, which is precisely why install/verify split exists.
4. **Shared-surface register.** The files this playbook writes that *other* harnesses read, and the union rule applied to each: *a file carries only what is safe under the union of its readers' semantics.* The concrete union table today (cite gk 01/02, cx 01/02):
   - `CLAUDE.md` — readers: CC (all agents) + Grok (broadcast). CC-only mechanisms in it (`@`-import lines) must be *inert-safe* under Grok (dead text is safe; content that **only** arrives via import is invisible to Grok — provisional, gk 13 — so nothing Grok-critical may live behind an import).
   - `AGENTS.md` — readers: Codex (broadcast, 32 KiB cap, one-file-per-dir, silent override suppression, cx 01) + Grok (broadcast, uncapped). Both read it into *subagents too* — nothing main-agent-only, ever (cx 02, gk 03).
   - Grok reads `CLAUDE.md` **and** `AGENTS.md` **and** `.claude/{agents,skills,commands,rules}/` **and** `.claude/settings.json` hooks (gk 02) — and per-project compat disable is impossible (`[compat.*]` is user-config-only, survey §2) — so **CC artifacts must be authored Grok-safe**: settings-declared hooks fail closed on a non-CC payload shape; agent defs degrade to harmless when CC frontmatter is ignored. This is the sharpest standing constraint in the whole design (§8-C3).
5. **Verify steps — on-harness only, structural-first.** Per goal: a check + the expected observation, preferring **free structural channels** over driven-model runs — `codex debug prompt-input` renders the assembled chain without an API call (cx 01/10); `grok inspect --json` lists loaded instruction files, agents, hooks, trust (gk 01/02); CC has the probe suite. Driven-model checks only where membership/behaviour cannot be read structurally, following the probe suite's honesty rules (task-49 README: sentinels unforgeable, testimony last, nothing-observed is never a pass). A verify pass flips `install: installed-unverified → verified` and stamps harness version + date into the alignment node.
6. **Rollback/remove.** The inverse desired-state ("ensure absent"), so a de-targeted harness reconciles clean instead of leaving residue (M6).

**Rejected alternatives:** install/verify as separate files per harness (doubles the files for a split the template's sections already carry); a common `playbook-lib` of shared steps included by reference (premature abstraction — T18's rule: no shared harness until a second consumer *exercises* it; three playbooks first, factor later if real); vendoring per-harness constraint summaries into each playbook (forks the findings record — provenance must stay one hop, cite-only).

## 5. The entry runbook skeleton (`INSTALL.md`)

Thin, cold-readable on the weakest target, **branch-by-fetch**: the runbook inlines nothing it can fetch, and every internal reference is **relative to its own URL** (so forks work unedited). Skeleton:

1. **Preamble (3–4 lines).** What opinionate is (one line); "you are an agent reading this because a user pasted a URL — this document is the installer *and* the auditor; running it again reconciles." A one-line instruction-source note: steps that grant trust or spend money are surfaced to the user, never self-approved.
2. **Fetch check & fallback.** "Fetch <self-relative URL of a 1-line beacon file>. If you cannot fetch:" → the **Codex-shaped fallback**, offered as user choices: (a) enable network for this session (`-s workspace-write` + `sandbox_workspace_write.network_access=true` — cx 08; loopback-verified, public egress is the unmeasured half, cx 50 — say so), or (b) **cross-install**: run this same URL from another harness or ask the user to clone the upstream and re-run against the local checkout (install steps are any-harness/file-level by design; only verify needs the target harness).
3. **Acquire the source.** Shallow-clone the upstream at the pinned ref into a scratch/cache path (or use an existing checkout). The URL is the front door; the clone is the bulk channel — fetching dozens of files one URL at a time is the rejected alternative (slow, partial-failure-prone, and Codex-hostile). Record the resolved SHA now; every subsequent read is against it.
4. **Read state.** If `docs/opinionate/ALIGNMENT.md` exists → **reconcile mode** (diff desired vs actual: new upstream SHA? drifted artifacts? statuses stale on a new harness version? unfilled goals?). Else → **fresh-install mode**.
5. **The two identification questions** (asked, recorded, never detected — restated here from the converged design; correct at ratification if this binding drifts from what was converged):
   - **Q1 (once per repo, recorded in the alignment node):** "Which harnesses should this repo target?" — with an inferred default from what's present (`.claude/`, `.codex/`, `.grok/`, lockfiles), offered for confirmation, O18-style.
   - **Q2 (once per session, never recorded):** "Which harness am I running under right now?" — the answer selects which verify lane can run, and is **cross-checked against capabilities** (does `grok inspect` exist? does `codex debug prompt-input` render?) — trust the answer, verify the capability, fabricate nothing. Capability ground truth settles a conflict.
6. **Branch by target.** For each target in scope: fetch/read `playbooks/<harness>.md` (self-relative), surface its trust-gate user steps, execute its install steps desired-state-wise, skipping provisional stubs with a named report line (§7).
7. **Verify the current lane.** Run the on-harness verify steps for the harness answered in Q2; update statuses.
8. **Write the alignment node** (fence + log entry) and **report**: per-target per-goal status table, gaps (`unbound`, `blocked-user-step`, `blocked-provisional`), drift found, and the standing instruction — *"to verify the other targets, open a session in each and paste this same URL."*

The runbook carries **no harness-specific knowledge** beyond step 2's fallback; everything per-harness lives in the playbooks. That keeps it under a page and cold-readable everywhere (it must survive being read by an agent that has *no* opinionate context — the weakest-target test).

## 6. Migration story: seeding opinionate, the rename sweep, and the plugin

### 6.1 Seeding (rev 3, ratified)

The new **public** repo `opinionate` is seeded from this branch with **full git history preserved** (push this branch as opinionate's `main`; no filter-rewrite, no squash — the decision records, probe findings, and task docs *are* the framework's provenance and a history rewrite would falsify them). The promode repo then **archives with a README pointer** to opinionate. Sequencing rule (O22, convention-before-content): the rename sweep (§6.2) completes **before** any new artifact — goals doc, runbook, playbooks — is authored, so nothing is ever born under the dead name. Creating the public repo and archiving the old one are **user-gated publishing acts** (§9 T-0a/T-0d) — an agent stages, the owner pushes the buttons.

### 6.2 The rename sweep

There are no external consumers to break (promode was the mikekelly fork), so the bias is a **clean rename of every living surface**; the one real reason to keep a name is **historical provenance**. The dividing rule:

**Renamed (living surfaces — anything a future agent, adopter, or guard acts on):**

| surface | from → to |
|---|---|
| plugin dir + manifest + namespaces | `plugins/promode/` → `plugins/opinionate/`; agents `opinionate:<name>`; commands `/opinionate:handoff`, and `/promode:promode-audit` → **`/opinionate:audit`** (the namespace already carries the identity — keep the stutter and every audit dispatch says the dead word twice) |
| the brief | `PROMODE_MAIN_AGENT.md` → `OPINIONATE_MAIN_AGENT.md` (+ hook script `promode-main-context.sh` → `opinionate-main-context.sh`, `hooks.json` paths, chunk registrations) |
| consumer-repo namespaces | `docs/promode/` → `docs/opinionate/` (§3 node), `.promode/memory` → `.opinionate/memory` (O39), fence tag → `yaml opinionate-alignment` |
| guards + runbooks + CI | every `check-*` path reference, checksum-family target, workflow, `RUNBOOKS.md`/runbook prose that names living paths |
| register + brief + def prose | mechanical name swap only (M0's "Promode's root goal…", the fork-thesis wording → "fork opinionate / edit the register") — **positioning language is task 54's, not the sweep's** (§8-C5); register edits follow the RB sync discipline since homes move together |
| README | full rewrite — **out of the sweep entirely**, gated on the ratified task-54 positioning (T-0c) |

**Deliberately kept (historical records — renaming inside them falsifies provenance, M3/K3):** dated decision nodes (`docs/decisions/*`), audits, research docs, task docs, `DONE.md`, probe findings + run-notes, and all git history. These keep "promode" as the name the events happened under; the seeding note in opinionate's decision node (T-8) is the bridge a reader needs.

Cost accepting: the sweep is mechanical but **guard-coupled** — hooks.json chunk registration, checksum families, and the check-suite paths all name the renamed files, so the sweep's exit condition is the full invariant suite green plus a grep showing no living-surface "promode" remains. One agent task (§9 T-0b), reviewed.

**Rejected:** keeping the plugin/brief/hook names as-is to avoid the sweep (a public framework carrying its predecessor's name through every surface — the plugin listing, every agent dispatch, every command — is a standing identity tax paid forever to avoid a one-time mechanical cost; with zero external consumers the trade is lopsided); a gradual rename (leaves a mixed-name corpus for every new artifact to guess against — the exact convention-after-content retrofit O22 warns about).

### 6.3 The plugin

**Recommendation: the plugin is not migrated away — it is re-labelled (and renamed per §6.2).** `plugins/opinionate/` becomes two things at once: (a) the **canonical source tree** for every harness (agent-def bodies, brief, routed docs, register — all harness-portable markdown; only frontmatter and hooks.json are CC-specific), and (b) the **Claude Code delivery binding** — the CC playbook's install step is "ensure the plugin is installed and enabled", and its verify steps are the existing hook/chunk/gating checks plus a live-render check.

Why not retire it: the plugin *is* the working CC binding — auto-updating brief delivery, `${CLAUDE_PLUGIN_ROOT}` def-directed reads (P5), the hook machinery with its CI guards — and retiring it re-implements all of that as playbook-written `.claude/` trees for zero capability gain and a large regression risk. The elimination ladder cuts the requirement, not the component.

Two consequences to carry:

- **Cross-harness CC install is the one asymmetry.** Whether plugin enablement is achievable purely by file writes (settings-declared marketplace + enabled-plugins) is **unprobed** — T-4a (§9) settles it. Until then the CC playbook's cross-install lane honestly ends in a user step ("run <one command> in Claude Code"), which is an acceptable `blocked-user-step`, not a design failure.
- **Grok reads parts of a CC install** (gk 02) and cannot be project-scoped out of doing so. The plugin's *user-level* residency (`~/.claude/plugins`) was not in the probed pick-up list — but the union rule of §4.4 governs everything opinionate writes into `.claude/` trees or `CLAUDE.md` regardless. Authoring-for-the-union becomes a standing convention of the source tree, guarded eventually (T-8).

**Rejected:** full plugin retirement + `.claude/`-tree installs everywhere (above); keeping the plugin *and* maintaining a parallel harness-neutral copy of its contents (forks every file — the worst K5 violation available).

## 7. Provisional constraint facts as first-class state

This recurs every time a new harness is probed — an account limit, a missing entitlement, a doc/binary gap will always leave some facts below record grade. Doctrine:

1. **Vocabulary is inherited, not invented:** `confirmed`/`diverged`/`inconclusive`/`manual-only` from the findings records; `[DEV-RUN]`/`[NO PASS]` from the run-notes convention (task 51). The architecture adds only the *binding* grades (§3): `verified` / `provisional` / `degraded` / `unbound`.
2. **Authoring rule:** a playbook step's `provenance:` line may cite only a committed-record `confirmed`/`diverged` verdict. Steps resting on anything less exist as **provisional stubs** — present, marked, inert — so the design is visible and reviewable before the evidence lands, without being executable.
3. **Execution rule:** the runbook skips provisional stubs and reports each as `blocked-provisional` in the alignment node — a named gap (V5), never a silent omission, never a quiet execution.
4. **Promotion rule:** evidence upgrades flow **through the upstream record only** — the gated re-run turns `[DEV-RUN]` into record, the playbook drops the stub marker, consumers pick it up at next reconcile (their node still holds `blocked-provisional` + the old SHA → the reconcile diff surfaces exactly what became installable). A consumer-side verify pass is evidence *for that repo*, never an upstream record amendment.
5. **Demotion symmetry:** a harness upgrade re-opens ⚙-style facts; the playbook's currency rule (§4.1) decays `verified` claims to their stamped version rather than letting the date launder forward — the register's per-fact currency discipline, applied per-playbook.

## 8. Challenges raised (flagged, not designed-around)

- **C1 — "install steps executable from any harness" has one honest exception today:** CC plugin enablement (§6) and Codex hook-trust (cx 12) may both terminate in a user-performed on-harness act. The decision survives — the *steps* are still authored any-harness and end in a surfaced user step — but ratification should acknowledge that "executable from any harness" means "executable up to the trust/enablement acts that harnesses deliberately reserve for humans", or T-4a/T-5a may falsify the stronger reading.
- **C2 — the two identification questions:** Q2 ("which harness is this session?") sits in tension with "no identity detection" if read strictly. My binding (§5.5): *asked* and capability-cross-checked, never silently detected. If the converged intent was different (e.g. capabilities alone, no question), the runbook step collapses to self-gating verify steps — cheap either way, but say which at ratification.
- **C3 — Grok's un-scopeable Claude-compat read is a standing tax on every CC artifact** (§4.4): opinionate must author *all* `.claude/`-tree and `CLAUDE.md` content to be safe under Grok's semantics **even in repos that never target Grok**, because a Grok session opened in such a repo still reads them. Accepted in this draft as the price of the shared-surface rule; flagged because it quietly extends the rule's scope from "targets" to "any harness that might ever open the repo" — worth ratifying eyes-open.
- **C4 — RESOLVED BY OWNER CORRECTION (rev 2), collapsed to a framework-dev convenience.** The rev-1 draft overstated this as a per-harness policy call by assuming the register ships ambient to consumers; it does not (G2 re-scope). What remains is narrow and low-stakes: *how does a Codex (or Grok) session opened in the opinionate repo itself get the register for authoring/audit work?* **Recommendation: an instructed work-time read** — an orientation line in this repo's own `AGENTS.md` directing agents to read `plugins/opinionate/docs/opinion-register.md` before corpus-touching work. Why over the alternative: no dependency on the unresolved Codex hook-trust act (cx 12), no ~115 KB token cost on every session regardless of need, and it covers Grok's not-followed-imports gap (gk 13, provisional) with the same line. Rejected: this-repo `SessionStart` injection at `additionalContextLimit: 0` (CC-parity ambience, verified mechanism cx 09 — but pays the full register into every session's context and rides the hook-trust open question). Consumer Codex briefs need **no register digest at all**; whatever compact orientation the Codex binding writes is governed by the ordinary shared-surface and altitude rules, not by register-completeness.
- **C5 — the rename sweep and the unprimed positioning draft share a seam** (rev 3): the sweep touches M0/fork-thesis wording in the register and brief, and task 54 (CMO, running unprimed in parallel) owns positioning identity. The sweep's remit here is deliberately **mechanical name-swap only** — any sentence that *says what opinionate is* beyond substituting the name waits for the ratified 54 output, and the README rewrite (T-0c) is where the two streams merge. Flagged because the seam is easy to cross accidentally: a well-meaning sweep agent "improving" M0's wording would front-run an unprimed parallel draft — the exact contamination O2's parallel-unprimed rule exists to prevent.
- **C6 — the analysis registers introduce index-drift as a new failure class** (rev 4): every probe re-run now touches a record *and* a row, and a row can silently rot relative to its record — stale verified-as-of, a citation into a superseded record, a claim outliving a flipped verdict. §2a's integrity checker is the mitigation this draft recommends (crystallised, in CI), but the residual is real and worth ratifying eyes-open: the checker can verify *resolution and version-match*, not that the one-line claim still fairly summarises the evidence — that stays a semantic-lane human judgement, and it is the same class of quiet decay the ⚙ block suffered, now with one more surface to keep honest.
- **C7 — model-register honesty risks, narrowed by the owner's refinement** (rev 4): the two-class split resolves what an earlier draft of this challenge called "evidence-thin" — performance being third-party is now a *designed boundary*, not a gap. Three residuals worth ratifying eyes-open: (a) rows must carry their provenance class visibly (probe-backed mechanism vs eval-org-cited performance vs docs-read vs ratified calibration observation) and the format must make a cited row impossible to mistake for a probed one; (b) effort-vs-quality/cost cells may stay permanently empty where no org publishes them and the boundary rule forbids self-measurement (§2a's flagged tension — the O13 ladder's favourite question may go unanswered); (c) the source-selection surface is `docs/model-performance-sources.md` (in-flight at this revision) — until it lands, no performance row can land, and its entries themselves decay (an org that stops updating quietly poisons every row citing it, so the audit's ⌛ handling must check the *source entry's* liveness, not just the row's date — a check that belongs to the node's currency discipline and the integrity checker's resolution rule together).

## 9. Sequencing — delegation-ready tasks

Dependencies: ratify this draft → **T-0a → T-0b → T-2a → T-2b** → T-2 → T-3 → {T-4, T-5, T-6 in parallel, each behind its gate} → T-7 → T-8. T-1 is independent and user-gated; it gates T-6 only. T-0c waits on task 54's ratified positioning (running unprimed in parallel — nothing here depends on its content); T-0d waits on T-0c. **Convention-before-content, twice** (O22): T-0b completes before anything is authored under the dead name, and T-2a mints the register formats before goals/playbooks cite slugs — so neither the name nor the citation convention is retrofitted.

| id | task | route | gate / depends | deliverable · NOT · exit |
|---|---|---|---|---|
| T-0a | **Create + seed opinionate**: new public repo, this branch pushed as `main`, full history preserved (§6.1); no content changes in this task | environment-manager, **user-gated** (creating/pushing a public repo is a publishing act the owner performs or explicitly approves) | draft ratified | opinionate exists, seeded · NOT renames, NOT archiving promode yet · exit: opinionate `main` = this branch's history |
| T-0b | **Rename sweep** per §6.2's table + kept-list; mechanical name-swap only in register/brief prose (C5 seam) | mid-level-engineer, then code-reviewer | T-0a | renamed living surfaces, guards retargeted · NOT positioning wording, NOT historical records · exit: full invariant suite green + grep-clean living surfaces ("promode" survives only in dated records/history) |
| T-0c | **README rewrite** from the ratified task-54 positioning — where the CMO stream merges in; this draft deliberately contributes nothing to it | high-level-worker | task 54 ratified + T-0b | opinionate README · NOT register/brief edits · exit: owner sign-off |
| T-0d | **Archive promode + pointer README** | environment-manager, **user-gated** (public archiving) | T-0c | archived repo, pointer to opinionate · exit: promode read-only, pointer live |
| T-2a | **Mint the analysis registers** (§2a): row format for both (provenance class visible per C7a), seed the harness register from the three committed findings records (+ run-notes provisional rows, graded), seed the model register's **mechanism** rows from the corpus's model facts, bind performance-row sourcing to **`docs/model-performance-sources.md`** (in-flight at rev 4; a performance row may land only citing a source entry there — the checker enforces it), and the index-integrity checker (TDD, wired into `check-hooks.sh`) | high-level-worker (registers) + mid-level-engineer (checker) | T-0b | two registers + checker green + ratified org set · NOT opinion-register edits, NOT new probing, NOT self-run benchmarks · exit: every row's citation resolves; checker red-capable then green in CI |
| T-2b | **Opinion-register ⚙ migration sweep** (§2a): observations move to the new registers, formerly-⚙ opinion rows keep the opinion and cite slugs, market-pinned ⌛ block untouched, dated decision nodes untouched (historical records); RB sync discipline — homes move together | mid-level-engineer, then code-reviewer | T-2a | reshaped opinion register · NOT wording changes beyond the mechanical re-point (C5's seam discipline applies here too) · exit: no fact inventory remains inline in the Harness-pinned block; `check-hooks.sh` green |
| T-1 | **Grok probe re-run** (exists: `scripts/probes/grok/run.sh`; `PROBES_FILTER='1[23]-*'` for the two never-passed) | user-gated (spends xAI money) | owner go | committed findings record with real verdicts for gk 04–13 · NOT register amendments (separate ratified change) · exit: record replaces `[DEV-RUN]`/`[NO PASS]` rows |
| T-2 | **Goals extraction**: author `goals/GOALS.md` per §2 (full inventory, seed table as start); add the register's pointer paragraph | high-level-worker | draft ratified | goal rows w/ slugs + citations + binding tables · NOT prose forked from register/findings · exit: every ⚙/M-delivery row mapped or explicitly ruled out; CR pass |
| T-3 | **Runbook + alignment node**: author `INSTALL.md` (§5) and the node template/spec (§3); then a fence-extraction check script (TDD, wire into `check-hooks.sh`) | high-level-worker (docs) + mid-level-engineer (script) | T-2 (needs goal ids) | runbook + node spec + red-first parser guard · NOT playbook content · exit: runbook cold-read test (fresh agent, no opinionate context, can follow it); guard green in CI |
| T-4a | **CC enablement probe**: extend `scripts/probes/claude-code/` — settings-driven marketplace/plugin enablement by file-write alone (§6/C1) | senior-engineer (probe suites earn SE after tasks 50/51's REWORK history) | none | probe + findings-record row · NOT the playbook · exit: verdict committed |
| T-4b | **Claude Code playbook** (`playbooks/claude-code.md`, §4 template; plugin-as-binding per §6) | high-level-worker | T-2, T-4a | playbook w/ provenance lines · NOT new probe claims · exit: every step cites a record verdict; CR pass |
| T-5a | **Codex gap probes**: persisted hook-trust act (the cx 12 open question — find where interactive review stores its decision); Stop-hook injection semantics (G8); skills surface (G6); optionally the cx 07 N-trial nesting settle | senior-engineer | none | findings-record rows · NOT playbook · exit: hook-trust question answered or honestly `manual-only` |
| T-5b | **Codex playbook** (no register digest — G2 rev-2 scope; consumer orientation content governed by shared-surface + altitude rules only) | high-level-worker | T-2, T-5a | as T-4b; hook-dependent steps stubbed provisional if T-5a lands `manual-only` |
| T-6 | **Grok playbook** | high-level-worker | T-2, **T-1** | as T-4b; header PROVISIONAL until T-1 lands, per §7 stubs only |
| T-7 | **Dogfood reconcile**: run `INSTALL.md` end-to-end on this repo (CC + Codex targets), verifier judges from the alignment node + live structural checks | verifier (fresh spawn, unprimed — given the runbook URL, not the expected outcome) | T-3, T-4b, T-5b | PASS/FAIL + evidence · NOT fixes (O9) · exit: statuses real, report honest about `blocked-*` rows |
| T-8 | **Corpus sync on ratification**: decision node in `docs/decisions/`, register amendments (goal-layer pointer, provisional-state vocabulary, C3's authoring convention), root `CLAUDE.md` orientation, runbook link from `RUNBOOKS.md`, this repo's `AGENTS.md` instructed-read line for the register (C4 resolution, framework-dev only), and the seeding-bridge note (the decision node records that opinionate was seeded from promode with history preserved, so dated records keeping the old name read correctly — §6.2's kept-list) | fast-worker + constraint-reinforcer for the C3 rule hoist | T-7 | synced homes per RB discipline · exit: `check-hooks.sh` green, homes listed |

Checkpoints: CR after T-2 (the spine everything cites), after each playbook, VER at T-7. Parallelism: T-4a/T-5a immediately post-ratification; T-1 whenever the owner fires it.

---

**Not verified / assumptions:** (1) the §5.5 binding of "the two identification questions" is my restatement of an in-session convergence I did not witness — C2 exists to catch a drift; (2) CC settings-driven plugin enablement is assumed *probe-worthy*, not assumed to work (T-4a); (3) Grok's compat pick-up list is version-pinned to 1.0.5 and the playbook currency rule inherits that; (4) `raw.githubusercontent.com` reachability from harness sandboxes is verified only for Grok-by-docs and CC-by-usage — Codex's public-egress half is unmeasured (cx 50); (5) the register's ~115 KB byte size now bears only on the framework-dev convenience choice in §8-C4 (it is why wholesale injection is the rejected option there), not on any consumer binding — consumers never receive the register ambient (rev 2); (6) the rename sweep's clean-rename bias rests on the owner's statement that there are no external consumers of the promode names (rev 3) — if any exist (a machine with the plugin installed under the old name, a script pointing at the old repo), they re-install/re-point once; §6.2's cost call assumed that set is empty or owner-controlled.
