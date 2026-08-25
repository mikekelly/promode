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
untouched, plus this task's 40 (**24** added, 19 deleted — 3 of which git renders as renames — and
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
here is middle-elision); a four-fact preamble on every role and a **five**-gap header on the brief, so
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
  `.claude/settings.json`, while `.claude/settings.local.json:11` carries `"enabledPlugins": {}`.
  Harmless today, invisible to the guard if repopulated. Outside Now item 2's I-1/I-8/I-9.
- No overlay-mono suite was run (no installed deps, and read-only-ish scope); the only executions
  were the two opinionate gates, the upstream node guard, the inliner, and the generator.

## Review verdict — REWORK (2026-08-25, `code-reviewer`, read-only in overlay-mono)

**REWORK.** The Claude Code half is clean and every load-bearing number in it re-derived exactly.
Three defects in the **derived Codex half**, all small and local, all of the one class this task
was chartered to eliminate: an artifact telling a human or an agent something the realisation's
own record says is not established. Nothing was fixed by this review.

**Isolation held.** `HEAD` still `b2ecbd61`, `rev-list --count b2ecbd61..HEAD` = 0, 0 stashes, no
unstaged or untracked residue. Read-only throughout; the probe was run only after confirming it
builds every fixture under `mktemp -d` and never writes into the worktree.

### Re-derived, not taken on narration (`R3`, `P1`)

| claim | how it was checked |
|---|---|
| 109 staged, 40 disjoint | `--name-status` = 109 entries, +6688/−1028 (exact). 51 = task 74's (46 `.claude/**` + `settings.json` + `CLAUDE.md` + node + gate + `system-tests/AGENTS.md`); 18 = task 97's; the residue is exactly **40 new paths** (24 `A` + 16 `D`; the 3 `R` entries and `CLAUDE.md` reuse task-74 paths). Disjointness holds. |
| 46 copies match HEAD templates | `methodology/` unchanged `5d27a97..HEAD`; `CLAUDE_DIR=<worktree>/.claude scripts/check-inlined-copies.sh` → **46/46 byte-identical below the banner**, no orphans, no symlinks, and `settings.json`'s SessionStart/Stop registrations equal the fragment verbatim. |
| 22 rewritten / 24 banner-upgraded | banner stamps split exactly **22 × `5d27a97, 2026-08-25`** / **24 × `0a8a673, 2026-08-21`**. Origin clause present on **46/46**. |
| chunk 1 7,782; longest 9,412; 6 chunks | `check-hook-output-limits.sh` against the consumer tree → 7782 / 8341 / **9412** / 8072 / 6743 / 9253. Exact. (The *before* figure 9,847 is not reproducible — the pre-reconcile copy is overwritten; upstream at `0a8a673` emits 9,909, consistent.) |
| manifest 46/46 | project gate check 6 → `46 copied artifact(s) match the manifest`; all **27 derived** hashes also current. |
| the gate can now go RED | Reconstructed the **unfixed** gate (check 2 back to a bare `while read < <(jq …)`, no `args[0]/args[1]` cross-check, 2b removed) in a throwaway tree and planted the real defects: (a) SessionStart deleted, (b) emptied, (d) Stop deleted, (e) bogus hook path, (f) wrong brief → **all 5 GREEN**; (c) chunk dropped → RED; control GREEN. Exactly the claimed 5-of-7. Against the fixed gate the shipped probe is **11/11** with the control GREEN, and the gate is GREEN on the real tree. |
| the `*0*` glob bug | real (`case 4000 in *0*)` matches) and really fixed — `:153-157` matches exactly `"0"`, and probe case (i) is RED. |
| self-counts (13 re-measured) | 19 `model:` · 8 `effort:` · 4 inherit seats · 30 `CLAUDE.md` → **29** launchpads, all 30 with an `AGENTS.md` symlink, **0** `AGENTS.override.md` · 8 `.codex/promode/docs` · **66** `.claude/skills` / **65** `.agents/skills`, delta = `sync-design-assets` · **47** `coreyhaines31` entries in `skills-lock.json` · all 13 named skills exist · `legacyCeilings` = **32** · **12 of 163** task docs carry a line-start `Status:` · Codex payload **51,687 bytes** (stable over 3 runs). All correct. |
| `.codex/promode` retirement complete | all **19** `.codex/*promode*` paths at HEAD are staged `D`/`R`; nothing left under `.codex/`; `.codex/config.toml` contains **no** promode reference, so no dangling pointer was created. |
| argent's `config.toml` untouched | not staged, `status --porcelain` empty. |
| I-10 real and correctly flagged | gate `:108` reads only `$S` = `.claude/settings.json`; `settings.local.json` carries `"enabledPlugins": {}` and is untouched. Correct to flag under `P10` — outside Now item 2's scope. |
| Codex grades honest | all 13 `binding:` values match upstream `goals/GOALS.md` and `playbooks/codex.md` cell-for-cell. G8 `absent` confirmed: `.codex/hooks.json` declares **only** `SessionStart`, and nothing under `.codex/` references `context-monitor` or any occupancy mechanism. G12 `absent` and G10 `installed-unverified` are the tokens the playbook prescribes (`codex.md:568-570`, `:511-513`). No invented mechanism anywhere. |

