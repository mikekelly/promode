# Review — the organisation lens (2026-08-23)

**What this is.** One of several concurrent, independent reviews of where opinionate is and where it is going (owner ask 2026-08-23: *test* the direction, do not defend it). This one reads the repo as the **head of engineering at a 30-engineer company with ~40 repos on mixed harnesses** (Claude Code, Codex, some Grok Build) who wants one house methodology for AI-assisted development applied across all of them — the buyer owner ruling 5 widened the product to. Author: `chief-product-officer`, unprimed by the sibling reviews (`…-target-outcome-review.md`, `…-review-consumer-adoption.md`, `…-review-product.md`), which were being written at the same time and were not read.

**Evidence label, up front (mk-simulation-grounding, PD4).** The organisation persona here is **simulated** — there is no interviewed eng leader, no org pilot, no fleet. Every "the org needs" claim below is a hypothesis graded in §5; none is customer evidence. What *is* evidence is the repo as read at `3f0ff32` on 2026-08-23: the register (245 live slug-bearing rows measured today, 191,762 bytes; the dispatch brief said 247), the board's fourteen owner rulings, the auditor definition, `INSTALL.md`, `goals/GOALS.md`, the alignment node and its spec, the two 2026-08 decision nodes, the MDL assessment, and task 74's first-consumer run.

Ordered for reaction (O42/O49): the recommendation and the three decisions most likely to change first, then the analysis the brief asked for, then the build/kill/defer list, then what I could not verify.

---

## 0. Recommendation, and the three tweakables

