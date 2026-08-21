# Task 77 — fix the INSTALL.md / playbook / machinery defects the overlay-mono run found (task 74 I-1..I-7, P-2, P-3, P-4, P-6 + the verifier's addition)

## Brief
- **Orient** — `tasks/74-overlay-mono-reconcile.md` (Outcome: the 13 findings with line numbers; `### Verifier replay`: the +1 and the agree/disagree table), `INSTALL.md`, `playbooks/claude-code.md`, `docs/opinionate/alignment-node.md` (install-state vocabulary), `scripts/check-alignment-node.sh` (the env-override interface — `REPO_ROOT`/`NODE_FILE`/`CLAUDE_DIR`/`GOALS_FILE`/`INSTALL_FILE`/`METHODOLOGY_DIR` — the model for P-2/P-3), the five guards P-2 names as neither copied nor parameterised (read the Outcome for which), `scripts/check-component-frontmatter.sh` (P-4: false-fails on a valid YAML folded scalar `description: >`), `goals/GOALS.md` G12 (P-6: `worktree.baseRef` + auto-memory keys unnamed in any goal block), architecture rev 8 §5/§6.3 and C10. Tasks 75 (inliner sweep) and 76 (cap unit / chunk split) landed first — rebase on them; P-1 and P-5 are theirs, not yours.
- **Specify** — one reviewed batch, each finding closed or explicitly declined with why: **I-1** a first-class local-checkout path in §1 (the URL fetch is one of two equal entry forms; relative links must resolve in both); **I-2** the SHA pin: state what is pinned when the source is a live checkout (HEAD at read time, recorded with a `-dirty` note if the tree is dirty) — never an unachievable instruction; **I-3** reconcile §4's ask-Q1/Q2 with §7 rule 3's unattended runs (unattended = answer from config presence and record the inference as an assumption in the node; never block); **I-4** an instruction for a project carrying another harness's stale install (M6: a finding to surface — removal only when that harness is de-targeted by the human's answer); **I-5** move the trust gate before the steps it blocks, or state the ordering and why each later step is safe to stage untrusted; **I-6** the alignment node's path follows the project's graph root (the step says how to find it — `CLAUDE.md`'s links — default `docs/opinionate/` only when the project has `docs/`; the guard's `NODE_FILE` override already allows it); **I-7** an install-state token for "met, no artifact" (e.g. `met-no-artifact`) added to the closed vocabulary in the spec + guard (red-first; G2/G12 in this repo's node re-stated if they now fit it better); **P-2/P-3** every guard the playbook tells a consumer to run gets the same env-override interface, documented in one place the playbook links (a short `scripts/README` section or the spec's "running the guards against a consumer" paragraph) — or the playbook stops naming guards it can't run; **P-4** `check-component-frontmatter.sh` accepts YAML block/folded scalars (red-first fixture with `description: >`); **P-6** G12's playbook block names `worktree.baseRef: "head"` and the in-repo auto-memory keys as the reference settings it realises; **verifier +1** the derived `tools/check-opinionate-alignment.sh` pointing at a log entry that doesn't exist is overlay-mono-side (in the staged diff) — fix the *template/instruction* that produced it here if one exists, else record as owner-side. Acceptance: every finding appears in the Outcome with closed/declined + why; all guards green (`check-playbook-citations.sh`, `check-alignment-node.sh` incl. `INSTALL.md`'s summary block, `check-hooks.sh`); `CLAUDE.md` ≤ 50 lines.
- **Why** — these are the first execution-derived defects in the product's front door; each one is a place the next consumer's agent guesses. Closing them before a second consumer run is what makes the overlay-mono run worth its cost.
- **Verified vs assumed** — *Verified:* each finding independently reproduced or read-confirmed by the verifier (`5b9c6fe`). *Assumed:* the overlay-mono staged diff is not re-run here — it is the owner's to review; nothing in this task touches that worktree.
- **Not / exit** — don't touch `~/code/overlay-mono` or its worktree; no register row rewrites (a hazard row that proves wrong gets a dated note, never a rewrite); pathspec commits; `.claude/` via the inliner; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — closed-or-declined per finding; all guards green
- **Established facts** — 13 + 1 findings, verifier-confirmed; 75 + 76 landed first
- **Pending goals / next step** — fresh code-reviewer

## Outcome

### 2026-08-21 — done. Every finding closed; one deliberately reframed, none declined.

**Per finding.**

