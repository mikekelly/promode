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

## Review (code-reviewer, 2026-08-20) — **REWORK** (one narrow fix)

Reviewed commit `84015a2` + current `README.md` against the ratified positioning (`docs/design/2026-08-20-opinionate-positioning.md` §1/§7/§9) and the tree.

**Spec — PASS on three of four dimensions.** Ledger (§9): clean. Hype/outcome sweep found only negations ("Nobody here claims these opinions make your software better", "not faked … trusted by"); the banned lead, the Fable-savings pitch and the context-stays-small assertion are gone; `any-harness` survives only inside the "not yet built — do not read these as shipped" block, with the graded table above the fold. Arc (§7): all ten sections present, no positioning invented beyond the ratified doc. Designed-not-built boundary: unambiguous ("Today the only install path is the Claude Code plugin above"), and `docs/goals*`, `INSTALL.md`, playbooks confirmed absent. Facts spot-checked and correct: 19 agent defs / 2 commands / 0 skills (repo's own `check-component-frontmatter.sh`), all three findings-record `Totals:` lines match the table verbatim, probe 04 (`diverged`, structural isolation) and probe 08 (`confirmed`, effort silently discarded) match their cited claims, `check-hooks.sh` + CI guard set accurate, `worktree.baseRef` correctly downgraded to probe 56 `manual-only`, 234 slug-bearing register rows ⇒ "230-odd" fair, all four `model: inherit` seats correct, DONE.md:8 backs "designed and ratified". All 16 relative links resolve; both anchors slug correctly.

**REQUIRED (1) — README:21 reads inverted.** "Nothing observed is ever recorded as a pass" parses naturally as *no observed thing is ever a pass* — the opposite of the rule. `scripts/probes/README.md:76` states it as: a fact the probe **could not** observe is `inconclusive`, never a pass. Reword, e.g. "A fact the probes cannot observe is recorded as `inconclusive`, never a pass". This is the credibility close of the harness table on the repo's public face, so it should not ship as written.

**Flagged for the main agent (out of this task's `NOT other files` scope):**
- **Blocks the visibility flip:** both design docs the README cites still head with "**Status: DRAFT — not ratified** … nothing here binds", while DONE.md:8 records them RATIFIED. A public reader following the README's architecture link reads a direct contradiction of "designed and ratified". Fix the two stale status lines.
- **Drift watch:** `plugins/opinionate/docs/{harness,model}-register.md` and `scripts/check-register-integrity.sh` exist **untracked** in this tree. README's ledger calls them not-yet-built — true for the committed tree, false the moment the sibling task commits. Re-check the ledger block before the flip.
- `.claude-plugin/marketplace.json` description is "Opinionate enhances Claude Code so it builds software more intelligently" — an unbacked outcome claim on the public surface the README's own `/plugin marketplace add` line reaches. Ledger-relevant; card it.
- Install line is true only if T-0a seeds exactly `mikekelly/opinionate`.

**Non-blocking (considered, not blocking):** two accurate mechanics dropped from the old README — "no services, no MCP servers, no lock-in" and the register being `@`-imported into every agent in this repo — worth restoring; "there is no hidden opinion to trip over" derives a fact from a rule root `CLAUDE.md` calls *not deterministically enforced*, but the README is faithful to positioning §6.5 here, so not its invention (consider "by house rule").

**Not verified / assumptions:** no live currency-check was performed on any platform or benchmark claim, because the README makes none — every dated fact in it is a first-party in-repo probe record (CC 2.1.237, Codex 0.148.0, Grok 1.0.5, all stamped 2026-08-20) read from the committed files, not from the live harnesses; the model-tier names (Fable 5 / Opus / Sonnet / Haiku) are taken from the brief's own table, unverified against the live harness this session. The invariant suite was not run (README is not a guarded surface, and three sibling tasks were editing the tree concurrently). "230-odd opinions" is a grep count of slug-bearing register rows, including a small number struck through as superseded.

## Rework (senior-marketer, 2026-08-20) — REWORK findings addressed

**REQUIRED fix landed.** `README.md:21` reworded to match `scripts/probes/README.md:76` exactly: *"A fact the probes cannot observe is recorded as `inconclusive`, never as a pass — that rule is built into the probe libraries and negative-tested in CI."* The old phrasing ("Nothing observed is ever recorded as a pass") did parse as the inverse of the rule; the reviewer's reading was right and the fix takes their suggested wording, with `inconclusive` set in code voice so the record's verdict vocabulary is visible at the credibility close of the harness table.

**All three non-blocking suggestions taken:**
1. **"No services, no MCP servers, no lock-in" restored**, as a mechanics sentence closing §"What opinionate is": *"Mechanically it is 19 agent definitions, two slash commands, one hook, and a set of routed mechanics docs. No services, no MCP servers, no lock-in — every prompt it ships is in this repo, readable."* Counts re-verified against the tree. The duplicate readable-prompts tail was trimmed from Provenance (now just "MIT licensed."), so the claim lands once.
2. **The register's `@`-import restored, scoped exactly** as `CLAUDE.md:25` states it — added to the pack-vs-register paragraph: in *this* repo the register is `@`-imported into every agent session as shared authoring/audit vocabulary; in a consumer repo it is never ambient, agents there receive the opinions pre-compiled into the brief, defs and routed docs, and the register is a plugin file to consult.
3. **"No hidden opinion to trip over" qualified** — now "…— a house rule agents follow while authoring and fix where they find it violated, not a deterministic check", matching root `CLAUDE.md`'s own "not deterministically enforced" wording. A rule-derived fact no longer reads as a mechanical guarantee.

**Ledger updated to the moved tree** (registers landed in `299f011` between my commit and the review): the harness + model registers and their integrity checker moved **out** of "designed and ratified, but not yet built" and **into** the verified block, with links to `harness-register.md`, `model-register.md` and `scripts/check-register-integrity.sh`. The designed-not-built block now names only what is genuinely absent — the one-URL install runbook, goals doc, alignment node, and the Codex/Grok playbooks (all four confirmed absent from the tree). Claim scoped to what the checker actually asserts: I read `check-register-integrity.sh` rather than assuming, and **corrected my own first draft of that sentence** — it verifies citation resolution (named record exists and contains the probe id), column shape, and that the currency stamp and verdict are present and drawn from the records' vocabulary; it does **not** assert the stamp matches the record's version, so the README no longer says it does.

**Re-verified after the edits:** all relative links resolve (now 19, including the three new register/checker links); both design docs the README cites now head **RATIFIED 2026-08-20**, so "designed and ratified" no longer contradicts the linked doc; the checker is wired at `scripts/check-hooks.sh:35` with its negative-control test at `:36`, and `check-hooks.sh` runs in CI. No re-check needed on the harness table, roster, or hype sweep — untouched by this rework.

**Still-open flags unchanged from above:** the install line is true only once T-0a seeds exactly `mikekelly/opinionate`; the archive-side half of the reciprocal pointer is T-0d's; opinionate's own persona (F2) remains named-as-absent rather than invented. Flags 1 and 2 from my first pass are now discharged in the tree (positioning §5 count corrected, stale checksum card retired) and `.claude-plugin/marketplace.json` now carries the ratified description string.

**Not verified / assumptions (rework pass):** unchanged from above — no live platform or harness check was run this pass either; every fact re-verified was read from the committed tree. The invariant suite still was not run (README is unguarded; siblings active).
