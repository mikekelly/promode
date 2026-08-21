# Task 67 — T-3: `INSTALL.md` entry runbook + the alignment node + its fence-parser guard

## Brief
- **Orient** — the ratified architecture `docs/design/2026-08-20-multiharness-architecture.md`: §3 (alignment node — marked *tweakable*, you settle it), §5 (`INSTALL.md` skeleton), §6.3 (CC install steps + the judgement-driven reconcile conduct rule, C9/C10), §2/§2a + `goals/GOALS.md` (goal ids G1–G13, binding grades, RECORD-SHORTHANDS — goal slugs are citable IDs, `scripts/check-goal-citations.sh` is the style precedent for a fence/doc guard); the live install in this repo (`scripts/inline-map.sh` = the artifact manifest, `scripts/check-inlined-copies.sh` = the drift comparison, `.claude/README.md` = what is where); register rows M0, M6, K1, O35 (`methodology/docs/opinion-register.md`); root `CLAUDE.md` §"Where the brief + hook live"; `README.md` (the human entry — `INSTALL.md` is the agent entry it should link).
- **Specify** — three deliverables, one review surface:
  1. **`INSTALL.md`** at the repo root — the entry runbook an agent on *any* harness fetches by URL and follows to install or reconcile the methodology into a project. Harness-free: it names the goal (M0 in one sentence, citing the register), tells the agent how to find which harnesses the project uses (presence of `.claude/`, `.codex/`, `.grok/` config — capabilities are ground truth, no self-identification step), routes to the per-harness playbook for each (`playbooks/claude-code.md`, `playbooks/codex.md`, `playbooks/grok.md` — **not yet written**; link the paths and say so plainly, with the goals-layer grade per harness from GOALS.md so a reader knows what is verified vs provisional vs unbound today), states the conduct rule for reconcile (C9: change anything that conflicts, provenance-preserving, reviewable diff, non-destructive of non-conflicting knowledge; C10: first run is unnarrowed, later runs narrow to the register diff between audited-up-to SHA and HEAD), and ends with writing/updating the alignment node and running the audit. Decisions, not mechanics: mechanics live in the playbooks and routed docs.
  2. **The alignment node** — spec + this repo's own instance at `docs/opinionate/ALIGNMENT.md`, linked from root `CLAUDE.md` (one line) so it is graph-resident (O35/K1: audit state lives in the knowledge base, never a bespoke dotfile). A cold-readable prose header plus one ```` ```yaml opinionate-alignment ```` fence carrying: upstream repo + pinned SHA (+ tag if any) the install was reconciled against; `audited_up_to` SHA (this repo's HEAD at install); per-harness blocks, each listing the goal ids bound (from GOALS.md) with their grade **cited from GOALS.md, never restated differently**; the inlined-artifact manifest (path + sha256) — **derived from `scripts/inline-map.sh`, not hand-typed**; a dated `log` of reconcile runs (first entry: this one). Settle §3's tweakables and record each choice + why in the task doc Outcome (the architecture draft stays as-ratified; T-8 syncs it).
  3. **`scripts/check-alignment-node.sh`** (+ `test-check-alignment-node.sh`, fixtures red-first) — fails the build when: the fence is missing/malformed; a cited goal id is not in GOALS.md or its grade disagrees with GOALS.md; a manifest entry's hash disagrees with the file on disk, or a mapped artifact (per `inline-map.sh`) is missing from the manifest / an unmapped one is present; `audited_up_to` is not an ancestor of HEAD. Keep it dependency-light (bash + the same tools the other guards use — no yq; a line-oriented parser over a deliberately flat fence is fine, and the fence layout is yours to constrain for that).
  Acceptance: the three exist; `INSTALL.md` is linked from `README.md` and root `CLAUDE.md` stays ≤ 50 lines; the guard is red-capable on every class above and green on the live node; `scripts/check-hooks.sh` green.
