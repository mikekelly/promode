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

### Code-reviewer round 1 (2026-08-21) — REWORK

Landed scope reviewed at `5555e71` from a clean archive checkout: `83aaece` (methodology tree),
`bf2d891` (repo surfaces, runbooks, guard header, two node notes), `dab6a7c` (three script-comment
homes), `5555e71` (Outcome). **The 67-gated trio — `INSTALL.md`, `goals/GOALS.md`,
`docs/opinionate/ALIGNMENT.md`'s prose head — is out of scope here and pending a second pass**;
this verdict does not cover it. `goals/GOALS.md:394`'s M6 label still reads "(restated: installs
are project-resident and reconciled)" — correctly deferred, and it must move on that pass.

**Blocking — one clause of a ratified owner ruling was dropped, and the O16 inventory says it
survived (M3, O16, M6).** The 2026-08-20 M6 statement led with "**Installs are project-resident
and reconciled, with no packaging on any harness.**" The restated M6 drops the third clause.
Inventory row #1 claims all seven rules "survive verbatim in the restated M6" — six do; *no
packaging on any harness* does not. `methodology/agents/auditor.md`'s frontmatter description
dropped the same clause in `83aaece`, uninventoried (the inventory's row #6 covers line 14 only).
Measured: after the sweep, "packaging" appears in **no** opinion row of
`methodology/docs/opinion-register.md`, **nowhere** in `methodology/OPINIONATE_MAIN_AGENT.md`, and
**nowhere** in `methodology/agents/auditor.md`. Its only surviving living homes are root
`CLAUDE.md:43`, `README.md:13`, and `KANBAN_BOARD.md:22` (a dated record).

Why this blocks rather than being noted: rulings 3 and 4 are cumulative — rev 8 did not reverse
rev 7 — and M6 is the *only* register home for ruling 3's no-packaging opinion. The register is
`@`-imported in this repo only; consumers receive the opinions pre-compiled into the brief, defs
and routed docs, so with the clause gone from all three, a consumer install now carries no
statement of ruling 3 anywhere in its methodology text. Before `83aaece`, `auditor.md`'s
description carried it. That is a reach regression, not only a canonical-row one. §6.6's
restatement text omitting the clause is not a defence: the O16 inventory exists precisely to catch
what a restatement drops, and here it reported green while red (R3 — the narration was weighed at
zero against the diff).

Fix (additive, non-conflicting with ruling 4):
1. Restore "with no packaging on any harness" to M6's statement in `methodology/docs/opinion-register.md`.
2. Restore it to `methodology/agents/auditor.md` (description or the pre-flight paragraph).
3. Re-inline + `check-alignment-node.sh --write-manifest` in the same commit pathspec.
4. Correct inventory row #1 to name the clause and its restored home.

**Non-blocking findings (act on the second pass; not gating this verdict):**

1. **Second-sweep pattern gap — three more same-class script comments survive.**
   `scripts/check-json-valid.sh:7-9` asserts unconditionally that "the only JSON template left is
   the settings-fragment the CC playbook **copies into a consumer's** `.claude/settings.json`";
   `scripts/inline-map.sh:2` ("which `methodology/` template **lands where in a consumer's**
   `.claude/` tree"); `scripts/check-hook-chunk-registration.sh:4` ("the consumer-settings template
   fragment"). The Outcome's second-sweep pattern
   (`inlining template|inlined into consumer|copied into a consumer|copies of every template`)
   matches none of these phrasings. Same class as the three fixed in `dab6a7c`; comment-only.
2. **New rev-8 note carries a link broken in the home agents actually read.**
   `methodology/docs/main-agent-delivery.md:7` links
   `../../docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`, which
   resolves from `methodology/docs/` but **not** from `.claude/opinionate/docs/` (the def-directed
   read path). The sibling rev-5 note on line 5 uses `../../../docs/design/…`, correct for the
   inlined home. Pre-existing sibling defect at line 54; this adds one instance. Fix: `../../../`.
3. **P7's new `INSTALL c` home is phantom until the gated pass lands conduct rule 7.** §6.6
   mandated it and the Outcome discloses the gating, so this is disclosed, not hidden — but the
   board already tracks one M6 phantom home, so close this one on the same pass.
4. **M5 evidence transfer: sound for P5, loose for P3.** P5 → `cc-project-def-directed-relative-read`
   is supported by the row's own text ("the replacement for `${CLAUDE_PLUGIN_ROOT}`-rooted
   def-directed reads"). For P3, neither `cc-project-resident-binding-delivers` (hook chunks + def
   dispatchability) nor `cc-project-command-namespace-from-path` (namespace exposure via
   `slash_commands`) measures the *`$ARGUMENTS` expands in a command body* half of
   `cc-plugin-commands-args-and-root`; the 2026-08-21 record contains no `$ARGUMENTS` finding at
   all (checked). Nothing is untraceable — both plugin rows stay named as superseded evidence — but
   "P3's successors" over-claims by that half. Either probe it at the project form or name the
   residual explicitly.
5. **Ruling-3 residue passed over inside lines the sweep was already editing.**
   `methodology/docs/agent-knowledge-wiki.md:81` still says "canonical: **the plugin's**
   `docs/opinion-register.md`" — in the very paragraph `83aaece` extended;
   `methodology/docs/opinion-register.md:4` still says "the **plugin** commands". Out of ruling-4
   scope, cheap to take.
6. `runbooks/verify-hook-delivery.md:18,69,70` keeps "template" framing beside the new rev-8
   paragraph. Cosmetic, same class as the deliberately-deferred `inline-methodology.sh` banner.

**Verified by re-running, not by reading the Outcome:**
- Chunk map reproduces **exactly** as claimed — 9893 / 6960 / 8098 / 9085 / 1707 / 8067 against the
  10k cap; 5 `<!-- CHUNK -->` markers (N=6); §opinionate-audit is **chunk 5**, §agent-knowledge
  **chunk 3**; 6 hook commands registered in each of the 4 `SessionStart` matchers. §6.6's "line
  155 is in chunk 1, land it as a new `<!-- CHUNK -->`" was wrong, and the author measured rather
  than obeyed (P1). Finding (a) **upheld**; M4 satisfied with no rationale trimmed.
- Finding (b) — the three homes beyond §6.6 are real, carried the superseded framing, and are
  comment-only. **Sound**, but incomplete: see non-blocking 1.
- The one §6.6 row deliberately not taken (`inline-methodology.sh` banner) is **acceptable** —
  §6.6 itself recommends leaving it, and T-3b/task 71 regenerates the manifest anyway.
- Guards green at `5555e71`: `check-hooks.sh`, `check-inlined-copies.sh`,
  `check-shared-principle-checksums.sh`, `check-alignment-node.sh` (82 claims: 13 goal rows, 46
  artifacts), `check-goal-citations.sh`, `check-register-integrity.sh`, `check-claude-md-imports.sh`.
- Pathspec hygiene **clean**: no `INSTALL.md`, no `goals/GOALS.md`, no task-67 file in any of the
  four commits. `ALIGNMENT.md` diffs are **machine-section only** — zero prose lines changed.
- Decision-node edits are **one dated clause each**, appended inside the existing 2026-08-20 note;
  both holdings untouched.
- Every changed line in `scripts/` and `methodology/hooks/` is a comment — zero behaviour change.
- Residual grep re-run independently over living surfaces: every surviving hit is either inside a
  dated supersession quotation, a dated record (`KANBAN_BOARD.md`, `DONE.md`, the rev-8 draft), or
  names the framing as **rejected** — except the three in non-blocking 1.
- O16 spot-check of three replaced passages: row #6 (`auditor.md:14`, five rules) **all survive**;
  row #10 (root `CLAUDE.md`, eight rules, file still 49 lines) **all survive**; row #12
  (`.claude/README.md` §Why a copy, four rules) **all survive**. Row #1 is the failure above.

**Considered, not blocking:** the long explanatory parentheticals added to P6/P7's homes column read
as more prose than the register's "slug + one-line statement + homes" convention invites, but rows
M0, O11 and R4 already carry comparable calibration clauses — within project norms (R5).

**Not verified:** no live Claude Code session was run, so hook delivery of the edited chunks was
measured only through `opinionate-main-context.sh` directly, not observed in a real session; the
manual tier of `runbooks/verify-hook-delivery.md` was not exercised. I did not run the test suite
(R2) — the guards above were run as read-time evidence for claims in the Outcome, not as a suite
baseline. The gated trio was not reviewed. No background processes were left running.

---

## Second pass + round-1 rework (2026-08-21)

Commits `8618e86` (round-1 rework) and `01ea34c` (the three files gated on task 67, closed
APPROVED round 4 at `f040080`). All guards green before each: `check-hooks.sh`,
`check-alignment-node.sh` (82 claims — 13 goal rows, 46 artifacts), `check-goal-citations.sh`
(119 citations), `check-register-integrity.sh`, `check-claude-md-imports.sh`,
`check-inlined-copies.sh`, `check-shared-principle-checksums.sh`.

### Correction to O16 row #1 (the round-1 blocker)

Row #1 of the first-pass inventory claimed all **seven** rules of the 2026-08-20 M6 statement
"survive verbatim in the restated M6". **Six did.** The seventh — **"with no packaging on any
harness"**, ratified as owner ruling 3 / rev 7 — was dropped from M6's statement, and `83aaece`
dropped it from `methodology/agents/auditor.md`'s frontmatter description as well, uninventoried.
Measured after that sweep: `packaging` appeared in **no** opinion row of the register, **nowhere**
in the brief, and **nowhere** in `auditor.md`.

Why it mattered rather than being cosmetic: **rulings 3 and 4 are cumulative** — rev 8 restated
what an install *is*, it did not reinstate packaging — and M6 is ruling 3's **only** register home.
Consumers never receive the `@`-imported register; they get the opinions pre-compiled into brief,
defs and routed docs. With the clause gone from all three, a consumer install carried no statement
of ruling 3 anywhere in its methodology text. Restored in `8618e86`:

| home | restored form |
|---|---|
| `methodology/docs/opinion-register.md` M6 | statement now leads "project-resident realisations of the goals, reconciled, **with no packaging on any harness**", with the cumulativeness said out loud so a future restatement cannot re-read the clause as superseded |
| `methodology/agents/auditor.md` | frontmatter description **and** the §your-role pre-flight paragraph |

Deliberately **not** added to the brief: M6's homes are `CM, AUD`, so a third home is a
homes-column change §6.6 did not mandate; root `CLAUDE.md` and `README.md` already carry it.

**The failure mode is the finding worth keeping.** The O16 inventory *reported green while red* —
it asserted survival of a clause the diff had removed. An inventory is only evidence if it is
checked against the diff rather than written from intent (R3, applied to my own narration). The
cheap counter-check, now stated as a constraint: **for every replaced passage, grep the distinctive
phrase of each rule it carried across the post-edit tree before writing the row.**

### Non-blocking findings, all six closed

1. **Three more same-class script comments** the second sweep's pattern missed —
   `scripts/check-json-valid.sh` (the settings fragment is the reference implementation of hook
   registration), `scripts/inline-map.sh` (the map describes the **copy rung**, not the definition
   of an install — a deriving project has no entry in it), `scripts/check-hook-chunk-registration.sh`.
   Comments only, zero behaviour change. **Pattern gap named:** these say "copies into a consumer's",
   "lands where in a consumer's", "the consumer-settings template fragment" — none matched
   `inlining template|inlined into consumer|copied into a consumer|copies of every template`. A
   future sweep should search the *concept* (`consumer'?s .claude|template`) rather than a phrase list.
2. **`main-agent-delivery.md`'s rev-8 note linked `../../docs/decisions/…`** — resolves from
   `methodology/docs/` but **not** from `.claude/opinionate/docs/`, the home agents actually read it
   from by def-directed read. Now `../../../`, matching the rev-5 sibling. Verified by resolving the
   path from the inlined home, not by reading it.
3. **Ruling-3 residue inside lines this task had already edited** — the wiki's "the plugin's
   `docs/opinion-register.md`" (now names the real path, and states that consumers receive the
   opinions pre-compiled rather than the register itself) and the register preamble's "the plugin
   commands".
