# Opinionate — positioning & messaging: CMO draft for ratification

**Status: RATIFIED 2026-08-20** (owner: "just go"; with one post-ratification factual correction — the register count in §5, see the dated note there — and see `DONE.md`). Task: `tasks/54-opinionate-positioning.md`. Author: chief-marketing-officer, 2026-08-20. Deliberately **unprimed** by the parallel technical-migration draft; product mechanics were taken from `docs/design/2026-08-20-multiharness-architecture.md` (ratified the same day) per the task's Orient. Seeding `docs/marketing/` from this node is positioning follow-up F3 (carded).

> **Owner refinement (post-ratification, 2026-08-20)** — the core promise gains two dimensions the ratified draft under-weighted, in the owner's words: "it's a way for people to **track their opinions on methodology** and **ensure that they are applied across projects**" — the register as the living, evolving source of truth; the methodology *inlined* into each project; harnesses **and models** as the varying substrate applied to accord with the register (the constraints distillation is the machinery absorbing that variance). Tracked-over-time + across-projects join the enforcement wedge as first-class promise elements; the dotfiles analogy may carry more weight than §2 assigned it. F3's `docs/marketing/` seed inherits this refinement. **The ruling verbatim (owner, 2026-08-20, as recorded in `tasks/61-root-goal-coherence.md`):** "the overall goal is to ensure that a methodology is inlined into a given project so that various harnesses (and models) are applied to accord with the opinion register — i.e. it's a way for people to track their opinions on methodology and ensure that they are applied across projects … It should be designed to be forked and modified in terms of opinions and then (re)applied to repos. It's essential that this is through the whole repo and nothing conflicts with this goal." This block is the durable home register row M0's `w:` pointer cites.

> **Owner refinement (post-ratification, 2026-08-21) — ruling 5: not a per-user preference, and the supporting analogy is retired.** **The ruling verbatim (owner, 2026-08-21, as recorded on `KANBAN_BOARD.md` §Owner rulings item 5):** "I don't like the dotfiles analogy in the README - this isn't a per-user preference, it's built directly into the repos. It's a framework that people and organisations can use to establish and maintain their opinions on how AI software development should work in a project; ensuring that the project makes the most of popular harnesses such as claude code, codex, and grok build." Two consequences for the ratified body below, **noted here rather than rewritten in place** (the body stays the record of what was ratified on 2026-08-20): (1) **§2's supporting analogy — *dotfiles for your coding agents* — is retired**, together with the "personal" adjective it carried and the 2026-08-20 refinement's line that the analogy "may carry more weight than §2 assigned it". The ruling names the analogy itself as the thing that mis-sells the product to a reader who sets standards for a team, so it comes out of the README and is not resurrected in body copy; the taste-not-truth doctrine (§4) it used to set up is unaffected and now stands on the fork story alone. (2) **§4/§7's audience assumption is re-stated**: senior practitioners with formed opinions **and the teams and organisations they set standards for**. The evidence grade does not move — still n=1, self-authored, still no `docs/product/PERSONAS.md` (§9's CPO one-way door) — only the assumed buyer widens, so the honesty argument in §4 reads unchanged with "one person's real, coherent taste" understood as *the fork's* taste, whoever maintains it. What is **unchanged**: the category (*an opinion framework for coding agents*), the tagline ("Strong opinions, structurally enforced."), the one-liner, the two-claims doctrine (§4), and the fork lifecycle — the *who* widens to people and organisations, and the framing leads with the **project**, not the person. Absorbed by `tasks/79-positioning-people-and-organisations.md`.

**What it traces to (PD5):** the owner's relaunch decision of 2026-08-20 (recorded in the task doc: new public repo `opinionate`, batteries-included, name fixed) and register item **M0** (`owner-preferences-root` — the framework thesis). **Persona status (V5 finding):** opinionate has no `docs/product/PERSONAS.md`. The only persona on record is the self-assessment's "Methodical Principal" (+ "Vibe-Coder" anti-persona), graded **n=1, self-authored** (`docs/audits/2026-07-07-product-framing-self-assessment.md`). This draft cites it as the working audience assumption and grades every audience claim accordingly. Persona *establishment* is a CPO one-way door — follow-up in §9, not settled here.

Ordered for reaction (O42): the three tweakables first — one-liner, category, problem narrative — then the load-bearing positioning doctrine, messaging spine, README arc, naming surface, honest-claims ledger, and follow-ups.

