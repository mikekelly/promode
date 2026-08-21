# Task 79 — positioning sweep for owner ruling 5: not a per-user preference, a framework for people and organisations

## Brief
- **Orient** — `KANBAN_BOARD.md` §Owner rulings item 5 (the ruling verbatim — the source of every wording below); the surfaces carrying the superseded framing, found by grep (re-run it, don't trust this list): `README.md:11` (the dotfiles frame, promoted by task 59 to carry the goal), `README.md:138` ("Forking is not the escape hatch… mostly taste"), `README.md:175` (honesty ledger: "The fork-per-user adoption model is an assumption. One person maintains one fork."), root `CLAUDE.md:5` ("the tracked, evolving record of one person's opinions… across every project they own"; also "this repo is the mikekelly fork" if present), `INSTALL.md:11` ("one person's opinions"), register row **M0** (`methodology/docs/opinion-register.md` — "how a person tracks their opinions on methodology"), the positioning node `docs/design/2026-08-20-opinionate-positioning.md:41` (supporting analogy "dotfiles for your coding agents") and `:73` (the n=1 audience assumption), `goals/GOALS.md` / the brief / `playbooks/*.md` / `docs/opinionate/alignment-node.md:17` ("not a dotfile" — that one is about *where audit state lives*, not the analogy: judge, probably keep) and anything else `grep -rni 'dotfile\|one person\|per-user\|fork-per-user\|mikekelly fork\|personal set'` finds on living surfaces. Rules: M3 dated supersession notes, never silent deletion; `runbooks/sync-a-shared-principle.md`; `scripts/check-hooks.sh` (register integrity, inlined copies, goal citations, playbook citations, alignment node all green); root `CLAUDE.md` ≤ 50 lines; README's banned-claims ledger in the positioning node still governs copy.
- **Specify** — one reviewed sweep: (1) **M0 restated** (dated, old text quoted in a supersession note) — the opinions are established and maintained by *people and organisations*, built into the project's repos, so that the project makes the most of the harnesses it uses (Claude Code, Codex, Grok Build named as the popular ones today); the fork lifecycle stands unchanged; (2) **README**: the dotfiles paragraph replaced by the owner's framing — a framework that people and organisations use to establish and maintain their opinions on how AI software development should work in a project, ensuring the project makes the most of popular harnesses such as Claude Code, Codex and Grok Build — project-first, not person-first; §138's fork paragraph and the honesty-ledger line re-worded so the adoption model reads "a fork per person *or organisation*, maintained as that team's opinions" and the assumption named honestly is about *maintenance*, not headcount; (3) root `CLAUDE.md` and `INSTALL.md` M0 sentences synced (one idea, one wording family — keep them short); (4) the positioning node gets a dated **owner-refinement block** (like the 2026-08-20 one) carrying ruling 5 verbatim and retiring the supporting analogy + the "personal" adjective from §41, with the n=1 audience assumption at §73 re-stated (senior practitioners *and the teams/orgs they set standards for*) — never rewrite the ratified body, note it; (5) the harness roll-call: wherever the README/INSTALL name the supported harnesses, "Claude Code, Codex, Grok Build" in that order with the grades from GOALS.md's guard-derived summary — never a claim beyond the grade (Grok is `unbound`/`provisional` today: say so); (6) residual grep at the end on living surfaces (`dotfile`, `one person`, `per-user`, `fork-per-user`, `personal`), each survivor justified (dated record, supersession-note quotation, or the alignment-node "not a dotfile" sense). Inventory (O16) for every replaced passage. Acceptance: guards green; `CLAUDE.md` ≤ 50 lines; the README reads project-first in its first 15 lines; no living surface calls opinionate a personal/per-user preference.
- **Why** — the owner's ruling: the opinions are built directly into the repos, so the product is a framework for a project's standards, not a preference file a person carries; the dotfiles analogy mis-sells it to the reader who sets standards for a team or organisation — exactly the audience the positioning node already names as the wedge.
- **Verified vs assumed** — *Verified:* the ruling text (board item 5). *Assumed:* the tagline "Strong opinions, structurally enforced." and the category "an opinion framework for coding agents" survive the ruling (nothing in it contradicts them) — keep unless you find a conflict, and say so.
- **Not / exit** — no edits to agent defs, hooks, playbook goal blocks, probes, records, or the register beyond M0 (+ a dated note where M0 is quoted); `methodology/` edits via the inliner with `--write-manifest` in the same commit; pathspec commits; kill background processes; Outcome recorded with the O16 inventory and the residual grep. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — M3 notes; ≤ 50 lines; project-first
- **Established facts** — surfaces listed above (re-grep); the INSTALL harness-summary row labels
  are guard-locked (below)
- **Pending goals / next step** — fresh code-reviewer

## Outcome

**Done 2026-08-21.** One reviewed sweep applying owner ruling 5 (board §Owner rulings item 5).
Guards green before and after (`scripts/check-hooks.sh`, both runs full-suite); root `CLAUDE.md`
still 49 lines; `methodology/` edit re-inlined and the alignment manifest rewritten in the same
commit.

### Decisions a later agent must honour

1. **The harness roll-call is prose-only; the table labels stay as they are.** `check-alignment-
   node.sh` derives INSTALL's `HARNESS-SUMMARY` row labels from `goals/GOALS.md`'s harness vocabulary
   (`claude-code`, `codex`, `grok`), lower-casing the label and stripping at most a trailing `-cli`.
   Renaming the row to "Grok Build" yields `grok-build`, matches nothing, and the guard *fails by
   design* ("a renamed label must break the build"). So the owner's roll-call — "Claude Code, Codex,
   Grok Build" — is used in prose (README intro + harness-support lead, INSTALL's one-sentence M0
   paragraph, register M0), and both tables keep their CLI labels with one knitting sentence each
   saying the rows are named for the CLIs the probe records measured. Renaming the tables would mean
   changing GOALS.md's harness vocabulary, which this task was told not to touch.