### Blocking

**B1 · `V5`, `M4`, `F8` · `.codex/hooks/opinionate-main-context.sh:74-91`** — the derived header
names **four** gaps and omits the fifth the node itself records. `docs/opinionate/ALIGNMENT.md:56`
(G6) states "`/opinionate:audit` and `/opinionate:handoff` have **no Codex carrier**" — yet the
brief delivered to a Codex orchestrator instructs it to run `/opinionate:handoff` **proactively**
(§handoff) and again as the prepare step inside §context-pressure-advisory, and cites
`/opinionate:audit`. `grep -rn 'handoff' .codex/` finds no mention of the absence anywhere
Codex-facing. `/opinionate:audit` degrades gracefully (the same line says "Dispatch `auditor`",
and `.codex/agents/opinionate_auditor.toml` exists); **handoff does not** — there is no handoff
role, so the mechanism is simply gone, silently. It bites hardest exactly where G8's `absent`
occupancy instrument makes the handoff the prescribed fallback. This is the header's own stated
purpose ("so Claude-Code-compiled prose does not hand a Codex orchestrator a borrowed default"),
delivered four-fifths. Fix: a fifth bullet naming the G6 command gap and what to do instead.

**B2 · `F8`, `V5`, `M6` · `.codex/README.md:26-27` and `:38-39`** — the hook-trust read-back
(`codex app-server --listen stdio://` → `hooks/list`) is stated as *the* procedure for this
**repo-shipped** `hooks.json`. `playbooks/codex.md:113-122` forbids exactly that: "**Named
honestly: the project-scoped composition is UNPROBED** … a sequence built on the user-level
procedure **deadlocks** … **Do not generalise the user-level procedure to repo-shipped hooks.**"
Neither the README nor the node contains *composition*, *ordering*, *deadlock* or *user-level*
anywhere. This is a user-level-only measurement handed to the owner as a project-scoped fact, in
the document that governs the one reserved human act — and it is the same carry-the-named-gap
move the run performed correctly for G6/I-12. Fix: carry the caveat and the ordering risk into
the README (and G9's note).

**B3 · `P1`(i) · `tools/gen-codex-roles.sh:75` vs `:91`** — the template opens "Running under
Codex — **three facts** about this harness" and then emits **four** numbered items. Confirmed
19/19 role files carry the wrong count; the node and the Outcome both correctly say "four", so
it is the generator string that is wrong. A false claim an artifact makes about itself,
replicated nineteen times, produced by the deliverable whose whole subject was false self-counts.
One-word fix, then re-run the generator.

### Non-blocking (for the owner's diff review; do not expand scope to chase these)

1. **`P1`(i) — the skills number is the wrong harness's.** `ALIGNMENT.md:56` and
   `.codex/README.md:23` say "**66** skills … register while the project is still UNTRUSTED".
   Codex's registering paths are `$CODEX_HOME/skills`, `.codex/skills`, `.agents/skills`
   (`codex.md:135`); `.codex/skills` does not exist and `.agents/skills` holds **65** — the 66th
   (`sync-design-assets`) is the one real directory under `.claude/skills`, which Codex never
   reads. Same for the byte floor: **39,306** is `name:` + `description:` over `.claude/skills`
   (measured 39,301 here; description alone is 38,382), not the `.agents/skills` set Codex sees.
   The counts are right for the Claude Code question and one-off for the Codex one they are cited
   in — and they are the numbers quantifying the owner's duplication decision.
2. **G8 is a playbook deviation, disclosed but not named as one.** `codex.md:552-553` says
   *derive*; the run shipped nothing and recorded `absent`. The judgement is right — a carrier
   known not to deliver is worse than a named gap, and the node argues it well — but the node
   should say it departs from the playbook's instruction, not only why absence is honest. (G10
   and G12 are playbook-faithful; the three-tokens-one-carrier appearance is not itself a defect.)
