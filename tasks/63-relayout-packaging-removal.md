# Task 63 — Relayout + plugin-packaging removal (T-9a)

## Brief

- **Orient** — Spec: architecture draft rev 7 (`docs/design/2026-08-20-multiharness-architecture.md` §1, §6.4 incl. the guard-fate table, §9 T-9a; commit `8d0c4a3`), applying owner ruling 3 ("no plugin at all" — board, "Owner rulings 2026-08-20"). Precondition: task 62's wording sweep has landed and passed review (same files; never run concurrently). Kept-rule: dated records (`docs/decisions/`, `docs/design/`, `docs/audits/`, `docs/research/`, `tasks/`, `DONE.md`, findings records) are untouched — they keep old paths and names as history.
- **Specify** — Mechanical, one move: (1) `git mv plugins/opinionate methodology` (internal layout unchanged); (2) delete plugin packaging — `methodology/.claude-plugin/plugin.json` (the only manifest; confirm no root `marketplace.json` exists — rev 7 notes `cut-a-release.md` mentions one that isn't there), `.claude-plugin/` dirs; convert `hooks/hooks.json` into `hooks/settings.hooks.json`, a **template fragment** of a consumer's `.claude/settings.json` (same chunk registrations, paths native to `.claude/opinionate/...`); (3) remove every `${CLAUDE_PLUGIN_ROOT}` — templates name their repo-relative/`.claude/opinionate/` paths natively per §6.4 (no rewrite step survives); (4) retarget every living reference — root `CLAUDE.md` (keep ≤50 lines; the `@`-import path moves to `methodology/docs/opinion-register.md`), README, runbooks, the guard scripts per the §6.4 fate table (`check-hooks.sh` family defaults, chunk-registration reads the fragment, agent-gating/output-limits retarget, `check-claude-md-imports.sh` new path, component-frontmatter/json-valid narrowed as the table says, `version-in-context` → banner-placeholder check per table — or flag if that needs T-9b), CI workflow paths, probe suites' path references (`cc.sh` etc.; probe 20 and the live-load lane are marked *retire* in the table — retire them here with a note, their assertion migrates to the CC playbook's verify-step later), `.claude/settings.json`'s `enabledPlugins`/marketplace entries (this repo's own consumption moves to T-9b — leave a dated note, do not half-install); (5) `methodology/docs/managing-promode-retirement.md` (a dated decided record, moved with the tree) still asserts "nothing to copy into `.claude/`" — add a dated supersession banner pointing at owner ruling 3 / rev 7 §6.4 (kept-rule: banner only, original text intact), or move it to `docs/decisions/` as §6.4 suggests; (6) the `@`-import still guards green; all seven guard scripts + CI green. Success: suite green; grep-clean of `plugins/opinionate`, `CLAUDE_PLUGIN_ROOT`, `.claude-plugin`, `marketplace` on living surfaces with the kept-list stated; O16 inventory of every retired guard/file → its surviving home or its dated retirement note.
- **Why** — Convention-before-content, third time: goals, playbooks and the cutover must be authored under the final layout; and the plugin packaging contradicts ruling 3 every minute it remains.
- **Verified vs assumed** — Verified: rev 7 ratified; task 57's probe 20 proved the plugin form loads, so retiring it is a deliberate supersession not a loss (record it). Assumed: the guard scripts' path defaults are all `AGENTS_DIR`/`PLUGIN_ROOT`-style variables (task 55 found so) — verify by grep.
- **Not / exit** — NOT this repo's own cutover into `.claude/` (T-9b); NOT content/wording changes beyond path retargets; dated records untouched. Exit: committed with **explicit pathspecs**, suites green, inventory recorded. CR review follows; T-9b then goals extraction dispatch on APPROVED.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — blocked on task 62 + its review; pathspec commits; kept-rule
- **Established facts** — rev 7 `8d0c4a3` is the spec; plugin form proven loadable (probe 20) before retirement
- **Pending goals / next step** — dispatch after 62 clears; then T-9b (task 64), then T-2 goals

## Outcome

**Done.** `git mv plugins/opinionate methodology` executed; all plugin packaging deleted; `hooks.json` → `hooks/settings.hooks.json` (a template fragment, `${CLAUDE_PLUGIN_ROOT}` args replaced with native `.claude/opinionate/...` paths, non-schema `description` key dropped); every living `${CLAUDE_PLUGIN_ROOT}` in agent defs/docs replaced with `.claude/opinionate/...`; every living `plugins/opinionate` reference retargeted to `methodology`; all seven guards + `check-hooks.sh` (16 sibling checks) green; `check-shared-principle-checksums.sh` confirms the SE/ME body and other checksum families stayed byte-identical after the path edits. Committed with explicit pathspecs (no `git add -A`).

**Discrepancy from the brief, resolved and recorded:** rev 7's text claims "no root `marketplace.json` exists". False — `.claude-plugin/marketplace.json` *did* exist at the repo root and was deleted as packaging (git `rm`), same as `methodology/.claude-plugin/plugin.json`. `docs/design/2026-08-20-multiharness-architecture.md` is a dated record (untouched per kept-rule) so it still asserts the file's absence; flagging here rather than silently "fixing" a ratified spec.

**O16 inventory — every retired guard/file → surviving home or dated retirement note:**