---

## 1. The one-liner (tweakable)

Three surfaces, one voice:

- **Tagline** (under the title, ≤6 words):
  **"Strong opinions, structurally enforced."**
- **One-liner** (the sentence that answers "what is it?"):
  **"Opinionate turns your engineering opinions into your coding agents' operating mode — enforced structurally, session after session, so you are never the enforcement."**
- **GitHub repo description** (~140 chars):
  **"Make your coding agents opinionated. Ship your methodology as an enforced, forkable opinion pack — batteries included."**

Why this shape: every clause is a *mechanism* claim the repo can back (enforcement is structural and guarded; the pack is forkable by design). No outcome adjectives — no "better", "faster", "cheaper" (§8). The "you are never the enforcement" clause names the felt pain (you remembering, prompting, policing) without promising a measured result.

**Alternates kept viable:**
- *"Give your coding agents strong opinions — yours."* — punchier, works as a hero line; weaker as a standalone description (doesn't say how). Good second-line pairing with the tagline.
- *"Your methodology, installed."* — shortest true statement; too cryptic alone.

**Rejected:**
- *"Grow high-quality codebases fast while keeping costs down"* (current README lead) — banned outcome claim, all three parts unmeasured (self-assessment §3). Not resurrected in any form.
- Anything with *"AI-powered" / "supercharge" / "10x"* — banned hype register (`mk-banned-hype-vocabulary`).
- *"Works with every harness"* as a headline fact — support is graded (Claude Code verified; Codex partial; Grok provisional per the probe records). The claim belongs in a status table, not a headline (§8).

## 2. Category framing (tweakable)

**Recommendation: name a small category and anchor it with an alternative-to.**

- **Category:** *an opinion framework for coding agents.* New enough to own, plain enough to parse. "Framework" signals structure + forkability; "opinion" is the product's actual substance; "coding agents" (not "Claude Code") is the shelf-widening move the relaunch exists for.
- **Alternative-to (what the buyer currently does):** a hand-written `CLAUDE.md`/`AGENTS.md`, a folder of rules files, a library of skills — per repo, per harness, unenforced. The category edge in one sentence: **rules files and skills are suggestions the model may or may not take; opinionate's surfaces are non-voluntary — dispatch, gated hooks, imported registers — so the opinions arrive whether or not anything remembers to invoke them.** Enforcement-vs-suggestion is the wedge; it is also mechanically true and probed.
- **Supporting analogy (body copy, not the category):** *dotfiles for your coding agents* — personal, versioned, forkable, and nobody pretends their dotfiles are objectively correct. It sets up the taste-not-truth doctrine (§4) in four words. Kept as analogy because as a *category* it undersells enforcement and repo-level scope. *(**Retired 2026-08-21 by owner ruling 5** — see the dated owner-refinement block at the top of this node. The analogy and its "personal" framing are out of the README, replaced by the built-into-the-repo framing; this bullet stays as the record of what was ratified and why it was dropped, never as live guidance.)*

**Rejected categories, strongest first:**
- **"Claude Code plugin (now multi-harness)"** — the incumbent framing. A component shelf, not a value shelf; ties the identity to one harness the day the product's point becomes harness-portability. The plugin survives as the Claude Code *binding*, not the identity.
- **"AI agent framework"** — collides head-on with the agent-*building* SDK shelf (LangChain/CrewAI mental slot). A buyer arriving with that frame expects code to build agents, bounces off a register of opinions.
- **"Methodology" / "engineering process framework"** — consultant smell, no artifact in the frame, attracts process-tourists and repels the actual persona (practitioners who want machinery, not doctrine documents).
- **"Omakase for agentic development"** — accurate (batteries-included curated taste, substitutions welcome) but Rails-insider; "batteries included" carries the same meaning with 10× the recognition. Keep omakase as an occasional flourish at most.

## 3. Problem narrative (tweakable)

Three beats, each mechanism-grade honest:

1. **Unopinionated agents drift.** A vanilla coding agent builds software however the model's defaults lean that day. Every session re-litigates taste from scratch — how much process, when to test, what counts as done, where knowledge lives. (Observable mechanism; the current README's strongest passage — keep its substance.)
2. **The available fixes make *you* the enforcement.** Rules files, skills, memory: all voluntary surfaces. The model may read them, may fire them, may not — so you remember, you prompt, you police, session after session. The methodology's orchestration is left to the human it was supposed to relieve. (Mechanism-grade: voluntary invocation is the documented reason promode ships no skills — `docs/decisions/2026-07-skills-elimination.md`.)
3. **And your methodology is forking across harnesses.** `CLAUDE.md` here, `AGENTS.md` there, `.grok/` next — each harness its own config dialect, each copy drifting from the others. Your opinions end up maintained N times and enforced zero times. (Fact-grade: the surfaces and their divergent semantics are probed and recorded in `scripts/probes/`.)

