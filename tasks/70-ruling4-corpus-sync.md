# Task 70 — corpus sync for owner ruling 4 (after task 69 is ratified)

## Brief
- **Orient** — **rev 8 §6.6 is the inventory (27 rows, file · line · change, plus restatement text for the load-bearing homes)** — ratified 2026-08-21 (task 69 Outcome); the decision node `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`; rev 8 §0 (tweakables, ratified) and §8 C13–C15; `KANBAN_BOARD.md` §"Owner rulings" item 4; `runbooks/sync-a-shared-principle.md`; `scripts/check-hooks.sh` (all guards must stay green — shared-principle checksum families, hook output limits, inlined copies, goal citations, alignment node).
- **Specify** — apply the ruling to every home task 69 inventoried, with dated supersession notes where a framing is replaced (M3; never silent deletion): register rows M6 and K1 restated (delivery = realisation of goals with references, not hash-reconciled text), brief §opinionate-audit + §agent-knowledge, `auditor.md`, `INSTALL.md`'s conduct section (the open question closed), `README.md` (mechanism paragraph, honesty ledger, "The opinions" map if affected), `.claude/README.md`, `main-agent-delivery.md`, `agent-knowledge-wiki.md`, plus whatever else §6.6 names — **and** a one-clause dated rev-8 note on the two 2026-07 decision nodes whose rev-5/7 notes say "templates the CC playbook copies" (ratified call; rev 5/7 precedent — a note, never a rewrite). Edit `methodology/` then re-run `scripts/inline-methodology.sh`; re-write the alignment manifest if hashes move (`scripts/check-alignment-node.sh --write-manifest`). Inventory (O16) for every condensed/replaced passage.
- **Why** — a corpus that says two things about what delivery is would have the next agent build the superseded one; M0 says nothing may conflict.
- **Verified vs assumed** — *Verified:* ruling text + rev 8 (once ratified). *Assumed:* the brief's chunk 1 has ~107 chars of headroom — an edit there needs a new `<!-- CHUNK -->` + registration (M4), never a trimmed rationale.
- **Not / exit** — no probe records or dated drafts rewritten (the two decision-node *notes* above are the only node edits); **`INSTALL.md`, `goals/GOALS.md`, `docs/opinionate/ALIGNMENT.md` are edited LAST and only once `git log` shows tasks 67 and 68 closed** (their round-2 reviews are in flight on those files — if they are not closed when the rest is done, commit the rest, list those three as pending in the Outcome, and stop); T-3b's node-schema change is task 71, not yours; pathspec commits; suite green; Outcome with the O16 inventory. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — three homes still gated on task 67 closing (below); every future
  `scripts/inline-methodology.sh` run must carry `check-alignment-node.sh --write-manifest`
  and `docs/opinionate/ALIGNMENT.md` in the SAME commit pathspec
- **Established facts** — see task 69; plus the three measured here (chunk map, §6.6 grep
  gaps, the plugin-row evidence transfer) under Outcome
- **Pending goals / next step** — `INSTALL.md`, `goals/GOALS.md`, `ALIGNMENT.md` prose head,
  then a fresh code-reviewer

## Outcome

**Status: the §6.6 inventory is landed except the three files gated on task 67** (round 3 under
review at the time of writing; task 68 closed). Commits `83aaece` (methodology tree),
`bf2d891` (repo surfaces, runbooks, guard header, two node notes), `dab6a7c` (three
script-comment homes the §6.6 grep missed). `scripts/check-hooks.sh` green before each.

### Decisions recorded as constraints for whoever picks this up

1. **No new `<!-- CHUNK -->` marker was added, and the brief's chunk 1 was never touched.** The
   brief's §opinionate-audit is **chunk 5**, not chunk 1 — measured, not assumed: chunk sizes
   after the edits are 9893 / 6960 / 8098 / 9085 / 1707 / 8067 against the 10,000 cap. §6.6's
   note ("chunk 1 headroom is ~107 chars; land it as a new `<!-- CHUNK -->` + registration")
   mis-identified which chunk holds line 155. Chunk 1 is untouched at 9893; §agent-knowledge is
   chunk 3 (7806 → 8098). M4 is satisfied with no rationale trimmed, and `settings.hooks.json`
   still registers 6 chunks in each of its 4 matchers. **Constraint for the next editor:** the
   headroom that matters is per-chunk — measure with
   `printf '{"source":"startup","hook_event_name":"SessionStart"}' | ./methodology/hooks/opinionate-main-context.sh methodology/OPINIONATE_MAIN_AGENT.md <n> 6 | jq -r '.hookSpecificOutput.additionalContext|length'`
   before assuming a marker is needed.
