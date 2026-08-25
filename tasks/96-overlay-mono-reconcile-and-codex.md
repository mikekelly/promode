# Task 96 — overlay-mono: reconcile the staged install to current upstream + derive the Codex realisation

## Brief
- **Orient** — audit `docs/audits/2026-08-24-overlay-mono-first-field-audit.md` (Now items 1, 2, 7: reconcile; fix the alignment check's SessionStart blind spot; correct the alignment node's four false self-counts before the owner reviews); `INSTALL.md` (the entry runbook); `playbooks/codex.md` + `goals/GOALS.md` (per-goal Codex bindings and grades); the target worktree /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/overlay-mono-opinionate (branch `opinionate/first-reconcile`, HEAD `b2ecbd61`, 51-file staged diff). Owner decision 2026-08-25: **Codex IS a target for overlay-mono.**
- **Specify** — in the target worktree, all changes STAGED (`git add`), **never committed** (owner's standing rule): (1) re-run the install/reconcile against current opinionate HEAD (task 95's consumer-safe inliner) — expect ~22 files, chunk 1 shrinks; (2) fix `tools/check-opinionate-alignment.sh` so deleting the SessionStart registration fails it (plant the real defect to prove red — T2); (3) re-measure and correct every self-count in the staged alignment node (P1(i)); (4) **derive the Codex realisation**: per goal, bind per the Codex playbook where graded, mark honestly `unbound`/`degraded` where the playbook says so — never claim past the grade; AGENTS.md-rooted orientation aliasing the same graph; reconcile or retire the stale `.codex/promode` tree and the voluntary-surface skills that duplicate routed docs (M5) — judgement, every removal staged and listed; record the Codex realisation in the alignment node with per-goal grades.
- **Why** — the pin is 249 commits stale and the audit showed it failing exactly as the missing clauses predict; the owner reviews the staged diff as the gate, so what is staged must be true (P1) and complete for both target harnesses.
- **Verified vs assumed** — *Verified:* owner ratified Codex as a target; the audit's findings. *Assumed:* the stale-`.codex`/skills disposition is proposal-grade — stage it, list it, the owner's diff review decides.
- **Not / exit** — NO `git commit`/`push`/`stash` anywhere under overlay-mono; no edits outside the target worktree except this task doc + a findings note if needed; do not touch overlay-mono's other worktrees; the opinionate repo is read-only for you except this task doc. Exit: staged tree consistent, alignment node true, both harnesses realised with honest grades, Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — staged-only; the owner's staged-diff review is the gate · **Established facts** — Codex is a target (owner, 2026-08-25); no `codex` binary exists in this environment, so nothing Codex-side has external evidence · **Pending goals / next step** — DONE, awaiting the owner's review in overlay-mono

## Outcome

**Done 2026-08-25.** All four deliverables staged in the overlay-mono worktree. **Nothing
committed, pushed or stashed there** — `HEAD` is still `b2ecbd61`, 0 commits, 0 stashes, no
unstaged or untracked residue. **109 files staged, +6688/−1028**: task 74's 51 and task 97's 18
untouched, plus this task's 40 (26 added, 19 deleted — 3 of which git renders as renames — and
`CLAUDE.md` modified; the 46 re-inlined `.claude/` copies were already staged as adds).

### 1. Reconcile — `0a8a6736` → `5d27a970` (249 commits, 45 touching `methodology/`)