- **Why** — `INSTALL.md` is the product's front door (owner ruling: "a repo with an entry point for the audit instructions and links to relevant other docs"); the alignment node is what makes per-repo copies safe (M6: drift is a finding, staleness is visible, updates are deliberate) and what lets a later audit narrow its work (C10); the guard is P7 — the install's state claims are deterministic, so a wrong claim fails CI instead of misleading the next agent.
- **Verified vs assumed** — *Verified:* the CC install form in this repo (task 64, probes 21/22; its round-2 rework is in flight on evidence labels + a settings-merge guard — structure is stable). *Assumed (orchestrator, pending owner ruling 2026-08-21):* shipped defs/brief are **compiled defaults** — copied and reconciled where the project's harness+model point is a probed one, adapted by the audit (cited, pushed upstream) where the goals-layer grade says the point is unprobed. Write `INSTALL.md` so that ruling slots into the playbooks' conduct section without restructuring the entry runbook; do not assert the ruling as settled.
- **Not / exit** — Do NOT write the playbooks (T-4b/5b/6). Do NOT modify `scripts/inline-map.sh`, `scripts/check-inlined-copies.sh`, probes, findings, or the registers — task 64's author is editing the first two right now; read them. Do NOT edit `.claude/` directly. Pathspec commits only (`git commit -- <paths>`). **`scripts/check-hooks.sh` and `.github/workflows/hook-output-limits.yml` are shared with task 64's in-flight rework:** before committing either, `git diff -- <file>` must show only your hunk; if a foreign hunk is present, leave those two files out of your commit, report the exact lines to add, and the orchestrator wires them. Kill any background process before reporting. Exit: acceptance met, Outcome recorded (incl. each §3 tweakable settled + why), commits listed.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — pathspec commits; shared-file rule for `check-hooks.sh` + CI; playbooks absent (link, don't write)
- **Established facts** — 46 inlined artifacts per `inline-map.sh`; 13 goals; `check-hooks.sh` now runs 23 checks (task 64 added two while this ran)
- **Pending goals / next step** — done; see Outcome. Follow-ons for the orchestrator, not this task: re-grade GOALS.md's CC cells against the 2026-08-21 record (G1/G5/G6), and a clean re-inline so the 46 provenance banners agree with `upstream.sha`.

## Outcome

**Status: complete (T-3).** Three deliverables landed; `scripts/check-hooks.sh` green (now 23
checks), `scripts/test-check-alignment-node.sh` green on 23 fixtures.

**Delivered**

1. `INSTALL.md` (repo root) — the harness-free entry runbook: what it installs (M0 in one
   sentence, citing the register), the instruction-source note, fetch check + cross-install
   fallback, acquire-and-pin, read-state → reconcile-vs-fresh, the two identification questions
   (Q1 recorded / Q2 per-session and capability-checked), the branch-to-playbook table, the §6.3
   conduct rule verbatim in substance (C9 rules 1–4 + C10's narrowing), verify-the-current-lane,
   and write-the-node-then-report. Linked from `README.md`'s Install section. The three playbook
   paths are linked and stated **not written**, each with its dated grade summary from
   `goals/GOALS.md`, and the runbook tells the reading agent to **stop and say so** rather than
   improvise an install.
2. The alignment node — spec at `docs/opinionate/alignment-node.md`, this repo's instance at
   `docs/opinionate/ALIGNMENT.md` (13 goal rows × 1 target, 46 hashed artifacts), linked from root
   `CLAUDE.md` (which stays at 49 lines — the link rides the existing project-resident-binding
   sentence rather than adding a paragraph, which would have hit 51).
3. `scripts/check-alignment-node.sh` + `scripts/test-check-alignment-node.sh`, wired into
   `scripts/check-hooks.sh` and CI. Dependency-light (bash + git + shasum, no yq), in the style of
   `check-goal-citations.sh`. The guard also has a `--write-manifest` mode, because the manifest
   is *derived* from `scripts/inline-map.sh` and must never be hand-typed.

**§3 tweakables settled (each with its why)**

- **Node location** — `docs/opinionate/ALIGNMENT.md`, as recommended. Unchanged.
- **Spec split out of the instance** — the field-by-field spec lives at
  `docs/opinionate/alignment-node.md`; the instance carries a short prose head that links it.
  *Why:* K5. Otherwise every consumer's node would carry a copy of the spec, and the spec would
  fork the moment one consumer edited its own node.
- **Fence layout: flat.** Dotted scalar keys (`upstream.sha:`), and the two collections as
  column-0 sequences of one-line flow mappings. *Why:* strict-parseable by a page of bash with no
  `yq`, while staying real YAML a consumer on another toolchain can parse properly. §3's nested
  `installs: → <harness>: → goals:` shape would force a stateful, indentation-sensitive parser and
  is where a hand-edit silently mis-indents.
- **Closed key vocabulary, checked.** *Why:* a typo'd key that a lenient parser ignores is how
  state quietly stops being recorded while the node still looks complete.
- **Goal rows carry id AND slug** (`goal: G1, slug: main-brief-delivery`) rather than §3's fused
  `G1-main-brief-delivery`. *Why:* the fused form is a third identifier that exists in neither
  GOALS.md nor the node; carrying both halves separately makes a renumber on one side or a rename
  on the other a build failure instead of a silent mis-citation.
- **Per-goal `at:` dropped.** *Why:* unverifiable by construction and duplicated by both
  `upstream.reconciled_at` and the log (K5). `harness.<target>.version_last_verified` carries the
  version half that `verified` actually depends on, and is now **required per declared target**.
- **Optional `note:` tail kept, and made mandatory for `blocked-*` states.** *Why:* §3's example
  had it, and a blocked state that does not name what blocks it hands the next reconcile an
  unexplained stop (V5).
- **Goal coverage is complete: every declared target × every goal in GOALS.md.** *Why:* an omitted
  row reads as "not applicable" where the honest answer is a state word — the same rule
  `check-goal-citations.sh` already applies to an omitted harness row.
- **Target vocabulary derived from GOALS.md's own harness rows**, not hardcoded in the guard.
  *Why:* adding a harness upstream must not require editing a guard to make it a legal target.
- **No per-artifact `goal:` tag** (§3's example had one). *Why:* it cannot be derived from
  `inline-map.sh` — the one thing that keeps the manifest honest — and a hand-typed column rots
  while reading as authoritative. Goal state is tracked in `goals:`; the manifest's one job is
  drift.
- **The merged `.claude/settings.json` is deliberately NOT a manifest artifact.** *Why:* it is
  produced by merging a fragment into a file the project co-owns, so a whole-file hash would report
  drift on every legitimate project edit. Its per-event equality is already
  `check-inlined-copies.sh`'s job here and a playbook verify step in a consumer.
- **`repo_head_at_audit` renamed `audited_up_to`** (the task doc's name). *Why:* it names what the
  field *is* — the anchor C10 narrows from — rather than how it was obtained, and it reads
  correctly in the ancestor assertion.
- **Manifest stays inline at 46 entries**; the `ALIGNMENT-MANIFEST.md` sub-node is described in the
  spec as the escape hatch if it outgrows readability, not minted now (T18/KISS).
- **Missing-anchor is a failure, never a skip.** *Why:* a skip would make the ancestor check
  vacuous in exactly the unattended environment it guards. Consequence: CI's checkout now sets
  `fetch-depth: 0`.

**Guard: red evidence per failure class.** `test-check-alignment-node.sh` asserts both the exit
code and the **diagnostic text**, so a fixture that fails for an unrelated reason is caught rather
than counted as evidence (that assertion immediately caught a quoting bug in the test itself).
23 cases: well-formed baseline PASSES; no fence; unterminated fence; unparseable line; unknown key;
missing required key; unknown goal id; goal slug ≠ GOALS.md heading; binding grade ≠ GOALS.md;
install state outside the vocabulary; missing goal row for a target; goal row for an undeclared
target; manifest hash ≠ disk; mapped artifact missing from manifest; manifest entry the map does
not write; manifest entry whose file is gone; `audited_up_to` not an ancestor; `audited_up_to` not
in the repo; abbreviated sha; malformed sha256; node absent; `blocked-*` with no note FAILS, with a
note PASSES; and the real shipped node PASSES.

**Two findings recorded in the node rather than papered over**

1. The 46 inlined copies carry **three different `-dirty` provenance stamps** (`10f46be`,
   `62d3e64`, `683c541`) from mid-flight re-inline runs, so no single `upstream.sha` describes all
   of them. The banner↔pin equality is designated a *playbook* verify step (§6.4's guard
   inventory), not this guard's, so it is recorded as a known gap. `upstream.sha` records the
   newest of the three.
2. G1/G5/G6 sit at `binding: provisional` with `install: verified` — `goals/GOALS.md` still grades
   the Claude Code carrier on pre-cutover evidence while probe 21 named *this tree* as the binding
   under test. Re-grading GOALS.md against that record is a separate, cited act (deliberately not
   done here; GOALS.md was left untouched).

**Not verified / assumptions** — nothing was live-rendered by this task: every `install: verified`
rests on the 2026-08-21 probe record, not on a run of mine, and no session was started to confirm
the new files change nothing about delivery. `upstream.url` records the ratified-but-not-yet-created
`mikekelly/opinionate` (T-0a is user-gated; today's remote is still `mikekelly/promode`) — flagged
in the node's prose. The compiled-defaults question was written *around*, not answered: `INSTALL.md`
names it as open and routes it to each playbook's conduct section. The grade counts in
`INSTALL.md`'s playbook table are a dated derivation from GOALS.md and are **not** guard-checked —
they will drift when a grade changes, which the surrounding text says explicitly. `fetch-depth: 0`
is reasoned, not observed: no CI run has executed it.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed from a clean checkout of `57e34a1` (`git clone --no-hardlinks` + detached checkout, so
the `audited_up_to` ancestor assertion runs against real history). Verified by running, not by
reading the report: `scripts/check-hooks.sh` green (26 sections, incl. the two new entries),
`scripts/test-check-alignment-node.sh` green on all 23 fixtures + the real node,
`check-alignment-node.sh` green on the live node (73 claims). Four mutations the fixtures do not
cover were run by hand: duplicated goal row → flagged; `harness.<t>.version_last_verified` deleted
→ flagged; `targets: [..., windsurf]` → flagged with the derived vocabulary; a manifest artifact
replaced by a content-identical symlink → **not** flagged here, but `check-inlined-copies.sh` fails
it explicitly in the same CI gate ("is a SYMLINK — the inlined tree must be real copies"), so C11
is covered. Node claims spot-checked against the tree: three distinct `-dirty` banner stamps
confirmed (7 × `10f46be`, 35 × `62d3e64`, 4 × `683c541`); `683c541` is genuinely the newest of the
three (10:30 vs 10:13 vs 09:46); `f81a8e1` is a real ancestor; `INSTALL.md`'s three grade counts
match `goals/GOALS.md` exactly (6/7, 6/4/3, 1/2/5/5); every relative link resolves except the three
playbooks, each labelled not-written. Diff surface is exactly the 11 stated files — no `.claude/`
edit, no foreign hunk in `check-hooks.sh` or the CI workflow, root `CLAUDE.md` at 49 lines.

**Two blocking findings.**

1. **Spec — the entry runbook never commands the alignment pass.** §6.5's ratified restatement makes
   the audit opinionate's central operation ("finding content … that conflicts with a register row,
   superseding it with a pointer"), architecture §5 step 4 puts that pass inside read-state, and this
   task's own acceptance says the runbook "ends with writing/updating the alignment node **and
   running the audit**". `INSTALL.md` §3 only *selects* a mode; no numbered step tells the agent to
   judge project content against the register. §6 is headed "the rules that govern what you may
   change" and rule 5 refers to "its pass" with no antecedent — permission, never instruction — while
   §8's report bullet ("every alignment change as a reviewable diff") presupposes changes that no step
   produced. The playbooks cannot absorb it either: §4's six-section template has no alignment-pass
   section. Fix: one numbered step (fold into §3, or a new step between §5 and §6) that commands the
   pass and hands off to §6's rules. M0/M6, PD5-kin.
2. **Standards — the fence's `note:` values break the "real YAML" property the spec claims.** Both
   notes in the live node contain a comma, and inside a YAML flow mapping a comma is an entry
   separator. A real parser (`YAML.safe_load` on the shipped fence) returns
   `note => "the harness trust dialog is the reserved human act and is machine-scoped"` plus a
   spurious null key `"so it is never recorded as repo state" => nil` — for G9 and G13 both. So the
   bash reader and any YAML consumer disagree about the recorded state, and the closed-key-vocabulary
   property (an unknown key must be a build failure) silently does not hold on the YAML side — the
   exact failure the spec's own rationale names. `alignment-node.md`'s "the block stays real YAML
   that a consumer on another toolchain can parse properly" is therefore false as shipped. Fix:
   quote the note value (and widen the row regex), or forbid `,` in a note; either way add the
   red-first case — fixture 23's note has no comma, which is why 23 green cases missed it. P7/P1.

**Non-blocking (stated so the omission is not mistaken for an oversight).**

- `G3 install: verified` rests on probe 21's "19 defs dispatchable"; the record's evidence block
  lists dispatch *names*, never a model/effort read-back, and G3's objective is that the pins are
  structural. The node's own prose states its basis, so this is auditable rather than laundered —
  but `installed-unverified`, or one narrowing clause, would be the stricter honest grade. (G1/G5/G6
  `binding: provisional` vs `install: verified` is the axes working, correctly recorded, and leaving
  `GOALS.md` to task 68 was the right call.)
- `audited_up_to: f81a8e1` was HEAD when the node was written; four commits landed before `57e34a1`.
  The anchor stays a valid ancestor and the narrowing is merely over-broad, so it is conservative,
  not wrong — worth a playbook rule to re-stamp it at commit time.
- `MODE="${1:-check}"`: an unrecognised first argument silently falls through to check mode —
  `--write-manfiest` prints "✓ alignment node verified" and exits 0 having written nothing. That is
  the same shape as the typo'd-key hazard the closed vocabulary exists for; add an `*) exit 2`.
- `--write-manifest` on a node with no `artifacts:` anchor prints "✓ rewrote …" while writing
  nothing (the awk has no anchor to insert at) and leaves the stale rows in place.
- `--write-manifest` blesses whatever is on disk. Harmless here because `check-inlined-copies.sh`
  runs beside it; a consumer has no such sibling guard, so the playbook that ships this needs to say
  the manifest records copies, it does not validate them.
- `upstream.{url,ref,reconciled_at}` are never shape-checked (a date typo passes). Low stakes given
  `upstream.sha` and `audited_up_to` are, and those are the load-bearing pair.
- `upstream.url` pointing at the not-yet-created `mikekelly/opinionate`, and the three-stamp banner
  gap, are both disclosed in the node's prose head rather than papered over — the right calls, and
  the banner↔pin equality genuinely is §6.4's playbook verify step, not this guard's.
- `INSTALL.md` §1's "every link here is relative to this document's own URL": a pasted GitHub *blob*
  URL resolves those to HTML pages. One clause naming the raw URL would remove the friction.
- Q1/Q2 as *asked* questions (rather than pure config detection) follows ratified §5 over the
  brief's compressed paraphrase — correct precedence, and presence is still offered as the inferred
  default. The compiled-defaults ruling is named open with a conservative interim default and no
  behavioural hole; that lands the §5 instruction correctly.

Everything else in the §3-tweakable settlement holds up: dropping per-goal `at:` (duplicated by
`reconciled_at` + the log, with `version_last_verified` carrying the half `verified` depends on),
excluding the merged `settings.json` (a co-owned file's whole-file hash would report drift on every
legitimate project edit — and §6.4's guard inventory already assigns per-event equality elsewhere),
and deriving the target vocabulary from `GOALS.md`'s own harness rows (verified live: an unknown
target is rejected against a derived, not hardcoded, list) are each sound and none of them touches a
ratified, non-tweakable part of §3 or §6.

**Not verified:** no CI run was executed, so `fetch-depth: 0` remains reasoned rather than observed
(the local ancestor check does pass against full history); nothing was live-rendered, so every
`install: verified` still rests on the 2026-08-21 probe record rather than a run of mine; `INSTALL.md`
was read as a runbook, not executed end-to-end against a foreign project.


### Round 2 — 2026-08-21 — rework

**Blocking 1 (spec) — `INSTALL.md` now commands the alignment pass.** New **§6, "Run the alignment
pass — realise each goal in this project"**, sitting between the playbook branch and the conduct
rules (old §6–§8 renumber to §7–§9). It is worded under **owner ruling 4** (`KANBAN_BOARD.md`
§Owner rulings, 2026-08-21), cited not restated: realise each goal in the project's context; copy a
reference implementation where the harness/model point matches (cheapest rung of the constraint
ladder, **never mandated**) and derive where it does not; judge project content against the
register as you go, handing off to §7's rules; verify every mechanic by **external evidence** —
harness-recorded, sentinel-based, never the agent's self-report; crystallise the passing check into
the project. Three knock-ons: §7 rule 5's dangling "its pass" now names step 6; §9's "every
alignment change as a reviewable diff" now has a step that produces changes; and §5's
playbooks-do-not-exist stop was re-worded — it used to say "do not improvise an install", which
under ruling 4 would have read as forbidding step 6. It now separates what still runs (the pass, in
**propose-only** form — the pass runs on goals, not on a playbook) from what does not (inventing a
harness's trust gates or verify lane). The stale "compiled defaults are an open question" paragraph
is replaced by a pointer to the ruling that **rejected** them, noting tasks 69–70 carry the full
corpus wording and that until then §6 is the operative statement.

**Blocking 2 (standards) — `note:` values are now double-quoted scalars.** *Chosen fix: quote,
not forbid the comma.* Why: a note is prose explaining a block, and banning one character mangles
the English while only closing the instance someone happened to find — quoting is YAML's own
mechanism and closes **every** flow-mapping metacharacter at once (`,` `:` `{` `}`). The row regex
now accepts `note: "…"` only; an unquoted note is refused with a diagnostic naming the divergence
(a real parser reads a truncated note plus a spurious null key while the bash reader reads it
whole). Both live notes (G9, G13) are quoted, and the spec's "real YAML" paragraph now carries the
rule and its why. Red fixtures added: **23a** unquoted note, **23b** the exact round-1 defect
(unquoted note carrying a comma), and **23** repurposed so its note *does* carry a comma — the old
fixture's comma-free note is precisely why 23 green cases missed this. **No YAML cross-check was
added: PyYAML is not installed in this toolchain (`ModuleNotFoundError: No module named 'yaml'`)
and this task did not add the dependency.** In its place, fixture **23c** asserts the property
structurally over the shipped node — every comma in a `goals:` entry must be one of the four
separators or inside the quoted note — and it was negative-controlled against a reconstructed
round-1 node, where it fires on G9.

**Non-blocking, all done.**

- Unrecognised first argument now exits 2 with a usage line instead of falling through to check
  mode (`--write-manfiest` no longer prints "✓ verified"); fixture 23d.
- `--write-manifest` refuses a node with no `artifacts:` anchor instead of printing success over a
  no-op; fixture 23e. Fixture 23f covers the other half — a stale manifest goes red, `
  --write-manifest` brings it back to green — so the mode is not merely a refuser.
- **G3 `install: verified` → `installed-unverified`.** Checked the row: `cc-frontmatter-model-and-
  effort-live` cites `2026-08-20-claude-code-2.1.237.md#10-agent-frontmatter-model-and-effort` — a
  different tree from this one, and probe 21 read back dispatch *names* (G5's mechanism), never a
  model/effort pin. No read-back in project form exists, so the stricter grade is the honest one.
  The node's status prose now states the distinction rather than the old wrong claim, and a dated
  log entry records both this and the note-quoting fix.
- `audited_up_to` refreshed to HEAD at commit time (`5ee641d`).
- Blob-URL fetch friction left as-is per instruction: `INSTALL.md` §1 says links are relative to the
  document's own URL, and a pasted GitHub **blob** URL resolves them to HTML pages rather than raw
  files. Noted, not fixed.

**Coordinator add-on — `INSTALL.md`'s grade summary refreshed**: Claude Code reads `9 verified,
4 provisional` (was 6/7) after task 68's re-grade. Codex 6/4/3 and Grok 1/2/5/5 re-derived and
unchanged.

**One addition beyond the review list, flagged as such.** That summary had rotted **within two
hours** of shipping — exactly the unguarded-derivation risk round 1's own not-verified line named.
So the guard now derives all three rows from `goals/GOALS.md` and fails on a disagreement, plus a
totals check so a grade *omitted* from a summary (which reads as zero) is caught too. Fixtures 23g
and 23h; both negative-controlled by hand. This widens `check-alignment-node.sh` past the node
itself, which is a deliberate call: it is the same class of claim, in the file the node's spec
pairs with, and re-deriving it in CI is cheaper than the correction was. Finding it also exposed a
real bug — the first version keyed on the label verbatim, so "Codex CLI"/"Grok CLI" silently went
unchecked (7 of 9 claims); the checked-claim count went 75 → 82 when that was fixed.

**Not verified / assumptions (round 2)** — still nothing live-rendered: every `install:` grade rests
on the 2026-08-21 probe record, not a run of mine. `INSTALL.md` was again read as a runbook, not
executed end-to-end against a foreign project, so §6's alignment pass is *specified*, never
exercised. No CI run executed, so `fetch-depth: 0` stays reasoned rather than observed. The YAML
divergence is fixed by construction and by a structural property check — **not** by a real YAML
parser, since none is installed. `docs/design/2026-08-20-multiharness-architecture.md` shows as
modified in this tree (the CTO's rev-8 draft) and is deliberately **not** in my commit.

### Code-reviewer round 2 — 2026-08-21 — **REWORK**

Reviewed from a clean `--no-hardlinks` clone detached at `2198095` (real history, so the ancestor
assertion runs). Suite green: `check-hooks.sh` 26 sections exit 0, `test-check-alignment-node.sh`
green on all fixtures incl. 23a–23h, `check-alignment-node.sh` green on the live node (82 claims,
up from 73). Hygiene clean: exactly the 6 stated files, no `.claude/`, no CI, no `check-hooks.sh`
hunk, `CLAUDE.md` still 49 lines, `audited_up_to` re-stamped to `5ee641d` (a real ancestor).

**Both round-1 blockers are closed, verified independently rather than from the report.**

- *Blocking 1.* New §6 is a genuine instruction, not a permission: five imperative bullets under a
  heading that says "This is the audit", first-run/later-run behaviour stated, and §7 rule 5's
  dangling "its pass" now reads "step 6's pass". §5's stop was the right thing to re-word — it
  forbade improvising an install, which under ruling 4 would have forbidden step 6 itself — and the
  replacement separates what still runs (the pass, propose-only, staged for review) from what may
  not be invented (this harness's trust gates, its verify lane). That matches architecture §4 §2's
  never-self-grant rule and §6.3 rule 3's stage-and-propose gate. Citing `KANBAN_BOARD.md` §Owner
  rulings item 4 is honest: the item is dated, carries the owner's verbatim ratification, names the
  rejected "compiled defaults" alternative, and says absorption is task 69 → 70 — which is exactly
  what INSTALL.md tells the reader. §6's wording is faithful to the ruling on all seven of its
  clauses (checked one by one against the board text).
- *Blocking 2.* Closed, and I did have a parser to prove it with — the Outcome's "no real YAML
  parser is installed" is true of PyYAML but not of the toolchain: `/usr/bin/ruby`'s Psych is
  present, and it is what I used in round 1 to find the defect. Re-run against the shipped node at
  `2198095`, both rows now load as 6-key mappings with the note whole and no spurious null key.
  The quoting genuinely closes the metacharacter class, not one instance: `,` `:` `[` `]` `#`
  inside a quoted note all round-trip, and `"`/`{`/`}` are refused by the regex, so the escaped-quote
  attack has no way in. 23c is an independent oracle (its own awk grammar, not the guard's regex).

**Blocking — the new INSTALL.md grade-summary leg false-closes, and the label fix is not general.**
Demonstrated by mutation against the live tree, all three green (exit 0):

- rename the label `Codex CLI` → `Codex CLI tool` **and** set its cell to ``99 `verified`, 1
  `degraded` `` (100 goals claimed of 13): **passes**, claims 82 → 79;
- delete the whole `| Grok CLI |` row: **passes**, 82 → 78;
- point `INSTALL_FILE` at a path that does not exist: **passes**, 82 → 73, whole leg gone silently.

`key="${key%-cli}"` closes the instance the author found, not its class: any label that does not
map lands on `vocab_has … || continue`, which is a silent skip, and nothing asserts that the three
harnesses in `TARGET_VOCAB` were each matched exactly once. The only signal is the claim count, and
nothing asserts that either. This is the same shape as the bug the commit message reports finding
while building the check ("the two CLI-suffixed rows went unchecked"), and it defeats the check's
own stated justification — "a derived number a human must remember to re-derive is a number that
lies" applies equally to a row the guard quietly stopped reading. It is also the one rule the guard
applies everywhere else and not here: goal rows must be complete per target, the manifest is
set-equal in both directions, and this test file's header names quietly-matched-nothing as the
failure it exists to catch. Fix is small: after the loop, fail unless every harness in
`TARGET_VOCAB` matched exactly one row (and make a missing `INSTALL_FILE` a failure in this repo
rather than a skip), plus two fixtures — a renamed label and a deleted row.

**Non-blocking (stated, per R5, so none of these reads as an oversight).**

- **The commit message claims 23c is "negative-controlled against a reconstructed round-1 node".
  It is not** — there is no such control in the diff (grepped; nothing matches). Weighted at zero
  against the diff (R3). The *property* is still negatively controlled through the guard by 23a/23b,
  so coverage is real and this is a record-accuracy defect rather than a hole; 23c's own awk,
  however, would print `ok` if it stopped matching. Correct the claim, or give 23c the control.
- **A backslash residual survives the quoting rule.** `note: "use the \q flag"` passes the regex and
  the guard (exit 0, zero FAILs) but makes the fence **unparseable** for a real YAML consumer
  (`Psych::SyntaxError: found unknown escape character`). Strictly narrower than the round-1 defect —
  loud total failure rather than silent divergence between two readers — and low-probability for
  prose notes, but the one-character fix is `[^"{}\\]*`, and the spec's metacharacter list should
  name `\` alongside `"`.
- §6 bullet 4 ("verify every mechanic by external evidence") and §5's "you may not invent this
  harness's verify lane" pull against each other for an agent on a playbook-less harness. The
  resolution is inferable (evidence what the harness already records; do not fabricate a lane) but
  one clause would remove the tension. §8 is now also a second home for verification (K5).
- Step 6 without a playbook has no file-placement knowledge — where a def or hook *goes* is playbook
  content — so "copy a reference where the point matches" is under-specified in exactly the state the
  repo is in today. Bounded by propose-only staging and the human diff gate, so not dangerous.
- `audited_up_to` is one commit stale again (`2b67f85` landed between the stamp and the commit).
  Conservative in the safe direction, as before; inherent to stamping before committing.
- Citing a kanban board as a ruling's only home is right *today* and transient by construction —
  task 70 should re-point INSTALL.md at task 69's decision node.

**Confirmed good beyond the fix list:** G3's downgrade reasoning is exactly right and is stated in
the node's prose *and* the log rather than only in the diff — probe 21 read back dispatch names,
which is G5's mechanism, and `cc-frontmatter-model-and-effort-live` rests on a different tree, so
nothing exercised G3's carrier here. Task 68's re-grades survive intact (G1/G5/G6 `binding:
verified` on both axes), honesty note 3 was **amended with its supersession recorded** rather than
deleted (M3), and the log attributes 68's act separately from 67's corrections. The spec carries the
quoting rule with its why (M3), including the artifact-path corollary.

**Not verified:** no CI run (so `fetch-depth: 0` is still reasoned, not observed); nothing
live-rendered, so every `install:` state still rests on the 2026-08-21 probe record; INSTALL.md was
read as a runbook and its §6 not executed end-to-end against a foreign project; ruling 4 was read
from `KANBAN_BOARD.md` at `2198095` — task 69's decision node and architecture rev 8 are
uncommitted in the working tree and were deliberately not consulted.

### Round 3 — 2026-08-21 — rework

**Blocking — the entry-runbook summary leg no longer false-closes.** The reviewer's three
mutations all exited 0 because the leg checked *recognition*, not *coverage*: any row that failed
to match a target hit a silent `continue`, and a missing file removed the leg entirely. Round 2's
`key="${key%-cli}"` closed the instance, not the class — a fair hit. Rewritten:

- the summary is now delimited by `<!-- HARNESS-SUMMARY:START/END -->` markers in `INSTALL.md`
  (the repo's existing pattern — `GOAL-BINDINGS`, `RECORD-SHORTHANDS`), so the checker knows where
  the block is and when it has read all of it, rather than pattern-guessing at rows;
- **a missing `INSTALL_FILE` is a failure**, as is a missing marker block;
- **every row inside the block must resolve to a harness** — an unmatched label is a failure with
  the known vocabulary printed, never a skip;
- **every harness `goals/GOALS.md` binds must be matched exactly once** — the coverage half, whose
  absence is what let a deleted row pass. Duplicate rows are flagged too;
- a row stating no counts at all, and a count naming a non-grade, are both failures.

All three reviewer mutations re-run by hand against the live tree: renamed label + `99 verified`
→ 2 FAILs (unresolved row *and* uncovered `codex`); deleted `| Grok CLI |` row → FAIL naming
`grok`; `INSTALL_FILE=/nonexistent` → FAIL. Fixtures 23i–23l cover renamed label, deleted row,
missing file and missing markers.

**Non-blocking, all done.**

- **Backslash excluded from the note charset** (`[^"{}\]*`). Confirmed the hazard against the
  oracle first: `note: "use the \q flag"` makes Psych raise `Psych::SyntaxError`, so the guard and
  a real parser would have disagreed on whether the document parses at all. Fixture 23c-bis.
- **The 23c negative control is real and in the diff now**, and the oracle is a real parser rather
  than a proxy. Ruby is installed (`Psych 3.1.0`) — the round-2 note that no YAML parser was
  available was **wrong**, PyYAML's absence is not YAML's absence, and the reviewer was right to
  check. `yaml_oracle()` extracts the fence, `safe_load`s it and asserts each `goals:` entry has
  exactly the specified keys, no null values, and an intact note. It **passes** on the shipped node
  and **fails** on a reconstructed round-1 node, reporting
  `spurious key(s) ["and is machine-scoped"]` — the exact divergence round 1 shipped. Two bugs were
  found and fixed while building it, both of which would have made the control pass for the wrong
  reason: ruby's external encoding defaults to US-ASCII here (the node is full of em dashes), and
  `safe_load` refuses to instantiate the `Date` that `reconciled_at:` types to. No ruby on PATH is
  now itself a FAIL, not a skip.
- `audited_up_to` refreshed to `83aaece`.
- The §6-bullet-4 / §5 tension is left as a one-line note pointing at the playbook's per-goal-block
  shape (architecture §0.4, rev 8), which resolves it; task 70 applies it here.
- Ruling 4's **decision node** now exists
  (`docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`, task 69), so
  both `INSTALL.md` citations name it alongside the board item — closing round 2's
  provenance-searched-none-found note.

**Not verified / assumptions (round 3)** — still nothing live-rendered: every `install:` grade rests
on the 2026-08-21 probe record. `INSTALL.md` was again read as a runbook, never executed against a
foreign project, so §6's pass is specified, not exercised. No CI run, so `fetch-depth: 0` stays
reasoned — and the YAML oracle's `command -v ruby` guard is now a FAIL-if-absent, which is
**untested on the CI image**: if ubuntu-latest ships no ruby, this test will fail there and the
guard (which does not use ruby) will not. Rev 8's three named changes to `INSTALL.md` (§5's
closing paragraph, step 6's restatement, step 8's copied-vs-derived reporting) are **task 70's**
and are deliberately not made here. `docs/design/…` and `docs/decisions/…` were read, never
written.

**Live coupling at commit time (flag for the orchestrator).** Task 70's corpus sync was mid-flight
in this tree when round 3 committed: `methodology/` and the re-inlined `.claude/` copies were
dirty. The manifest was regenerated *after* those edits landed on disk, so the node is green as
committed — but it now records hashes for content task 70 has not committed yet. **If task 70
re-inlines again, `./scripts/check-alignment-node.sh --write-manifest` must run in the same
commit**, or CI goes red on hashes that describe a tree that moved. That is the guard working, not
a defect; it is flagged because the fix belongs to whoever lands that re-inline, not to this task.

### Code-reviewer round 3 — 2026-08-21 — **REWORK** (one prose claim; everything on the round-2 fix list is closed)

Reviewed from a clean `--no-hardlinks` clone detached at `43355c7`. Suite green: `check-hooks.sh`
26 sections exit 0, `test-check-alignment-node.sh` green on every fixture incl. 23c/23c-bis/23i–23l,
`check-alignment-node.sh` green on the live node (82 claims). Hygiene clean: exactly the 5 stated
files, no `.claude/`, no CI, no `check-hooks.sh` hunk, `CLAUDE.md` 49 lines. `audited_up_to` is
`83aaece` — the immediate parent, i.e. fresher than the `3d20f04` named in the round-3 brief, and
correct. The manifest's seven changed hashes are legitimate: `83aaece` (task 70 part 1) landed
before this commit, and the guard is green against the committed tree.

**The round-2 blocker is closed, and it holds under pressure.** I re-ran my three mutations and
added eight more; every one now fails loudly, none silently:

| mutation | result |
|---|---|
| `Codex CLI` → `Codex CLI tool` + ``99 `verified`, 1 `degraded` `` | FAIL ×2 (unresolved label **and** coverage) |
| `| Grok CLI |` row deleted | FAIL (no row for 'grok') |
| `INSTALL_FILE` absent | FAIL (missing entry runbook) |
| **counts swapped between Codex and Grok** (both rows resolve) | FAIL ×7, one per wrong count |
| **fourth harness row** (`Gemini CLI`, 13 `verified`) | FAIL (matches no harness GOALS.md binds) |
| markers stripped | FAIL (no delimited block) |
| empty grade cell | FAIL (no counts at all) |
| non-grade word (`13 \`maybe\``) | FAIL (not a binding grade) |
| duplicate `Codex CLI` row | FAIL (more than one row) |
| extra column inserted before the grade cell | FAIL ×3 — fails safe rather than mis-reading |

Both cases the brief asked me to press are genuinely covered: the swap is caught per-grade because
each row is compared against its *own* harness in GOALS.md, and a fourth harness is rejected until
GOALS.md binds it — the right ordering, since GOALS.md is canonical and the summary derives from it.
"Unrecognised is a failure, never a skip" is the correct generalisation of the round-2 defect.

**The other round-2 items are closed too, verified rather than taken on report.** The negative
control is in the diff this time and rejects a reconstructed round-1 node with the exact spurious
key `["and is machine-scoped"]`; it also guards against passing for the wrong reason by asserting
the mutation actually applied before requiring rejection. The oracle is a real parser (Psych), not
a proxy, so it is an independent oracle (T7). No-ruby-is-a-FAIL is the right call and matches the
probe suite's own honesty rule that nothing-observed is never a pass. The backslash hazard is
closed — I re-ran `note: "use the \q flag"` against the live node and the guard now refuses it.
Both INSTALL.md citations name the decision node, which exists at this commit, and the §6/§5
tension note points at architecture §0.4 (rev 8), which does carry the resolution: the per-goal
block keeps verification in the playbook whether or not a reference exists.

**Blocking — the node's honesty note 2 is now false of the tree it describes, and it went stale
inside this commit.** It reads: "The 46 copies carry **three** different `-dirty` stamps … 
`upstream.sha` records the **newest of the three**." At `43355c7` the 46 manifested files carry
**five** distinct stamps — `62d3e64` ×34, `742bd1b` ×6, `10f46be` ×4, `3d20f04` ×1, `683c541` ×1 —
and `upstream.sha` (`683c541`, 10:30) is **not** the newest: `742bd1b` and `3d20f04` (both 11:12)
are later commits. At today's HEAD (`5555e71`) it is already **six**, with `bf2d891` added by task
70 part 2. This commit rewrote seven manifest hashes and re-stamped `audited_up_to` — it was in
this file regenerating claims about exactly these copies — and left the sentence describing them
untouched.

It is blocking for the reason the three rounds have applied throughout: a claim in the node must be
true of the tree it describes, and this one sits in the section headed "things this node is honest
about". It is also the very failure this task's own guard exists to prevent, one file over: *a
derived number nobody re-derives is a number that lies.*

The fix is two lines, and **must not be "change three to five"** — that number has been 3, then 5,
then 6 within a day and will move again with every re-inline. Drop the count and the superlative:
say the copies carry several distinct mid-flight `-dirty` stamps, that `upstream.sha` is not
guaranteed to be the newest of them until a clean re-inline runs, and keep the existing (still
correct, and now more load-bearing) point that banner↔pin equality is the playbook's verify step.
That phrasing is stable under further re-inlines. If a number is wanted, it has to be derived by
the guard, not typed.

**Non-blocking.**

- **CI ruby.** GitHub's `ubuntu-latest` images have long shipped Ruby as a preinstalled language
  runtime alongside Python/Node/Go, so the oracle should find it — but I cannot verify the current
  image's tool list from here, so treat that as **unverified**, not as my assurance. The risk is
  bounded in the safe direction: a missing interpreter turns CI red with an actionable message, it
  never produces a false pass. If you want it deterministic, either assert `ruby -v` as its own
  workflow step (so the failure names the image rather than the test) or pin `ruby/setup-ruby`.
- A markdown separator row written with alignment colons (`|:---|:---|:---|`) is rejected as a row
  labelled `':---'`. Fail-safe but confusing for the next editor; skipping cells that are only
  `-`/`:` characters is a one-line fix.
- `upstream.sha` now genuinely lags the tree (several copies came from commits after it). The
  shape check can't catch that and shouldn't try — the honesty note is the compensating control,
  which is the second reason to get its wording right.
- Task 70 part 2 has landed since this commit, so the manifest will want another
  `--write-manifest` pass; RUNBOOKS already documents that, and the guard is green at HEAD.

**Not verified:** no CI run, so `fetch-depth: 0` and the ruby-on-`ubuntu-latest` question are both
reasoned rather than observed; nothing live-rendered, so every `install:` state still rests on the
2026-08-21 probe record; INSTALL.md's §6 was read as a runbook, not executed against a foreign
project; the working tree's task-70 files were deliberately not consulted beyond a read-only check
of the banner stamps and the guard's exit status at HEAD.

### Round 4 — 2026-08-21 — rework

**Blocking — honesty note 2 no longer carries a number it cannot keep.** The note claimed "three
different `-dirty` stamps" and that `upstream.sha` "records the newest of the three". It was wrong
at `43355c7` (five stamps, and `683c541` was not newest) and wronger at HEAD (six) — and my own
round-3 commit rewrote seven hashes in that file while leaving the sentence alone, which is the
sharper finding: the note sat next to the data that falsified it. **The fix is not a new number.**
It now says the copies carry *several distinct* mid-flight stamps, that every re-inline adds
another, and that `upstream.sha` is **not guaranteed to be the newest** until a clean re-inline
stamps the whole tree at one commit — with one sentence saying *why* the count is deliberately
absent (it was wrong twice, each time because a re-inline landed after it was written). Kept: the
banner↔pin equality is a playbook verify step, not this guard's. Added: what *is* checked — the
manifest hashes always describe the copies on disk, whatever they are stamped with. Stable under
any number of further re-inlines, because it asserts a direction rather than a count.

The dated **log** entries still say "three" where they were written. That is deliberate: the log
is an append-only record of what was true on a date (M3/K3), and back-dating it would falsify
provenance. Only the standing honesty note had to be true *now*.

**Non-blocking, both done.**

- **Alignment-colon separator rows are rejected by what they are.** `|:---|` is legitimate markdown
  but not the form this checker reads, and it used to reach the label branch as a harness named
  `':---'` — a diagnostic that sends the reader hunting for a harness nobody wrote. It now names
  the separator and says which form to use. Negative-controlled on the live tree, and fixture
  added.
- **CI installs ruby explicitly** and prints `ruby -v` plus the Psych version before the checks
  run. The oracle FAILS rather than skips when ruby is absent, so its dependency must be
  deterministic rather than inherited from whatever the runner image happens to ship — this closes
  round 3's own not-verified line, which flagged exactly this as the round's new CI risk. The
  workflow diff was re-checked for foreign hunks immediately before committing: mine only.
- `audited_up_to` refreshed to `bfb5c78`.

**Task 70's four commits (`83aaece`…`5555e71`) needed no manifest change.** Re-ran
`--write-manifest`: it rewrote nothing, so the hashes committed at `43355c7` already described the
re-inlined tree. The node is green at 82 claims.

**Not verified / assumptions (round 4)** — the CI ruby step is **still unobserved**: no workflow run
has executed it, so "ruby is installable on ubuntu-latest via apt" is reasoned, not measured (the
`command -v` guard means a runner that already ships ruby skips the install either way). Nothing
live-rendered, so every `install:` grade continues to rest on the 2026-08-21 probe record.
`INSTALL.md` remains specified-not-exercised — no end-to-end run against a foreign project. Rev 8's
three named `INSTALL.md` changes stay task 70's. Note 2's new wording was checked against the tree
at this commit; it is designed to need no re-check, which is the property being claimed and the one
thing a future re-inline could still disprove.

### Code-reviewer round 4 — 2026-08-21 — **APPROVED**

Reviewed from a clean `--no-hardlinks` clone detached at `f040080`. Green: `check-hooks.sh` 26
sections exit 0, `test-check-alignment-node.sh` green on every fixture incl. the new
alignment-separator case, `check-alignment-node.sh` green on the live node (82 claims). Exactly the
5 stated files; no `.claude/`, no `INSTALL.md` churn this round (correctly — nothing needed it),
`audited_up_to` = `bfb5c78`, which is `f040080`'s immediate parent.

**The round-3 blocker is closed, and closed in the durable form.** Honesty note 2 now states a
*direction*, not a count: several distinct `-dirty` stamps, every re-inline adds another,
`upstream.sha` **not guaranteed to be the newest** until a clean re-inline stamps the whole tree at
one commit. Verified true at this commit — the 46 manifested copies carry six distinct stamps
(`62d3e64` ×33, `742bd1b` ×6, `10f46be` ×4, `3d20f04`, `683c541`, `bf2d891`), and `683c541` (10:30)
is older than three of them (11:12, 11:12, 11:17). The wording survives all six; it would have
survived the three and the five too, which is the property that was missing. The added sentence
naming *why* the count is absent ("this note was wrong twice by carrying one") is the right record
to leave — the next author now knows not to helpfully re-add it. Pairing it with what *is* checked
(the manifest describes the copies on disk) closes the reader's obvious next question.

**The dated log entries are untouched, and that is correct.** The only `three` removed by this diff
is honesty note 2's; the node-created log entry at line 179 still reads "three different `-dirty`
stamps". A dated entry records what was true when written, and back-dating it would falsify the
record — M3/K3, the same supersede-don't-overwrite discipline the node applies to honesty note 3.
Standing claim current, historical claim preserved, no contradiction between them because one is
dated and the other is not.

**Separator handling** rejects `|:---|`, `|---:|`, `|:---:|` with a diagnostic that names it as a
separator this checker does not recognise, rather than as a harness called `':---'` — it flags, it
does not skip, so the fail-safe direction is unchanged. Fixture added. I re-ran two coverage
mutations (deleted row, renamed label) to confirm the new `continue` in that loop introduced no
regression: both still fail, the renamed label still with two independent diagnostics.

**CI step is foreign-hunk-free** — the workflow diff is exactly the two added steps, nothing from
another task's lane.

**Non-blocking.**

- **The `command -v` guard on the ruby step does not guard.** `A || B && C` parses as `(A || B) &&
  C`, so `command -v ruby >/dev/null || sudo apt-get update && sudo apt-get install -y ruby` runs
  the install *unconditionally* — I probed the precedence to be sure. It faithfully mirrors the
  pre-existing `jq` line, so this is a consistency-preserving copy of a latent bug rather than a
  regression, and the cost is one redundant apt call plus a small spurious-red surface if that call
  fails on a runner that already had ruby. `if ! command -v ruby >/dev/null; then sudo apt-get
  update && sudo apt-get install -y ruby; fi` fixes both lines when someone is next in that file.
- The next rot-prone count in the node is "**The four rows** still `binding: provisional`" (honesty
  note 3 and the task-68 log entry). Materially lower risk than the banner count was: those four
  are fence rows the guard compares against `GOALS.md`, so a re-grade turns CI red and forces a
  visit to this exact file — the prose can only go stale in the same edit that someone is already
  making. Worth knowing it is the same class, not worth pre-emptive surgery.
- The ruby-in-CI path is still **unobserved**: no run has executed it. The failure direction stays
  safe (red CI with an actionable message, never a false pass).

**Not verified:** no CI run, so `fetch-depth: 0`, the ruby install and the `Psych` version print are
all reasoned rather than observed; nothing was live-rendered, so every `install:` state still rests
on the 2026-08-21 probe record; `INSTALL.md`'s §6 was read as a runbook, never executed against a
foreign project; task 70's in-flight review was not consulted.

**Verdict: APPROVED.** Four rounds, and each blocker was a claim the artifact made about itself that
was not true — the runbook reporting changes no step produced, a fence two parsers read differently,
a summary leg that checked recognition instead of coverage, and a note whose number went stale
inside the commit that rewrote the hashes beside it. All four are now either enforced by the guard
or written so they cannot rot.