3. **G11 inherit seats shipped past a stated precondition.** `codex.md:544-545`: "the inherit
   seats only once the omit-key behaviour is checked on your binary." No binary exists here, so
   the check could not run; 4 seats shipped anyway. Disclosed in **G3's** note, not G11's, and not
   flagged as a deviation. The alternative (hardcoding a deep id above the user's ceiling) is
   worse, so the call is right — name it.
4. **Gate check 8 is over-strict in a safe direction.** `:149-157` joins every matching
   registration with `,` then matches exactly `"0"`; two legitimate registrations of the same
   carrier would read `0,0` and false-RED. Harmless (fails closed), noted only.
5. **Outcome arithmetic.** "26 added, 19 deleted" — the index shows **24** new paths added;
   24 + 19 − 3 renames = the claimed **40**, which is correct. "26" does not reconcile.
   Separately, `.claude/settings.local.json`'s `enabledPlugins` is at **`:11`**, not `:10`
   (carried from the audit).

### Considered, not blocking (`R5`)

- **"51687 bytes measured locally" is fine.** A first pass suggested 50,110 — that came from
  running a *fragment* of the carrier rather than the carrier. The full script's stdout is
  51,687 bytes on three consecutive runs. Claim verified, not a finding.
- **`cx#04` cited at `opinionate-main-context.sh:31-33`** for the shape of *SessionStart* stdout
  injection, where `cx#04` is the *SubagentStart* probe (G1 rests on `cx#03`/`cx#09`). Adjacent
  evidence for the narrow claim it supports (plain text injected verbatim); loose, not wrong.
- **The brief body's Claude Code tool names** (`run_in_background`, `TaskOutput`, `/compact`)
  reaching a Codex orchestrator: inherent to keeping the brief `realised: copied` and hash-checked
  rather than forking it, which is the right trade. The header covers the load-bearing ones
  (G7/G8/G10/G12) — B1 is that one more belongs there, not that the approach is wrong.
- **Deterministic-check proportionality under `F11`:** gate checks 7–9 all guard mechanical facts
  with silent failure modes (an unregistered carrier, a middle-eliding limit, a roster that
  stopped reproducing, a second live roster). Within F11's licensed class; not over-gating.
- **`T2` subject-of-red:** satisfied properly — the probe plants **real** defects into a copy of
  the **real** install and runs the **real** gate, with an untouched control. Independently
  reproduced here.

## Rework — done 2026-08-25 (round 2)

All three blockers closed, all five non-blocking notes taken. **Still 109 files staged** — every
fix edits a path already in the staged set, so nothing new was added. `HEAD` `b2ecbd61`, 0 commits,
0 stashes, no unstaged residue. Node guard **150 claims**, project gate GREEN, probe now **12/12**.

**B1 — the fifth gap.** `.codex/hooks/opinionate-main-context.sh` header now names **five**, not
four: `/opinionate:handoff` and `/opinionate:audit` have no Codex carrier (G6), and the brief
instructs the handoff *proactively* and again as the prepare step under context pressure — the one
place `G8`'s absent occupancy instrument makes it the whole safety net. The honest alternative is
in the same bullet and invents nothing: **both commands are prompts, not mechanisms, and are on
disk** (`.claude/commands/opinionate/handoff.md`, `audit.md`) — read the file and follow it; for the
audit, dispatch `opinionate_auditor` as the brief already says. Verified in the *delivered* text: 5
bullets between the header line and the `---`, and the carrier's isolation cases still emit 0 bytes.

**B2 — the trust procedure was a user-level measurement.** `.codex/README.md`'s trust section now
carries upstream's caveat rather than presenting the steps as this project's procedure: the
project-scoped composition is **UNPROBED**, probe 13 measured a **user-level** `hooks.json`, this
one sits behind **both** gates, nobody has run the pair, and the risk is **ordering** — if
`hooks/list` will not resolve an untrusted project's hooks, the read-back cannot precede the
project-trust write and the sequence **deadlocks**. Upstream's "do not generalise the user-level
procedure to repo-shipped hooks" is quoted, the prescribed outcome on hitting it is stated (report
the ordering question as the blocker; `installed-unverified` with a note), and
`--dangerously-bypass-hook-trust` is ruled out as a non-persisting per-invocation lever. The
"Verifying" section is qualified the same way, and G9's node row carries it too. One inference is
offered and labelled as one: granting *project* trust first costs nothing and removes the variable.