| id | verdict | what landed |
|---|---|---|
| I-1 | closed | `INSTALL.md` §1 rewritten as two equal entry forms — a fetched URL and a local checkout — each stating what relative links resolve against, and the checkout form named as the one that works today rather than a recovery. The no-network-no-checkout case keeps its two fallbacks. |
| I-2 | closed | §2 gains four rules for a live checkout: resolve HEAD **once**, treat a dirty tree as not-that-SHA (record `-dirty`), prefer `git worktree add --detach` at the resolved SHA, and re-resolve at the end — if it moved, diff and re-read. |
| I-3 | closed | §4 gains the unattended branch: infer Q1 from config presence, record the inference **as an inference** (node `note:` + first item in the report), report Q2 without recording it, and treat an unconfirmed inference as barring anything that *removes* a harness's install. |
| I-4 | closed | §5 gains "a project already carrying another harness's install": M6 makes it a finding to surface; removal is that harness's rollback path and runs only once the human's answer de-targets it; where Q1 is an unconfirmed inference, report and stop. |
| I-5 | closed | **Both halves.** The trust gate moves to a forward pointer above §1, *and* the ordering argument is stated: everything before §8 executes no repo-shipped code, so it is safe to stage untrusted; what the closed gate blocks is the verification. §6 bullet 4 carries the pointer at the line where it bites. |
| I-6 | closed | The node follows the project's own graph root — `docs/opinionate/` is the default only where a `docs/` tree exists. Three homes: `INSTALL.md` §3 (detection: search, don't assume), §9 (writing it, with `NODE_FILE=` named), and the spec's opening paragraph, which had stated the path as invariant. |
| I-7 | closed | `met-no-artifact` added to the closed install vocabulary — guard, spec, and the guard's test (red first). Same mandatory `note:` as `blocked-user-step`. Not-applicable deliberately gets **no** second token: `absent` + a note already says it, honestly. |
| P-2 | closed | Every guard the playbook names takes the same override shape, and the playbook stops pointing at them without saying how: a new cross-cutting section links `scripts/README.md`, which is the one documented home. |
| P-3 | closed | Same commit: `check-alignment-node.sh`'s interface (and every sibling's) is written down, with a worked invocation per guard, and held by a test. |
| P-4 | closed | `check-component-frontmatter.sh` reads YAML block/folded scalars; indentation that is *not* a block-scalar body still fails, with negative controls. |
| P-6 | closed (reframed on its second half) | G12's block names `worktree.baseRef: "head"` in a JSON snippet. The auto-memory keys did **not** go into G12 — they serve O35, not G12's objective, and filing them there would be PD6's post-hoc guise inside the traceability layer itself. They land in a new cross-cutting playbook section naming both keys and the in-repo requirement, with the trace stated plainly: this step serves an opinion and **no goal**, which is a flag for the owner (added to GOALS.md §Flagged for the owner), not a licence — minting a goal is ratified, never smuggled by a playbook. |
| verifier +1 | closed, owner-side | No template produced the dangling `see the ALIGNMENT.md log` comment — the derived script is the consumer's own work, so the artifact itself is overlay-mono's to fix. What upstream owned was the *instruction*: §6 bullet 5 now says a crystallised check may only cite a record that exists — write the log entry first, or state the fact in the check. |
| 75's carried flag | closed | `check-inlined-copies.sh`'s orphan sweep now follows the banner, matching the writer. Task 74's stronger remedy ("orphan = a path previously in this project's manifest") stays unimplemented — the banner rule is the storage-free approximation, and it is now the same rule on both sides. |

