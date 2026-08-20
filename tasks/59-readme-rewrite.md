# Task 59 — README rewrite from the ratified positioning (T-0c)

## Brief

- **Orient** — The ratified positioning is the spec: `docs/design/2026-08-20-opinionate-positioning.md` (owner-ratified 2026-08-20, unchanged) — the 10-section README arc, drafted key copy moments, the framework-claims-vs-taste doctrine, and the **banned-claims ledger, which binds you hard** (no outcome claims, no unqualified any-harness, no faked adoption; cost-economics demoted to pack-internal opinion, not the pitch). Current `README.md` post-rename carries mechanical name-swaps only; its structure/claims predate the positioning. The rename is landed: `/opinionate:audit`, `opinionate:*` agents, `plugins/opinionate/`.
- **Specify** — Rewrite `README.md` to the ratified arc: tagline *"Strong opinions, structurally enforced."*; one-liner and repo description as ratified; category = an opinion framework for coding agents (alternative-to hand-written CLAUDE.md/rules/skills; enforcement-vs-suggestion wedge); three-beat problem narrative; batteries-included fork story ("start from these opinions or replace them"); proof points strictly from what is real and committed (live-probed harness records, deterministic guards, no-skills decision node, install-is-audit design — the multi-harness runbook is DESIGNED-not-yet-built: say so honestly, never present it as shipped); "who it's not for"; the public honesty ledger section; keep the agent-roster table and mechanics sections that remain accurate, updated to opinionate names. Every factual claim must be checkable against the repo today (PD4/PD6 — this also discharges the old "README honesty pass" board card: outcome claims become flagged hypotheses or get cut).
- **Why** — The README is the repo's positioning made durable; it gates the promode-archive pointer (T-0d) and the visibility flip — the first thing any adopter reads must already carry the ratified identity and survive the banned-claims ledger.
- **Verified vs assumed** — Verified: positioning ratified verbatim; rename landed. Assumed: current README's mechanics sections (roster table, how-it-works) are factually current post-rename — verify against the tree, don't trust.
- **Not / exit** — NOT new positioning decisions (ratified doc is canonical; escalate genuine gaps); NOT claiming unbuilt things as shipped; no other files (the repo *description* string lands when the GitHub repo exists — note it in the Outcome for the seed step). Exit: README committed, every claim repo-checkable, Outcome recorded incl. the honesty-pass discharge note. Parallel tasks 56/57/58 in this checkout: explicit-path staging; your surface is `README.md` + this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — banned-claims ledger; staging discipline
- **Established facts** — positioning ratified; rename landed; runbook/playbooks not yet built
- **Pending goals / next step** — gates T-0d (promode archive pointer) and the visibility flip

## Outcome

**Done — `README.md` rewritten to the ratified positioning** (`docs/design/2026-08-20-opinionate-positioning.md`), committed. Every claim was checked against the post-rename tree rather than the old README.

**Arc delivered (§7, all ten sections):** title + tagline ("Strong opinions, structurally enforced.") + one-liner verbatim from §1 · harness support table above the fold · category + alternative-to + dotfiles analogy (§2) · three-beat problem narrative (§3) · the two-claims paragraph, framework-vs-taste, near-verbatim from §7.3 (§4) · install (Claude Code) + the "the audit is the drift check" line · how enforcement works, incl. `No skills` and the agent roster · "The batteries" under "Start from these opinions, or replace them" + the first-fork-is-its-own-upstream provenance label (§5) · Fork it (three-step register workflow, survives) · "Who it's not for" near-verbatim from §7.8 · the honesty ledger ("What's verified, and what isn't") · Recommended settings / Requirements / Provenance.

