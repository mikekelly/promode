# Task 75 — `inline-methodology.sh` must never delete a project-owned file (task 74 finding P-1)

## Brief
- **Orient** — `scripts/inline-methodology.sh` (`INLINE_OWNED_DIRS` includes `agents`; the orphan sweep `rm -f`s every file in an owned dir that `scripts/inline-map.sh` does not name), `scripts/check-inlined-copies.sh` + `test-check-inlined-copies.sh`, `scripts/test-inline-methodology-merge.sh` (the existing harness that drives the real inliner via `METHODOLOGY_DIR`/`CLAUDE_DIR` overrides — extend it), the C8 banner (`opinionate-source: …`) every copy carries, `INSTALL.md` §7 rule 4 + Rollback rule 2 (never discard non-conflicting project content; owner ruling 2), task 74's Outcome P-1 (sandbox evidence: `agents/argent-environment-inspector.md` and `agents/references/quality-control-checklist.md` removed), `playbooks/claude-code.md` wherever it points a consumer at the map/inliner.
- **Specify** — TDD, red-first in `test-inline-methodology-merge.sh`: a consumer fixture with a project-owned def in `agents/` (no opinionate banner) and a nested `agents/references/x.md` must survive a run untouched; a stale *opinionate* copy (carries the banner, no longer mapped) is still removed; a file that carries the banner but was hand-edited is reported, not deleted (the drift guard's job). Rule: the sweep may remove only files that carry the opinionate source banner — ownership is the banner, never the directory. Update the script header (it currently scopes itself to "this repo's own `.claude/`" while being the only executable realisation of the map consumers are pointed at — say what it is safe for now) and the playbook/INSTALL.md sentence that points consumers at it, if any, to state the banner rule. Acceptance: new fixtures red then green; `check-hooks.sh` green; this repo's own re-inline still idempotent (0 written, manifest unchanged).
- **Why** — the first real-consumer run found the reference tooling would have deleted a project's own agent definitions; the whole conduct rule (change what conflicts, never discard non-conflicting knowledge) is void if the copy rung's script ignores it.
- **Verified vs assumed** — *Verified:* the deletion in a sandbox copy of overlay-mono (task 74 Outcome). *Assumed:* no consumer has run the script yet (this repo is the only consumer; provenance for `agents` being map-owned: none found — task 74 searched).
- **Not / exit** — pathspec commits; don't touch `playbooks/` beyond the one pointing sentence; `.claude/` via the inliner only; kill background processes; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — ownership = banner
- **Established facts** — see P-1
- **Pending goals / next step** — done; see Outcome

## Outcome

### 2026-08-21 — done. The sweep deletes only what it can prove it wrote.

**The rule, as a constraint the next agent must honour.** `scripts/inline-methodology.sh`'s
orphan sweep may remove an unmapped file **only** when that file carries exactly one real C8
`opinionate-source:` banner. Ownership is the banner, never the directory. Four classes, one
deletion:

| class | tell | outcome |
|---|---|---|
| the project's own file | no banner line | left untouched, **and not narrated** — a writer that named every project file it walked past would bury the lines that matter |
| a retired opinionate copy | exactly one banner, not the `unstamped` placeholder | `removing orphan: <path>` (M6 — the reason the step exists) |
| hand-placed or hand-edited | a banner that is not a clean single stamp: two banners, or the `unstamped` placeholder | `keeping (opinionate banner, but hand-placed or hand-edited — reporting, not removing): <path>` |
| a symlink | `-L` | `keeping (a symlink is not a copy this script wrote): <path>` — the inliner writes real copies only, so a symlink is not ours whatever it points at |

Why the third class is kept rather than removed: the costs are asymmetric. A stale file left
behind is noise a guard will name; a deleted one is lost work. Judging a touched copy is the
drift guard's job and the human's call, not the writer's.

**What "hand-edited" is detectable as, and what it is not.** For an *unmapped* file there is no
template left to diff against, so a body edit is not observable from here — the only honest
signal is the integrity of the provenance stamp itself. The rule is therefore stated as *the
sweep deletes only a clean, singly-stamped copy*, and everything else banner-carrying is
reported. A consumer who edits a still-mapped copy is caught by the drift guard, which is where
that judgement belongs; a consumer who edits a copy whose template has since retired is
reported here and never silently deleted. Recorded as a deliberate boundary, not an oversight.

**Empty-directory prune kept**, with its why now in the script: git cannot record an empty
directory, so pruning one can never discard committed project content — it is only the shape
left behind by a removal.

**Red evidence, per fixture** (`scripts/test-inline-methodology-merge.sh`, commit `a6e7c99`;
8 failures, every one reading `got []` — the file was *gone* when hashed, not merely changed):

- `a project-owned agent def with no banner survives the sweep` — FAIL, `got []`
- `a project-owned file nested under agents/ survives the sweep` — FAIL, `got []`
- `a banner-carrying but unstamped (hand-placed) file is not deleted` — FAIL, `got []`
- `a double-stamped (hand-edited) file is not deleted` — FAIL, `got []`
- `the sweep REPORTS agents/hand-placed.md on a line that is not a removal` — FAIL
- `the sweep REPORTS agents/double-stamped.md on a line that is not a removal` — FAIL
- `the sweep says nothing about a plainly project-owned file` — FAIL (it printed
  `removing orphan: agents/argent-environment-inspector.md`)
- `re-running with project-owned files present still leaves them untouched` — FAIL, `got []`
- **green already, and must stay green:** the two `a stale opinionate copy … is removed`
  assertions — the fix must not defang the sweep into a no-op.

The two project-owned fixtures reuse the names task 74's sandbox actually lost:
`agents/argent-environment-inspector.md` and `agents/references/quality-control-checklist.md`.

**One red assertion was passing for the wrong reason and was tightened before the fix**
(same commit): `grep -q "agents/$f.md"` is satisfied by `removing orphan: agents/$f.md` — i.e.
by the exact behaviour the fixture forbids. It now requires the path on a line that is *not* a
removal.

**Negative control** added for the sweep block alongside the existing merge one: a deleted
project file, a surviving stale copy, and a missing report must each make an assertion react.

**Acceptance.** 23/23 tests green (was 12 + 8 red + 3 spurious). `scripts/check-hooks.sh`
exit 0. This repo's own re-inline is unchanged: `46 file(s) … (0 written/re-stamped, 46 already
current)`, `git status` clean for `.claude/`, alignment manifest untouched (`check-alignment-node.sh`
green inside the suite). No `keeping`/`removing` lines fire here — this repo has no unmapped
files in the owned dirs, so the output is byte-identical to before.

**Docs.** `playbooks/claude-code.md` — one sentence in G-reconcile's reference block (the place a
consumer is pointed at the writer), citing §7 rule 4 and P-1. `scripts/inline-methodology.sh`'s
header gained a *what it is safe to run against* paragraph: it writes only paths the map names and
deletes only its own banner-carrying files, and what it still is **not** is a consumer install (no
fetch, no pinned SHA, no alignment node, no judgement). `INSTALL.md` deliberately untouched — it
names the map and the manifest, never the inliner, so there was no pointing sentence to amend.

**Commits** (pathspec): `a6e7c99` red fixtures · `308ca8f` the banner-scoped sweep ·
`112ef3e` the playbook sentence.

**Carried, not fixed (out of scope).** `scripts/check-inlined-copies.sh`'s own orphan check is
still directory-scoped: it would FAIL on a project-owned file in `.claude/agents/`. Harmless
today — it is *this repo's* crystallised check on its own realisation (its header says so) and it
is **not** in `inline-map.sh`, so no consumer receives it — but the writer and the guard now
disagree about what an orphan is, and a consumer who copies the guard would inherit the old rule.
Task 74's P-1 remedy sentence ("orphan = a path previously in *this project's* manifest") is the
stronger form and is still unimplemented; the banner rule is the storage-free approximation that
needs no manifest.