4. **`runbooks/verify-hook-delivery.md`**'s "template" framing beside the new rev-8 paragraph.
5. **P7's `INSTALL c` home is no longer phantom** — `INSTALL.md` §7 conduct rule 7 ("External
   evidence before `verified`", with the crystallise-where-replayable clause) landed in `01ea34c`.
6. **The M5 transfer's P3 half no longer over-claims (V5).** The dated note now says plainly that
   P5's successor is exact (`cc-project-def-directed-relative-read` says in its own text that it
   replaces `${CLAUDE_PLUGIN_ROOT}`-rooted def-directed reads) but **neither successor row measures
   the `$ARGUMENTS`-expands-in-a-command-body half** of `cc-plugin-commands-args-and-root`, and the
   2026-08-21 record contains no `$ARGUMENTS` finding at all — so that half **stands on the
   plugin-form row until someone probes it at the project form**. Both plugin rows stay named and
   stay unchanged in `harness-register.md`.

### O16 rows for the second pass

| # | passage replaced | rules it carried, and where each survives |
|---|---|---|
| 16 | `INSTALL.md` §5 `provisional` gloss ("a step resting on it is a marked, inert stub that the runbook **skips** and reports as `blocked-provisional`") | *evidence below record grade* survives; *the runbook must not silently treat it as verified* survives as "never copy-and-trust" + "verify it externally here". The replaced sentence is quoted in the row. **The `blocked-provisional` token is NOT retired here** — that is task 71's; §9 still names it, and the note says so |
| 17 | `INSTALL.md` §5 closing sentence ("The full corpus wording that implements the ruling lands with tasks 69–70; until it does, step 6 is the operative statement…") | *step 6 is the operative statement* survives, now alongside the landed homes; the interim framing is replaced because it became false when task 70 landed. Nothing lost — the paragraph gains which artifact is canonical for what |
| 18 | `goals/GOALS.md` grade table (`provisional` / `degraded` / `unbound` glosses) + the `grade` column meaning | *evidence-below-record-grade*, *weaker mechanism, the playbook says so at the step*, *a named gap never a silent omission*, *only `unbound` may leave evidence empty and the checker fails an empty cell otherwise* — **all four survive**. The superseded per-goal reading and the stub/skip sentence are quoted. **No cell, citation or grade value moved**; `check-goal-citations.sh` green (119) |
| 19 | `ALIGNMENT.md` opening paragraph ("a real copy of the `methodology/` templates, written the same way a consumer's would be") | *opinionate is the first consumer of its own methodology*, *the `.claude/` tree is a real copy*, *this repo carries the same node any consumer gets*, *what the node records* — all survive; the replaced clause is quoted, and the reason this repo copies (§0.5) is added |
| 20 | `ALIGNMENT.md` honesty notes 2 and 3 | nothing removed — note 2 is scoped to copied artifacts (the count-free discipline 67 fought for is untouched), note 3 keeps its whole two-axes argument and gains the forward pointer to task 71 |
| 21 | three script comments + `verify-hook-delivery.md` + wiki/register residue (non-blocking 1, 3, 4) | comment/prose labels only; every existing WHY sentence survives verbatim in each |