**Honesty-pass discharge (the old board card "README honesty pass — outcome claims → flagged hypotheses"): this task discharges it.** Concretely:
- Deleted the banned lead ("grow high quality codebases fast whilst keeping costs down") and the Fable-economics savings pitch as fact; the tier ladder survives only as a pack opinion with its reasoning, plus an explicit "reasoning, not a measurement" line in the ledger.
- Deleted "the main context stays small … the methodology survives the session" as accomplished fact (self-assessment §3's second citation).
- Every grade-D claim from `docs/audits/2026-07-07-product-framing-self-assessment.md` is now stated as a hypothesis in the ledger: core efficacy thesis (A3/A4 fused) explicitly **not validated, n=1, self-referential, no A/B run**, linking the self-assessment; tier-ladder economics (A5) unmeasured; fork-per-user adoption (A3) an assumption; **no persona of its own** named as a gap by its own PD3 rule.
- "Not present, and not faked: adoption numbers, testimonials, benchmarks, trusted-by." Zero stated as zero, never faked.
- Reader-cost honesty (self-assessment's "flattered persona" finding): "read every prompt it ships" is no longer sold as a benefit — it appears once as a plain fact in Provenance and as a **cost** in "Who it's not for"; a "costs the pack chooses deliberately" line names the fork's sync-maintenance tax.
- The board card can be moved to `DONE.md`.

**Designed-not-built stated honestly** (its own ledger block, "do not read these as shipped"): the one-URL any-harness install / goals doc / playbooks / alignment node (links the architecture draft), the harness+model registers and their integrity checker, and the Codex+Grok playbooks. The only install path claimed is the Claude Code plugin.

**Harness support table — graded, never "any harness"** (banned-claim §9): Claude Code **Supported** (plugin; 16 confirmed · 1 diverged · 1 inconclusive · 12 manual-only, CC 2.1.237) · Codex **Probed, no install path yet** (11 confirmed · 1 inconclusive · 1 manual-only, 0.148.0) — with the still-real "Codex as a peer engineer" route retained · Grok **Provisional** (2 confirmed · 1 diverged · 9 inconclusive · 3 manual-only, 1.0.5 — account-limited run). Counts read from the committed findings records' Totals lines.

**Mechanics verified against the tree, not the old README:**
- 19 agent defs / 2 commands / 19 routed docs (incl. exactly ten `marketing-*.md`) — roster table checked file-by-file; all 19 defs present and named as listed. Old README's "No skills" section named only 2 routed docs — corrected to the real categories.
- Brief-isolation wording corrected to the **structural** fact (`SessionStart` never fires for a subagent's own session — cc probe 04 `diverged`; `agent_id` gate is belt-and-braces), matching current `CLAUDE.md`, not the old gating story.
- CI/guard claim widened and verified: `scripts/check-hooks.sh` runs the three hook checks **plus** `check-claude-md-imports.sh` and `check-shared-principle-checksums.sh`, and CI additionally runs the checkers' own negative-control tests + probe-lib self-tests.
- `worktree.baseRef` parenthetical downgraded: the old "(Verified against Claude Code 2.1.x)" is not backed by a committed probe — probe 56 is `manual-only`. Now states the manual-only status and names why.
- Register size corrected: **234 slug-bearing rows** counted in the register (positioning §5's "~90" is an undercount) → README says "230-odd".
- Effort-dispatch claim now cites both the decision node **and** cc probe 08.
- All 16 relative links verified to resolve; both in-page anchors verified against GFM slugging. No external anchor deps on the README (grepped).

**For the T-0a seed step — the GitHub repo description string** (ratified §1, 117 chars):
`Make your coding agents opinionated. Ship your methodology as an enforced, forkable opinion pack — batteries included.`

**Escalations / flags for the main agent** (none blocked the rewrite):
1. **Positioning §5's "~90 registered opinions" is factually wrong** — the register carries 234 slug-bearing rows. I used the tree's number. If `docs/marketing/` is seeded from this node (F3), that figure should be corrected there too.
2. **Stale board card:** "Ready → Add check-shared-principle-checksums.sh + wire into check-hooks.sh & CI" is already done — the script exists and is wired at `scripts/check-hooks.sh:29`, its self-test at :30 and in CI. Card should move to `DONE.md`.
3. **Install URL is forward-looking:** `/plugin marketplace add mikekelly/opinionate` is true only once T-0a seeds the public repo. Kept (the README ships *with* that repo) — but it is the one line in the README not checkable in this tree today.
4. **Positioning §7.10 wants the promode↔opinionate pointer reciprocal.** The README carries the provenance half (rename + unbroken history, dated records keep the old name); the archive-side pointer is T-0d's.
5. Not decided here (correctly CMO/CPO territory): opinionate's own persona (F2) — the README names its absence rather than inventing one.

**Not verified / assumptions:** no live currency-check was performed on any platform or benchmark claim, because the README makes none — every dated fact in it is a first-party in-repo probe record (CC 2.1.237, Codex 0.148.0, Grok 1.0.5, all stamped 2026-08-20) read from the committed files, not from the live harnesses; the model-tier names (Fable 5 / Opus / Sonnet / Haiku) are taken from the brief's own table, unverified against the live harness this session. The invariant suite was not run (README is not a guarded surface, and three sibling tasks were editing the tree concurrently). "230-odd opinions" is a grep count of slug-bearing register rows, including a small number struck through as superseded.
