# Wave AAR — evidence pass (tasks 64–77, 2026-08-21/22)

Analyst: `promode:agent-analyzer`. Sources: `tasks/64-*.md` … `tasks/77-*.md` (author Outcomes + every
code-reviewer round verdict), `DONE.md`, `KANBAN_BOARD.md`, and this session's subagent transcripts
under `<session>/tasks/a*.output`, read with the bundled inspector / targeted `jq`/`python3` extraction
— never opened whole. This is a **verification pass over the orchestrator's own handoff testimony**
(`/var/folders/.../handoff-opinionate-buildout.md`): claims are checked against the task docs and
transcripts, not restated. Two of the handoff's claims did **not** hold up (§3, §5) — that divergence is
itself reported, per O31/AN3, even though the claim's author here is the orchestrator, not a subject
agent.

## 1. "First-round blocker was a self-referential claim outrunning its evidence" — per task, with root-cause class

The claim is **TRUE for 5 of 8**, **PARTLY TRUE for 3 of 8** — a second, equally common root-cause class
sits underneath it: **a guard/test that structurally cannot fail on the class of defect it claims to
catch**. Both classes are real and recurring; conflating them understates the guard-coverage problem.

| task | rounds | round-1 blocker(s) | root-cause class | verdict on the claim |
|---|---|---|---|---|
| 64 | 2 | (1) findings record states as fact that the harness "rejects" a colon in a def name — neither probe tested it, six sites cite a circular source; (2) the settings-merge step is untested and unguarded | (1) **asserted without measuring** — inference dressed as OBSERVED; (2) guard/test gap | **TRUE** (primary blocker) |
| 66 | 2 | (1) the guard's negative control is aggregate — a whole `SURFACE` path can vanish (`2>/dev/null` swallows it) and the guard still reports ✓, demonstrated live by moving `.claude/` aside with a real violation planted inside; (2) no `test-check-*.sh` companion, against the repo's own convention | **guard that couldn't fail** (both blockers) — non-blocking finding 1 (RED count "145/15" vs reproducible "138/16") is the self-referential-claim class, but wasn't the blocker | **PARTLY** — the actual REWORK cause was guard-coverage, not a claim about the corpus's own content |
| 67 | **4** | R1: (a) the runbook never *commands* the alignment pass — a missing instruction, not a false claim; (b) the YAML `note:` fence isn't real YAML — commas break it, contradicting the spec's own "real YAML" property. R2: a new grade-summary guard leg silently skips an unresolved label instead of failing (renamed `Codex CLI` label + wrong counts → still exit 0). R3: the node's own honesty note ("three different `-dirty` stamps") went **stale inside the commit that regenerated the very hashes beside it** — five stamps at commit time, six by HEAD. R4: APPROVED. | R1a: missing spec step; R1b + R3: **claim outran evidence** (self-referential, and R3 is the sharpest instance in the wave); R2: **guard that couldn't fail** | **TRUE**, and the reviewer's own round-4 verdict text states the pattern verbatim: *"each blocker was a claim the artifact made about itself that was not true"* |
| 68 | 2 | Three blockers, all self-referential: (1) G6's cell claims both command halves are "measured in the shipped form" — command *execution* is only measured in the retired plugin form; (2) `ALIGNMENT.md` honesty note 3 names rows ("G8, G9, G12, G13") that, re-read against their actual `install:` values, don't match the pattern it claims; (3) `INSTALL.md`'s stale grade summary line (6/7) is already wrong (9/4) the same day it was dated | **claim outran evidence**, all three | **TRUE**, strongly — cleanest confirmation in the wave besides 67 |
| 70 | 2 | A ratified owner-ruling clause ("no packaging on any harness") was dropped from all three living register homes during the restatement sweep, and the task's own O16 survival-inventory **claimed all seven clauses survived verbatim** — six did, one didn't, and the inventory reported green | **claim outran evidence** — an inventory asserting completeness that a grep disproves | **TRUE** |
| 72 | 2 | Three integrity holes in the new citation guard: (a) an unresolvable register slug (`cx-...`, no such namespace) is silently skipped, not flagged; (b) the below-record marker check is self-satisfying — the corpus's only `inconclusive` row has the word "inconclusive" inside its own slug, so stripping every real hedge from the block still passes; (c) `(caveat)` is matched block-wide, so one marker licenses every other below-record citation in the block. Reviewer proved it by reverting the fixed content alone against the *shipped* guard: still green both times. | **guard that couldn't fail** — all three, by construction rather than by a missed case | **PARTLY/FALSE for the strict class** — root cause was the guard's own detection logic, not a claim about the playbook's content (content passed spec axis clean) |
| 75 | 2 | The inliner's new orphan-sweep-safety fix ships a real, dangerous new code path (a `-L` branch that decides whether to delete a symlink) with **zero test coverage** — demonstrated live: pre-fix the sweep deletes a project symlink, post-fix it survives, and the harness (23 tests) stays green either way because nothing seeds a symlink fixture. Second half: the script's own doctrine block still says "three fixtures, one per class" while shipping four classes. | primarily **guard/test gap** (untested delete-path); secondarily **claim outran evidence** (stale "three classes" doc text understating the shipped rule) | **PARTLY** — the blocking finding was missing coverage on the one code path that deletes, not a false self-report |
| 76 | 2 | Probe 25's `confirmed` branch puts two **unlabelled inferences** inside its `OBSERVED:` span (byte-cap-refuted → "counts characters", one 9,600-char sample → "delivered intact under 10,000") where its own sibling `diverged` branch correctly labels an inference `INFERRED`; the register row dropped the `~` from a threshold that is still bracketed, not pinned; chunk 1 sits inside the never-measured band with nothing saying so | **claim outran evidence** — unlabelled inference presented as observation, hedge silently dropped | **TRUE**, cleanly — same shape as 67R3/68 |