2. **A goal/role that gets no realisation, and a realisation with no external verification
   recorded, are the audit's setup findings; a derived artifact is never a finding for being
   derived.** That sentence is now the auditor's pre-flight and must stay consistent across
   `auditor.md`, the brief §opinionate-audit, `commands/audit.md`, the register's AG-auditor row
   and README's auditor row — five homes, M2 family, none of them a link to the others.
3. **This repo copies because it *is* the probed point (rev 8 §0.5) — never phrase that as a
   consumer rule.** Every home that mentions the byte-match guard now says so explicitly
   (`.claude/README.md`, `check-inlined-copies.sh`, `verify-hook-delivery.md`, `RUNBOOKS.md`,
   root `CLAUDE.md`, README's honesty ledger).

### O16 inventory — every condensed or replaced passage, and where each rule it carried survives

Nothing was deleted; every replaced framing is quoted inside its own dated supersession note.

| # | passage replaced | rules it carried, and their surviving home |
|---|---|---|
| 1 | register M6 (2026-08-20 statement: "the playbooks write the methodology text … recorded with hashes … the reconcile against the pinned upstream SHA is what makes per-repo copies safe") | *project-resident*, *reconciled*, *no packaging on any harness*, *drift is a finding*, *staleness visible / updates deliberate*, *stale superseded-mechanism artifacts are findings*, *trust is the one reserved human act* — **all seven survive verbatim in the restated M6**; the copy-specific half is now scoped to copied artifacts. The replaced text is quoted in M6's own parenthetical, and its own predecessor ("copies no delivery machinery… never a copied brief") stays named there too |
| 2 | register K1 | **nothing replaced** — a dated ruling-4 sentence appended; the 2026-08-20 integrate-don't-fence statement is untouched |
| 3 | register Components › Docs heading ("the inlined home; authored upstream as `methodology/docs/`") | the routed-doc read path and probe P5 citation are unchanged; only the label moves to "realised home / reference implementations" |
| 4 | register AG-auditor pre-flight clause ("stale copy-install leftovers + recommended settings") | *stale leftovers* and *recommended settings* both survive inside the widened four-issue list; M6/O6/O35 citations kept |
| 5 | register Harness-pinned M5-surfaces paragraph (68's reviewer's addition to my brief) | probes P1–P5 all still cited; P3's and P5's **evidence** moves from `cc-plugin-commands-args-and-root` / `cc-plugin-root-expands-in-agent-def` to `cc-project-resident-binding-delivers`, `cc-project-command-namespace-from-path`, `cc-project-def-directed-relative-read` (all `confirmed`, cc 2.1.237). **Both plugin rows stay named in the paragraph as the superseded evidence and stay in `harness-register.md` unchanged** — they are still true of the harness, and their own currency notes already said they are no longer load-bearing here. Nothing was deleted from the harness register |
| 6 | `auditor.md` line 14 pre-flight ("methodology text is copied into the project's own files (namespaced, hashed, reconciled …)" + "a missing or drifted *inlined binding* is [a finding]") | *the CC binding is the one whose setup this check knows*, *stale plugin/copy-install leftovers*, *missing recommended settings*, *a missing plugin is never a finding*, *another harness's premise comes from its own playbook* — **all five survive** in the restated paragraph and the sentence after it; the replaced text is quoted in the note |
| 7 | `auditor.md` line 103 ("If the file is absent (older plugin install), assess without slugs") | *never fail the audit over a missing register* survives; the derived-project case is added ahead of it, with "read the register at the pinned upstream SHA" as the first fallback |
| 8 | `main-agent-delivery.md` lines 13 + 47 ("ships *with the plugin* … never copied into the project"; "The plugin ships the hook … nothing is copied into a project, and updating the plugin updates the brief") | *main-agent-only injection*, *never in `CLAUDE.md`*, *the 10k chunking rule and its two references* all survive in place; both replaced sentences are quoted in italic supersession parentheticals. **This also clears the board's carried item** "`main-agent-delivery.md` §How-it's-delivered still says 'the plugin ships the hook… nothing is copied' (flagged by 66)" |
| 9 | `agent-knowledge-wiki.md` line 79 ("authored upstream as `methodology/agents/*.md`") | the whole opinions-not-tutorials convention is untouched; only the parenthetical label changes. The §81 addition is net-new (homes-column-as-spec, no new spec artifact, coverage judged not grepped) |
| 10 | root `CLAUDE.md` lines 1 + 43 | *no plugin packaging*, *project-resident + reconciled*, *edit `methodology/` then run the inliner, never edit `.claude/` directly*, *the drift guard*, *a hook/def change is live only next session*, *fail-closed off-harness*, *the live-delivery evidence link*, *the alignment node link* — **all survive**; file still 49 lines |
| 11 | `README.md` lines 13, 21, 53, 114, 167 | *installs are project-resident, no packaging on any harness*, *the trust gate is the one reserved human act*, *T-9a/T-9b history*, *there is still no install path for your repo* — all survive. The superseded clause is quoted in line 13's italic note. Line 158's ledger **gains** the §0.5 line |
| 12 | `.claude/README.md` §Why a copy ("every consumer receives the methodology as text copied into its own files") | *no plugin packaging*, *this repo is the first consumer*, *a symlinked dogfood eats a different meal*, *the C11 price* — all survive; the replaced sentence is quoted in a closing M3 parenthetical |
| 13 | `cut-a-release.md` (banner re-stamp), `verify-hook-delivery.md` (intro + step 5), `add-a-subagent.md`, `RUNBOOKS.md` | no rule removed anywhere — each is an addition or a copied/derived split of an existing sentence |
| 14 | `check-inlined-copies.sh` + `check-component-frontmatter.sh` + `opinionate-main-context.sh` header comments | **comments only, zero behaviour change**; every existing WHY sentence survives, with the superseded "INLINING TEMPLATE / the CC playbook copies it" framing quoted in a note |
| 15 | `docs/decisions/2026-07-skills-elimination.md`, `2026-07-activate-command-rejection.md` | **nothing replaced** — a one-clause dated rev-8 addendum beside each existing 2026-08-20 note, per the rev-5/rev-7 precedent. Neither holding changes |

### Homes found beyond §6.6's inventory (O16 — the "anything it finds beyond the list" clause)

§6.6's grep pattern did not cover shell comments carrying `INLINING TEMPLATE`, so three living
surfaces were missed and are handled in `dab6a7c`: `methodology/hooks/opinionate-main-context.sh`
(+ inlined copy), `scripts/check-component-frontmatter.sh`, `scripts/check-inlined-copies.sh:8`.
One home in §6.6's table was deliberately **not** taken, as §6.6 itself recommends:
`scripts/inline-methodology.sh`'s banner text (`methodology/ template` → "reference
implementation") — cosmetic, and it would rewrite 46 banner lines plus the whole manifest;
leave it to T-3b (task 71), which regenerates the manifest anyway.

### Residual grep — the six superseded terms across living surfaces

`docs/design/2026-08-20-multiharness-architecture.md` (the dated rev-8 draft itself), `tasks/`,
`DONE.md`, `docs/audits/`, `docs/research/` and `scripts/probes/**/findings/` are dated records,
excluded by §6.6's own rule. Every surviving hit on a living surface is one of two things — a
term quoted **inside** a dated supersession note, or the rejected framing named as rejected:

- `text-inlined` — `main-agent-delivery.md:5` (+ copy): the rev-5 note's own heading, now
  followed by the rev-8 note. Dated record.
- `hashed and tracked` / `reconciles drift` — `README.md:13`, `CLAUDE.md:43`: both occur only
  inside `supersedes the earlier "…" reading` quotations I wrote. Verified by inspection.
- `copies the methodology text` — brief:155 and `auditor.md`:12 quote *"the install copies the
  methodology text in"* as the superseded reading; `managing-promode-retirement.md:8` is the
  2026-08-20 supersession note's body, amended (not rewritten) by the rev-8 sentence after it.
- `compiled default` — `KANBAN_BOARD.md:24` (the ruling record), the decision node's own title
  and text, and `INSTALL.md:105` (task 67's file, already ruling-4-aware). All name it as
  **rejected**, which is the point.
- `never a copied brief` — the register's M6 row, quoting M6's own pre-2026-08-20 predecessor.

A second sweep for `inlining template|inlined into consumer|copied into a consumer|copies of
every template` returned only the three script comments (now fixed), the architecture draft, and
`KANBAN_BOARD.md:22`'s verbatim record of owner ruling 3.

### Still pending — gated, with the wording ready

Task 67 is on **round 3**, so per the brief these three were not touched and their §6.6 wording
is unchanged and waiting: **`INSTALL.md`** (§5's open question closes; conduct rules 6–7; step 7's
"recorded by the harness, carrying a sentinel only the realised artifact contains"; step 8's
copied-vs-derived report + narrowed drift bullet; the §5 table heading → "reference grades
today"), **`goals/GOALS.md`** (the grade column grades the *reference implementation*, never the
goal; `provisional` / `unbound` / `degraded` re-readings; the M6 label at line 393), and
**`docs/opinionate/ALIGNMENT.md`'s prose head** (lines 4/27/33 — largely T-3b/task 71's).

**ALIGNMENT.md was touched in one narrow, mechanical way only**: `--write-manifest` regenerated
the artifact hashes and `audited_up_to` after each re-inline, in the same commit as that re-inline
(the standing coupling). No goal row, note, or prose line was edited.
