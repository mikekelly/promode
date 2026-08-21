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

**Done 2026-08-22.** One reviewed sweep applying owner ruling 5 (board §Owner rulings item 5).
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
| 2 | root `CLAUDE.md:5` (= `AGENTS.md`, symlink) | "the tracked, evolving record of one person's opinions on methodology, kept once and applied **across every project they own**" | (a) tracked + evolving; (b) kept once; (c) applied across every project | all three kept, widened: "the opinions a person **or an organisation** holds on how AI software development should work, kept once and built directly into **every project they own**", dated `(owner ruling 5, 2026-08-22: not a per-user preference set)` |
| 3 | root `CLAUDE.md:10` | "**intended to be forked per user, then re-applied to every repo you own**" | fork-then-reapply lifecycle; methodology is taste; this repo is the mikekelly fork | lifecycle unchanged, who widened: "**forked by a person or an organisation, then re-applied to every repo they own**"; taste clause and mikekelly-fork provenance untouched |
| 4 | `INSTALL.md:9-13` | "the tracked, evolving record of one person's opinions on methodology, kept once and applied across every project they own" | same three as #2, plus the M0 row citation and the structural-delivery sentence | rewritten to the M0 wording family; M0 citation kept (moved earlier in the sentence so the two parentheticals don't collide); structural-delivery sentence kept verbatim; gains the harness clause + the never-claim-past-the-grades rule |
| 5 | `README.md:11` (the dotfiles paragraph) | "Think dotfiles, for how your agents work: one versioned, personal set of preferences you carry from machine to machine — here, from project to project. Forkable, inspectable, and nobody pretends their dotfiles are objectively correct." | (a) versioned; (b) travels across projects; (c) forkable + inspectable; (d) taste-not-truth ("nobody pretends…") | (a) "versioned and reviewed like the rest of it"; (b) recast per the ruling as *built into the repo* — the travel is the register's, not a person's, and the across-projects promise now sits in the goal sentence (`README:7`) and the Fork-it section; (c) "Forkable, inspectable" verbatim; (d) "nobody pretends these particular opinions are objectively correct — that is what the fork is for". The analogy itself is **retired**, recorded in the positioning node (§2 bullet note + the dated block) |
| 6 | `README.md:7` (goal sentence) | "keep your methodology in one place … and have it **applied to** every project you work in" | M0 in one sentence | same sentence, "you — or your organisation — stand behind", and "**built into** every project you work in" (the ruling's word) |
| 7 | `README.md:~17` (harness-support lead) | "The other harnesses are **probed, not yet installable**" | the not-installable status | unchanged status, harnesses now named ("Codex and Grok Build"), plus the CLI-naming knit |
| 8 | `README.md:138` (Fork it) | "This repository is the mikekelly fork; … Where your **taste** differs, fork it rather than fight it." | (a) forking is the adoption model; (b) methodology is mostly taste; (c) mikekelly-fork provenance; (d) install-as-is is a good default | all four kept verbatim or near-verbatim; one sentence added: "A fork belongs to whoever maintains it — one person, or an organisation setting a single standard across its repos and reviewing changes to it like any other code"; "your taste differs" → "your standards differ" |
| 9 | `README.md:175` (honesty ledger) | "**The fork-per-user adoption model** is an assumption. One person maintains one fork." | (a) the adoption model is an assumption, not evidence; (b) nobody else has been observed doing it (self-assessment A3) | both kept and made honest about *what* is assumed: "**The fork-and-maintain adoption model** is an assumption — and the assumption is about *maintenance*, not headcount … nobody outside this repo has been observed paying it" |
| 10 | positioning node §2 analogy bullet + §4 audience sentence | *(nothing deleted)* | the ratified reasoning for the analogy; the n=1 audience assumption | both bodies left intact; each gains a dated note (retired / re-stated) pointing at the new 2026-08-22 owner-refinement block |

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

### Commits

- `scripts/inline-methodology.sh` re-stamped `.claude/opinionate/docs/opinion-register.md` (its
  banner SHA was stale from a previous commit — `9521bda-dirty` → `c83a6ec-dirty`); the manifest hash
  for that path was rewritten by `check-alignment-node.sh --write-manifest`. Both ride the same
  commit as the `methodology/` edit.