**Not on the orchestrator's list, same pattern, worth folding in:** task **65** (not named, but round 1
REWORK) — the guard parses only the *first physical line* of a wrapped citation block, so 8 of 30 real
citations were never checked while the guard reported "92 citations" green (**guard that couldn't
fail**, same class as 66/72/75). Task **73** (not named) — round-1 blocker is a playbook line claiming
*"every artifact row on this harness carries `realised: derived` — there is no reference to compare
bytes against,"* which over-reaches the header's own narrower, correct rule and silently disables drift
detection on files that do have a reference (**claim outran evidence**, same shape as 68/76). Task **71**
(not named) — two blockers where the `derived` tag's guard support cannot record a real derivation and
silently downgrades a `derived` row to `copied` on `--write-manifest` (**guard/functionality gap**, not
a self-referential claim); a non-blocking finding (N4) is a claim-class defect (Outcome narrates the RED
evidence more strongly than the replay showed).

**Revised finding:** across the 11 tasks that had a code-review round-1 REWORK (64–68, 70–73, 75–76),
**6 blockers are cleanly "claim outran evidence"** (64, 67×2 instances, 68, 70, 76, 73) and **5 are
cleanly "a guard/test that structurally cannot fail"** (65, 66, 72, 75, 71-adjacent). These are not the
same defect wearing different clothes: the first is an authoring discipline gap (an agent writing a
sentence about its own artifact without re-deriving it), the second is a TDD discipline gap one level up
(a new checker shipped without a mutation/negative-control test proving it can fail for the reason it
claims to guard). Both are real, both recurred at roughly equal rates, and a fix aimed only at the first
(e.g. "verify every self-referential claim") would have caught 64/67/68/70/73/76 but **missed** 65/66/72/75.

