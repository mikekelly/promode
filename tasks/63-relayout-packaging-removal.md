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

## Review — code-reviewer, 2026-08-21 (round 1): **REWORK**

Reviewed `1260fa1` + `0bfaca5` + the current tree against the Brief and rev 7 §1/§6.4/§9 T-9a.
Narration weighted at zero (R3): every claim below was checked against the diff, the tree, or a
live run.

**Verified good (evidence, not the Outcome's word):**

- **Move complete, history preserved.** `git ls-tree -r HEAD` has **0** `plugins/` entries; no
  `plugins/` dir, no `.claude-plugin` anywhere, `git status --porcelain --ignored` clean.
  `git log --follow` walks `methodology/{OPINIONATE_MAIN_AGENT.md,docs/opinion-register.md}` and
  the retired probe back through `d1f04df`/`f3034d3`. `settings.hooks.json` does not `--follow`
  to `hooks.json` (rename + heavy content rewrite defeats similarity detection) — inherent, not
  a defect.
- **Packaging gone:** root `.claude-plugin/marketplace.json`, `methodology/.claude-plugin/plugin.json`,
  `hooks.json`, `scripts/bump-version.sh` all deleted. The author's flag that rev 7's "no root
  `marketplace.json` exists" was false is **confirmed** (it was tracked and is deleted in `1260fa1`);
  flagging rather than editing the dated spec was the right call (kept-rule).
- **`settings.hooks.json` is a correct consumer fragment:** top-level `hooks` key (merges into
  `.claude/settings.json`), 4 SessionStart matchers × chunks 1–6, `Stop` → `context-monitor.sh`;
  brief has 5 `<!-- CHUNK -->` markers → N=6, so registration is exactly complete. Non-schema
  `description` dropped. Every arg native `.claude/opinionate/...`; zero `${CLAUDE_PLUGIN_ROOT}`
  on any living surface (own grep: only negations, dated records, the banner-kept
  `managing-promode-retirement.md`, and the harness-generic probes 11/12/19 + `lib/cc.sh`, which
  test Claude Code's own plugin mechanism and correctly stay).
- **Guard-fate table honoured, and none of it vacuous** — I injected drift and confirmed RED:
  extra `<!-- CHUNK -->` → chunk-registration FAILs on all 4 matchers; banner text removed →
  version-in-context FAILs; trailing comma in the fragment → json-valid FAILs; `agent_id` grep
  neutered → agent-gating FAILs ("brief leaked to subagent"); `name:` mismatch in a real def →
  component-frontmatter FAILs; import repointed at a missing file → claude-md-imports FAILs;
  11k chars appended to the last chunk → output-limits FAILs. Tree restored after each.
  `check-hooks.sh` (16 checks) green; `test-check-component-frontmatter.sh` green after its
  skills-leg rewrite. The prefix-swap in output-limits/agent-gating is honestly documented as a
  test-harness accommodation, not a surviving rewrite step.
- **Retirements are dated with successors, not deletions:** `retired/README.md` + the
  `.sh.retired` file (outside `run.sh`'s `probes/` dir *and* its `*.sh` glob),
  `verify-hook-delivery.md`'s live-load lane marked `blocked-provisional` → T-9b/T-4b.
  `cut-a-release.md` is coherent tag-based (annotated tag, never moved, SHA is truth,
  `RUNBOOKS.md` index matches, no version field left anywhere in the tree).
- **Kept-rule honoured:** no file under `docs/{decisions,design,audits,research}/`, `DONE.md`, or
  another task doc touched; `managing-promode-retirement.md` diff is **banner-only** (zero
  deleted lines).
- **Root `CLAUDE.md` 49 lines**, `@methodology/docs/opinion-register.md` resolves, import guard
  green. CI workflow references only existing scripts and no `plugins/` path.
- **O16 inventory** matches what the diff actually retired — I diffed the name-status list
  against the table and found no retired/deleted item missing (pure path retargets legitimately
  carry no row).

**BLOCKING — one item.**

1. **Root `CLAUDE.md` (§"Where the brief + hook live") and the new `.claude/README.md` assert a
   live delivery path that does not exist, and contradict `README.md` in the same commit.**
   `CLAUDE.md`: *"Until then it still delivers straight out of `methodology/hooks/`
   (`settings.hooks.json` + `opinionate-main-context.sh`)"*. `.claude/README.md`: *"`/opinionate:audit`
   and this repo's own `SessionStart` brief delivery … run from `methodology/` directly"*.
   Both are false as of `0bfaca5`: `.claude/settings.json` has **no `hooks` key**, there is no
   `.claude/settings.local.json`, and both plugin manifests are deleted — so nothing registers
   those hooks and `/opinionate:audit` does not exist here. `settings.hooks.json` is an unmerged
   *template*, and its args point at `.claude/opinionate/...`, which does not exist until T-9b.
   `README.md`, edited in the same commit, states the truth (*"`/opinionate:audit` is not yet
   reachable in this repo's own session until T-9b lands"*), so this is an internal contradiction,
   not an interpretation gap. The pre-change sentence was true (the plugin loaded); this diff
   broke its truth condition while retargeting the paths inside it. It sits on the auto-loaded
   orientation root, where a future agent will read "delivery works" and not investigate a
   missing brief — the exact silent-drop failure class this repo's guard suite exists for.
   *Fix (two sentences):* say plainly that this repo currently has **no live brief delivery or
   command surface** — the plugin form is gone, the inlined `.claude/` copy lands in T-9b, and
   until then `scripts/check-hooks.sh` exercising the templates in place is the only delivery
   evidence (the wording `verify-hook-delivery.md` and `README.md` already use). Same correction
   in `.claude/README.md`. While there, drop or evidence the unverified *"harmless … resolves to
   nothing"* claim about the stale `enabledPlugins` entry.

**Non-blocking (noted, not gating):**

- `.claude/README.md`'s T-9b ownership story **is accurate** — `tasks/64-this-repo-cutover.md`
  exists and its scope (settings merge, `.claude/opinionate/**` copy, removing `enabledPlugins`
  in the same landing) matches. Leaving the entry rather than half-fixing it was right.
- Stale *plugin* framing survives on three living surfaces — `opinion-register.md` line 3 ("the
  plugin commands"), `discovery-to-determinism.md` line 112 ("beside this doc in the plugin's
  `docs/`"), `main-agent-delivery.md` line 12 (covered by its own rev-7 banner). Correctly out of
  task 63's scope ("NOT content/wording changes beyond path retargets") — route to the wording lane.
- `verify-hook-delivery.md` line 50 cites the retired probe at its **old** path
  (`probes/20-…sh`) and says "see the probe's own retirement note" without giving
  `retired/20-…sh.retired`; a reader following it finds nothing.
- The hook script's CHUNKING comment and `check-hook-chunk-registration.sh`'s header/failure text
  still say "hooks.json" — a filename that no longer exists.
- `README.md` line 44 says the brief arrives "in five chunks"; it is six (5 markers + 1).
  Pre-existing (`4f314af`), not introduced here.
- Accepted, spec-mandated consequence worth naming: every def-directed routed-doc read and the
  `inspect-agent.sh` path now name `.claude/opinionate/...`, which does not resolve in this
  checkout until T-9b. Correct per rev 7 §6.4 (templates carry consumer paths natively), and the
  live roster here comes from elsewhere, so nothing regresses today.
- The table's **new** "this-repo-is-aligned check" is T-9b's, not T-9a's — correctly absent.

## Review — code-reviewer, round 2: **REWORK (fixes not landed on this branch)**

The coordinator reported a fix commit on top of `0bfaca5` closing the blocking finding plus three
non-blocking items. **No such commit exists in this worktree or anywhere in this repo's history**
(narration verified against the tree, R3):

- `git log --oneline --all` tip is `a5b1054` (my round-1 verdict commit) on `96275d8` → `0bfaca5`.
  No commit between `0bfaca5` and the verdict, none after it. `git worktree list`: the other three
  checkouts sit at `c653d04`/`125b9a8`, neither a descendant of this branch.
- `git status --porcelain` is **clean** — the edits are not uncommitted-in-tree either.
- Every text the report says was changed is unchanged: root `CLAUDE.md` line 43 still reads
  *"Until then it still delivers straight out of `methodology/hooks/`"*; `.claude/README.md` lines
  20/23 still carry both *"this stale entry is harmless (there is nothing left for Claude Code to
  try to enable…)"* and *"they run from `methodology/` directly"*; `README.md` line 45 still says
  "five chunks"; `runbooks/verify-hook-delivery.md` line 50 still cites
  `scripts/probes/claude-code/probes/20-shipped-plugin-marketplace-load.sh`;
  `check-hook-chunk-registration.sh` lines 4/16/40/59 still say "hooks.json".

Nothing here judges the described edits — as described they would close the blocking finding
exactly. They are simply not on `claude/promode-inline-claudemd-ba6c58`. Land them (explicit
pathspecs) and re-request review; the round-1 checklist above is otherwise satisfied, so the
re-review is scoped to those five texts plus `CLAUDE.md` ≤ 50 lines and `check-hooks.sh` green.

## Review — code-reviewer, round 3: **APPROVED**

`dff5164` ("Task 63 review fixes: …") is now on the branch and closes the round-1 blocking
finding. Verified against the tree, not the report:

- **Blocking item closed.** Root `CLAUDE.md` line 43 now reads *"**Until T-9b (task 64) inlines
  these templates into this repo's own `.claude/`, they deliver nothing here** — the plugin
  registration is gone and `.claude/settings.json` registers no hooks; `/opinionate:audit` and the
  brief are unreachable in this checkout by design until the cutover lands."* That matches the
  measured state (`.claude/settings.json` has no `hooks` key, no `settings.local.json`, both
  manifests deleted) and no longer contradicts `README.md`. `.claude/README.md`'s closing
  paragraph is rewritten the same way, and the unevidenced *"harmless … resolves to nothing"*
  claim is replaced by the checkable *"registers nothing (both manifests are deleted)"*.
- **Non-blocking items taken:** `README.md` "five chunks" → "six" (correct: 5 markers + 1);
  `check-hook-chunk-registration.sh` header + missing-file message now name
  `hooks/settings.hooks.json`.
- **Still green, still non-vacuous after the edits:** `CLAUDE.md` 49 lines, `@`-import resolves,
  `check-hooks.sh` all 16 checks pass, and the re-touched chunk-registration guard still goes RED
  (4 matcher FAILs) on an injected unregistered `<!-- CHUNK -->` marker. `dff5164` touches exactly
  the five files reported, working tree clean.

**Two residual nits — not blocking, not re-litigating (R5), fold into any next pass:**

1. `runbooks/verify-hook-delivery.md` line 50 now cites
   `scripts/probes/claude-code/retired/20-shipped-plugin-marketplace-load.sh` — the directory is
   right but the file on disk is `20-shipped-plugin-marketplace-load.sh.retired`, so the path is
   still dead by one suffix.
2. `check-hook-chunk-registration.sh` lines 40 and 59 (the FAIL and Fix messages an agent actually
   reads when it breaks) still say "hooks.json"; only lines 4 and 16 were updated.
3. Prose dangler from the `CLAUDE.md` rewrite: the following sentence opens *"The same
   `settings.hooks.json` also wires a `Stop` hook…"*, but the replaced sentence was what named
   `settings.hooks.json` in that paragraph — "the same" now has no antecedent.

Everything from round 1 stands verified: move complete and history-preserving, all packaging gone
(incl. the root `marketplace.json` rev 7 wrongly said was absent — flagged, not silently
"corrected"), `settings.hooks.json` a correct 6-chunk × 4-matcher + Stop consumer fragment with
native paths, guard-fate table honoured with every retarget proven non-vacuous by injected drift,
retirements dated with successors, kept-rule intact, O16 inventory complete, CI paths valid.