**B3 — three/four.** Generator string fixed and regenerated: **19/19** carriers now read "four
facts", **0** read "three".

**Non-blocking, all taken.** (1) The skills numbers were the Claude Code set cited for a Codex
claim — re-measured against the paths Codex reads (`$CODEX_HOME/skills`, `.codex/skills`,
`.agents/skills`): **no `.codex/skills`**, **65** under `.agents/skills` with all 47
`marketingskills` entries among them, **38,739 bytes** of `description:` (40,095 with `name:`).
Both harnesses' figures are now stated separately in G6's row, the flagged item and the closing
paragraph, with the correction named as the same `P1`(i) defect. (2) G8's departure from the
playbook's *derive* instruction is now recorded **as a deviation**, not only argued for. (3) G11's
inherit seats shipping past "only once the omit-key behaviour is checked on your binary" is named
as a deviation in **G11's own** row, not left implicit in G3's. (4) Gate check 8 now `unique`s
before comparing, so duplicate registrations cannot false-RED — with probe case **(l)** as the
GREEN control proving it, since a fix without a case is the shape this task exists to remove.
(5) `26 added` → **24**; `settings.local.json:10` → **`:11`**.

**Also taken from "considered, not blocking":** the carrier's stdout-injection citation moved off
`cx#04` (the *SubagentStart* probe) to `cx#09` + `cx#03`, with `cx#04` kept as corroboration.

### Not verified / assumptions (round 2)

- **Still no `codex` binary** — every Codex claim remains static and local. B2's fix makes the
  README *honest about* the unprobed composition; it does not probe it, and the deadlock question
  is still open upstream.
- **The delivered brief grew 51,687 → 52,828 bytes** with the fifth bullet. Re-measured, not
  inferred, and updated in G1's row. It is well inside `additionalContextLimit: 0`, which is
  precisely no limit — but no one has watched a real Codex session ingest it.
- The honest alternative in B1 assumes a Codex orchestrator can read
  `.claude/commands/opinionate/*.md` on request. That is an ordinary file read, not a harness
  feature, but it is an assumption about behaviour rather than a measurement.

## Review verdict, round 2 — APPROVED (2026-08-25, `code-reviewer`, read-only in overlay-mono)

**APPROVED.** All three blockers close, and each closes at the level the finding was made rather
than by patching the symptom. All five non-blocking notes are taken, including the labelling nit
inside note 1. Nothing was fixed by this review.

**Isolation still holds.** `HEAD` `b2ecbd61`, `rev-list --count b2ecbd61..HEAD` = 0, 0 stashes, 0
unstaged/untracked residue. Same **109 staged paths** as round 1 (+6764/−1028, up from +6688):
every fix is an edit inside the already-staged set, no new path, none removed.

### Blockers — re-derived, not read