**Recommendation.** The direction — opinions in one register, applied per harness, conformance **judged** by agents rather than gated by scripts (F11) — survives the org lens. What does not survive is the implicit operating model around it: **the repo is governed as a single author's fork and ships nothing that makes a judged methodology legible, comparable, or propagable at fleet scale.** At 40 repos the product's own machinery — M8's "field findings are the effect instrument", R8's "recurrence stays visible under a stable name", C8's "reconcile is pull, not push", C9's "never commit past the human diff gate" — turns into costs that nothing in the repo currently carries. Three of the gaps are **core** (the product's own rules depend on them, org or not); the rest are scaffolding an org would build and should not be shipped pre-emptively (F9).

**Tweakable 1 — who ratifies a register change, and how a change propagates (governance; the social one-way door).** Today: the owner rules on the kanban board, the main agent ratifies, tasks sync homes. There is no proposal format, no named ratifier other than the author, no release cadence (the release runbook defines an annotated tag; `git tag` lists none), and propagation is 40 humans each re-running a URL and each reviewing a diff. My draft (§1): a **named methodology council of 2–4**, register changes land as *decision node + register diff + homes sync* in one reviewed PR, cut as a tagged **register release** on a fixed cadence (monthly; hotfix for a harness break), and copied artifacts propagate by **auto-staged PR per repo that a repo maintainer merges** — the human gate survives (O11/C9), the per-repo *judgement* cost does not, because a byte-identical copy of an upstream artifact the council already reviewed carries no new judgement. The strongest alternative I rejected: keep the per-repo full diff review. It is the status quo and it prices propagation at repos × changes × review-minutes — §2.4 puts a number on it.

**Tweakable 2 — findings become durable records, slug-indexed, and a fleet roll-up reads them (the F11 cost carried honestly).** Today an audit's findings exist as the auditor's final message and a free-text line in the alignment-node log. M8 says the effect of a row is measured by "the auditing agents' field findings … across repos and over time"; R8 says findings tag slugs so recurrence is visible — and **no artifact stores a finding, and nothing reads across repos**. At n=1 the owner's memory is the store; at 40 repos the instrument the register governs itself by does not exist. My draft (§2.2–2.3): the audit writes a dated findings record into the project's graph (`docs/opinionate/audits/<date>.md`: slug, file evidence, rating, disposition), the alignment node links the latest, and one read-only script rolls 40 nodes up into a table. This is informational, never a gate — the trap to police is in §7. Rejected alternative: leave findings in chat and let M8's bar stay "nobody has looked yet" forever; that is not patience, it is the instrument being unbuilt.

**Tweakable 3 — dissent needs a vocabulary: waivers in the alignment node, and lanes as opt-in (the product call I would most expect the owner to push back on).** K1/§7 rule 1 say the audit supersedes *any* project content that conflicts with a register row. In one person's repos that is the product. In a fleet of 40 it means the ML-notebooks repo, the infra repo and the mobile app each get T6/T12/T22 re-applied to them on every run, with no place to record "this row is waived here, by whom, until when". M0 forbids exactly that: an opinion that is re-litigated every session is not tracked. My draft (§1.4): a **`waivers:`** block in the alignment node — row slug, scope, reason, approver, review-by — that the audit honours, reports, and re-raises at expiry; and **lane applicability recorded per project** (marketing lane off by default for an engineering org — which also decides the pending C2 demotion from this lens: the 83 `mk-` rows are a lane, not the pack). Rejected alternatives: per-repo sub-forks (40 copies of a 190 KB document to keep coherent — the maintenance the README's honesty ledger already calls the unobserved cost, times 40) and per-repo register profiles (a second customisation surface beside the register, K5's fork-in-waiting).

---

## 1. Governance — who owns the fork, how opinions change, how they reach 40 repos, what a repo does when it disagrees

### 1.1 What exists today (measured)

- **Ownership:** one person. Every ratification in the corpus is the owner's ("just go", "sounds good", "yep that's me giving the word"), recorded on `KANBAN_BOARD.md` §Owner rulings 1–14, absorbed by tasks. The register preamble says the register is what "a person **or an organisation** forks" (ruling 5); nothing after that sentence says how an organisation would operate it.
- **Proposal → ratification:** a proposal is a C-suite draft (CTO/CPO/CMO, O2) or an AAR finding (O30); ratification is the owner's word; the record is a decision node (K3) plus the register row's provenance note (ruling 11: statement = strongest form, owner words in the note). Good discipline — for one ratifier. No proposal *format* a second person could submit; no CODEOWNERS-style ownership of blocks; no review bar stated for a register change beyond the repo's ordinary code review.
- **Versioning/propagation:** `runbooks/cut-a-release.md` defines an annotated `vX.Y.Z` tag as the unit consumers pin; no tag exists. Propagation is **pull** (architecture C8, accepted eyes-open): a repo updates only when someone re-runs `INSTALL.md`. Narrowing on re-run is deterministic (§7 rule 5: register delta between pinned SHA and HEAD ∪ project delta); conflict-finding is judgement. Every reconcile ends at a human diff review (§7 rule 3; C9 says a fork owner "will want auto-apply; O11 says no … the friction is deliberate").
- **Dissent:** a project may *derive* rather than copy (ruling 4, "never mandated") and must record why. That is dissent about *mechanism*. Dissent about an *opinion* — "row X does not apply to this repo" — has no home: §7 rule 1 says conflicting project content is superseded, the node spec has no waiver/exception vocabulary (grep: none), and the only escape is to fork the register.

### 1.2 The call: a council, a release, a PR per repo

| decision | draft | why | reversibility |
|---|---|---|---|
| Who can change the register | A **named council of 2–4** (head of eng + staff engineers per area); block-level owners for Testing/Architecture, Product, Marketing (if the lane is on) | 30 engineers will not maintain a 245-row register (§3); one author cannot be the bottleneck for 40 repos; block ownership mirrors the register's own area blocks and the Home-keys legend's role split | **One-way socially** (F10): once a council ratifies, rulings are no longer one person's; reverting means un-sharing authority. Cheap in files, expensive in trust |
| What a proposal is | One PR: decision node (decided/rejected/why) + register diff + homes sync + `derives-from` placement; the existing derivation guard and the sync runbook are the mechanical half | Already how tasks 80–93 landed — the draft only names it as the *only* path and makes the node mandatory before merge | Two-way |
| How changes ship | Tagged **register releases** on a cadence (monthly), hotfix tags for a harness/model break; the release note is the narrowed diff (§7 rule 5 computed once upstream, not 40 times downstream) | Batching is what makes repos × changes tractable (§2.4); the tag is what a manager can ask "which version is repo X on" against | Two-way |
| How a release reaches 40 repos | For **copied** artifacts (byte-identical to a council-reviewed reference): an auto-staged PR per repo, merged by the repo maintainer — no per-repo re-judgement. For **derived** artifacts and any **project-content** supersession: the full judged reconcile with diff review, as today | The O11 gate is about an agent holding untrusted input + consequential action; a reviewed upstream copy is neither new judgement nor new untrusted input, so the human act collapses to a merge click. The project-content half keeps its full gate because that is where the judgement and the risk are | Two-way; and it is the tweakable the owner is most likely to tighten (C9's "friction is deliberate") |
| What a repo does when it disagrees | **Waivers** in the alignment node (§1.4), approved by a council member, with a review-by date; lane applicability per project | M0: an untracked opinion is re-litigated; a waiver is the tracked form of "no, not here" | Two-way (a node field) |

### 1.3 Strongest rejected alternatives

- **Keep single-owner governance and scale by trust ("the head of eng is the owner").** Rejected: the head of eng *is* the fork owner in this persona, and still cannot personally review 40 diffs per change or arbitrate every repo's dissent; the register's size (§3) makes one-person maintenance the README's own flagged unobserved cost.
- **Org-level opinion *inheritance* (an org register that project registers extend).** Rejected for now: a second register is K5's fork; every project register is another 190 KB to keep coherent; and the need it serves (per-repo variation) is met more cheaply by waivers plus lane applicability. Revisit if waivers on one row exceed, say, a third of the fleet — that is a row that should not be in the org pack, and the waiver count is the evidence (M8's field-finding instrument doing its job).
- **Auto-apply everything (the fork owner's wish in C9).** Rejected on O11 and on the project-content half: the audit rewrites project-authored content, and that must stay human-gated per repo. Copies are the only class where the gate is redundant.

### 1.4 The waiver, concretely (a node-spec delta, for the senior-product-designer/CTO to shape)

`waivers:` — list of `{row: <slug>, scope: <repo | path glob>, reason, approved_by, approved_on, review_by}`. The audit: skips re-raising the row within scope, **lists every active waiver in its report** (a waived row is still visible to a manager), re-raises at `review_by`, and counts waivers per slug in the roll-up (§2.3). A waiver never covers a mechanical-silent fact (F11's licensed check class) — you may waive an opinion, not the hook-cap guard.

---

## 2. What "judged, not gated" (ruling 14, F11) means at org scale

I tested F11 against the four things a head of engineering actually asks, rather than against the lint-vs-review argument that justifies it (which I accept: a gate freezes one reading and keeps passing while it rots — F2 on the checker).

### 2.1 Consistency across 40 audits by 40 agent teams

**Finding: F11 trades consistency away and says so; the org must decide whether it wants the trade.** Ruling 4's own words — "it being non-deterministic and applied in the broader context of a project is a feature not a bug" — are correct for *fit* (the ML repo should not get the web repo's reading of T12) and wrong as a default for *verdicts*: two assessors will rate the same pattern Partial and Weak, and nothing today anchors the Strong/Partial/Weak scale. The auditor def's synthesis step already carries the remedy for *contested* ratings (R4: rubric per dimension, pairwise comparison, distrust frictionless approval) — as a judgement the auditor may apply, not a discipline the fleet can rely on. What a council needs is **calibration, not determinism**: rubric anchors per dimension written once (what Strong/Partial/Weak mean, with one example each), and the roll-up showing dispersion — a dimension rated Strong in 38 repos and Weak in 2 is a finding either about those repos or about the rubric. Both stay F11-clean: they make judgements comparable, they decide nothing.

**Evidence on variance that already exists in-repo:** the MDL assessment's sharpest line — P1/T2/T7 sat in every implementing def and 11 of 14 review rounds still opened with a REWORK of exactly their class; the behaviour came from the review gate (R2/R3 held 14/14), found "by re-deriving or mutating, never by reading". Read at org altitude: the judged audit *works* as a catcher, and it works *because* a second agent re-derives. Consistency will come from that second look being structural (the auditor's synthesis, a council spot-check), not from the first assessor being reliable.

### 2.2 Auditability to a manager who did not read the transcript

**Finding: not auditable today.** The auditor's report is its final message (P13 — "all the main agent sees"); the main agent "ratifies … and delivers it to the user"; the alignment node's log gets "what it did, what it found, what it left blocked" as prose. No file in the target project holds *the findings* in a form a third party can read a month later: which slugs were raised, on what evidence, what was done, what was waived. R8 ("recurrence stays visible across audits under a stable name") presupposes a record that does not exist. The O41 comprehension offer is for the *ratifier*, who was in the room; the manager was not.

**Draft:** the audit writes `docs/opinionate/audits/<date>-<target>.md` — per finding: slug · evidence path · rating · disposition (fixed in diff / proposed / waived → waiver id / declined with reason, R5) — and the alignment node links the latest. Cost: one file per run; it is the existing report persisted. **Core, not scaffolding**: M8 and R8 both cite this record as their instrument, and opinionate's own repo would benefit first (the MDL assessment had to reconstruct "which rows bore on behaviour" from 28 task docs).

### 2.3 Recurrence tracking

With §2.2's records in place, recurrence is a script reading 40 repos' latest records and counting by slug — read-only, informational, a table. Without them it is nobody's memory. Three signals the council gets for free from that table and from nowhere else: rows that recur fleet-wide (a candidate for a stronger home, a reference implementation, or a foundation — ruling 9's altitude move), rows never raised anywhere (M8's cut candidates — with the bar's own caveat that absence of occasion is not absence of effect), and rows waived widely (a row that is not this org's opinion, §1.3). This is **scaffolding** in the sense that an org builds it in a day from the records; the records are the core.

### 2.4 Cost per audit × repos × upstream changes — unsoftened

Assumptions stated so they can be challenged: ~4 chars/token; the auditor's assessor brief instructs *each* assessor to read the register "just-in-time"; eight dimensions on a full sweep; a medium repo where each assessor reads ~150–250k tokens of source and docs; no pricing quoted (prices move; the order of magnitude is the point).

- **Register read alone:** 191,762 bytes ≈ **48k tokens per assessor**, ×8 ≈ **~0.4M tokens per full audit** before any repo file is read. The register is ambient to assessors by the auditor's own brief — the exact cost the C4 note declined to pay per session ("~115 KB token cost on every session regardless of need"), now paid eight times per audit.
- **Full first-run audit of one medium repo:** order **1.5–3M tokens** (8 assessors × register + repo; auditor synthesis on Opus; main-agent ratification). Task 74's first-consumer run is the only measured point and it recorded no token count — a gap in the record worth closing on the next run.
- **Fleet first pass:** 40 × (1.5–3M) = **60–120M tokens** once.
- **Each register release thereafter:** narrowed re-runs (§7 rule 5) — say 0.3–1M per repo — **12–40M tokens per release**; monthly cadence ≈ 150–500M tokens/year in audit compute alone, before the fixes the audits propose.
- **The cost that dominates is human, not tokens.** Under C9 every reconcile ends at a per-repo diff review. At 30 minutes × 40 repos × 12 releases = **240 engineer-hours/year ≈ six engineer-weeks** spent reviewing diffs that are, for the copied half, byte-identical across 40 repos. That is the number §1.2's copy/derive split exists to cut; with it, the per-repo review collapses to the derived/project-content half, which is where the judgement actually is.
- **Harness churn multiplies it.** Every supported-harness release re-verifies the harness-pinned rows and regrades references; at fleet scale a Claude Code release is a 40-repo verify lane, and each harness's trust gate is machine- and user-scoped (node spec, both playbooks) — **30 engineers × the repos they open** accept a trust prompt each. Cheap per event; never zero.

What this buys, stated as plainly as the cost: a methodology that is *applied in context* rather than linted, and a council that learns from every audit which rows earn their place. The honest verdict: **worth it if the records of §2.2 exist; an unrecorded judged audit is the expensive kind of lint.**

---

## 3. Is a 245-row register governable by a group, or only by its author?

**Verdict: by a small council, after one cheap format change; not by the org at large, and not by one author for long.**

Evidence for "not by the org at large": 245 live rows, 191 KB; statement cells up to ~3,000 characters carrying the current statement *and* every supersession ("supersedes … which in turn superseded …"), dated provenance quotes, reviewer cross-references and homes corrections inline — M8 was restated twice in two days and both restatements live in the cell. A change to one row is a one-line diff of several thousand characters; GitHub renders it as a wall. The MDL assessment: 44% of rows never cited anywhere in the 28-task wave; marketing is 34% of rows with zero field citations; "ablation run on zero rows". The homes column is a hand-maintained index (P1's own `c` list is recorded as stale; P7's was corrected by measurement in task 93). That is an author's working document — superb as a record, hostile as a group-edited artifact.

Evidence for "not by one author for long": the README's honesty ledger already names fork maintenance as "real recurring labour, and nobody outside this repo has been observed paying it"; rulings 12 and 14 are the owner finding the register and its guards had grown past his own intent ("I've pushed back on this several times now").

**The format change (two-way door, cheap, high payoff):** the statement cell carries the **current statement only**; supersession history, quoted rulings and reviewer notes move to the decision node the row already cites (`w:`) or to a dated note *below* the table — ruling 11 already puts the owner's words in the note rather than the statement; this finishes the move. The `derives-from` DAG, the guard, and the slugs are unchanged. Result: a row diff is the opinion diff; a council can review it. **Rejected:** one file per row (breaks the `@`-import and the single-table read that makes the register one artifact; K5 would then need an index of 245 files) and a database/YAML register (the tooling cost is the same, the readability loss is worse; markdown-in-git is the right substrate for a reviewed record).

**On C2 (the pending 63-row marketing demotion), from this lens:** decide it as *lane applicability*, not as row count. An engineering org's fork switches the marketing lane off; the rows then cost nothing in audits (the dimension is already conditional) but still cost in every fork's read and every council review. Demote the tactics to the routed docs (the register's own precedent for time-pinned payloads) and keep the ~20 stances — and make the lane opt-in in the alignment node so a fork that never markets never reads them. Reversibility: two-way (rows retire with M3 notes; slugs stay citable).

---

## 4. What the org needs that the repo does not ship — core or scaffolding

"Core" = the product's own rules already depend on it (org or not). "Scaffolding" = an org builds it from core parts; shipping it pre-emptively is F9's unproven element.

| need | today | core / scaffolding | why |
|---|---|---|---|
| Governance statement — who ratifies, proposal format, release cadence | Owner rulings on a board; no second ratifier; release runbook with no tags | **Core** | M0's fork lifecycle is undefined past one person; ruling 5 widened the buyer without widening the process |
| Persisted, slug-indexed findings records (§2.2) | Final message + prose log line | **Core** | M8's effect instrument and R8's recurrence claim cite a record that does not exist |
| Waiver vocabulary in the alignment node (§1.4) | None; §7 rule 1 supersedes conflicts unconditionally | **Core** | M0: untracked dissent is re-litigated every run; the node is the only per-project state the product keeps |
| Lane applicability per project (marketing / product / design-references) | Auditor dimensions are conditional by the auditor's judgement; nothing recorded | **Core (small)** | Makes the conditional explicit and reviewable; decides C2 cleanly |
| Copied-vs-derived propagation split (§1.2) | One reconcile path; full diff review for all | **Core** | Without it the human gate scales linearly with repos × releases; with it O11 is intact |
| Register format: statement-only cells (§3) | History inline | **Core (format)** | The precondition for group review |
| Fleet roll-up (40 nodes → one table; dispersion by dimension; waivers by slug) | None | Scaffolding | A read-only script over §2.2's records; build after ≥5 repos carry nodes |
| Rubric anchors per dimension (§2.1) | R4 applies to contested ratings at the auditor's discretion | Scaffolding, council-authored | Calibration text is the org's taste; ship the *slot*, not the anchors |
| Codex and Grok playbooks that finish | Claude Code + Codex written; Grok absent; `INSTALL.md` "says so, and stops" | **Core for a mixed-harness org** | The pitch is "one methodology across harnesses"; a third of this org's harness mix has no install path. Honest today: the org de-targets Grok until T-6 lands |
| Mixed-harness *repo* behaviour (a repo opened by Claude Code and Codex engineers on the same day) | C3 notes Grok reads `.claude/` unscoped; no probe of double-delivery or conflicting orientation across two harness installs in one repo | Core, **unverified** | Named in §Not verified; I could not find a record that measured it |
| Token/cost telemetry per audit | None recorded (task 74 has no count) | Scaffolding | §2.4's numbers are estimates because the one real run did not measure |
| A `CHANGELOG`-style release note per register tag | Computable from §7 rule 5's narrowing | Scaffolding | The council writes it once per release; it is what 40 maintainers read instead of a diff |

What the org does **not** need and should not ask for: a compliance score or CI gate on opinion conformance (F11; §7 trap 1), per-repo register profiles (§1.3), phone-home or auto-update (C8's rejected push channel — an org's fleet tooling can pull on a schedule; the product should not push).

---

## 5. Personas at org altitude — graded claims

Every persona below is **assumed** (no org evidence exists; the only persona on record anywhere is the self-assessment's "Methodical Principal", n=1, self-authored, and `docs/product/PERSONAS.md` is still unwritten — a board card routed to CPO). I grade each by the *best available signal*, name what is missing, and give the validation path. None is ratified by this document; persona establishment is the one-way door the board already routes to CPO, and this review is input to it.

| persona | what they need from opinionate | evidence today | grade | validation path |
|---|---|---|---|---|
| **Methodology owner / head of engineering** — wants one standard across repos, legible to leadership, cheap to keep current | Governance, releases, a fleet view, a defensible cost | Owner ruling 5 (author intent that such a buyer exists); the README's "organisation setting one standard across its repos" line. No such person interviewed | **Assumed** | 3–5 conversations with eng leaders at 20–60-engineer companies who already run ≥2 harnesses; ask what they do *today* for agent rules across repos and what a judged (not scored) audit would have to show them |
| **Methodology council member** — a staff engineer who edits the register for their area | A reviewable row diff, block ownership, a proposal format | None; derived from §3's governability analysis | **Assumed** | Falls out of the first org pilot: do 2–3 named people actually submit register PRs in the first quarter? |
| **Line engineer** — one of the 27 who never reads the register; runs whichever harness they prefer; wants the agents to behave well and the audit not to nag | The opinions to arrive structurally (M0) with **zero reading**; a waiver path when a row hurts their repo | The README's "Who it's not for" **excludes** this person ("a poor fit if you won't read the prompts it ships") — a direct contradiction with ruling 5's org buyer, whose fleet is mostly this persona | **Assumed; and the corpus currently argues against its existence** | Observe one team of 4–6 on a pilot repo: do they open the register or the prompts at all in a month? If not, the "not for" paragraph is wrong for the org case and the product must work unread |
| **Dissenting repo maintainer** — owns the ML/notebooks or infra repo where T6/T12/T22 fit badly | A waiver that sticks, approved once | The self-assessment's anti-persona (Vibe-Coder / notebooks / spikes) describes this *repo class* as out of scope; in a fleet it is **inside** scope, so the anti-persona becomes an in-fleet dissent case | **Assumed, with the corpus's own anti-persona as indirect evidence** | Count, in a pilot fleet, how many repos need ≥1 waiver in the first audit; if most do, the pack is too opinionated for an org default and the lane/waiver design matters more than any row |
| **Anti-persona at org altitude: the compliance buyer** — wants a number, a badge, a CI gate | A score | F11 rules it out on principle; and this buyer is *exactly* what an engineering manager defaults to asking for | **Anti-persona by ruling** | The §2.2 records and the roll-up are the honest substitute; whether a manager accepts "judged, recorded, comparable" in place of "scored" is the single most important question the org validation above should ask |

**Missing evidence named (V5):** no org has been observed; no pilot; no second fork maintainer; no measured audit cost; the README's audience paragraph and "not for" paragraph disagree about whether the non-reading engineer is a user.

---

## 6. Kill / build / defer — with reversibility tags

Reversibility: **2W** = two-way door (a file, a field, a runbook — cheap to undo); **1W** = one-way (social authority, a public contract, or something 40 repos will have been authored against).

**Build (core):**
1. **Governance node** — `docs/opinionate/GOVERNANCE.md` (or a section of the register preamble): ratifier(s), proposal = node + diff + sync in one PR, block ownership, release cadence, hotfix rule, the copy/derive propagation split. **1W** in its authority claim, 2W in its text. → CTO drafts the propagation mechanics; CPO/owner ratify the authority question.
2. **Findings records** — audit writes `docs/opinionate/audits/<date>-<target>.md` (slug · evidence · rating · disposition), node links latest. **2W.** → auditor def + node spec delta; `senior-engineer` for the node guard's new field.
3. **Waivers + lane applicability in the alignment node** (§1.4). **2W.** → node spec (CTO/SPD), auditor honours and reports.
4. **Register statement-only cells**; history to nodes/notes (§3). **2W**, mechanical but large; one sweep task with the derivation guard as the safety net.
5. **First tagged register release** — `v0.x` on the next coherent state; the cut-a-release runbook already exists and has never been run. **2W.**

**Defer (scaffolding; build after evidence):**
6. Fleet roll-up script — after ≥5 repos carry nodes + findings records. **2W.**
7. Rubric anchors per dimension — council-authored after the first fleet pass shows dispersion. **2W.**
8. Release notes per tag — first real release. **2W.**
9. Audit cost telemetry — record tokens/time on the next real run (task 74's gap). **2W.**

**Kill / do not build:**
10. **Per-repo register profiles or sub-forks** — waivers + lanes first (§1.3). Kill for now; revisit on the waiver-count signal. **2W** to revisit.
11. **Any opinion-conformance score, badge or CI gate** — F11. **Not a door** at all under the current foundations; building it means rejecting F11 at foundation altitude, which is the fork's right, not a feature request.
12. **Marketing lane in the engineering-org default** — off by default; demote tactics to routed docs (C2, the lane-applicability form). **2W** (M3 retirement notes, slugs stay).
13. **Grok as a target for this org today** — de-target until T-6; keep Claude Code + Codex. **2W** (Q1's answer in the node).

---

## 7. Post-hoc-justification traps — named so they can be policed

1. **"Comparable" drifting back into "gated".** Rubric anchors and a roll-up are one step from a threshold and a red/green badge; the moment a number blocks a merge, F11 has been rejected by the back door (C14's "re-introduce the gate as a helper"). The guard is the roll-up's own statement: informational, read by the council, never consumed by CI.
2. **Stretching M0 to sponsor the org scaffolding.** "The opinions are applied across every project they own" can be read as licensing a fleet product — dashboards, push updates, enforcement. M0's own clause says *pull*, *structural*, *never a menu*; C8 rejected push. Everything in §4 marked scaffolding is the org's to build, not the pack's to ship.
3. **Flattering the org persona to justify the fork thesis.** Ruling 5 is the owner's intent, not a customer; every "an organisation needs" sentence here is a hypothesis (§5). The README already states the fork-and-maintain model is unobserved outside this repo; widening the buyer did not widen the evidence.
4. **Counting waivers as "field findings" too eagerly.** A widely waived row is *evidence* a row is wrong for this org; it is not a licensed cut under M8's bar (duplicate index entries only until findings exist) — and a waiver is a decision not to look, which is M8's own "never by the mere fact that nobody has looked yet".
5. **Reading the copy/derive propagation split as a licence to skip review.** It removes re-judgement of a byte-identical, already-reviewed copy; it never removes the merge act, and it never applies to derived artifacts or project-content supersessions.
6. **Citing ruling 4's "non-determinism is a feature" for verdict variance.** The ruling is about *fit in context*; it does not say two assessors disagreeing on the same pattern is a feature. Consistency is a cost F11 pays; name it, do not dress it as the point.

---

## 8. Where this review disagrees with the repo's current text

- **README "Who it's not for"** excludes the non-reading engineer; ruling 5's org is mostly non-reading engineers. One of the two is wrong for the org case; my draft says the paragraph is (it was written for the individual buyer) — but that is a product call for the persona one-way door, not for this review.
- **Auditor assessor brief:** "read the opinion register just-in-time" per assessor is the 8× register cost of §2.4. A per-dimension slug subset (the homes column already says which rows belong to which role/dimension) would cut it without a gate; it is the auditor def's own mechanics, a `senior-product-designer`/`senior-engineer` change, not a one-way door.
- **C9's "friction is deliberate"** is right for project-content supersession and wrong, at fleet scale, for reviewed copies — §1.2's split is the disagreement stated as a design.
- **M8's instrument ("field findings")** is declared and unbuilt — §2.2 is the build.

---

## Not verified / assumptions

- **The organisation is simulated.** No eng leader, council, line engineer or dissenting maintainer was observed; §5 grades every persona as assumed. Owner ruling 5 is author intent, not customer evidence.
- **Token figures in §2.4 are estimates** from byte counts at ~4 chars/token and an assumed eight-assessor sweep; task 74 recorded no token count, and no pricing is quoted.
- **Mixed-harness single-repo behaviour** (a repo realised for both Claude Code and Codex, opened by both) — I found no probe record; stated as unverified, not as a defect.
- **Row count:** I measured 245 live slug-bearing rows on 2026-08-23 (the dispatch brief said 247); three retired rows are struck through and excluded.
- **Sibling reviews** (`…-target-outcome-review.md`, `…-review-consumer-adoption.md`, `…-review-product.md`) and task 94's `scripts/` edits were not read or touched; overlap with them is expected and is the main agent's to synthesise.
- **Grok's status** is taken from `INSTALL.md`'s own table and the board (playbook unwritten, probe run account-limited); I did not re-run anything.
- No file outside this document was changed.
