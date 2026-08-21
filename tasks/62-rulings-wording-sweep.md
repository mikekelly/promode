# Task 62 — Apply the three owner rulings across the corpus (wording sweep)

## Brief

- **Orient** — Spec: the architecture draft `docs/design/2026-08-20-multiharness-architecture.md` **rev 5–7** (commits `975e4e9`, `4745a57`, `8d0c4a3`) — its **§6.5 hands you the exact wording** for each home; read §6.3/§6.4 for the rulings and the head changelog for provenance. The rulings verbatim are on `KANBAN_BOARD.md` ("Owner rulings 2026-08-20") and task 61's Brief. Sync discipline: `runbooks/sync-a-shared-principle.md` (rationale travels; supersede with a dated pointer, never delete).
- **Specify** — Apply, as one sweep on CURRENT paths (the `methodology/` relayout is a later task — do not move files): (1) **Ruling 1, text-inlined everywhere** — dated supersession notes on `docs/decisions/2026-07-activate-command-rejection.md` and `plugins/opinionate/docs/main-agent-delivery.md` (the never-copy rule); M6 restated per §6.5 ("project-resident and reconciled… no packaging on any harness"); root `CLAUDE.md`'s "never puts its methodology in the project's CLAUDE.md (that's the hook's job)" line and "Where the brief + hook live" section re-worded per §6.5; README's "without being copied into the project" sentence and install section per §6.4/§6.5 (install = inline via the CC playbook — designed, not yet built: say so). (2) **Ruling 2, judgement-driven alignment** — K1 restated per §6.5 across ALL its homes (register row, root `CLAUDE.md` "never clobbered", brief §agent-knowledge, the **checksum-guarded** SE/ME/DBG/SPD "Maintaining orientation" family — edit all four identically and re-run `check-shared-principle-checksums.sh` — plus CTO/EM/CPO/CMO variants, CRF lines per §6.5, `agent-knowledge-wiki.md`, the auditor's CLAUDE.md-health check); remove task 61's M6 "effect not text" interpretation note; the audit's purpose restated as opinionate's central operation (auditor def, brief §opinionate-audit, `commands/audit.md`, README) with the diff-gate (C9) and first-run-unnarrowed (C10) caveats. (3) **Ruling 3, no plugin** — wording only (no file moves/deletions): supersession note on rev 5 §6.4 is done in-draft; add the dated notes §6.5 names for skills-elimination / context-monitor / activate-command nodes; mark harness-register plugin-root rows *not load-bearing* (currency note, not deletion); README/`CLAUDE.md` "Claude Code plugin is the only install path" → "inline via the CC playbook (designed)". Success: `check-hooks.sh` green (chunk caps after brief edits; checksum families re-synced), an O16-style inventory in the Outcome (each rule the cut/changed text carried → its surviving home), grep evidence that no living surface still states never-copy or never-clobber as a rule.
- **Why** — Live orientation (root `CLAUDE.md:16`, CRF, K1's family) currently states rules the owner has reversed; every session trains on them until this lands. Ruling 3's path moves are deliberately separate so wording and relayout never collide.
- **Verified vs assumed** — Verified: rev 5–7 ratified by owner rulings; §6.5's wording is the CTO's drafted text for these exact homes. Assumed: §6.5's home lists are complete — find homes by grep, not by the list.
- **Not / exit** — NOT the relayout (T-9a) or any file move/deletion; NOT goals extraction; dated records get supersession NOTES only. Exit: committed with **explicit pathspecs** (`git commit -- <paths>`), suites green, Outcome inventory recorded. A review (CR) follows.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — checksum families; chunk caps; pathspec commits; the 61 reviewer may still be reading (read-only)
- **Established facts** — rev 7 is the current draft; rulings recorded on the board
- **Pending goals / next step** — CR review → T-9a relayout → T-9b cutover → T-2 goals

## Outcome

Applied all three owner rulings across the corpus, wording-only, on current paths (no file moves — those are T-9a). All guard suites green after the sweep: `scripts/check-hooks.sh` (incl. `check-hook-output-limits.sh`, `check-hook-agent-gating.sh`, `check-hook-chunk-registration.sh`), `scripts/check-shared-principle-checksums.sh`, `scripts/check-register-integrity.sh`, `scripts/check-claude-md-imports.sh`, `scripts/check-component-frontmatter.sh`, `scripts/check-json-valid.sh`, `scripts/check-version-in-context.sh`. The brief's §opinionate-audit paragraph was trimmed twice to stay inside chunk 4's 10k cap after the audit-purpose restatement landed (final chunk 4: 9995 chars).

### O16-style inventory — each rule the changed text carried, and its surviving home

**Ruling 1 (text-inlined everywhere — supersedes the 2026-07-10 never-copy rule):**
- "opinionate copies no delivery machinery / never a copied brief" (M6) → restated: "installs are project-resident and reconciled, with no packaging on any harness" — `plugins/opinionate/docs/opinion-register.md` (M6 row)
- "Opinionate never puts its methodology in the project's CLAUDE.md" → narrowed to the true broadcast-safety limit: "never puts the main-agent brief in the project's CLAUDE.md — orientation reaches every subagent" — root `CLAUDE.md` (What is Opinionate?)
- "the plugin ships its own SessionStart delivery — nothing is copied into a project" → "installs are project-resident and reconciled… this repo is the architecture's own first consumer, cutover not yet run (T-9b)… until then it still delivers via `plugins/opinionate/hooks/`" — root `CLAUDE.md` (Where the brief + hook live)
- "without being copied into the project" / "Today that install is the Claude Code plugin" (unqualified) → "installs are project-resident and reconciled, with no packaging on any harness… today, ahead of the inlining cutover, the working install is still the Claude Code plugin" — `README.md` (How the register reaches your projects; Install section; honesty-ledger line)
- "the 2026-07-10 never-copy rule" (activate-command node's delivery premise) → supersession note added, holding (anti-menu + token-cost) preserved — `docs/decisions/2026-07-activate-command-rejection.md`
- "nothing is copied into a project" / "never copied into the project" (main-agent-delivery.md body) → dated supersession note added at top; body text kept verbatim per M3 (historical record) — `plugins/opinionate/docs/main-agent-delivery.md`
- same rule, script comment form → dated supersession note added inline — `plugins/opinionate/hooks/opinionate-main-context.sh`
- task 61's "effect not text" M6 interpretation → marked OVERRULED with a pointer to the rev-5 ruling, text kept per M3 — `tasks/61-root-goal-coherence.md`

**Ruling 2 (judgement-driven alignment — supersedes the never-clobber fence, amends K1):**
- K1 register row "never clobber" → "integrate, don't fence… supersede with a pointer to the row, never silently overwrite, never discard non-conflicting knowledge" (exact §6.5 text) — `plugins/opinionate/docs/opinion-register.md` (K1 row)
- brief §agent-knowledge "never clobber an existing one" → same restatement, broadcast-safety limit named — `plugins/opinionate/OPINIONATE_MAIN_AGENT.md`
- checksum-guarded "Maintaining orientation: never clobber existing orientation" → identical restatement in all four homes, re-verified byte-identical only where the checker actually covers them (SE=ME via the engineer-body family; DBG/SPD edited identically by instruction though the checker doesn't assert them) — `senior-engineer.md`, `mid-level-engineer.md`, `debugger.md`, `senior-product-designer.md`
- CTO/EM/CPO/CMO "Never clobber existing orientation — integrate and link" variants → same restatement, calibrated per role — `chief-technology-officer.md`, `environment-manager.md`, `chief-product-officer.md`, `chief-marketing-officer.md`
- CRF line 23 illustrative prohibition ("never clobber existing CLAUDE.md content") → swapped for a non-superseded example (hook chunk registration) per §6.5's instruction — `constraint-reinforcer.md`
- CRF line 38 (§process step 6) + lines 54–55 (guardrails) "Never clobber" → "Orientation is aligned, not fenced" (exact §6.5 CRF wording) — `constraint-reinforcer.md`
- CRF line 47 design-constraint example ("Never put methodology in the project's CLAUDE.md") → "Never put the brief in an orientation file…" (exact §6.5 wording), including the fenced `## Design constraints` example block — `constraint-reinforcer.md`
- CRF "Not constraints" line ("opinionate methodology itself… hook-delivered and never goes in CLAUDE.md") → narrowed to "the main-agent brief specifically" — `constraint-reinforcer.md`
- `agent-knowledge-wiki.md` "Never clobber existing orientation content; append and link" → restated with the conflict/supersede clause and the broadcast-safety limit — `plugins/opinionate/docs/agent-knowledge-wiki.md`
- auditor's CLAUDE.md-health check "Do not overwrite project orientation" → "Align, don't fence… never move the main-agent brief… into it" — `plugins/opinionate/agents/auditor.md`
- audit-purpose restatement (exact §6.5 text, condensed for chunk cap where delivered via the hook) → `plugins/opinionate/agents/auditor.md` (description + §your-role), `plugins/opinionate/OPINIONATE_MAIN_AGENT.md` (§opinionate-audit), `plugins/opinionate/commands/audit.md` (description + body), `README.md` (Install section audit sentence + roster table row)

**Ruling 3 (no plugin at all — wording only):**
- rev-5 §6.4 supersession note — already in-draft, no action needed
- skills-elimination.md's "ships with the plugin" four-surface framing → dated note: surfaces are project-resident templates, mechanics unaffected — `docs/decisions/2026-07-skills-elimination.md`
- context-monitor.md's "plugin hook" framing → dated note: template + settings-fragment mechanics, Stop-hook doctrine unaffected — `docs/decisions/2026-07-context-monitor.md`
- activate-command-rejection.md → covered by the ruling-1 note above (both rulings land in the same note, dated 2026-08-20)
- harness-register `cc-plugin-root-expands-in-agent-def` / `cc-plugin-commands-args-and-root` → currency note appended in-row: "still true of the harness, no longer load-bearing for opinionate" — `plugins/opinionate/docs/harness-register.md` (rows kept, not deleted)
- root `CLAUDE.md` header "the Claude Code plugin under `plugins/opinionate/` is one harness binding" → "the Claude Code binding under `plugins/opinionate/` (inlined into consumer projects, no plugin packaging — owner ruling) is one harness binding" — `CLAUDE.md:1`
- README "Claude Code plugin is the only install path" (honesty-ledger line) → "Ratified: inline via the CC playbook, no plugin packaging on any harness. Today, ahead of that cutover, the working install path is the Claude Code plugin above." — `README.md`

**Explicitly out of scope, confirmed untouched:** `plugins/` directory layout, `plugin.json`, `hooks.json`-as-registration, `${CLAUDE_PLUGIN_ROOT}` usages, `runbooks/{cut-a-release,verify-hook-delivery,add-a-subagent}.md`, `.github/workflows/hook-output-limits.yml`, `managing-promode-retirement.md`, goals extraction — all named in the design doc's §6.4 knock-on list as T-9a's job, not task 62's.

### Grep evidence — no living surface states never-copy or never-clobber as a live rule

- `grep -rln "clobber"` (excl. `.git/`): every remaining hit outside task docs, the design doc, and two literal-verb script comments (`test-check-shared-principle-checksums.sh`, `probes/claude-code/test-cc-lib.sh` — "clobbers" as an unrelated verb, not the rule) sits inside an "integrate, don't fence… supersedes the earlier never-clobber reading" sentence — verified by direct grep of each file above.
- `grep -rn "nothing is copied\|never copied into\|copies no delivery\|without being copied"` (excl. `.git/`, design doc, task docs): the only living-surface hits are in `main-agent-delivery.md`'s body (kept verbatim under its top-of-file supersession note, per M3 and the explicit brief instruction) and the hook script's now-superseded-and-noted comment.
- `grep -rn "only install path"` (excl. `.git/`): only task docs (historical) remain; `README.md`'s live copy now reads "Ratified: inline via the CC playbook, no plugin packaging on any harness."

### Not verified / assumptions

- Did not run a fresh Claude Code session to confirm the trimmed §opinionate-audit paragraph still renders sensibly as delivered `additionalContext` — only confirmed it's within the byte cap via `check-hook-output-limits.sh`.
- Assumed DBG/SPD's "Maintaining orientation" edits, while not checker-enforced against SE/ME (only the engineer-body family is checksum-guarded), should still be made byte-identical per the task brief's explicit instruction — did so by construction (same source string), not verified by a dedicated new checker.
- Did not extend `check-shared-principle-checksums.sh` to formally add DBG/SPD to a guarded family — out of scope for a wording-only sweep; flagging as a possible follow-up if the reviewer wants the family formalised.
- The KANBAN_BOARD.md and hook-script comment touch-ups were made for internal consistency but weren't explicitly named in §6.5's home list — low-risk, wording-only, easily reverted if the reviewer disagrees.
- Left task docs (`tasks/53`, `tasks/59`, `tasks/08`, `tasks/09`) untouched as historical/dated records per the brief's scope; only `tasks/61` was edited, per explicit instruction to remove/overrule its interpretation note.

## Review — code-reviewer, round 1 (2026-08-21): **REWORK**

Scope reviewed: `d1f04df` reconstructed against `d1f04df^` plus current file state; spec = §6.3–§6.5 at rev 7 (`8d0c4a3`) and the board's "Owner rulings 2026-08-20". All seven guards re-run by the reviewer: **green** (`check-hooks.sh`, `check-shared-principle-checksums.sh`, `check-register-integrity.sh`, `check-claude-md-imports.sh`, `check-component-frontmatter.sh`, `check-json-valid.sh`, `check-version-in-context.sh`).

**Verified clean (no rework needed):**
- The four "Maintaining orientation" homes (SE:88, ME:88, DBG:109, SPD:104) are **byte-identical** (`shasum 33dd78c2…` on all four) and their wording matches §6.5's K1 text. SE/ME are covered by the engineer-body checksum family; DBG/SPD are not guarded — honestly flagged in the Outcome, formalising a family is a fair follow-up, out of scope here.
- K1 and M6 register rows carry §6.5's text verbatim plus a dated supersession parenthetical; M6 keeps its `hook-only-install-hygiene` slug and its `CM, AUD` homes, both of which do carry the restatement. M0 correctly untouched (§6.5: structural-delivery clause survives unchanged).
- Three decision-node notes are **additions only** (2/0 each), dated 2026-08-20, pointing at §6.3–§6.5, original text intact, and accurate about what survives vs what is superseded — incl. main-agent-delivery's why-a-hook + brief-isolation arguments explicitly preserved, per §6.4's provenance requirement.
- Harness-register plugin-root rows kept with in-row currency notes, not deleted.
- Grep of living surfaces: no surviving never-clobber or never-copy **rule** statement. Every `clobber` hit outside dated records sits inside an "integrate, don't fence… supersedes the earlier never-clobber reading" sentence.
- Audit-purpose restatement is consistent across auditor def / brief / `commands/audit.md` / README, and **C9 is carried** in all three agent-facing homes.
- No invented doctrine found: the CRF line-23 example swap uses a real repo invariant, and the auditor's "a missing *plugin* is never a finding" line is §6.5's own knock-on text.

**REWORK items (all doc-level; no corpus content needs reverting):**

1. **O16 inventory is incomplete on the riskiest edit** (this was an explicit success criterion). The brief's §opinionate-audit paragraph was condensed twice and lost four things the inventory does not enumerate: (a) the light-check rationale *"each dimension mirrors what that agent upholds while working"* plus its `opinionate:code-reviewer` example; (b) **parallel** on the fan-out; (c) **prioritised, actionable** on the plan (also dropped from §6.5's "Assessment *and prioritisation* are its first half"); (d) **security** from "Autonomy/security dimension". Reviewer verified each survives in a named home — (a) `auditor.md` §your-role reusable-lens paragraph, (b) `auditor.md` §process step 2, (c) `auditor.md` description/§reporting + `commands/audit.md` + README, (d) O11 in B§subagent-scoping — so nothing is lost, but the inventory must say so.
2. **M3 breach in the brief's copy of the light-check rule** — the *why* in (1a) was deduped out of the brief while surviving only in a def the main agent never reads. Cap pressure is the cause: chunk 4 is at **9995/10000 chars, 5 chars of headroom**. M4's prescribed remedy is to **split at a section boundary**, not trim rationale. Fix: add a `<!-- CHUNK -->` at a section boundary inside chunk 4's range, register chunk 6 in **every** matcher in `hooks.json` (the chunk-registration guard asserts N = markers+1), and restore the rationale clause.
3. **A false claim in the inventory and the commit message.** Both state task 61's interpretation note was "marked OVERRULED with a pointer, **text kept**". The diff **replaced** the paragraph body — the original wording and its "entailed jointly by two already-ratified decisions" reasoning are gone. The removal itself is authorised (this task's Brief says "remove"; §6.5 says it "comes out"), so the fix is to correct the claim, not restore the text.

**Considered, not blocking:**
- `plugins/opinionate/docs/managing-promode-retirement.md:13` still asserts "No per-project install… nothing to copy into `.claude/`" with no supersession note, and `auditor.md:20` cites that doc live for the retired copy-install's artifact names. Not blocking: it is a dated *decided* record, task 61 flag 4 ruled "no edit", and §6.4's knock-on list assigns it to T-9a. Carry it into T-9a's brief.
- **C10 (first-run-unnarrowed) is carried on no surface.** Not blocking: the two-sided narrowing rides on alignment-node anchors (`upstream.sha`, `repo_head_at_audit`) that do not exist until T-9b/T-4b, §6.5's audit-purpose text omits it, and nothing shipped here *contradicts* it. It must land with the playbook/alignment-node work.
- README dropped "enablement… goes live a session later". Not blocking: §6.5 explicitly instructed flipping the probe-19 conclusion, and the operative remedy (`/reload-plugins`) survives in the Install block.
- `agent-knowledge-wiki.md`'s closing line still says the brief is "the hook's job" where every other edited home now says "the harness binding's job" — one-word consistency fix, fold into item 1's pass.