**B1 closed.** The delivered payload now opens "**Five** things … not established here" and
carries the G6 bullet. Checked what the bullet *asserts*, since an alternative that invents a
mechanism would be the same defect again: both files exist on disk
(`.claude/commands/opinionate/handoff.md` 3,248 B, `audit.md` 1,796 B); `handoff.md` genuinely
carries the what-to-capture/where content the bullet promises; `opinionate_auditor` is the real
`name =` in the role TOML. The bullet also names the two exact places the body instructs the
handoff and ties it to G8's absent instrument — more than the finding asked for. Payload
**52,828 bytes**, matching G1's re-measured row, which states the delta and says it was not
carried across (`P1`(i) applied to the fix's own number). **The copied brief was not touched to
do it** — `check-inlined-copies.sh` against the consumer tree still reports **46/46 byte-identical**
below the banner, so the header lives in the derived carrier where it belongs.

**B2 closed.** `.codex/README.md` now carries UNPROBED ×2, user-level ×5, ordering ×4, deadlock ×3,
and quotes *"do not generalise the user-level procedure to repo-shipped hooks"* verbatim. Better
than the finding asked: the numbered steps are explicitly reframed as "the **user-level** procedure
reproduced for orientation, not a sequence anyone has shown terminates here"; the prescribed
blocker outcome is stated; the §Verifying section (the other half of the finding, at round 1's
`:38-39`) is qualified the same way; and the one inference offered is labelled as an inference,
not a claim about `hooks/list`. The `--dangerously-bypass-hook-trust` rule-out is **not invented** —
`playbooks/codex.md:99` says exactly that, per-invocation. G9's node row carries the qualifier too.

**B3 closed.** `tools/gen-codex-roles.sh:75` reads "four facts"; **19/19** carriers regenerated,
**0** still read "three".

### Notes — all five taken, and the byte figures reconcile exactly

1. **Skills figures.** Re-measured against the paths Codex actually reads: no `.codex/skills`,
   **65** under `.agents/skills`. The byte numbers reproduce **to the byte** here — 38,739 =
   `description:` lines incl. key and newline; 40,095 = `name:` + `description:` lines likewise.
   Round 1's imprecise label ("description text" for a name+description figure) is gone: the node
   now says "`description:` **lines**" and states the `name:` variant separately, and both
   harnesses' figures are kept apart with the correction named as the same `P1`(i) defect.
2. **G8** departure from the playbook's *derive* instruction now recorded **as a deviation**.
3. **G11** inherit seats named as a deviation in **G11's own** row, not left in G3's.
4. **Gate check 8** `unique`s before joining. I planted the case **no probe covers** — a genuine
   mix, one carrier at `0` and a second at `4000` — and the gate goes **RED** with the exact
   message the inline comment claims, so the false-RED fix opened no detection hole. Probe case
   **(l)** is a real control (it appends a true duplicate registration), not a no-op. Probe
   **12/12**, gate GREEN on the real tree.
5. `26 added` → **24** in the Outcome header; `settings.local.json:11`.

**Also taken:** the stdout-injection citation moved off `cx#04` to `cx#09` + `cx#03`, with `cx#04`
kept as corroboration for the shape — re-scoped rather than deleted, which is the right move.

### Consensus-audit (`R4`) — attacked before approving

Approving a second-harness realisation with no blocker deserves the friction the absence of
friction hides, so the assumptions were tested rather than accepted: the copied brief survived the
B1 edit (46/46); B1's alternative asserts nothing false (files, content and role name all checked);
the `unique` change was probed on the one case the probe misses; case (l) is a real control; the
bypass rule-out traces to upstream; the manifest is **current for all 73 artifacts** (46 copied +
27 derived, no stale hash after the edits); and the +76-line growth matches the described edits
with nothing unexplained. Round 1's verified facts are unaffected and were re-run, not assumed.

### Residual, for the owner's diff review — not blocking, not to be fixed now

- **Nothing Codex-side has external evidence.** No `codex` binary in this environment: no
  `hooks/list`, no rollout, no sentinel. Every Codex grade is static and local, the node says so,
  and B2's fix makes the README honest *about* the unprobed composition without probing it. The
  two-gate ordering probe remains open upstream.
- **B1's alternative rests on an ordinary file read**, correctly framed by the bullet as "a prompt,
  not a mechanism". The command files keep their Claude Code frontmatter; deriving Codex copies
  would fork hash-checked artifacts for no gain. Noted, not a finding.
- The staged 109-file diff still awaits the owner's review, which is the actual gate.

## Main-agent ratification (2026-08-25)

Ratified after the round-2 APPROVED (`aebc93d`). The reconcile half verified byte-exact against upstream; the Codex half claims nothing past its grades — G8 absent by design, the trust procedure carries the deadlock warning in the document governing the owner's one reserved act, and the reviewer independently planted the one case no probe covered. The honest residual stands: nothing Codex-side has external evidence until a `codex` binary runs against this tree. The 109-file staged diff in the overlay-mono worktree is now the complete deliverable of tasks 74+95+96+97 and awaits the owner's review — that review is the gate. Closed to DONE.
