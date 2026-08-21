# Task 66 — bare agent dispatch names (drop the `opinionate:` plugin-namespace prefix)

## Brief
- **Orient** — `tasks/64-this-repo-cutover.md` Outcome (decision 1: the harness reserves `:` for plugin-scoped identifiers and rejects a project def whose `name:` contains one — docs + binary-verified on 2.1.237); the inlined install under `.claude/` (defs exposed flat under bare names); `scripts/inline-methodology.sh` / `scripts/check-inlined-copies.sh`; `scripts/check-hooks.sh` (the whole guard suite, incl. hook output limits and the shared-principle checksum families); `runbooks/sync-a-shared-principle.md`.
- **Specify** — one sweep: every *dispatch reference* to an opinionate agent in the methodology corpus and its consumer-facing docs reads the **bare def name** (`senior-engineer`, `code-reviewer`, …), never `opinionate:<agent>`. Surface: `methodology/OPINIONATE_MAIN_AGENT.md` (§delegation-map and every in-prose reference), `methodology/agents/*.md` (auditor, agent-analyzer, constraint-reinforcer — and any other def found by grep), `methodology/commands/audit.md`, `methodology/docs/*.md` (d2d, ui-state-graph-edt, main-agent-delivery, opinion-register, and any other), `README.md`, `CLAUDE.md`, `.claude/README.md`, `scripts/inline-map.sh` if it carries names, then re-run `scripts/inline-methodology.sh` so the `.claude/` copies follow. Acceptance: (1) `grep -rn 'opinionate:[a-z]' methodology/ README.md CLAUDE.md .claude/` returns **only** the two command names `/opinionate:audit` and `/opinionate:handoff`; (2) `scripts/check-hooks.sh` fully green (checksum families stay byte-identical because the same replacement hits every home; chunk sizes only shrink); (3) a one-line note in the brief's §delegation-map or `main-agent-delivery.md` — wherever the naming is explained — states *why* names are bare (harness reserves `:` for plugins; the prefix was a plugin-namespace artifact; commands keep theirs because `.claude/commands/opinionate/` namespaces them) with the 2.1.237 date; (4) a deterministic guard: extend an existing check (or add `scripts/check-no-plugin-prefixed-agent-names.sh` wired into `check-hooks.sh` + CI) that fails on any `opinionate:<name>` in the corpus surface that is not one of the two commands — write it red-first against the current tree.
- **Why** — a dispatch name that the harness cannot resolve is a silent routing failure: the main agent asks for `opinionate:code-reviewer`, gets "unknown agent", and either falls back to `general-purpose` (no methodology) or does the work itself — exactly the leak the roster exists to prevent (register O13/M0: the tier recommendation is structural, not forgettable). Bare names were ruled (orchestrator, 2026-08-21) over an `opinionate-` hyphen prefix: the harness exposes project defs under their bare `name:`, the roster names are distinctive enough that collision with a project's own defs is unlikely, and where one occurs the reconcile's judgement rule handles it; the source banner — not the name — is what identifies an opinionate file.
- **Verified vs assumed** — *Verified:* `:` rejected in a project def `name:` (task 64, docs + binary). Commands under `.claude/commands/opinionate/` keep `/opinionate:audit` (observed in a session inventory, recorded `provisional` — do not touch the command names). *Assumed:* no def, script, or test keys off the prefixed form at runtime — grep `scripts/` to confirm, and report if one does.
- **Not / exit** — Do NOT touch dated records: anything under `scripts/probes/*/findings/`, `docs/decisions/`, `docs/design/*` dated drafts, `DONE.md`, `tasks/` (other than your own Outcome), or the harness/model registers' *verified-as-of* rows (kept-rule — history is left as written; if a register row's *statement* cites a prefixed dispatch name as current advice, supersede with a dated note rather than rewriting). Do NOT rename the two command names. Do NOT edit `.claude/` directly — edit `methodology/` then re-run the inliner. Commit with explicit pathspecs only (`git commit -- <paths>`; another agent is working in this tree on `goals/` + `scripts/check-goal-citations.sh` — never sweep its files into your commit). Kill any background process before reporting. Exit: acceptance 1–4 green, changes committed, Outcome recorded below.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — pathspec commits; kept-rule for dated records; commands keep their prefix
- **Established facts** — ~200 prefixed occurrences across the tree; ~74 on the corpus surface per task 64; the brief is 6 chunks, each < 10k
- **Pending goals / next step** — sweep → guard → inline → commit → Outcome

## Outcome
Delivered 2026-08-21. Every dispatch reference to an opinionate agent now reads the bare def
name; the two slash commands keep their path-derived prefix.

**Constraint for later agents** — the naming rule is now deterministic, not advisory:
`scripts/check-no-plugin-prefixed-agent-names.sh` fails on any `opinionate:<token>` across
`methodology/ README.md CLAUDE.md .claude/ runbooks/ goals/` unless the token is a file under
`methodology/commands/`. The allow-list is *derived* from that directory, so adding a command
permits its name automatically and retiring one starts failing its stale mentions — never
hardcode a pair back in. Its match class includes `<`/`>` on purpose: the first defect it
caught past plain prose was a **template placeholder** (the auditor def instructing its own
report to name an `opinionate:<agent>` executor — a generator of bad names that a plain
word-character class walks past). It runs inside `scripts/check-hooks.sh`, hence in CI.

**Red evidence (acceptance 4):** written before the sweep, run against the untouched tree, it
failed with 145 prefixed occurrences across 15 files — and passed its own negative control on
that run (it saw allowed `/opinionate:{audit|handoff}` mentions), so the failure was the real
defect and not an empty scan. Second red, after the sweep: re-inserting the auditor's
`opinionate:<agent>` placeholder failed it again; removing it went green.

**Decisions worth honouring:**
1. `methodology/docs/main-agent-delivery.md` referred to a rejected `/opinionate:activate`
   opt-in. Rephrased to "a user-typed activation-command opt-in" rather than kept as a literal:
   the exact proposed spelling lives in the dated decision node it links, and a corpus-surface
   carve-out for a command that never existed would have to be encoded in the guard forever.
2. The acceptance-3 note went in the brief's §delegation-map (not `main-agent-delivery.md`)
   because that is where the main agent reads dispatch names, so a hallucinated prefix is
   corrected at the point of use. **Chunk 1 is now 9885/10000 chars — 115 left, down from 202.**
   The note was cut twice to buy that back. The next edit to chunk 1 will likely need a new
   `<!-- CHUNK -->` marker (and its registration in `settings.hooks.json`).
3. No register row needed a dated supersession note: the register's only prefixed mentions were
   the two command names in the CMD-handoff / CMD-audit rows, which are still correct.

**Nothing keyed off the prefixed form at runtime** (the Brief's stated assumption, now checked):
no hook, settings entry, or non-probe script matches on `opinionate:<agent>`. The surviving
mentions in `scripts/probes/claude-code/probes/{12,60}-*.sh` are about the two *commands* and
are unaffected; `scripts/inline-map.sh` already documented the rule that agent defs take no
prefix.