| retired item | fate |
|---|---|
| `.claude-plugin/marketplace.json` (root) | deleted — no packaging on any harness |
| `methodology/.claude-plugin/plugin.json` | deleted — no packaging on any harness |
| `methodology/hooks/hooks.json` | renamed to `methodology/hooks/settings.hooks.json` (template fragment, content reshaped) |
| `scripts/bump-version.sh` | deleted — no manifest field to bump; `runbooks/cut-a-release.md` rewritten to tag-based (`git tag -a vX.Y.Z`) versioning, `RUNBOOKS.md` index entry updated to match |
| `scripts/check-version-in-context.sh`'s plugin.json-version check | narrowed to a template-side "source: banner placeholder exists" check (no manifest to compare against); the real SHA-matches-node check is a T-4b playbook verify-step, named in the script's own header |
| `methodology/hooks/opinionate-main-context.sh`'s plugin.json version read | replaced with an honest `source: unstamped (template — not yet inlined; see T-4b/T-9b)` placeholder banner — never a fabricated version |
| `scripts/check-component-frontmatter.sh`'s skills-dir leg (`SKILLS_DIR`) | retired — no `methodology/skills/` has existed since the skills-elimination migration (M5); `scripts/test-check-component-frontmatter.sh` rewritten in step (skills fixtures/cases removed, 2-arg `run_check`/`expect_*` signatures) |
| `scripts/check-json-valid.sh`'s `plugin.json`/`marketplace.json` manifest entries | removed — only `methodology/hooks/settings.hooks.json` remains to validate |
| `scripts/probes/claude-code/probes/20-shipped-plugin-marketplace-load.sh` | retired to `scripts/probes/claude-code/retired/20-shipped-plugin-marketplace-load.sh.retired` (kept, dated, out of `run.sh`'s `*.sh` glob) — retirement rationale + successor path (T-9b's live-render check, later T-4b's verify-step) recorded in the new `scripts/probes/claude-code/retired/README.md` |
| `runbooks/verify-hook-delivery.md`'s "Live probe" (`--plugin-dir`) section | replaced with a "Live-load lane — RETIRED" section, dated, naming the successor (T-9b exit check, T-4b verify-step) |
| `methodology/docs/managing-promode-retirement.md` | dated record — banner-only supersession note added at top (owner ruling 3 / rev 7 §6.4), body text kept verbatim per kept-rule |
| `.claude/settings.json`'s stale `enabledPlugins: {"opinionate@opinionate": true}` entry | left in place, NOT half-fixed — new `.claude/README.md` records why (nothing left for it to resolve against) and names T-9b as the task that removes it as part of a real cutover |
| README.md's plugin-install instructions (`/plugin marketplace add`/`/plugin install`) | replaced — "no working install for consumer projects" stated honestly, pointing at T-9b/T-4b; harness-support table row and two other stale "plugin" mentions (line ~43, ~165 pre-edit) corrected |
| `methodology/agents/auditor.md`'s "still deliver via the plugin's own SessionStart hook" claim | corrected — plugin form is fully gone (T-9a), this repo runs `methodology/hooks/` directly pending T-9b |

**Not retired (checked, correctly left as-is):** `scripts/probes/claude-code/probes/11-*`, `12-*`, `19-*.sh` and `lib/cc.sh` — these build their own synthetic plugin fixtures to test the Claude Code *harness's* generic plugin mechanism (still real, unrelated to opinionate's own packaging), not this repo's shipped plugin; `harness-register.md` rows `cc-plugin-root-expands-in-agent-def`/`cc-plugin-commands-args-and-root` — already carry task-62 currency notes ("no longer load-bearing for opinionate"), correctly left untouched; `methodology/docs/opinion-register.md` line 388 — a historical citation of probe P5's finding, left untouched; `docs/decisions/2026-07-skills-elimination.md` — dated record, untouched.

**Self-caught error:** the first blanket `plugins/opinionate` → `methodology` sed corrupted `KANBAN_BOARD.md`'s "T-9a relayout (`plugins/opinionate/` → `methodology/`...)" line into a no-op "methodology → methodology" — caught by a post-sed grep sweep for `X → X` self-references and fixed by hand (with a "— LANDED" note). Ran the same sweep across every bulk-sed'd file; no other instance found.

**Verified:** full `scripts/check-hooks.sh` (16 sibling checks incl. all probe-lib self-tests) green; `check-shared-principle-checksums.sh` green (checksum families intact); the four hook-delivery guards + `check-version-in-context.sh` individually green; grep-clean of `plugins/opinionate`, `CLAUDE_PLUGIN_ROOT`, `.claude-plugin`, `marketplace` on living surfaces (kept-list: `tasks/`, `DONE.md`, `docs/decisions/`, `docs/design/`, `docs/audits/`, `docs/research/`, `findings/`, plus the deliberately-preserved-with-banner `managing-promode-retirement.md`). Committed across the diff with explicit pathspecs in three `git add` batches (no `-A`/`.`).

**Not verified / assumptions:** did not spin up a live Claude Code session to confirm `settings.hooks.json` actually registers hooks once inlined (that's T-9b's job — this repo still runs `methodology/hooks/` directly, unchanged mechanism, confirmed only via the simulated guard scripts); did not verify the root `marketplace.json` discrepancy against any earlier commit history beyond confirming the file existed and was tracked; assumed (per the brief) that no external consumer depends on the retired `/plugin marketplace add mikekelly/opinionate` flow — the README now says so but no attempt was made to check for real installs elsewhere.

**Commit hygiene note:** landed as two commits, `1260fa1` then `0bfaca5`. The first commit's
pathspec list was built from `git diff --cached --name-only`, which reports only the *new* side
of a rename — so the old `plugins/opinionate/*` paths (and the old probe-20 path) were left
staged-as-deleted but not actually included in that commit's pathspec, leaving HEAD with both
the old and new trees present simultaneously for one commit. Caught immediately by a post-commit
`git status`/`git ls-tree` check; `0bfaca5` removes the stale old paths with their own explicit
pathspec list. Working tree is clean and `git ls-tree -r HEAD` confirms zero `plugins/` entries,
48 `methodology/` entries, as of `0bfaca5`.

No background processes left running.
