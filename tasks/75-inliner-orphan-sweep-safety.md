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

### 2026-08-21 — round 2, after REWORK (verdict `e590a4f`). Symlink class covered.

**Blocker addressed.** The `-L` branch was a real behaviour change — pre-fix the sweep printed
`removing orphan:` for a symlink and deleted it, post-fix it keeps and reports it — with **no
test behind it**: `grep -c 'ln -s'` on the harness returned 0, and the branch could be deleted
or inverted with all 23 tests still green. Untested code in the very step whose worst outcome is
unrecoverable.

**Fixture:** `.claude/agents/shared-def.md -> ../shared-def.md` — the monorepo shape (one def
authored once, linked into the harness's directory), which is the kind of repo that produced
P-1. The target deliberately carries a **clean stamp**, making it the discriminator between a
writer that tests `-L` first and one that greps *through* the link: the latter would delete a
file living outside the swept directory entirely.

**Four assertions, because three different failures hide behind "it's still there":**

| assertion | the failure it alone catches |
|---|---|
| still a symlink after the sweep | the link replaced by a real copy |
| still points at `../shared-def.md` | relinked or rewritten |
| target hash unchanged | the link resolved and the target deleted |
| reported on a non-removal line | kept, but silently |

**Red evidence — replayed, not retold.** The harness's `INLINER` is now overridable, so the
current assertions ran against the pre-fix writer at `308ca8f^` (`5b9c6fe`): **3 of the 4 new
assertions red** — `expected [symlink], got [not-a-symlink]`, `expected [../shared-def.md],
got []`, and the missing report. The fourth (target hash) passes there **honestly**: the old
sweep `rm -f`'d the *link*, never the target, so it guards the follow-the-link failure rather
than the delete-the-link one. The negative control now provokes that case too — 5 predicates,
was 3 (project file deleted · stale copy surviving · symlink replaced by a copy · target
resolved-and-deleted · missing report).

**Mutation-checked both ways the review named**, since a red replay alone would not prove the
branch is load-bearing *today*: branch deleted → 3 FAILs; condition inverted so it never fires
→ the same 3 FAILs.

**P3 fixed:** the harness's doctrine comment said "Three fixtures, one per class" while four
classes existed. Four now, with the symlink class's why beside it.

**Round-2 acceptance.** 27/27 green (was 23); `scripts/check-hooks.sh` exit 0; re-inline still
`0 written/re-stamped, 46 already current`. Commit `25e9310`.

**Closing the round-1 open question, with evidence (reviewer's non-blocking finding, verified
here independently).** The boundary paragraph above worried about a copy that predates the
banner. **That population is empty.** `git log --diff-filter=A --reverse -- .claude/agents`
names `b65fa1f` as the first commit to add anything under `.claude/agents/`, and
`git log -S INLINE_BANNER_RE -- scripts/inline-map.sh` names the *same* commit as the one that
introduced the banner. Tree and banner arrived together, so no unbannered opinionate copy has
ever existed upstream, and "no banner" can be read as "the project's" without a grandfathering
clause. That is a fact about *this* repo's history; a consumer that hand-placed defs from a
pre-inliner era would still read as project-owned — which is the safe direction.

**Carried, not fixed (out of scope).** `scripts/check-inlined-copies.sh`'s own orphan check is
still directory-scoped: it would FAIL on a project-owned file in `.claude/agents/`. Harmless
today — it is *this repo's* crystallised check on its own realisation (its header says so) and it
is **not** in `inline-map.sh`, so no consumer receives it — but the writer and the guard now
disagree about what an orphan is, and a consumer who copies the guard would inherit the old rule.
Task 74's P-1 remedy sentence ("orphan = a path previously in *this project's* manifest") is the
stronger form and is still unimplemented; the banner rule is the storage-free approximation that
needs no manifest.

### Code-reviewer round 1 — 2026-08-21 — **REWORK** (one blocking issue; the rest is sound)

Reviewed from a clean archive checkout of `5a07506`. Task 76's in-flight edits to the brief /
hook fragment / `check-hook-output-limits.sh` / probes were out of scope and not read.

**Spec axis: PASS.** Every acceptance criterion in the Brief is met and independently
re-derived, not read: the three named fixture classes are red-then-green, `check-hooks.sh`
exits 0, and this repo's re-inline is `46 file(s) … (0 written/re-stamped, 46 already current)`
with `.claude/` byte-identical (find+shasum digest `93eae512…` before and after) and
`git status` clean, so the alignment manifest is untouched. `INSTALL.md` deliberately untouched
is correct — `grep` confirms it names neither `inline-methodology.sh` nor the orphan step, so
there was no pointing sentence to amend.

**Red-first evidence: verified by replay, not by testimony (R3).** `git archive a6e7c99` (parent
`72fc239`, tests-only, 1 file) reproduces exactly the 8 failures the Outcome lists, every
survival assertion reading `got []`, with the two `a stale opinionate copy … is removed`
assertions green — so the fix demonstrably did not defang the sweep into a no-op.

**The tightened assertion is real and load-bearing (T7).** Replayed against the pre-fix sweep
output: the loose `grep -q "agents/hand-placed.md"` **passes** on the line
`removing orphan: agents/hand-placed.md` — i.e. green on the exact behaviour the fixture exists
to forbid — while the shipped
`grep -F -- … | grep -qv '^removing orphan:'` **fails**. A genuine tautological-test rescue,
correctly called.

**Mutation battery against the fix (13 mutations).** All behaved as the rule claims:
bannerless project files survive silently in `opinionate/` and `commands/opinionate/`, not just
`agents/` (the rule is directory-agnostic as advertised); a mid-file banner at line 40 is still
recognised; a `-dirty` sha is still a clean single stamp and is removed; a file whose *name*
contains `opinionate-source:` is untouched (name is not content); an unreadable file fails safe
and is kept; a leading-tab banner matches. Empty-dir prune leaves a dir holding only `.keep`.

---

#### Blocking — the symlink class is a real behaviour change with **zero** coverage, in the one code path that deletes

`inline-methodology.sh`'s `-L` branch is new behaviour, not a refactor. Replayed both ways on a
`.claude/agents/shared-def.md -> ../shared-def.md` fixture:

- pre-fix (`a6e7c99`): `removing orphan: agents/shared-def.md` — **the symlink was deleted**
- post-fix (`5a07506`): `keeping (a symlink is not a copy this script wrote): …` — survives

`grep -c 'ln -s' scripts/test-inline-methodology-merge.sh` → **0**. Nothing in the harness
seeds a symlink, so the branch that stops the sweep deleting one is unpinned: it can be deleted
or inverted and all 23 tests stay green. That is the *only* remaining way this script destroys
project content, in a task whose harness header calls the sweep "the one part of the writer
that DELETES, and so the one part whose worst failure is unrecoverable" — and a
`.claude/agents/x.md` symlink into shared content is the monorepo shape, which is precisely the
kind of repo (overlay-mono) that produced P-1. P7/T12: the finding was hardened into prose in
three places (script header, commit message, Outcome table) and into a test in none.

Second half of the same defect: the harness's own doctrine block still reads *"Three fixtures,
one per class, because the three outcomes are different"* and enumerates three, while the
script header, the commit message and the Outcome table all state **four** classes. P3 — the
tests are the documentation — so the documentation now understates the shipped rule.

**Fix (cheap, ~6 lines):** seed a symlink in `seed_sweep_fixtures` (a valid one is enough; a
broken one is a free second case), assert it survives as a symlink *and* that its target is
untouched, assert it is reported on a non-removal line, and update the three-class comment to
four. Re-run red-first against `308ca8f^` to confirm the fixture actually reds.

#### Considered, not blocking (R5)

1. **A project file that quotes a stamp verbatim at column 0 would be deleted.** Two forged
   fixtures — an agent def containing `opinionate-source: <tag> (<sha>, <date>)` at line start,
   and a project note containing `<!-- opinionate-source: v9 (deadbee, 2026-05-05) -->` — were
   both removed. Not blocking, because the anchored regex's real-world false-positive rate here
   is **zero**: grepping the whole repo with `INLINE_BANNER_RE` matches only genuine stamped
   copies and templates — no task doc, playbook, README or decision node false-matches, the
   new playbook sentence included (its `\`opinionate-source:\`` is mid-line). Both fixtures had
   to be deliberate forgeries. Worth a sentence in the script's class list if it is ever
   revisited; not worth a guard now.
2. **The "pre-banner opinionate copy" population does not exist** — the Brief's open question,
   answered with evidence rather than left assumed. `git log --diff-filter=A` shows the banner,
   `INLINE_BANNER_RE` and the whole `.claude/` copy tree were introduced in the *same* commit
   (`b65fa1f`, T-9b), so no inliner-written copy has ever lacked one. The one superseded
   mechanism that copied files landed them at `.claude/PROMODE_MAIN_AGENT.md` and
   `.claude/hooks/promode-main-context.sh` (`auditor.md`), both **outside** every
   `INLINE_OWNED_DIRS` entry — so the sweep never removed them before either, and M6's removal
   of them stays the auditor's job. The banner rule loses nothing.
3. **The carried `check-inlined-copies.sh` disagreement is correctly routed to task 77.** It
   does not bite this repo now (no unmapped files in the owned dirs) and the guard is **not** in
   `inline_map` — verified: `methodology/scripts/` holds only `inspect-agent.sh` and
   `test-fixtures`, so no consumer receives it. The writer-keeps / guard-fails-loudly split is
   also coherent by design for a hand-touched copy: the writer's own rationale is "noise some
   guard will name", and that is exactly what happens.
4. **The empty-directory prune can delete `$C/agents` itself** if a sweep empties it. Unchanged
   by this diff (comment only), and the "git cannot record an empty directory" rationale holds
   for a git-tracked consumer. Noted, not raised.

#### Not verified

Did not run the suite (R2) — the 23/23 green and the pre-fix 8-red were obtained by replaying
`test-inline-methodology-merge.sh` alone at both revisions, plus `check-hooks.sh` in the real
worktree (RC=0; the archive copy's only two failures are `check-alignment-node.sh` refusing to
resolve `audited_up_to` outside a git repo, an artifact of `git archive`, not of this diff).
Not examined: task 76's tree edits; the sweep's behaviour on a case-insensitive or
non-UTF-8 filesystem; `check-playbook-citations.sh` validates goal-id/slug integrity only, so
its green does **not** attest the new sentence's `§7 rule 4` / `P-1` citations — those were
checked by hand against `INSTALL.md` §7 and `tasks/74` P-1, and both resolve.

**Register slugs:** P2/T2 (red-first, confirmed red for the reason) · T7 (independent oracle —
the tightened assertion) · P7/T12 (crystallise the finding: the symlink class stayed prose) ·
P3 (tests are the documentation — the stale three-class block) · R2 (judged by reading and
replay, not by running the suite) · R3 (Outcome claims re-derived) · R5 (dismissed findings
stated) · M3 (the why travels in every home — done well here) · M6 (the sweep's reason to
exist, preserved) · O19 (Outcome recorded before reporting) · P12 (pathspec commits, one file
each).

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed from a clean archive checkout of `af83ee6`. The round-1 blocker is closed, and closed
by evidence I re-derived rather than read.

**Every round-2 claim replayed independently.**

| claim | how it was checked | result |
|---|---|---|
| 27/27 green | ran the harness at `af83ee6` | ✓ 27, RC 0 |
| red replay at `308ca8f^` via `INLINER` | built the pre-fix writer *inside* `scripts/` so it sources the right `inline-map.sh`, then ran the current assertions against it | ✓ **exactly 3 of 4 red** — `expected [symlink], got [not-a-symlink]`, `expected [../shared-def.md], got []`, missing report |
| the 4th passes pre-fix *honestly* | same replay | ✓ `ok  the symlink's target … is untouched` — the old sweep `rm -f`'d the link, not the target, exactly as disclosed |
| branch deleted → 3 FAILs | 3-line excision of the `-L` block | ✓ 3 FAILs, and only those 3 |
| condition inverted → 3 FAILs | `[ -L "$f" ] && false` | ✓ 3 FAILs, same 3 |
| doctrine comment → four classes | read | ✓ four, each with its why |
| pre-banner population empty | re-ran both `git log` queries | ✓ `b65fa1f` adds `.claude/agents/` **and** introduces `INLINE_BANNER_RE` |
| re-inline unchanged | ran it on this repo | ✓ `46 file(s) … (0 written/re-stamped, 46 already current)`, `.claude/` digest identical |
| `check-hooks.sh` exit 0 | ran at `af83ee6` | ✓ only the two known `git archive` artifacts (`check-alignment-node.sh` cannot resolve `audited_up_to` outside a git repo) |

**The stamped target is a real discriminator, not decoration — proved, not accepted.** The
fixture's justification is that a target carrying a clean stamp separates a writer that tests
`-L` first from one that greps through the link. Tested by removing the discriminator: with the
`-L` branch deleted, the shipped fixture yields **3 FAILs**; the identical fixture with the
stamp stripped from the target yields **1**. The stamp triples the mutant's visibility. Good
fixture design, and the kind of claim worth attacking before approving rather than after.

**Assertion set: no redundancy, no tautology (T7).** Four assertions, four distinct failures —
verified by construction, since the three mutants each red a *different* subset. "Still there"
alone would pass a writer that replaced the link with a real copy; `-L` plus `readlink` would
both pass while the target was resolved away; and the non-removal report line catches a silent
keep. The extended negative control (5 predicates, was 3) is what provokes the target-hash
assertion, which no real writer shape can red — correctly disclosed rather than dressed up.

**`INLINER` override — the CI question, answered.** It cannot silently point CI at the wrong
writer: `grep -rn INLINER` finds it set nowhere in the repo but the harness's own default, and
`.github/workflows/hook-output-limits.yml` declares no `env:` block, running
`./scripts/check-hooks.sh` on a fresh runner. Probed the failure mode directly —
`INLINER=/bin/true` yields 10 FAILs and RC 1, so a bogus writer does not blind-pass. The
override is also the same shape as the pre-existing `METHODOLOGY_DIR` / `CLAUDE_DIR` overrides
this harness already ships, so it adds no new exposure class.

**Commit hygiene.** `25e9310` touches `scripts/test-inline-methodology-merge.sh` only;
`af83ee6` touches this doc only. No foreign hunk — task 77's in-flight guard edits
(`check-alignment-node.sh`, `check-hook-*.sh`, `check-inlined-copies.sh`,
`test-check-inlined-copies.sh`, `check-no-plugin-prefixed-agent-names.sh`,
`test-guards-consumer-interface.sh`) are all uncommitted working-tree state and none of them
appears in either commit.

#### Non-blocking (R5 — stated, not silent)

1. **One sentence overstates by a step.** "a writer that grepped through the link … would delete
   a file living outside the swept directory entirely" appears in the harness comment, the
   commit message and the Outcome. Measured: a grep-through-link writer `rm -f`s the *link*; the
   target survives (mutant 1 leaves the target-hash assertion green, and so does the pre-fix
   writer). The accurate form is that it **decides** on content outside the swept dir — and that
   is still exactly why the stamped target earns its place, as the 3-vs-1 result above shows.
   Worth a word-level fix whenever this file is next touched; M3 wants the why to travel, and a
   travelling why should be true.
2. **The harness never names the writer it exercised.** `✓ all 27 settings-merge tests pass`
   does not itself attest that `scripts/inline-methodology.sh` is what passed. One
   `echo "writer under test: $INLINER"` would make a green line self-describing. Theoretical
   today (see above), cheap whenever convenient.
3. **The idempotence re-run still spot-checks one survivor (`own_a`).** The symlink is the
   fixture where a second pass could most plausibly differ. Nice-to-have, not a gap: the sweep
   is stateless and the shape predates this round.

#### Not verified

Did not run the suite (R2) — every figure above comes from replaying
`test-inline-methodology-merge.sh` under four writers (shipped, pre-fix `308ca8f^`, two
mutants, plus `/bin/true`) and `check-hooks.sh` in the `af83ee6` archive. `check-hooks.sh` was
**not** re-run in the live worktree this round because task 77 has six guard scripts dirty
there, which would confound the result; the archive run is the clean measurement. Not examined:
task 77's or task 76's changes; `ln -sfn` / bare `readlink` behaviour was reasoned as portable
across BSD and GNU but exercised only on macOS.

**Register slugs:** P2/T2 (red replayed, red for the reason) · T7 (four assertions, four
distinct failures; the discriminator proved by mutation) · P7/T12 (the finding is now a test,
not prose) · P3 (doctrine comment matches the shipped rule) · R2 (judged by reading and replay)
· R3 (no claim taken on narration — the design rationale itself was attacked) · R4
(consensus-audit: the frictionless parts were re-attacked before approving) · R5 (dismissals
stated) · P14/V5 (the author disclosed the assertion no real writer can red, rather than
implying it was earned) · M3 · O19 · P12.