**Add-on (task 76's reviewer): a guard's guard for the cap check.**
`scripts/test-check-hook-output-limits.sh` — both counting branches (JSON `additionalContext` and
plain stdout), each in a UTF-8 locale **and** `LC_ALL=C`, over-cap and under-cap fixtures, a
multibyte fixture at 9,900 characters / 29,700 bytes (the only fixture that can tell a
character-counting guard from a byte-counting one), the non-empty-brief rule and its scope, and
the shipped fragment under defaults. Wired into `check-hooks.sh` and CI's *Test the checkers*
step. The two sibling hook guards (`check-hook-agent-gating.sh`,
`check-hook-chunk-registration.sh`) have the same guard's-guard gap and are **carried forward**,
not closed here.

**Red evidence, per guard change** (each red read and confirmed to be red for the stated reason):

- **P-4** — 4 valid block-scalar fixtures failed (`malformed YAML (unexpected indentation)`), and
  `description: >` with an **empty** body *passed*: the header token `>` was being recorded as the
  value. The three negative controls (nested mapping, tab-indented body, `name:` declared after a
  block scalar) were already red-flagging and stayed so.
- **I-7** — a noted `met-no-artifact` row was rejected as outside the vocabulary; the unnoted one
  failed for that same reason rather than the missing note (the harness asserts the diagnostic, so
  a fixture failing for the wrong reason is caught).
- **75's flag** — `FAIL agents/argent-environment-inspector.md ORPHAN — inlined copy with no
  template`, reproduced by hand against a copy of the real `.claude/` tree, not only through the
  harness.
- **P-2/P-3** — the load-bearing red: **every** hook guard *passed* a deliberately broken consumer
  (missing brief, dropped chunk registration, a hook that leaks to a subagent, a hook that answers
  an off-harness payload), because none of them was reading the consumer at all. Two failed
  outright: the prefix guard aborted (`no commands found under methodology/commands/`), and
  `check-alignment-node.sh` **aborted under `set -u`** on an empty `artifacts:` block —
  `ART_ROWS[@]: unbound variable` — which is the shape a node whose goals are all
  `met-no-artifact` has by construction. Both fixed.
- **Add-on** — one assertion of ten was red: a registrations file declaring no command hooks
  *passed*, printing `✓ all 0 hook output(s) non-empty and within the cap`. The other nine pin
  behaviour that was already correct, which is what a guard's guard is mostly for.

**Two defects found in passing, both fixed** (neither was in the brief): the `set -u` empty-array
abort above, and `check-inlined-copies.sh` losing its "the settings fragment must never be copied
beside the tree" assertion the moment the orphan sweep narrowed — that assertion had only ever
been a side effect of directory scope. Both of the map's deliberate exclusions are now asserted by
name, with a fixture for the one that was passing by accident.

**This repo's own node: G2 and G12 were re-read against `met-no-artifact` and left alone.** The
token is for a goal met with *nothing installed*. This repo is framework-dev: G2 is carried by the
root `CLAUDE.md` `@`-import line (a real edit, guarded by `check-claude-md-imports.sh`) and G12 by
the `worktree.baseRef` key in its own settings — both are carriers in place and unexercised, which
is what `installed-unverified` says. Re-tagging them would have been the same overstatement in the
other direction. The consumer case the token exists for is the one the playbook's G2 realisation
rule describes.

**Constraints honoured.** Nothing under `~/code/overlay-mono` or its worktree was read or written.
No register row was rewritten (the register is untouched; every dated note landed in `GOALS.md`,
the playbook, the spec or a script header). `methodology/` is untouched, so no re-inline and no
`--write-manifest` were needed — `check-inlined-copies.sh` and the alignment manifest are green
unchanged. All commits are pathspec-scoped; no `git stash`. No background processes were started.

**Acceptance.** `scripts/check-hooks.sh` exit 0 (now carrying two more tests),
`check-playbook-citations.sh` ✓ 2 playbooks / 26 blocks / 122 assertions, `check-alignment-node.sh`
✓ 82 claims incl. `INSTALL.md`'s `HARNESS-SUMMARY` block (untouched, still guard-derived),
`check-goal-citations.sh` ✓ 119 citations, `CLAUDE.md` 49 lines.

**Commits** (pathspec): `811867b` P-4 · `5633607` I-7 · `27aa6df` 75's flag · `0541e87` P-2/P-3 +
`scripts/README.md` · `caa228b` the add-on guard's guard · `24f0425` I-1..I-6, P-6, verifier +1.

### Code-reviewer round 1

**2026-08-21 — APPROVED.** Reviewed from a clean detached worktree of `4f8c155` (nothing task 77
touched has moved since; `git diff 4f8c155 HEAD` is `DONE.md`/`KANBAN_BOARD.md`/`tasks/76` only).

**Spec.** All 13 findings + the verifier's +1 + task 75's carried flag are closed, one reframed,
none declined — and each closure was re-derived against the finding's own text in task 74's
Outcome rather than against this doc's account of it (R3). Acceptance re-run, not read: all four
guards exit 0 at `4f8c155` (`check-hooks.sh` 0 · `check-playbook-citations.sh` 2/26/122 ·
`check-alignment-node.sh` 82 claims / 13 goal rows / 46 artifacts · `check-goal-citations.sh` 119),
`CLAUDE.md` is 49 lines, and the `<!-- HARNESS-SUMMARY -->` block is byte-identical across the
whole task (`diff` of the extracted block at `002f560` vs `4f8c155`: empty).

**Red-first evidence — four of five reproduced independently** against the pre-fix guard, each
reproducing the Outcome's quoted diagnostic exactly (O26/P2):

- **P-4** — 4 valid block-scalar fixtures FAILed and `description: >` with an empty body PASSed;
  the three negative controls were already red. Matches the Outcome verbatim.
- **I-7** — `FAIL G2/claude-code records install state 'met-no-artifact', which is not one of: …`,
  and the unnoted fixture failed for that reason rather than the missing note — the harness pins
  the diagnostic substring, so the wrong-reason failure is caught, as claimed.
- **75's flag** — `FAIL agents/argent-environment-inspector.md ORPHAN — inlined copy with no
  template` (and the nested `references/` file), reproduced against the real `.claude/` tree.
- **P-2/P-3** — the load-bearing one: with the documented overrides set, the **pre-fix**
  `check-hook-chunk-registration.sh` printed `✓ all matchers register every chunk 1..6` against a
  consumer whose `SessionStart[0]` had 5 of 6 registrations; the post-fix guard prints
  `FAIL startup registers chunks: [1 2 3 4 5] expected: [1 2 3 4 5 6]`. The guard was not reading
  the consumer at all, exactly as recorded.

The add-on's red (vacuous pass) I took as read, but tested the assertion that actually carries it:
re-introducing `wc -m` on the plain-stdout branch turns **exactly one** assertion red — the
`LC_ALL=C` run of the 9,900-em-dash fixture (`29700 chars (> 10000)`), while the `en_US.UTF-8` run
still passes. The fixture separates the readings for real (`wc -m` reads 29,700 under `C` and 9,900
under UTF-8; `jq length` reads 9,900 in both), so it is an independent oracle, not a recomputation
of the guard's own arithmetic (T7).

**Standards.** Mutation-tested the one change that *loosens* a check (R3 — read the deletions):
banner-scoping the orphan sweep. A bannerless project-owned file in `.claude/agents/` passes, a
banner-carrying unmapped file fails, a copied settings fragment fails by name, and the writer
(`inline-methodology.sh`) leaves both project files in place — writer and guard now state the same
rule. The sweep's new blind spot is bounded: `inline-map.sh` declares exactly two exclusions, both
asserted by name, and no bannerless file exists anywhere under `.claude/opinionate/`. The
`${ARR[@]+"${ARR[@]}"}` fix verified on bash 3.2 to preserve space-bearing elements and expand to
nothing when empty. The block-scalar reader survived attack (trailing space after `>` with an empty
body still FAILs; keys after a block scalar are still read). `test-guards-consumer-interface.sh`'s
break-and-assert half is the right shape for exactly the failure class P-2 was.

**Pathspec hygiene: clean.** 77's six commits touched no `methodology/` or `.claude/` path, and
`check-hook-output-limits.sh` at `4f8c155` is byte-identical to task 76's `ff9d684` — `caa228b`
landed before it and nothing of 76's was clobbered or swept in.

**Judgement calls, both sound.** The **P-6 reframe** is right: the auto-memory keys serve O35 and no
goal, and filing them under G12 would be PD6's post-hoc guise inside the traceability layer — the
GOALS.md *Flagged for the owner* entry states the two-way rule and leaves the mint to the owner.
The **I-6 refinement** is right on its provenance: rev 8 §3 L161 does say "**Recommendation:** one
node, `docs/opinionate/ALIGNMENT.md`", never an invariant. And **G2/G12 left `installed-unverified`
is right**: the CC playbook's G2 rule splits consumer (no artifact) from "a fork doing corpus work
in its own repo" (copy the import line **and its guard**) — this repo is the latter, and G12's
`worktree.baseRef: "head"` is genuinely in its own `settings.json`. Carriers in place, unexercised.

**Non-blocking findings** (none gates the merge):

1. **The I-6 carry-forward is recorded nowhere durable.** Rev 8 still names the fixed path at §4
   step 4 (L257), §6.5 (L341) and the file-touch table (L461); leaving it unedited is *correct* by
   this repo's own convention (dated `docs/design/` is history — the prefix guard excludes it), and
   the supersession is properly recorded in the spec's opening paragraph. But the Outcome's I-6 row
   names three homes and no carry-forward, so the next architecture revision has nothing to pick
   up. The same doc's L205 also still enumerates the install vocabulary with the retired
   `blocked-provisional` and without `met-no-artifact` — pre-existing since task 71, not 77's
   regression, same paragraph to fix.
2. **Three carry-forwards named in the Outcome are not yet on the board's `carries:` line** — the
   agent-gating and chunk-registration guard's-guard gap, and task 74's stronger P-1 remedy
   ("orphan = a path previously in this project's manifest"). A close-out act, not a rework item.
3. `scripts/README.md`'s "**Every** guard the Claude Code playbook names now takes the same shape of
   environment override" is a universal quantifier the table does not satisfy: the playbook also
   names `check-claude-md-imports.sh` (G2 block) and `check-inlined-copies.sh` (G10 block). Both are
   correctly *out* of the consumer table — the first is framework-dev-only by that block's own
   words, the second is this repo's dogfood guard — so the omission is right and the sentence is
   what is loose. Scope it to "every guard the playbook names as consumer verification".
4. **`METHODOLOGY_DIR` carries two meanings across the table's own rows** — the root the
   `.claude/opinionate/` prefix resolves to (`$PROJ/.claude/opinionate`) for the hook guards, and
   upstream's reference tree (`$UP/methodology`) for `check-alignment-node.sh`. Both are documented
   and the table gives per-guard invocations rather than exports, so it is safe as written; an
   operator who `export`s it once gets two different intents from one name. One warning line, or a
   distinct name on the hook guards.
5. `test-guards-consumer-interface.sh`'s chunk-registration break asserts on the bare substring
   `"FAIL"` where every sibling pins a real diagnostic — any failure of that guard satisfies it.
   Tighten to the guard's own message.
6. `test-check-hook-output-limits.sh` runs each assertion under `en_US.UTF-8`; a runner with only
   `C.UTF-8` generated (common on ubuntu-latest) falls back silently and half the matrix collapses
   to `C`. Harmless for detection power — `C` is the run that catches the `wc -m` regression, as
   measured above — but the test would then be quietly narrower than its header claims.
7. `check-inlined-copies.sh`'s hand-placed branch only fires on ≥2 banner lines, so a single
   `unstamped`-placeholder banner (the `handplaced` fixture) is reported as "inlined copy with no
   template (retired upstream?)". The writer distinguishes those two cases; the guard's message does
   not. It still fails — a wording gap, not a behaviour gap.

**Dismissed, with reason** (R5):

- **I-5's opening sentence** ("Everything before §8 is safe to do with the gate still closed") is
  wider than strictly true — §6 bullet 4 is a verification step living before §8. Considered, not
  blocking: the very next clause says "what the closed gate blocks is the *verification*", and §6
  bullet 4 now carries the pointer inline at the line where it bites, which is the half of the
  finding that mattered. Everything else before §8 — reading, writing, merging config, staging a
  diff — genuinely executes no repo-shipped code, which I walked §1–§7 to confirm. Smaller: the
  forward pointer says "go to §5 now", and for a cross-install (§1 fallback b) the gate you need is
  the *target* harness's, which §4 has not identified yet.
- **`met-no-artifact` is not named at the two playbook instructions that motivated it** (G2's
  realisation rule; G12's "not-applicable-with-a-note"). Considered, not blocking: the spec's two
  new paragraphs name **both goals by id** as their worked examples, INSTALL.md §3 sends you to the
  spec before writing anything into the node, and duplicating a vocabulary token into the playbook
  would fork it (K5). G12's "not-applicable-with-a-note" reads like a token and is not one — worth
  rewording to "`absent` plus a note" when that block is next touched.
- **The tab rule now rejects a tab inside block-scalar content**, which is valid YAML. Not a
  regression (the pre-fix guard rejected tabs anywhere), and conservative in the safe direction.

**Slugs served.** P2/O26 (red-first on every guard change) · T7 (the em-dash fixture as an
independent oracle) · P7 + V5 (the vacuous-pass floor and `CORPUS_SURFACE`'s per-entry existence
assertion are absence-is-a-finding written as code) · M6 (stale-install-is-a-finding, I-4) · K1/K5
(I-6's integrate-don't-fence; the node path as spec-canonical, not forked) · PD5/PD6 (P-6's
goal-trace flag instead of a smuggled goal) · M3 (every guard header carries its own why) ·
R3/R5 applied in this review.

**Not verified.** No live Claude Code session was opened, so no hook actually fired — every check
here is static, exactly as `scripts/README.md`'s own caveat states. I did not run tasks 75's or
76's suites, did not read `~/code/overlay-mono` or its worktree (out of scope), and did not run CI
— `check-hooks.sh` was run locally, so the `en_US.UTF-8` availability behind finding 6 is
unconfirmed on the runner. No background processes were started; the scratch review worktree is
removed.