**Caught only by re-derivation, not by reading:** **8 of 8** of the orchestrator's named blockers, and
all 3 of the additional ones (65, 71, 73), were found because the reviewer re-ran, re-measured, or
re-derived the artifact's claim independently rather than trusting the Outcome's narration — every
round-1 verdict opens with an explicit statement to that effect ("verified independently, not taken
from the Outcome" / "re-derived from the primary sources... not from the Outcome table" / "verified by
running, not by reading the report"), and several (64, 66, 67, 68, 70, 72, 75, 76) demonstrate it live
by mutation: planting a real violation and confirming the guard or claim fails loudly. This is the
single strongest, most consistent methodological signal in the whole wave — R2/R3's discipline held
without exception across 14 review rounds.

## 2. Review cost and the authoring-time fix

**Rounds per task** (code-reviewer only; 69 was a CTO draft ratified without a review cycle, 74 used the
verifier not the reviewer, 77 has landed but has **no recorded review verdict yet** as of this pass —
`KANBAN_BOARD.md:9` still reads "under review"):

| task | rounds | round-2+ blocker, if any |
|---|---|---|
| 64 | 2 | none — round 2 APPROVED with notes only |
| 65 | 2 | none — round 2 APPROVED |
| 66 | 2 | none — round 2 APPROVED |
| **67** | **4** | round 2: **new finding** (grade-summary guard silently skips an unresolved label — not a tightening of round 1's items). Round 3: **new finding** (honesty-note count went stale inside the very commit that changed the numbers beside it) |
| 68 | 2 | none — round 2 APPROVED |
| 70 | 2 | none — round 2 (second pass) APPROVED |
| 71 | 2 | none — round 2 APPROVED |
| 72 | 2 | none — round 2 APPROVED (all three round-1 holes closed with their own red-first control) |
| 73 | 2 | none — round 2 APPROVED |
| 75 | 2 | none — round 2 APPROVED |
| 76 | 2 | none — round 2 APPROVED |

Every task but one settled in exactly 2 rounds; round-2 findings were essentially never present — when a
task went to round 2, the round-1 fix batch closed cleanly and round 2 checked closure rather than
finding fresh defects. **Task 67 is the sole outlier at 4 rounds**, and its round-2 and round-3 findings
were genuinely *new* discoveries (not the reviewer tightening on an unfixed round-1 item) — each surfaced
only because the artifact kept changing under further edits and each edit reintroduced the same failure
shape (a claim about the node's own state that the next commit invalidated). That recurrence — the same
class of defect landing three separate times inside one task — is the strongest single piece of evidence
for a brief/def fix, because catching it once in review did not stop it from recurring in the same task.

**Where a fix could land (named, not edited — O33):**
- **A guard-authoring clause is missing from the engineer defs' TDD section.** `senior-engineer.md` /
  `mid-level-engineer.md` carry T2 (`confirm-red-for-the-reason`) and T7 (`independent-oracle`), but
  neither instructs an agent to **negative-control a new guard against a live mutation of the real
  corpus before merging** — as opposed to a synthetic fixture. Every "guard that couldn't fail" case
  (65, 66, 72, 75) shipped with fixtures that passed and would have caught nothing on the actual
  regression class; the reviewer found each by planting a real defect in a live/cloned tree. A clause
  at T2/T18's home ("for a new or changed guard, additionally demonstrate it fails against a mutation of
  the real tree, not only a synthetic fixture — a fixture-only red is not evidence the guard generalises")
  would have caught this class at authoring time.
- **A self-referential-claim discipline is missing from the reporting/Outcome guidance.** P1
  (`evidence-over-assumptions`) and P14 (`assumptions-note-in-reports`) are close but don't name the
  specific failure mode seen in 67/68/70/76/73: a sentence describing the artifact's *own* state (a
  count, a "this now measures X", "N rows carry Y", "every row is Z") is exactly the sentence a reviewer
  will re-derive and that later commits will silently invalidate. A clause near P1/P14 in the shared
  engineer body — "a claim about the artifact's own current state (a count, a completeness statement, an
  inference wearing an `OBSERVED:` label) must be re-derived at write time, not carried forward from an
  earlier draft or a plausible inference" — targets 64/67/68/70/73/76 directly. Task 67 round 3 is the
  sharpest illustration: the same commit that changed the underlying numbers left the sentence describing
  them unchanged, twice.

## 3. Shared-worktree concurrency — inventory

The wave ran with no worktree isolation between concurrent agents (O6: worktrees are for independent
parallel work; this wave was chained/dependent, so the shared checkout was correct per policy) — all
friction below is native to that choice, not a misuse of it.

- **Explicit-pathspec discipline (the primary mitigation) held, with zero sweeps into the wrong task's
  commit found where it was tested for.** Every task doc's Brief carries an explicit pathspec
  instruction and, where two tasks' files overlap, names the sibling by number (task 66's brief: *"another
  agent is working in this tree on `goals/` + `check-goal-citations.sh` — never sweep its files into
  your commit"*; task 67's brief: *"`scripts/check-hooks.sh` and the CI workflow are shared with task
  64's in-flight rework: before committing either, `git diff -- <file>` must show only your hunk"*).
  Reviewers independently verified pathspec cleanliness at nearly every round (64R2: *"no task-66/67
  file swept in"*; 67R1/R4: *"foreign-hunk-free"*; 75R2: *"no foreign hunk — task 77's in-flight guard
  edits"*). **Confirmed file-collision surfaces that were managed correctly by hand:**
  `scripts/check-no-plugin-prefixed-agent-names.sh` (64 and 66 both edit it; 64R2 flags the collision
  risk explicitly and both landed clean), `scripts/check-hook-output-limits.sh` (72/76/77 all touch it
  in sequence), `docs/opinionate/ALIGNMENT.md` / `alignment-node.md` / `INSTALL.md` / `goals/GOALS.md`
  (67, 68, 70, 71 all touch this cluster; every reviewer of 67/68/70 explicitly names which sibling's
  in-flight files it deliberately excluded from its clean checkout).

- **One confirmed real sweep: task 76's header-edit fix to `check-hook-output-limits.sh` landed inside
  task 77's commit `caa228b`, not task 76's own commit** (task 76 round-2 review, "Considered, not
  blocking" §1: *"task 77's `0541e87`/`caa228b` swept in this author's header edits... `ff9d684` says
  the file 'was swept into task 77's `caa228b` mid-flight, so the fix is committed there, not here'"*).
  The reviewer verified the content was correct regardless of which commit carried it, and both commit
  messages cross-reference each other — so it was **caught, verified, and judged non-blocking**, not
  silently absorbed. This is the one instance in the wave where the pathspec rule's protection (each
  commit names only its own paths) didn't prevent a genuine cross-task landing, because both agents were
  independently and correctly editing the *same file* in overlapping windows — pathspec discipline
  scopes a commit's contents, it does not serialise access to a shared file. **Structural fix the
  evidence supports:** not worktree isolation (this was correctly chained work) and not a blanket
  file-ownership convention (both tasks had a legitimate reason to touch the file) — the concrete gap is
  that nothing *serialised* the two edits, so whichever agent committed second captured both. A cheap,
  targeted fix: before committing a file also named as "shared" in another task's still-open brief, `git
  diff -- <file>` against the last known-good SHA and confirm the diff is exactly the agent's own hunk —
  which is already 67's and 75's practice (see above) — extended to be a standing rule rather than a
  per-brief callout.

- **`git stash -u` (untargeted, no pathspec, includes untracked files) in the shared tree: one confirmed
  live instance, correctly attributed.** Task 72's author (transcript `adb806bf86e8bdf8e`, line 145) ran
  `git stash -u >/dev/null 2>&1 && ./scripts/test-check-alignment-node.sh ...; git stash pop` to check
  whether a test failure pre-existed at HEAD — untargeted, so it would have stashed every concurrent
  agent's untracked in-flight files too. It popped clean here (matching the handoff's own note). Every
  *other* stash use found in the wave's transcripts was pathspec-scoped to a single file (task 65:
  `git stash push -q -- methodology/docs/opinion-register.md`; task 66:
  `-- methodology/OPINIONATE_MAIN_AGENT.md`; task 71's reviewer: `-- scripts/check-alignment-node.sh`,
  twice, with `--keep-index`) — the safe form. **The handoff's claim that task 75 also used `git stash
  -u` does not hold up**: no transcript associated with task 75 (engineer `a3491e62fb8e0094f`'s only
  match is this AAR's own dispatch text, not a stash command; reviewer `ae719f5e8e513cb20` has zero
  stash commands) contains any `stash` invocation. This is a testimony/evidence divergence in the
  orchestrator's own handoff, not a subject agent's self-report, but it is worth naming per O31's spirit
  — the "task 72, and task 75 used stash too" line should be corrected to "task 72, once" when the
  handoff is next revised. **Structural fix the evidence supports:** a pathspec-scoped stash (or the
  `git archive`-extract-to-a-temp-dir approach the handoff itself recommends as the replacement) is
  already what every other agent in the wave independently converged on; the risk is real but rare (1
  untargeted use in ~14 tasks) and the fix is a one-line convention ("stash always takes a pathspec, or
  use a temp archive extract instead"), not new isolation machinery.

## 4. SendMessage-to-running-agent channel — this wave

**41 distinct steer messages** (`isMeta: true`, injected mid-turn as "The coordinator sent a message
while you were working: ...") were found across this session's subagent transcripts. Of these, **24
explicitly instructed "Confirm receipt... then act/review"** — the protocol the pre-wave incident
(`docs/research/2026-08-20-sendmessage-queued-loss.md`, tasks 53/59, dated 2026-08-20, before this
wave) recommended. **Every one of the 24 that asked for confirmation received an explicit "Receipt
confirmed" / "Confirmed receipt" as the agent's next text turn** — verified directly against the JSONL
(streamed as a `thinking`-only assistant line immediately followed by the confirming `text` line; a
naive single-line scan misses this and reads as no confirmation — corrected during this pass). This
covers every named task in the wave that went to a second review round: 64, 65, 66, 67 (×3, rounds
2/3/4), 68, 70, 71, 72, 73, 75, 76.

**Zero losses or unacknowledged deliveries were found within the wave.** The one confirmed loss visible
in this session's transcripts (`a96b0ccda95e01e97`, line 113: *"I never received that queued message —
my last instruction was the REWORK..."*) belongs to task 59, which predates the wave and is the
incident the existing research doc already documents — not a new occurrence.

**Evidence supports keeping "require receipt confirmation" as the protocol, with no change indicated.**
The 24-for-24 record inside this wave, against 2 pre-wave incidents (1 loss, 1 delivered-but-unacted)
before the rule existed, is a clean before/after — the rule appears to have fully closed the gap it was
designed for. The steers that did *not* ask for confirmation were uniformly the ones that didn't need
action (status pings, "the coordinator applied your finding directly," stale-poller notifications the
receiving agent correctly identified and no-op'd on — e.g. `a330ff2d56af4a782` lines 536/538, *"Stale
poller, same run. No action needed"*) — so the asymmetry in the data (17 of 41 steers with no
confirmation text) is by design, not a gap.

## 5. Beyond the task docs

- **Testimony/evidence divergence, but in the orchestrator's own handoff rather than a subject agent's
  self-report** (§3): the "task 75 used stash too" claim does not survive a transcript check. Treat it
  as a signal that even a careful handoff accumulates small unverified generalizations across a long
  session — a reason to keep AAR evidence passes as a standing practice (O30/O32), not a one-off.
- **The receipt-confirmation mechanic itself was invisible in the task docs** (§4) — no task Outcome
  mentions receiving a coordinator steer or confirming it; the entire protocol, and its 24-for-24 success
  record, exists only in the raw transcripts. If the AAR relied on task docs alone (as the reviewer
  rounds correctly refuse to do for artifact claims — R2/R3), this would have gone unverified. Worth a
  one-line pointer from `B§background-delegation` to "the wave AAR transcript-derived confirmation rate"
  as a citable precedent the next SendMessage-protocol question can point to, rather than re-deriving it.
- **No repeated retries, unaddressed errors, or stalled/dead agents were found in the sampled
  transcripts.** Every reviewed round completed with an explicit "Not verified" line (P14) rather than
  silently omitting scope, and no agent's final report was found more confident than its own transcript
  supports — the one place a report *understated* its own strength (68R2's Finding 3, closed "better than
  asked" per the reviewer) is the opposite failure mode from the one AN2 warns about, and is not a
  problem.
- **Task 77 has no recorded review verdict as of this pass** (`KANBAN_BOARD.md:9`, "under review") — Q1/Q2's
  table above correctly excludes it; a follow-up evidence pass should revisit it once a verdict lands,
  since its Outcome (13 findings self-closed, no adversarial round yet) is exactly the shape that
  produced the guard-coverage-gap class of blocker in 65/66/72/75.

## Not verified

- This pass did not re-run any of the wave's guards, probes, or tests — every claim above is either
  quoted from a task doc's recorded review text (itself independently re-derived by that round's
  reviewer, per §1's finding) or extracted directly from transcript JSONL via `jq`/`python3` (steer
  content, receipt-confirmation text, Bash `stash` command lines) and re-read by eye, not executed.
- The steer inventory in §4 covers only transcripts present under this session's `tasks/*.output`
  symlink directory; a steer sent to an agent whose transcript was not captured there (if any) would not
  appear in the 41-message count.
- §3's "one confirmed real sweep" and "one confirmed `stash -u`" are each a single transcript-verified
  instance; this pass did not exhaustively replay every commit in the wave against every task's stated
  file surface — only the surfaces the handoff and the task docs' own review rounds flagged as
  contested were checked.
- No background processes were started by this pass; none required killing before this report.