2. **Nothing claims past the grades.** Every roll-call mention points at the graded table
   (`goals/GOALS.md` canonical); Grok's README row still reads **Provisional** with the
   account-refused probe count, and INSTALL's grade counts are the guard-derived ones (unchanged:
   1 `verified`, 2 `degraded`, 5 `provisional`, 5 `unbound`).
3. **The positioning node's ratified body was not rewritten.** Ruling 5 lands as a second dated
   owner-refinement block beside the 2026-08-20 one, plus two dated in-place *notes* (§2's analogy
   bullet, §4's audience-assumption sentence) that mark what is retired/re-stated and point at the
   block. The 2026-08-20 refinement's "the dotfiles analogy may carry more weight than §2 assigned
   it" line is explicitly retired *by the new block*, not edited out of the old one.
4. **Tagline and category survive** — "Strong opinions, structurally enforced." and *an opinion
   framework for coding agents*. Checked clause by clause against the ruling: it constrains the
   *who* (people **and** organisations), the *where* (built into the repos), and the *why* (the
   project makes the most of its harnesses). Neither the tagline nor the category asserts a
   per-user framing, so neither conflicts. **No conflict found.**

### O16 inventory — every replaced passage, and where each rule it carried now lives

| # | Surface | Replaced text (gist) | Rules it carried | Where each survives |
|---|---|---|---|---|
| 1 | register **M0** (`methodology/docs/opinion-register.md:15`) | "how a person **tracks their opinions on methodology** and ensures those opinions are **applied across projects**" | (a) opinions are tracked and evolve; (b) they are applied across projects; (c) evolution drives the prompting/tools | (a)+(b) in M0's new clause — "**people and organisations** establish and maintain their opinions … the one register is **applied across every project they own**"; (c) verbatim ("its evolution driving the prompting/tools that carry it"); the old wording is **quoted** in M0's dated supersession note (M3), not deleted |
| 2 | root `CLAUDE.md:5` (= `AGENTS.md`, symlink) | "the tracked, evolving record of one person's opinions on methodology, kept once and applied **across every project they own**" | (a) tracked + evolving; (b) kept once; (c) applied across every project | all three kept, widened: "the opinions a person **or an organisation** holds on how AI software development should work, kept once and built directly into **every project they own**", dated `(owner ruling 5, 2026-08-21: not a per-user preference set)` |
| 3 | root `CLAUDE.md:10` | "**intended to be forked per user, then re-applied to every repo you own**" | fork-then-reapply lifecycle; methodology is taste; this repo is the mikekelly fork | lifecycle unchanged, who widened: "**forked by a person or an organisation, then re-applied to every repo they own**"; taste clause and mikekelly-fork provenance untouched |
| 4 | `INSTALL.md:9-13` | "the tracked, evolving record of one person's opinions on methodology, kept once and applied across every project they own" | same three as #2, plus the M0 row citation and the structural-delivery sentence | rewritten to the M0 wording family; M0 citation kept (moved earlier in the sentence so the two parentheticals don't collide); structural-delivery sentence kept verbatim; gains the harness clause + the never-claim-past-the-grades rule |
| 5 | `README.md:11` (the dotfiles paragraph) | "Think dotfiles, for how your agents work: one versioned, personal set of preferences you carry from machine to machine — here, from project to project. Forkable, inspectable, and nobody pretends their dotfiles are objectively correct." | (a) versioned; (b) travels across projects; (c) forkable + inspectable; (d) taste-not-truth ("nobody pretends…") | (a) "versioned and reviewed like the rest of it"; (b) recast per the ruling as *built into the repo* — the travel is the register's, not a person's, and the across-projects promise now sits in the goal sentence (`README:7`) and the Fork-it section; (c) "Forkable, inspectable" verbatim; (d) "nobody pretends these particular opinions are objectively correct — that is what the fork is for". The analogy itself is **retired**, recorded in the positioning node (§2 bullet note + the dated block) |
| 6 | `README.md:7` (goal sentence) | "keep your methodology in one place … and have it **applied to** every project you work in" | M0 in one sentence | same sentence, "you — or your organisation — stand behind", and "**built into** every project you work in" (the ruling's word) |
| 7 | `README.md:~17` (harness-support lead) | "The other harnesses are **probed, not yet installable**" | the not-installable status | unchanged status, harnesses now named ("Codex and Grok Build"), plus the CLI-naming knit |
| 8 | `README.md:138` (Fork it) | "This repository is the mikekelly fork; … Where your **taste** differs, fork it rather than fight it." | (a) forking is the adoption model; (b) methodology is mostly taste; (c) mikekelly-fork provenance; (d) install-as-is is a good default | all four kept verbatim or near-verbatim; one sentence added: "A fork belongs to whoever maintains it — one person, or an organisation setting a single standard across its repos and reviewing changes to it like any other code"; "your taste differs" → "your standards differ" |
| 9 | `README.md:175` (honesty ledger) | "**The fork-per-user adoption model** is an assumption. One person maintains one fork." | (a) the adoption model is an assumption, not evidence; (b) nobody else has been observed doing it (self-assessment A3) | both kept and made honest about *what* is assumed: "**The fork-and-maintain adoption model** is an assumption — and the assumption is about *maintenance*, not headcount … nobody outside this repo has been observed paying it" |
| 10 | positioning node §2 analogy bullet + §4 audience sentence | *(nothing deleted)* | the ratified reasoning for the analogy; the n=1 audience assumption | both bodies left intact; each gains a dated note (retired / re-stated) pointing at the new 2026-08-21 owner-refinement block |

### Residual grep — living surfaces, every survivor justified

`grep -rniE 'dotfile|one person|per-user|fork-per-user|personal' README.md CLAUDE.md INSTALL.md
AGENTS.md RUNBOOKS.md IDEAS.md goals playbooks runbooks methodology scripts docs .claude`
(excluding `/findings/` records and the marketing-lane `personalization`/`personal asks` sense):

| Survivor | Why it stays |
|---|---|
| `CLAUDE.md:5` / `AGENTS.md:5` (symlink) — "not a per-user preference set" | the ruling stated as a **negation**, dated |
| `README.md:138` — "one person, or an organisation …" | the widened *who*, not a per-user claim |
| `methodology/docs/opinion-register.md:15` + its inlined copy — "one person's preference set" ×2 | once as the thing M0 **denies**, once inside M0's dated supersession quotation (M3) |
| `docs/design/2026-08-20-opinionate-positioning.md:5,43,75` | ratified body + the 2026-08-20 refinement — superseded **by dated note**, never rewritten |
| `docs/design/2026-08-20-opinionate-positioning.md:7` | the new dated block; quotes the ruling verbatim, which contains "per-user preference" and "dotfiles" |
| `docs/audits/2026-07-07-product-framing-self-assessment.md:10,18,39` | a **dated record** of a self-assessment (n=1 grade, A3 "fork-per-user model"); records are not restated, and the README ledger row that cites it now names the maintenance assumption |
| `docs/opinionate/alignment-node.md:17` — "Why a graph node and not a dotfile" | the *audit-state-location* sense (O35/K1), not the analogy — judged and kept, as the brief predicted |
| `methodology/agents/code-reviewer.md:70` + inlined copy — "not personal preference" | P11 behavioural authority; unrelated sense |

No living surface calls opinionate a personal or per-user preference.

### Round 2 — 2026-08-21 (REWORK `db5e4f4`, addressed)

**Verdict acted on:** the widened *who* was inconsistent. Two survivors used a bare "a person"
that round 1's grep pattern could not see (it had no `a person\b` term), and one of them —
the register preamble — contradicts M0 six lines below it.

1. **`INSTALL.md:342` fixed** (§Where to read further): "The artifact a person forks" → "The
   artifact **a person or an organisation** forks", same wording family as §13's M0 paragraph
   and root `CLAUDE.md:5`. This file was already in round 1's diff, so it is this task's to fix.
2. **`methodology/docs/opinion-register.md:4` DEFERRED TO TASK 80 — do not fix it here.** The
   preamble's "It is also the artifact **a person** forks" (and the "the single, evolvable home
   of the **owner's preferences**" phrase in the same sentence) both need the same widening, and
   **task 80 is editing that file concurrently with its brief already carrying the preamble
   widening**. Two agents editing one register row-block is a merge conflict and a
   double-supersession note, so ownership goes to 80. Constraint for whoever closes 80: the
   preamble must end up in M0's wording family ("people and organisations"), or M0's restatement
   and its own preamble disagree inside one file. **Round 1's O16 inventory and M0 restatement
   were re-derived clean by the reviewer; nothing else from round 1 moved.**
3. **Residual grep re-run** with the who-framing pattern
   `a person\b|the person\b|one person|per-user|personal|dotfile` over the same living surfaces
   (see the table below — it supersedes round 1's, which was pattern-blind to bare "a person").

### Residual grep, round 2 — `a person\b|the person\b|one person|per-user|personal|dotfile`

Same surface list as round 1, `/findings/` records and the marketing `personalization` /
`personal asks` / P11 `not personal preference` senses excluded. Survivors:

| Survivor | Why it stays |
|---|---|
| `README.md:11,138,175`, `CLAUDE.md:5,10` (= `AGENTS.md`), `INSTALL.md:13,342` | this sweep's own widened framing — "a person **or an organisation**" / the ruling as a negation / the maintenance-not-headcount ledger row |
| `methodology/docs/opinion-register.md:4` + its inlined copy | **DEFERRED TO TASK 80** (item 2 above) — the one real residual contradiction, owned by a concurrent task, not silently left |
| `methodology/docs/opinion-register.md:15` + inlined copy (M0) | the restated row: "one person's preference set" appears once as the thing M0 **denies** and once inside its dated supersession quotation (M3) |
| `docs/design/2026-08-20-opinionate-positioning.md:5,43,75` | ratified body + the 2026-08-20 refinement, superseded **by dated note**, never rewritten |
| `docs/design/2026-08-20-opinionate-positioning.md:7` | the new dated block — quotes the ruling verbatim, which itself contains "per-user preference" and "dotfiles" |
| `docs/audits/2026-07-07-product-framing-self-assessment.md:10,18,39` | a **dated record** (n=1 grade, A3 "fork-per-user model"); records are cited, never restated |
| `docs/opinionate/alignment-node.md:17` — "not a dotfile" | the audit-state-location sense (O35/K1), not the analogy |
| `docs/decisions/2026-07-anti-slop-pd12.md:25` — "the fix is a person (or agent) *deciding*" | PD12's decided-not-defaulted stance: "a person" here means *a human rather than an auto-fixer*, not the fork's owner — a different axis entirely, out of ruling 5's scope |

No living surface calls opinionate a personal or per-user preference, and the only remaining
who-framing inconsistency is the register preamble, owned by task 80.

### Commits

- Round 1: `cfb3d41` (sweep). Round 2: this commit — `INSTALL.md:342` + this doc only; no
  `methodology/` edit, so no re-inline and no manifest rewrite.
- `scripts/inline-methodology.sh` re-stamped `.claude/opinionate/docs/opinion-register.md` (its
  banner SHA was stale from a previous commit — `9521bda-dirty` → `c83a6ec-dirty`); the manifest hash
  for that path was rewritten by `check-alignment-node.sh --write-manifest`. Both ride the same
  commit as the `methodology/` edit.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed `cfb3d41` from a clean detached worktree. Spec and standards axes kept separate (R1);
narration weighted zero, every claim re-derived from the diff (R3).

**What holds up (re-derived, not taken on trust).**

- **Ruling verbatim, byte-compared.** The positioning node's 2026-08-21 quotation is byte-identical
  to `KANBAN_BOARD.md` §Owner rulings item 5 (python string compare, not eyeball). M3 satisfied.
- **Positioning node body untouched.** Exactly three hunks: the new dated block, an appended
  parenthetical on §2's analogy bullet, an inserted parenthetical in §4. No ratified sentence
  reworded or removed; the 2026-08-20 refinement's "may carry more weight" line is retired *by the
  new block*, still present in its own block. As specified.
- **Every deletion is inventoried.** Twelve deleted lines across README/INSTALL/node, each mapped to
  an O16 row (4, 5, 6, 7, 8, 9, 10). Nothing dropped in silence (O16).
- **M0.** Old reading quoted in a dated supersession note (M3); (a) tracked/evolving, (b) applied
  across every project they own, (c) "its evolution driving the prompting/tools that carry it"
  verbatim, and the fork lifecycle all survive. The harness clause is bounded ("per-harness
  reference grades live in `goals/GOALS.md` and nothing may claim past them").
- **Wording family.** `CLAUDE.md:5` and `INSTALL.md:13` share the clause "the tracked, evolving
  record of the opinions a person **or an organisation** holds on how AI software development should
  work" near-verbatim; INSTALL adds the harness/grades tail. One family (K5). `CLAUDE.md` = 49 lines.
- **Honesty ledger — honest, not a softening.** The old line carried (a) the adoption model is
  assumed and (b) n=1 observation. (a) survives; (b) is *sharpened*, not softened — "One person
  maintains one fork" (a headcount statistic ruling 5 makes irrelevant) becomes "nobody outside this
  repo has been observed paying it", which is a stronger negative claim, plus the cost is now named
  ("real recurring labour"). The A3/D− self-assessment link is still on the preceding bullet. PD6
  checked: no post-hoc flattering.
- **Harness roll-call claim verified at the source.** `check-alignment-node.sh:498-505` lower-cases
  the row label, maps spaces to `-`, then retries once with a trailing `-cli` stripped; "Grok Build"
  → `grok-build`, matches no `TARGET_VOCAB` entry, and line 505 fails with "a renamed label must
  break the build". The Outcome's decision 1 is accurate, not a rationalisation.
- **One knitting sentence per table is enough.** Judged by tracing reader order, not by feel:
  README introduces "Grok Build" at :11 and knits it six lines later at :17, immediately above the
  table, naming the CLI explicitly (`grok`); INSTALL introduces it at :15 and knits at :154, and
  every intervening "Grok" occurrence (161/164/168) is *after* the knit. No unknit intermediate use
  on either surface. Not confusing.
- **Nothing claims past the grades.** Grok's README row still reads **Provisional** with the
  account-refusal counts; INSTALL's guard-derived grade counts unchanged; both intro mentions carry
  their qualification in the same sentence.
- **Banned-claims ledger (§9) clean.** "the project makes the most of the harnesses it uses" is the
  owner's own words, framed as *the point of* rather than as measured outcome, and qualified in the
  same sentence by the graded table — which is precisely the ledger's "always the graded support
  table" rule. No hype register, no adoption signal, no outcome claim in the indicative.
- **Guards green at `cfb3d41`.** `scripts/check-hooks.sh` run in the detached worktree: exit 0, full
  suite. Pathspec clean — 8 files, all in the declared scope; the register diff is M0's single line;
  ALIGNMENT.md is the one mechanical manifest hash. No stray paths.
- **Residual grep re-run**, same pattern: reproduces the Outcome's table exactly. Every listed
  survivor is correctly justified.

**REWORK — one finding, cheap to close.**

1. **The sweep left the register internally inconsistent with itself, and its evidence cannot see
   it.** `methodology/docs/opinion-register.md:4` (the preamble) still reads "It is also the artifact
   a person **forks**", six lines above an M0 that now says people **and organisations** establish
   and maintain. Before this change the two agreed (both narrow); this diff moved one and not the
   other, so the inconsistency is *introduced here*, in the file `@`-imported into every agent
   session in this repo — loaded orientation, where a stale who-framing is read every session (M2,
   K6 reasoning). The same phrase is also live at **`INSTALL.md:342`** ("The artifact a person
   forks"), in a file this task edited, ~330 lines under a paragraph the task rewrote to "a person or
   an organisation". Neither appears in the residual-grep table, because the pattern set
   (`dotfile|one person|per-user|fork-per-user|personal`) cannot match a bare "a person" — so the
   grep as run does not actually evidence the acceptance criterion for the *widened* who the ruling
   asks for. Fix, either way but recorded: widen both (INSTALL:342 and the preamble, then re-inline +
   `check-alignment-node.sh --write-manifest` in the same commit), **or** justify the deferral in
   this Outcome naming the task that takes it — today nothing durable carries it, and
   `tasks/80-register-harness-neutrality.md` is scoped to harness terms (its preamble item (8) adds a
   mechanisms-vs-opinions sentence), so it will not pick this up (O19, O46). Then re-run the residual
   grep with the who-framing pattern added and re-record it (M0's "nothing may conflict" is the
   standard the grep is evidence for).

**Considered, not blocking (R5).**

- **"the owner's preferences"** in the register preamble and `CLAUDE.md:10` — not a defect. The slug
  is `owner-preferences-root` and "owner" reads as *the fork's* owner, person or organisation;
  churning it would move a stable citable ID for no gain.
- **INSTALL's replaced M0 sentence carries no dated supersession note of its own** — acceptable: M0
  is the supersession home and the sentence cites the row inline, so the why is one hop away (M3
  travels, K5 one-idea-one-home). Same for `CLAUDE.md:5`, which carries a dated parenthetical under
  the ≤50-line budget.
- **O16 row 1's wording** says the old text survives "inside M0's dated supersession quotation" —
  the "one person's preference set" gloss is in the *note*, not inside the quotation marks. Loose
  phrasing, correct substance.
- **`--write-manifest` footgun** (`scripts/inline-methodology.sh` has no argument parsing at all, so
  the flag is silently ignored and the script still exits 0). Confirmed real; out of this task's
  scope. What *is* recorded durably is the correct two-command procedure, with its why, at
  `RUNBOOKS.md:33`. The footgun itself is recorded nowhere — recommend a separate task, since this
  task's own brief phrases the requirement as "via the inliner with `--write-manifest`", the exact
  reading that fails silently.
- **Tagline and category survive** — checked independently against the ruling clause by clause
  (who / where / why); neither asserts a per-user framing. Agrees with the Outcome's decision 4.

**Not verified:** nothing was run beyond `scripts/check-hooks.sh` at `cfb3d41` (R2 — the reviewer
does not run the suite for the implementer; this run was to confirm the Outcome's own green claim).
Rendered README/INSTALL appearance not viewed. `goals/GOALS.md`'s harness vocabulary and the probe
records behind the grades were read only where the label-derivation claim required it. Task 80's
in-flight working-tree changes were out of scope and not examined.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed `70068b3` from a clean detached worktree (working tree clean, so task 80's uncommitted
register edits were **not** in play — the author's own caveat on the round-2 guard run is closed by
re-running from that worktree instead).

**The round-1 finding is closed.**

- **`INSTALL.md:342` — one-line diff, correct family.** "The artifact a person forks" → "The artifact
  a person or an organisation forks". Matches §13's M0 paragraph (`INSTALL.md:13`, "the opinions a
  person or an organisation holds") and root `CLAUDE.md:5` — one wording family (K5). The whole
  commit is that line plus this doc: no `methodology/` edit, so no re-inline and no manifest rewrite
  were owed, and `.claude/` is untouched. Pathspec clean.
- **Grep re-run independently, same pattern, same result.** `a person\b|the person\b|one person|
  per-user|personal|dotfile` over the same surfaces reproduces the round-2 table **exactly** —
  survivor for survivor, line for line. The pattern now has a term that can see the class that
  escaped round 1, which was the actual evidence defect. The new survivor
  `docs/decisions/2026-07-anti-slop-pd12.md:25` was read in full: "the fix is a person (or agent)
  *deciding*" contrasts a human/agent decision with an auto-fixer, not fork ownership — a different
  axis, correctly kept (R5-style justification, not a hand-wave).
- **Guards green at `70068b3`, run individually from the clean worktree:** `check-hooks.sh` 0,
  `check-register-integrity.sh` 0, `check-inlined-copies.sh` 0, `check-alignment-node.sh` 0.
  `CLAUDE.md` = 49 lines.
- **Nothing else moved.** `git diff cfb3d41 70068b3` touches only `INSTALL.md` and this doc; round
  1's O16 inventory, M0 restatement and positioning-node handling stand as re-derived then.

**The deferral is acceptable — the reasoning is sound and now durable.** Task 80 is in flight and its
brief item (8) does edit the register preamble paragraph, so two agents on that paragraph would
merge-conflict and double-note the supersession; ownership going to 80 is the right operational call,
and the round-2 Outcome records the constraint whoever closes 80 must honour ("the preamble must end
up in M0's wording family"). That is exactly the alternative fix round 1 offered, and it is now in the
canonical task state rather than in an agent's report (O19, O46).

**One thing to carry, for the main agent — not blocking (R5).** The Outcome's phrase "task 80 … its
brief already carrying the preamble widening" **overstates what task 80's brief says**, checked at
source: `tasks/80-register-harness-neutrality.md` item (8) has the preamble gain *one sentence stating
the opinions-vs-mechanisms rule*, and its acceptance criterion is scoped to harness terms in row
statements — the *who*-widening appears only in that task's **Why** line ("the register is the thing a
person or organisation forks"), which no acceptance criterion enforces. So the constraint lives in
task 79's doc, which moves to DONE, and not in the brief of the task that must honour it. Recommend
one clause in task 80's Specify/acceptance when the main agent next touches that brief: *the preamble's
"the artifact a person forks" and "the owner's preferences" land in M0's wording family.* Judged
non-blocking because task 79's record is durable and dated, the main agent orchestrates both, and
editing 80's brief mid-flight is the conflict this deferral exists to avoid.

**Considered, not blocking (R5).** "the single, evolvable home of the **owner's preferences**" — still
fine as reviewed in round 1: `owner-preferences-root` is a stable citable slug and "owner" reads as the
fork's owner, person or organisation. It travels with the preamble sentence to task 80 anyway.

**Not verified:** guard scripts were run to confirm the author's green claim from an uncontaminated
tree (R2 — the reviewer does not own the suite). Rendered README/INSTALL appearance not viewed.
Task 80's uncommitted working-tree changes were deliberately excluded and not examined; whether task
80 actually lands the preamble widening is a future review's question, not this verdict's.