**Resolution beat:** opinions live once — in a register — and delivery is structural per harness: paste one URL into any supported harness and an agent installs your opinionated operating mode into the repo; re-running the same URL *is* the audit. (State support honestly: per-harness status table, §8.)

**Rejected narrative frames:**
- **Cost-economics lead** (the current README's actual opener: Fable credits, cheap-tier delegation) — the single biggest change this draft makes. Rejected as the *lead* because: the savings claim is unmeasured (self-assessment A5, grade D); it is harness- and model-specific in a product being repositioned as harness-portable; and it frames the product as a cost hack rather than a taste engine. The tier-ladder economics survive *inside the pack* as one of its opinions — a proof of the pack's depth, not the pitch.
- **"Agents are unreliable/unsafe" fear frame** — untrue to the product (it governs methodology, not safety) and points at the wrong buyer.
- **Productivity-outcome frame** ("ship faster with…") — banned unbacked outcome claim (§8).

## 4. The load-bearing positioning doctrine: two claims, kept separate

This is the decision the whole surface hangs on; every section above already obeys it.

**Opinionate makes two different kinds of claim and must never blur them:**

- **The framework claim — mechanical, provable, stated in the indicative.** Opinions live in one evolvable register; they reach every agent through non-voluntary surfaces; delivery is guarded (CI checks, checksums, probes); forking is the intended adoption and is mechanically supported (change the row → sync the homes). All of this is verifiable in-repo, and the repo verifies it.
- **The opinion-pack claim — taste, stated as taste.** The shipped default is one practitioner's complete, coherent, battle-used methodology. It is *not* presented as best practice, community consensus, or a measured productivity win — because no such evidence exists (self-assessment: every outcome claim grades D). The honest sell to this audience: **"these opinions make your agents consistent with *you*; whether they're the right opinions is your call — that's why the register is the customisation surface."**

Why this is the strong move and not a concession: the audience assumption (n=1-grade, §7-assumptions) is senior practitioners with *formed* opinions — people who smell inflated claims and are actively repelled by "best practices" marketing. *(**Re-stated 2026-08-21 by owner ruling 5:** the assumption now reads senior practitioners with formed opinions **and the teams and organisations they set standards for**. Same n=1 evidence grade, same missing persona — only the assumed buyer widens; the argument below is unchanged, with "one person's taste" read as the fork's taste, whoever maintains it. Dated block at the top of this node.)* For them, "one person's real, coherent taste, fully inspectable, built to be replaced with yours" out-positions fake consensus. Honesty is the differentiation, not the tax — and AI answer engines increasingly cross-check claims, so machine-checked honesty compounds (`mk-honest-machine-checked-claims`).

**Rejected:** positioning opinionate as "the best way to run coding agents" (a best-practices play). It would require exactly the claims the honesty ledger bans, it invites benchmark fights the product can't win with n=1 evidence, and it erases the fork story — if the defaults were objectively best, why would forking be the adoption model?

## 5. Batteries-included framing

The phrase to standardise: **"Start from these opinions, or replace them."**

- The default pack is a *working example and a usable default at once* — 230-odd registered opinions spanning engineering, product, marketing, and knowledge management, each with a stable slug, a one-line statement, and the exact homes that carry it. *(Post-ratification factual correction 2026-08-20: originally "~90", an undercount — task 59's tree count found 234 slug-bearing rows; the positioning judgement is unchanged.)*
- Forking is not an escape hatch, it is the adoption model (M0): change an opinion in the register, sync its named homes, and the fork is coherently yours. Three steps, mechanical, no archaeology — the current README's "Fork it" section carries this well and should survive largely intact.
- Label the default pack honestly and proudly: *"the shipped pack is the author's own methodology — the framework's first fork is its own upstream."* This converts the self-assessment's n=1 weakness into stated provenance.
- Naming: call it **"the opinion pack"** (the shipped bundle) vs **"the opinion register"** (the mechanism/file). Keeping the two nouns distinct is what makes "replace the pack, keep the framework" sayable.

## 6. Proof points — drawn only from what's real

Mechanism proof, each citable in-repo (these are the README's "receipts"; none is an outcome claim):

1. **No voluntary invocation, as a documented decision.** Zero skills shipped; every capability rides dispatch, gated hooks, def-directed reads, or typed commands — with the rejected-alternatives record public (`docs/decisions/2026-07-skills-elimination.md`).
2. **Enforcement is itself tested.** CI guards the delivery machinery: hook-output cap, main-agent-only gating, chunk registration (`scripts/check-hooks.sh` family), register-import guard, checksummed shared principles across their homes.
3. **Live-probed harness facts, dated and versioned.** Per-harness probe suites with committed findings records (Claude Code 2.1.237, Codex 0.148.0, Grok 1.0.5 as of 2026-08-20); a fact below record grade is marked provisional and the installer *refuses to execute steps that rest on it* — honesty enforced by construction, not tone.
4. **Install is the audit.** The install runbook is idempotent desired-state reconciliation: re-running the URL diffs desired vs actual and reports drift; alignment state distinguishes "installed" from "verified" so the status can't launder. *(Mechanics per the unratified architecture draft — downgrade or date this proof point if that draft moves.)*
5. **Every clause traces to an opinion.** The register is a complete index — a prompt clause serving no register item is a defect by house rule, so there is no hidden opinion to trip over. The decision log keeps rejected alternatives, and superseded ideas are struck through with their record, never silently deleted.

Explicitly **absent** from the proof-point list: adoption numbers (none exist), outcome measurements (none exist — A4/A5 unvalidated), testimonials (none exist; never invent — `mk-grounded-creative-inputs`).

## 7. README narrative arc (outline + key copy moments — not the full README)

1. **Title + tagline + one-liner** (§1), then immediately the **harness support table** — harness / status (verified · partial · provisional) / evidence link. Support honesty above the fold is itself a credibility move for this audience.
2. **The problem** — the three beats of §3, compressed to ~6 sentences.
3. **What opinionate is** — framework + pack, the two-claims paragraph. Key copy moment (draft):
   > Opinionate makes two kinds of claim, and keeps them separate. The framework claims are mechanical and testable: your opinions live in one register, reach every agent through non-voluntary surfaces, and the delivery is guarded in CI. The opinion-pack claims are taste: this is how its author ships software. Nobody here claims these opinions make your software better — they make your agents *consistent with you*, which is the point.
4. **Install** — the URL, one paste, per-harness notes; "re-run it any time: the same URL is the audit."
5. **How enforcement works** — hook-delivered brief (main agent only), self-contained agent defs, dispatch-reached docs, no skills by design; your `CLAUDE.md` stays yours. (Condensed from the current README's strongest sections — "How it works", "No skills".)
6. **The batteries** — the opinion-pack map (the current "The opinions" bullet map survives, re-headed under §5's framing and provenance label).
7. **Fork it** — the three-step register workflow (survives near-verbatim).
8. **Who it's not for** — new, required by the honesty pass. Key copy moment (draft):
   > If you use coding agents to explore, prototype, or vibe your way through unfamiliar problems — no formed methodology and no appetite for adopting someone else's — opinionate will read as friction. It's built for people who already have opinions and are tired of re-asserting them.
9. **Honesty ledger** — a short "what's verified vs what's hypothesis" block: mechanism claims verified in-repo; the efficacy thesis ("this beats a good hand-written `CLAUDE.md`") explicitly flagged as *unvalidated, n=1, A/B not yet run*. Turning the self-assessment's finding into public copy is the credibility play, and it pre-empts the exact critique this audience makes first.
10. **Requirements / archive pointer** — promode archives with a pointer here; keep the redirect line reciprocal.

Deltas vs the current README, named: cost-economics demoted from lead to pack-internal opinion (§3-rejected); single-harness identity dropped (§2); outcome claims removed (§8); "not for" + honesty ledger added; everything else largely survives re-ordered.

## 8. Naming surface

- **The name is a verb — use it.** CTA register: *"Opinionate your repo."* / *"Opinionate any repo in one paste."* The back-formation (opinionated → opinionate) reads playful-technical, at home in dev-tool naming culture; no defensive explanation needed.
- **Tagline / description / one-liner:** §1 strings, used consistently across GitHub description, README, and any directory listing — with per-surface *lead* variation where a surface type demands it (`mk-positioning-varies-by-surface`), but the tagline string itself stays stable.
- **Vocabulary discipline:** "the opinion pack" (shipped bundle) vs "the opinion register" (mechanism) per §5; "harness" (not "platform"/"IDE") for Claude Code/Codex/Grok; "install/reconcile" (not "sync"/"update") for the URL flow. Small set, worth policing — it is the product's domain vocabulary (T10-kin).
- **Namespace check:** one search (US index, single query) found no prominent GitHub/npm collision for "opinionate" — the word is quiet, so the tagline needn't spend words disambiguating. *Low-confidence scan, not a clearance* — a proper collision/trademark sweep is a cheap pre-publication follow-up (§9).
- **The `opinionate:` prefix — flagged, not decided (CTO territory).** Interactions marketing cares about: (a) the agent/command prefix is a *daily-typed brand surface* — users literally type the brand every dispatch, so prefix ≡ repo name compounds recall; (b) against that, length is a real per-invocation ergonomic cost ("opinionate:senior-engineer" is long) and an abbreviation (`opin:`? `op:`?) would fragment the name's public consistency; (c) whichever way it lands, README examples, docs, and the install runbook all echo it — the decision should precede the README rewrite, not follow it. Recommendation to the ratifier: sequence the CTO's prefix call before dispatching §9-F1.

## 9. Honest-claims check (the ledger the README rewrite is bound by)

**Banned (do not resurrect — self-assessment §3, PD6):**
- "grow high quality codebases fast whilst keeping costs down" — and any better/faster/cheaper outcome claim in the indicative.
- "the main context stays small … the methodology survives the session" as accomplished fact — allowed only as *design intent* ("built so that…", "designed to…") and sparingly.
- The Fable-economics savings pitch as fact ("keeping costs down") — the tier-ladder ships as a pack opinion with its economic *reasoning*, not a measured-savings claim.
- "works on any harness" unqualified — always the graded support table.
- Any adoption signal, testimonial, or "trusted by" — none exists; zero is the honest number and it goes unstated rather than faked.
- The hype register wholesale (`mk-banned-hype-vocabulary`).

**Allowed and encouraged:** mechanism claims in the indicative (§6 — all verifiable in-repo); taste claims labeled as taste (§4); the unvalidated-efficacy flag stated in public (§7.9); specific dated facts over superlatives, always.

## 10. Delegation-ready follow-ups (after ratification)

- **F1 — README rewrite** → `senior-marketer`: full copy off the §7 arc, bound by the §9 ledger and §8 vocabulary; deliverable = README.md PR; NOT launch material; exit = every claim traceable to §6/§9-allowed, reviewed against this node. *Gate: sequence after the CTO's prefix call (§8) and the migration draft's repo mechanics.*
- **F2 — Persona establishment** → `chief-product-officer` (product one-way door, not mine to settle): establish `docs/product/PERSONAS.md` for opinionate — the self-assessment's Methodical Principal + Vibe-Coder anti-persona as n=1-flagged input; exit = personas with graded evidence + validation path.
- **F3 — Seed `docs/marketing/`** → `fast-worker` on ratification: this node (as ratified) becomes `docs/marketing/` root strategy node, linked from root `CLAUDE.md`; positioning decisions recorded as decided/rejected/why.
- **F4 — Name sweep** → `fast-worker`: proper collision scan (GitHub, npm, PyPI, crates, trademark-obvious) for "opinionate"; report-only. Cheap, pre-publication.
- **Deferred by design:** launch/channel plan (a later one-way door — after the repo exists), pricing surface (n/a), any coordination with the technical-migration draft (synthesis is the main agent's, with two unprimed drafts in hand).

---

**Not verified / assumptions:** (1) the audience is the M0 thesis + a self-authored n=1 persona, **not** customer evidence — every "this audience wants/smells/prefers" claim above inherits that grade and should be read as a hypothesis the F2/F4 follow-ups and first public contact will test; (2) product mechanics (URL-install, install-is-audit, per-harness statuses) are taken from the **unratified** architecture draft — if its ratification moves the mechanics, §3's resolution beat, §6.4, and §7.1/§7.4 track it; (3) the namespace scan is one US-index web query, not a clearance; (4) no live currency-check was needed for platform claims — no §-mk platform tactics are load-bearing in this draft.