### Still open after this pass

- **Task 71 (T-3b)** owns the alignment-node schema: `realised: copied|derived` per manifest
  entry, and retiring `blocked-provisional`. Three places now carry a forward pointer to it
  (`INSTALL.md` §5, `goals/GOALS.md`'s `provisional` row, `ALIGNMENT.md` note 3) — those pointers
  are what task 71 should sweep.
- **The `$ARGUMENTS`-at-project-form probe** (non-blocking 6) is an unprobed residual, now named
  in the register rather than rounded up.

### Code-reviewer round 2 (2026-08-21) — APPROVED

Reviewed `8618e86`, `01ea34c`, `b1527a2` from a clean detached worktree at `b1527a2` (the live tree
was excluded deliberately: task 71 is mid-flight on `INSTALL.md`, `ALIGNMENT.md`,
`alignment-node.md`, `GOALS.md`, the node guard and its fixtures). The round-1 blocker is closed and
all six non-blockers are closed. **The gated trio is now landed and in scope for this verdict.**

**Round-1 blocker — closed, and closed better than asked.** M6's statement now leads "project-resident
realisations of the goals, reconciled, **with no packaging on any harness**", and adds a gloss I did
not ask for and that earns its place: *rulings 3 and 4 are cumulative — ruling 4 restated what an
install is, it did not reinstate packaging; this row is ruling 3's only register home.* That converts
a clause a future restatement could drop again into one it cannot drop by accident (M3). The clause is
restored in `auditor.md`'s frontmatter description **and** its §your-role pre-flight. Re-derived all
seven rules of the superseded M6 by grepping each rule's distinctive phrase against the post-edit row
— **7/7 present**, so O16 row #1 is now true as written. The decision *not* to add a third home in the
brief is correctly reasoned (M6's homes are `CM, AUD`; root `CLAUDE.md` and `README.md` already carry
it) and is a dismissal with a stated reason, not a silence (R5).

**Non-blockers 1–6 — all closed, verified individually:**
1. The three same-class script comments are conditionalised, not merely relabelled —
   `check-json-valid.sh` now says copied "**where that consumer's harness/model point matches**,
   derived from the goal where it does not"; `inline-map.sh` says the map "describes the copy rung,
   not the definition of an install" and that a deriving project has no entry in it. The Outcome also
   names the pattern gap and prescribes searching the *concept* next time — the right fix.
2. Link fix verified by **resolving it from both homes**, not by reading: at `b1527a2` the rev-8 link
   is `../../../docs/decisions/…`, which resolves from `.claude/opinionate/docs/` (the def-directed
   read path) and matches the rev-5 sibling.
3/4. Ruling-3 residue and `verify-hook-delivery.md` framing closed; the wiki now names the real
   register path and adds that consumers receive the opinions pre-compiled rather than the register.
5. P7's `INSTALL c` home is **real** — `INSTALL.md` §7 conduct rule 7 carries the
   crystallise-where-replayable clause. P6's install-side home likewise.
6. The P3 residual is now named in the register under V5 — exactly the honest ceiling, not rounded up.

**Assumption 1 pressed — the guard's header skip. Safe, and the "missing negative control" concern
resolves as already covered.** Tested empirically rather than read: (a) baseline passes; (b) renaming
the **third** column again still passes, so the skip is independent of the heading task 70 moved —
`check-alignment-node.sh:406` keys on `| target |`, the first column, untouched; (c) renaming the
**first** column does **not** false-close — it fails loudly with an accurate diagnostic ("a renamed
label must break the build, not quietly unhook the row from its check"). Task 67 round-3's
coverage-not-recognition hardening already guarantees the fail-loud property, so a dedicated fixture
would re-assert what the existing coverage assertion enforces (T18 proportionality). No action needed;
recording it so the concern is not re-raised.

**Assumption 2 pressed — conduct rules 6–7. Sound.** §6.6 mandates them in the conduct section by
name, and the landed text matches the mandated text plus its why (M3). They do restate step 6's
bullets 1/2 and 4/5 within ~70 lines, which is a mild K5 tension — but it is signposted in both
directions (rule 6 ends "Mechanics: step 6"; step 6 bullet 3 says "see §7 for the rules that govern
how"), each copy carries its own rationale, and §7 is explicitly the normative list an agent consults
for what it may change. Within project norms; not blocking.

**`01ea34c` against §6.6 and §0.2 — faithful.** `INSTALL.md`: §5 heading third column only
("reference grades today"), grade glosses restated to grade the reference, §5's open question closed
with the landed homes named and canonical ownership split (M6 for the opinion, GOALS.md for grades,
INSTALL.md for procedure), conduct rules 6–7, step 8's sentinel clause with "a derived realisation
earns `verified` on exactly the same evidence a copied one does", step 9's copied-vs-derived reporting
and drift narrowed to copies. `GOALS.md`: grade column meaning + the four glosses restated per §0.2
(grades grade the reference, never the goal), `unbound` gains "→ derive". **Verified the "no cell,
citation or grade value moved" claim mechanically — zero binding-table rows changed in the diff**, and
`check-goal-citations.sh` resolves 119. `ALIGNMENT.md` is **prose-head only** in `01ea34c` (no
`sha256`, `audited_up_to`, `install:` or `binding:` line touched); `8618e86`'s `ALIGNMENT.md` hunk is
**machine-only** manifest regeneration in the same pathspec as its re-inline, the standing coupling.
Nothing 67/68 wrote was lost: note 2's count-free discipline is intact, note 3 keeps its whole
two-axes argument.

**The deliberate `blocked-provisional` deferral is coherent.** Rev 8 §0.3(b) assigns the token's
retirement to T-3b, and all three surfaces say so with a date — `GOALS.md`'s `provisional` row,
`INSTALL.md` §5's note ("so §9 still names it"), and `ALIGNMENT.md` note 3. `INSTALL.md` §9 therefore
still lists the token by design. This is a *disclosed, dated, assigned* transient rather than a corpus
that silently says two things, which is the M3/M0 line — and it closes with task 71.

**Verified at `b1527a2` in a clean git checkout:** `check-hooks.sh` **green**;
`check-alignment-node.sh` 82 claims (13 goal rows, 46 artifacts); `check-goal-citations.sh` 119;
`check-inlined-copies.sh`, `check-shared-principle-checksums.sh`, `check-register-integrity.sh`,
`check-claude-md-imports.sh` all green. **Note for whoever runs the suite next:** `check-hooks.sh`
fails in the *live working tree* right now, and it is **not** task 70 — it is task 71's uncommitted
red-first fixtures carrying `realised: copied` against a guard that does not accept the tag yet, which
is the correct RED state for T-3b. Confirmed by running the suite at `b1527a2` in isolation.

Residual grep re-run independently over living surfaces: every surviving hit is a dated record, a
quotation inside a dated supersession note, a framing named as **rejected**, or an explicitly
conditionalised copy-rung statement. No living surface asserts the superseded framing as current.

**Considered, not blocking:** `methodology/docs/main-agent-delivery.md:54`'s pre-existing
`../../docs/decisions/2026-07-activate-command-rejection.md` still breaks from the inlined home. I
flagged it in round 1 as pre-existing and asked only for the new instance; leaving it is correct
scope discipline (P10). Worth a one-character fix whenever that file is next opened.

**Not verified:** no live Claude Code session was run, so chunk delivery of the edited brief was not
observed in a real session and the manual tier of `runbooks/verify-hook-delivery.md` was not
exercised. I did not run the test suite as a baseline (R2) — the guards above were run as read-time
evidence for the Outcome's claims. Task 71's in-flight changes were deliberately not reviewed. The
`$ARGUMENTS`-at-project-form fact remains unprobed, correctly recorded as a residual rather than
closed. No background processes left running; the review worktree was removed.