Ran task 95's consumer-safe inliner (`METHODOLOGY_DIR`/`CLAUDE_DIR` overrides) at current HEAD.
**22 files rewritten, 24 already current**; all 24 of the latter had their C8 banner **upgraded in
place** to carry the origin clause, keeping their original tag/SHA/date — without which 43 of the
46 copies would still cite paths no consumer can resolve. **No re-chunking** (5 markers → 6 chunks,
unchanged), **no settings change owed**, and **chunk 1 fell 9,847 → 7,782 chars** (98.5% of the cap
→ 78%; longest is now chunk 3 at 9,412). Manifest rewritten with
`check-alignment-node.sh --write-manifest`; the project's own gate reports 46/46 matching. The
project's own `.claude/agents/argent-environment-inspector.md` and `agents/references/` survived
untouched (task 75's ownership-is-the-banner rule, working).

### 2. The gate's blind spot — red first, on the planted real defect

`tools/check-opinionate-alignment.probe.sh` (new) copies the real install into a throwaway tree,
plants each **real** defect, and runs the **real** gate — no synthetic settings fixture, per `T2`'s
subject-of-red clause. **RED first**: 5 of 7 cases passed green against the unfixed gate (the whole
`SessionStart` key deleted, the key emptied, `Stop` deleted, a matcher pointing at a missing script,
a matcher pointing at a different brief), with the untouched control GREEN and the
partial-chunk-drop case already RED. Fixed (I-1/I-8/I-9): the matcher rows are materialised and
their presence asserted before the loop is trusted; `args[0]`/`args[1]` are cross-checked against
this install's hook and brief; the `Stop` registration is checked. **The probe then caught a real
bug in the fix** — a glob `*0*` read `additionalContextLimit: 4000` as a pass. Now **11/11**, and
the gate is green on the real tree.

### 3. Self-counts — every claim in the node re-measured

I-4 `19 defs declare model+effort` → **19 `model:`, 8 `effort:`**. I-5 `28 subtree launchpads` →
**29** (30 `CLAUDE.md`, one is the root; also +2 since the audit, from task 97). I-6 `7 codex docs`
→ **8**. I-7 `roughly fifty skills, about a dozen overlapping` → **66 / 65**, **47** vendored from
`coreyhaines31/marketingskills`, against **10** routed marketing docs; all 13 named skills exist.
Also corrected: G2's note claimed no not-applicable token existed — `met-no-artifact` was minted
upstream in task 77, so the row is now `met-no-artifact`. K-2's stale `design/` certification
withdrawn from the node **and** from root `CLAUDE.md` (the bullet, its broken link, and the mapping
row); K-3's mapping row narrowed to `K1` with `K6` explained; K-8's `~36` → **32**; K-9's `O20` row
qualified with the 12-of-163 exception named. Every number above was measured in this run, not
carried across.

### 4. Codex realised — 13 goals, honest grades, `.codex/promode` retired

Everything is `realised: derived` (upstream ships no Codex reference), and **no `codex` binary was
run**, so `harness.codex.version_last_verified` reads `none-run-here` rather than borrowing
upstream's `0.148.0`. Written: 19 `.codex/agents/opinionate_*.toml` **generated** by
`tools/gen-codex-roles.sh` from the copied defs (so the roster reproduces, which is the only drift
check a derived carrier can have); `.codex/hooks/opinionate-main-context.sh` + `.codex/hooks.json`
delivering the whole brief with `additionalContextLimit: 0` (chunking does not port — the failure
here is middle-elision); a four-fact preamble on every role and a four-gap header on the brief, so
Claude-Code-compiled prose does not hand a Codex orchestrator a borrowed default; `.codex/README.md`
for the two grants. **Not written:** `.codex/config.toml` (the project's own, argent-managed), any
`AGENTS.md` content (all 30 `CLAUDE.md` files already carry an `AGENTS.md` symlink — G4 needed no
write, and no `AGENTS.override.md` exists), and **no G8 carrier at all** (`Stop` stdout reaches
nobody here; the named gap beats a mechanism known not to deliver). **Removed, staged:**
`.codex/promode/` (8 docs) + 11 `promode_*.toml` — `M6` residue of `$promode-codex:sync`, `M5` for
its `$promode-codex:activate` surface, and stale on its face. Q1 being answered is what turned
task 74's "de-targeting" objection into "replacing a superseded install of the same harness".
Gate extended with three Codex checks; probe extended with four Codex cases.

**Per-goal Codex grades** (binding from upstream `goals/GOALS.md`, verified by the node guard):
G1 verified/blocked-user-step · G2 degraded/met-no-artifact · G3 verified/blocked-user-step ·
G4 verified/installed-unverified · G5 verified/blocked-user-step · G6 degraded/blocked-user-step ·
G7 degraded/blocked-user-step · **G8 degraded/absent** · G9 verified/blocked-user-step ·
**G10 unbound/installed-unverified** · G11 verified/blocked-user-step · **G12 unbound/absent** ·
G13 unbound/installed-unverified.

### Left to the owner, with the numbers corrected rather than a call made

The 66 skills duplicating the routed marketing docs are **not deleted** — they are the project's
own, 47 vendored, and may serve non-agent uses (`§7` rule 4). What this run did instead: corrected
the counts before the question is put, settled *precedence* where it is free (every Codex role is
told the routed doc outranks the listing), and added the new evidence Codex makes relevant — those
descriptions register **while the project is untrusted**, ≥39,306 bytes into every session. And the
**three Codex model ids are unverified against any account**: carried from the retired promode
roster, editable in one rung table at the top of `tools/gen-codex-roles.sh`.

### Not verified / assumptions

- **No `codex` binary in this environment.** Nothing Codex-side has external evidence: `hooks/list`
  unread, no rollout inspected, no sentinel planted. The role TOML parses (`tomllib`, 19/19) and
  the brief carrier was driven by hand with real payload shapes — that is static, not firing.
- **Unmeasured, and not designed around:** whether a project hook's command resolves a relative
  path (the command resolves the repo root itself instead); whether Codex tolerates the role-name
  underscore convention (taken from the repo's own promode prior art); whether the omitted-model
  inherit behaviour holds (documented, unprobed — the failure mode if not is a fallback to the
  harness default, chosen over hardcoding above the user's ceiling).
- **Extended past the literal brief line** for deliverable 3: the audit's Now item 7 also covers
  K-2/K-3/K-8/K-9 in root `CLAUDE.md`, which nobody else holds and which the node's own
  certifications repeat. Done, and named here rather than left half-finished.
- **Flagged, not fixed** (`P10`): finding I-10 — the `enabledPlugins` check reads only
  `.claude/settings.json`, while `.claude/settings.local.json:10` carries `"enabledPlugins": {}`.
  Harmless today, invisible to the guard if repopulated. Outside Now item 2's I-1/I-8/I-9.
- No overlay-mono suite was run (no installed deps, and read-only-ish scope); the only executions
  were the two opinionate gates, the upstream node guard, the inliner, and the generator.
