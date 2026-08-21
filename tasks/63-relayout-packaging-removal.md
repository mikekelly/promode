# Task 63 — Relayout + plugin-packaging removal (T-9a)

## Brief

- **Orient** — Spec: architecture draft rev 7 (`docs/design/2026-08-20-multiharness-architecture.md` §1, §6.4 incl. the guard-fate table, §9 T-9a; commit `8d0c4a3`), applying owner ruling 3 ("no plugin at all" — board, "Owner rulings 2026-08-20"). Precondition: task 62's wording sweep has landed and passed review (same files; never run concurrently). Kept-rule: dated records (`docs/decisions/`, `docs/design/`, `docs/audits/`, `docs/research/`, `tasks/`, `DONE.md`, findings records) are untouched — they keep old paths and names as history.
- **Specify** — Mechanical, one move: (1) `git mv plugins/opinionate methodology` (internal layout unchanged); (2) delete plugin packaging — `methodology/.claude-plugin/plugin.json` (the only manifest; confirm no root `marketplace.json` exists — rev 7 notes `cut-a-release.md` mentions one that isn't there), `.claude-plugin/` dirs; convert `hooks/hooks.json` into `hooks/settings.hooks.json`, a **template fragment** of a consumer's `.claude/settings.json` (same chunk registrations, paths native to `.claude/opinionate/...`); (3) remove every `${CLAUDE_PLUGIN_ROOT}` — templates name their repo-relative/`.claude/opinionate/` paths natively per §6.4 (no rewrite step survives); (4) retarget every living reference — root `CLAUDE.md` (keep ≤50 lines; the `@`-import path moves to `methodology/docs/opinion-register.md`), README, runbooks, the guard scripts per the §6.4 fate table (`check-hooks.sh` family defaults, chunk-registration reads the fragment, agent-gating/output-limits retarget, `check-claude-md-imports.sh` new path, component-frontmatter/json-valid narrowed as the table says, `version-in-context` → banner-placeholder check per table — or flag if that needs T-9b), CI workflow paths, probe suites' path references (`cc.sh` etc.; probe 20 and the live-load lane are marked *retire* in the table — retire them here with a note, their assertion migrates to the CC playbook's verify-step later), `.claude/settings.json`'s `enabledPlugins`/marketplace entries (this repo's own consumption moves to T-9b — leave a dated note, do not half-install); (5) the `@`-import still guards green; all seven guard scripts + CI green. Success: suite green; grep-clean of `plugins/opinionate`, `CLAUDE_PLUGIN_ROOT`, `.claude-plugin`, `marketplace` on living surfaces with the kept-list stated; O16 inventory of every retired guard/file → its surviving home or its dated retirement note.
- **Why** — Convention-before-content, third time: goals, playbooks and the cutover must be authored under the final layout; and the plugin packaging contradicts ruling 3 every minute it remains.
- **Verified vs assumed** — Verified: rev 7 ratified; task 57's probe 20 proved the plugin form loads, so retiring it is a deliberate supersession not a loss (record it). Assumed: the guard scripts' path defaults are all `AGENTS_DIR`/`PLUGIN_ROOT`-style variables (task 55 found so) — verify by grep.
- **Not / exit** — NOT this repo's own cutover into `.claude/` (T-9b); NOT content/wording changes beyond path retargets; dated records untouched. Exit: committed with **explicit pathspecs**, suites green, inventory recorded. CR review follows; T-9b then goals extraction dispatch on APPROVED.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — blocked on task 62 + its review; pathspec commits; kept-rule
- **Established facts** — rev 7 `8d0c4a3` is the spec; plugin form proven loadable (probe 20) before retirement
- **Pending goals / next step** — dispatch after 62 clears; then T-9b (task 64), then T-2 goals

## Outcome

(filled by the agent on completion)
