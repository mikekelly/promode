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
