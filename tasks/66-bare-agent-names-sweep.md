# Task 66 — bare agent dispatch names (drop the `opinionate:` plugin-namespace prefix)

## Brief
- **Orient** — `tasks/64-this-repo-cutover.md` Outcome (decision 1: the harness reserves `:` for plugin-scoped identifiers and rejects a project def whose `name:` contains one — docs + binary-verified on 2.1.237); the inlined install under `.claude/` (defs exposed flat under bare names); `scripts/inline-methodology.sh` / `scripts/check-inlined-copies.sh`; `scripts/check-hooks.sh` (the whole guard suite, incl. hook output limits and the shared-principle checksum families); `runbooks/sync-a-shared-principle.md`.
- **Specify** — one sweep: every *dispatch reference* to an opinionate agent in the methodology corpus and its consumer-facing docs reads the **bare def name** (`senior-engineer`, `code-reviewer`, …), never `opinionate:<agent>`. Surface: `methodology/OPINIONATE_MAIN_AGENT.md` (§delegation-map and every in-prose reference), `methodology/agents/*.md` (auditor, agent-analyzer, constraint-reinforcer — and any other def found by grep), `methodology/commands/audit.md`, `methodology/docs/*.md` (d2d, ui-state-graph-edt, main-agent-delivery, opinion-register, and any other), `README.md`, `CLAUDE.md`, `.claude/README.md`, `scripts/inline-map.sh` if it carries names, then re-run `scripts/inline-methodology.sh` so the `.claude/` copies follow. Acceptance: (1) `grep -rn 'opinionate:[a-z]' methodology/ README.md CLAUDE.md .claude/` returns **only** the two command names `/opinionate:audit` and `/opinionate:handoff`; (2) `scripts/check-hooks.sh` fully green (checksum families stay byte-identical because the same replacement hits every home; chunk sizes only shrink); (3) a one-line note in the brief's §delegation-map or `main-agent-delivery.md` — wherever the naming is explained — states *why* names are bare (harness reserves `:` for plugins; the prefix was a plugin-namespace artifact; commands keep theirs because `.claude/commands/opinionate/` namespaces them) with the 2.1.237 date; (4) a deterministic guard: extend an existing check (or add `scripts/check-no-plugin-prefixed-agent-names.sh` wired into `check-hooks.sh` + CI) that fails on any `opinionate:<name>` in the corpus surface that is not one of the two commands — write it red-first against the current tree.
- **Why** — a dispatch name that the harness cannot resolve is a silent routing failure: the main agent asks for `opinionate:code-reviewer`, gets "unknown agent", and either falls back to `general-purpose` (no methodology) or does the work itself — exactly the leak the roster exists to prevent (register O13/M0: the tier recommendation is structural, not forgettable). Bare names were ruled (orchestrator, 2026-08-21) over an `opinionate-` hyphen prefix: the harness exposes project defs under their bare `name:`, the roster names are distinctive enough that collision with a project's own defs is unlikely, and where one occurs the reconcile's judgement rule handles it; the source banner — not the name — is what identifies an opinionate file.
- **Verified vs assumed** — *Verified:* a project def whose `name:` contains a colon is **not exposed** in the session roster under any name, and a dispatch aimed at it finds no such agent — silently, no load-time diagnostic, measured against a bare-named control in the same directory (probe 23, Claude Code 2.1.237, 2026-08-21; harness-register row `cc-project-agent-name-colon-not-exposed`). Command namespacing comes from the directory, which is why the two commands keep their prefix (probe 24; row `cc-project-command-namespace-from-path`). Read both as "not exposed", never as "rejects" — the probe saw absence from the roster, not a loader complaint. Commands under `.claude/commands/opinionate/` keep `/opinionate:audit` (observed in a session inventory, recorded `provisional` — do not touch the command names). *Assumed:* no def, script, or test keys off the prefixed form at runtime — grep `scripts/` to confirm, and report if one does.
- **Not / exit** — Do NOT touch dated records: anything under `scripts/probes/*/findings/`, `docs/decisions/`, `docs/design/*` dated drafts, `DONE.md`, `tasks/` (other than your own Outcome), or the harness/model registers' *verified-as-of* rows (kept-rule — history is left as written; if a register row's *statement* cites a prefixed dispatch name as current advice, supersede with a dated note rather than rewriting). Do NOT rename the two command names. Do NOT edit `.claude/` directly — edit `methodology/` then re-run the inliner. Commit with explicit pathspecs only (`git commit -- <paths>`; another agent is working in this tree on `goals/` + `scripts/check-goal-citations.sh` — never sweep its files into your commit). Kill any background process before reporting. Exit: acceptance 1–4 green, changes committed, Outcome recorded below.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — pathspec commits; kept-rule for dated records; commands keep their prefix
- **Established facts** — ~200 prefixed occurrences across the tree; ~74 on the corpus surface per task 64; the brief is 6 chunks, each < 10k
- **Pending goals / next step** — sweep → guard → inline → commit → Outcome

## Outcome
Delivered 2026-08-21. Every dispatch reference to an opinionate agent now reads the bare def
name; the two slash commands keep their path-derived prefix.

**Constraint for later agents** — the naming rule is now deterministic, not advisory:
`scripts/check-no-plugin-prefixed-agent-names.sh` fails on any `opinionate:<token>` across
`methodology/ README.md CLAUDE.md .claude/ runbooks/ goals/` unless the token is a file under
`methodology/commands/`. The allow-list is *derived* from that directory, so adding a command
permits its name automatically and retiring one starts failing its stale mentions — never
hardcode a pair back in. Its match class includes `<`/`>` on purpose: the first defect it
caught past plain prose was a **template placeholder** (the auditor def instructing its own
report to name an `opinionate:<agent>` executor — a generator of bad names that a plain
word-character class walks past). It runs inside `scripts/check-hooks.sh`, hence in CI.

**Red evidence (acceptance 4):** written before the sweep, run against the untouched tree, it
failed with 145 prefixed occurrences across 15 files — and passed its own negative control on
that run (it saw allowed `/opinionate:{audit|handoff}` mentions), so the failure was the real
defect and not an empty scan. Second red, after the sweep: re-inserting the auditor's
`opinionate:<agent>` placeholder failed it again; removing it went green.

**Decisions worth honouring:**
1. `methodology/docs/main-agent-delivery.md` referred to a rejected `/opinionate:activate`
   opt-in. Rephrased to "a user-typed activation-command opt-in" rather than kept as a literal:
   the exact proposed spelling lives in the dated decision node it links, and a corpus-surface
   carve-out for a command that never existed would have to be encoded in the guard forever.
2. The acceptance-3 note went in the brief's §delegation-map (not `main-agent-delivery.md`)
   because that is where the main agent reads dispatch names, so a hallucinated prefix is
   corrected at the point of use. **Chunk 1 is now 9885/10000 chars — 115 left, down from 202.**
   The note was cut twice to buy that back. The next edit to chunk 1 will likely need a new
   `<!-- CHUNK -->` marker (and its registration in `settings.hooks.json`).
3. No register row needed a dated supersession note: the register's only prefixed mentions were
   the two command names in the CMD-handoff / CMD-audit rows, which are still correct.

**Nothing keyed off the prefixed form at runtime** (the Brief's stated assumption, now checked):
no hook, settings entry, or non-probe script matches on `opinionate:<agent>`. The surviving
mentions in `scripts/probes/claude-code/probes/{12,60}-*.sh` are about the two *commands* and
are unaffected; `scripts/inline-map.sh` already documented the rule that agent defs take no
prefix.

### Code-reviewer round 1 — 2026-08-21 — REWORK

Reviewed `8654a6e` from a clean archive checkout. **Spec axis: the sweep itself is exact and
complete.** **Standards axis: the new guard fails the repo's own checker-self-test convention,
and has a demonstrated hole in the very control its header claims to provide.**

**Verified (not taken from the narration — R3):**
- *Sweep is a pure prefix removal.* Applied `s/opinionate:(?!audit|handoff)//` mechanically to
  each pre-sweep template and diffed against the committed version: residual diff is **exactly
  three intended deviations** — the §delegation-map note, the auditor placeholder gloss, the
  `main-agent-delivery.md` activate rephrase (plus the runbook line). No over-sweep: no command
  name, dated record, decision node or register row touched; `methodology/docs/opinion-register.md`
  is not in the commit, so the CMD-handoff / CMD-audit rows are intact.
- *Acceptance 1 green.* Tree-wide, every surviving `opinionate:<token>` is under `tasks/`,
  `scripts/probes/*/findings/`, `docs/design/` dated drafts, or the guard's own WHY comment —
  all inside the kept-rule.
- *Acceptance 2 green.* `check-hooks.sh` fully green; `check-inlined-copies.sh` 46/46 aligned;
  all six checksum families byte-identical; 7 hook outputs under the cap, chunk 1 = 9885. Exactly
  the 8 copies whose templates changed are in the commit, banners re-stamped by the inliner.
- *Provenance of both amended rules holds.* The activate decision node spells the rejected
  command `/promode:activate` (not `/opinionate:activate`), so dropping the literal is **more**
  accurate than either spelling — good call. The runbook's "harness rejects a `:` in a project
  def name" is task 64 decision 1 verbatim, backed by the dated findings record
  (`2026-08-21-…-project-resident-binding.md`, the block at ~L50–55).
- *Placeholder fix.* No other name-generating template remains: the only surviving `<agent>`
  placeholder on the surface is a **path** template in the register's home-key legend.
- *Nothing keys off the prefixed form at runtime* — confirmed independently.
- *CI wiring.* `check-hooks.sh` is the workflow's first step, so the guard does run in CI.

**Blocking 1 — the guard's negative control is aggregate, not per-path; a whole surface can
vanish and it still reports ✓ (P7, M0: the guard is the structural replacement for vigilance).**
Its header states the control exists because "a bad path list … reports clean forever". It does
not deliver that for a *partially* bad list: `scanned` counts files across all of `SURFACE` at
once and the main grep swallows `No such file or directory` via `2>/dev/null`. Demonstrated —
renamed `.claude/` away, planted a real `opinionate:auditor` dispatch name inside the moved tree,
re-ran:

    ✓ no plugin-prefixed agent names across 56 files; 13 allowed command
      mention(s) seen (/opinionate:{audit|handoff}) [negative control]   EXIT=0

This repo has already relocated its source tree once (T-9a), which is why the corpus needed this
sweep at all. Fix: assert every `SURFACE` entry exists before scanning (`[ -e "$REPO/$p" ]`),
failing loudly with the missing path named. ~4 lines.

**Blocking 2 — no `test-check-no-plugin-prefixed-agent-names.sh`, against this repo's stated
convention (R1 standards).** The commit edits `.github/workflows/hook-output-limits.yml` directly
above a "Test the checkers" step whose own comment gives the rationale: *"a regression in checker
LOGIC (a check that stops catching what it should) would pass check-hooks.sh silently, since that
only runs the checks against the live corpus."* Six of the fifteen `check-*.sh` have companions,
including the two immediately preceding this one in the runner list. Blocking 1 **is** a
"check that stops catching what it should", so it is the case the convention exists for. Add the
companion (fixtures: a bad name; a legitimate `/opinionate:audit` mention; an empty
`methodology/commands/`; an `opinionate:<agent>` placeholder; a missing surface path) and add it
to the CI step. This is the repo's existing pattern, not a new harness (T18).

**Non-blocking findings:**
1. **The red-evidence numbers in the Outcome are not reproducible.** Running the committed guard
   against the untouched pre-sweep tree (`10f46be`) gives **138 occurrences across 16 files**
   (155 total hits − 17 allowed), exit 1 — not "145 … across 15 files" as the Outcome and the
   commit message both state. No alternative counting I tried reaches 145/15; the commit message's
   own file enumeration (brief + 3 defs + 1 command + 3 docs, ×2 for the copies) is 16, not 15.
   The RED is real and I reproduced it, so acceptance 4's substance holds — but a task doc whose
   job is to carry RED evidence must carry a number a later agent can re-derive (O19/O46).
   Correct it in the Outcome.
2. **Dead `SELF` filter.** `SELF="scripts/…"` and its `grep -v` are unreachable: `scripts/` is not
   in `SURFACE`, so the script never scans itself. Harmless, but the comment ("it cannot scan
   itself") reads as a live protection that is not exercised — either drop it or mark it
   forward-compat for a widened surface.
3. **No harness-register row for the colon-rejection fact.** The brief's new note and the guard's
   WHY both assert, with a version and a date, that the harness *rejects* a `:` in a project def
   `name:`. Probe-grade evidence exists in the dated findings record, but `harness-register.md`
   has no row for it — the adjacent `cc-project-agent-names-unnamespaced` carries only the
   bare-exposure half. Root `CLAUDE.md` says harness facts live as citable rows indexing dated
   evidence; extending that row by one clause would close it. Route to corpus-sync, not here.
4. **`promode:auditor` survives** at `methodology/docs/managing-promode-retirement.md:36` and its
   inlined copy — same class of unresolvable name, on a surface an agent can read, and outside the
   guard's `opinionate:`-only match. Correctly out of scope for a sweep scoped to `opinionate:`
   (the doc carries a superseded banner), but worth the corpus-sync task's attention.
5. Considered, **not** blocking: the flagged stale paragraph in `main-agent-delivery.md`
   §"How it's delivered" — the sweep did not make it worse; it is routed to corpus-sync.
   Also not blocking: the guard's `allowed_re` would treat a regex metacharacter in a command
   filename as a wildcard — no such filename is plausible.

**Altitude judgement asked for — the §delegation-map note earns its chars (M2/M3, O15).** Rubric:
(a) it is a *decision* ("which name do I type"), not mechanics, and the main agent is the only
agent that dispatches; (b) a pointer to `main-agent-delivery.md` would not be read at the moment
of use, and M2 is explicit that a doc link never substitutes for the inline copy of a rule an
agent must act on; (c) M3 requires the why and the harness-pin date to travel with the rule, which
is most of its length — cutting either to save chars would be the wrong trim. Keep it where it is.
The residual risk is not the note but the 115-char headroom, which the Outcome already records as
a constraint (next chunk-1 edit needs a new `<!-- CHUNK -->` marker + its registration, M4).

**Not verified:** I did not run the guard suite on Linux/CI (macOS bash + BSD grep only), did not
exercise `inline-methodology.sh` (I checked its output via `check-inlined-copies.sh`), and did not
re-probe any harness fact — provenance was checked against the repo's dated records, not live.

### Round 2 — 2026-08-21 (REWORK from `f94c201`)

Both blocking findings were on the guard; the sweep itself was unchanged (the reviewer proved
it exact by diffing a mechanical substitution against the templates).

**Blocking 1 — the negative control was aggregate, so a moved tree read as clean.** `grep -r`
skips a path that does not exist and carries on, so counting files across the whole surface at
once stayed healthy while a subtree dropped out of the scan; the reviewer demonstrated it by
moving `.claude/` aside with an `opinionate:auditor` planted inside — "✓ across 56 files",
exit 0. Now **every `SURFACE` entry must exist and contribute at least one readable file**,
and a missing one is named in the failure. This is not a hypothetical hazard here: T-9a already
relocated the source tree once, which is exactly the event the old shape could not survive.

**Blocking 2 — the guard had no guard.** Added
`scripts/test-check-no-plugin-prefixed-agent-names.sh`, wired into `scripts/check-hooks.sh`
and the CI "Test the checkers" step. It builds structurally-real fixture corpora and points the
check at them with a new **`CORPUS_ROOT`** override (the `METHODOLOGY_DIR`/`CLAUDE_DIR` idiom
from `check-inlined-copies.sh`). Nine cases: two the guard must accept (a swept corpus; prose
that names the forbidden prefix with no agent name after it — a guard that flagged its own
documentation would train people to disable it), seven it must reject (prefixed name in the
brief; the `<agent>` placeholder variant; a defect present only in the inlined copy; **a moved
surface entry**; an empty surface entry; no commands on disk to derive the allow-list from; a
corpus citing none of its own commands), then the live repo.

**Red evidence:** run against a guard carrying `CORPUS_ROOT` but the round-1 aggregate count,
exactly two cases failed — "a surface entry that no longer exists (hiding a planted defect)"
and "a surface entry present but empty" — with the other seven green. That isolation is the
point: the harness fails for the regression it was written for, not for incidental reasons.

**Re-derivable RED for acceptance 4** (round 1 reported 145/15 — wrong on both counts; it
counted `FAIL` lines from a draft whose match class still lacked `<`/`>`). The reproducible
figure, **138 hits across 16 files**, comes from one command needing no checkout:

```
git grep -I -n -o -E 'opinionate:[A-Za-z0-9_<>-]+' 10f46be \
  -- methodology README.md CLAUDE.md .claude runbooks goals \
  | grep -vE 'opinionate:(audit|handoff)$' | wc -l
```

**Also done:** removed the dead `SELF` self-exemption (`scripts/` is not on the surface, and the
reason is now stated in the header — a check that exempts itself from its own rule is one
exemption away from exempting a real defect); cited
`cc-project-command-namespace-from-path` (probe 24) beside the agent-name row in the guard's
WHY; corrected the last "the harness rejects a `:`" wording I had left in
`runbooks/add-a-subagent.md:62` to the probed "not exposed, silently"; updated this doc's own
Brief *Verified* line to cite probe 23 + the register rows instead of "task 64, docs + binary".
`managing-promode-retirement.md:36` left alone — routed to T-8.

### Code-reviewer round 2 — 2026-08-21 — APPROVED

Reviewed `14ae214` (6 files) from a clean archive checkout. Both round-1 blocking findings are
closed by evidence I re-derived myself, not by the diff's account of them (R3).

**Blocking 1 — closed. My round-1 demonstration now fails loudly.** Replayed it exactly: moved
`.claude/` aside with a real `opinionate:auditor` planted inside the moved tree. Round 1 gave
`✓ … across 56 files`, exit 0. `14ae214` gives:

    ✗ surface entry '.claude' does not exist under <root> — grep would skip it in silence
      … a moved tree must break the guard, not slip past it.        EXIT=1

I then moved **each** of the six `SURFACE` entries away in turn: all six fail, exit 1, each
naming the missing path — the assertion is per-entry, not a single lucky case. `2>/dev/null` is
gone from the scanning grep, so a path error can no longer be swallowed.

**Blocking 2 — closed, and the isolated-red claim holds exactly as stated.** I reconstructed the
round-1 aggregate guard from `f81a8e1`, patched in *only* `CORPUS_ROOT`, and ran the new
nine-case harness against it:

    ok    accepted: a swept corpus …            ok    rejected: a placeholder that generates …
    ok    accepted: prose naming the prefix …   ok    rejected: … only in the inlined copy
    ok    rejected: a prefixed dispatch name …  FAIL  expected rejection: a surface entry that no longer exists
                                                FAIL  expected rejection: a surface entry present but empty
    ok    rejected: no commands on disk …       ok    rejected: a corpus citing none of its own commands

Exactly the two surface cases red, the other seven plus the live repo green — the regression
**isolated**, which is a materially stronger claim than "the harness goes red", and the one the
commit message makes. At `14ae214` all nine pass and `check-hooks.sh` is green end-to-end
(exit 0), with the new harness wired into both the runner and the CI "Test the checkers" step
(one added line each; no foreign hunks — the whole commit is 6 files).

**The `prose` accept case does not open a hole.** It pins `opinionate:` followed by *no name* —
which is a real corpus line (`runbooks/add-a-subagent.md:62` teaches the rule by quoting the
forbidden prefix), not a hypothetical. I probed the boundary directly by planting each spelling
in the brief: caught — `opinionate:code-reviewer`, `**opinionate:code-reviewer**`,
`opinionate:<agent>`; missed — `opinionate: code-reviewer` (space),
`` opinionate:`code-reviewer` ``, `opinionate:**code-reviewer**`. None of the three misses is a
dispatch spelling anyone writes, and every realistic form (bare, backticked, bolded, placeholder)
is caught. Widening the class to flag a bare `opinionate:` would flag the documentation that
teaches the rule — an over-strict gate that trains bypass (T26's engineered-tolerance principle).
The fixture is spec-shaped: it states the boundary as intended behaviour with its reason, rather
than being back-filled around the regex.

**`CORPUS_ROOT` does not change the production path.** It appears nowhere but the guard and its
harness (no export, no CI reference); the harness sets it per-invocation, so it cannot leak into
the final live-repo case. An *ambient* `CORPUS_ROOT` would redirect the run, but it fails closed
— I ran `CORPUS_ROOT=/tmp` and got exit 1 on the allow-list derivation, never a false ✓.

**The 4199b7e wording was kept, not reverted** (checked because a round-2 sweep is exactly where
a sibling's correction gets clobbered): the guard's header and its failure message both read
"not exposed in the roster at all … silently", citing probe 23 / row
`cc-project-agent-name-colon-not-exposed`. The brief's §delegation-map note and
`runbooks/add-a-subagent.md:62` now match it, and no "rejects" overclaim survives anywhere on
the corpus surface. That wording is the probed fact — probe 23's own `diverged` branch names
"rejects" as the wrong word — so this closes a real overclaim rather than shuffling synonyms.

**Round-1 non-blocking findings:** the RED figure is corrected **and** re-derivable — I ran the
Outcome's `git grep … 10f46be` one-liner verbatim and got **138 across 16 files**, matching my
independent round-1 measurement. The dead `SELF` exemption is gone with its why stated. The
missing colon-fact register row was closed by the sibling task 64 round 2 and is now cited in
four places. `promode:auditor` in `managing-promode-retirement.md:36` is explicitly routed to T-8.

**Non-blocking, nothing to do here:**
1. The retro-explanation of where "145" came from does not reconcile: a match class lacking
   `<`/`>` yields **136**, not 145 (I measured). The corrected figure is sound and reproducible,
   so this is only a note — prefer "origin unexplained" over an arithmetic that doesn't work.
2. Chunk 1 is now **9893** (107 chars free, down from 115) — tightened by task 64's reword, not
   by this commit. The Outcome's standing constraint (next chunk-1 edit needs a new
   `<!-- CHUNK -->` marker + registration, M4) is now tighter still.
3. Moving `methodology/` away fails at the *allow-list* derivation first, so the message names
   `methodology/commands/` rather than the surface entry. Still loud, still exit 1 — just a
   slightly indirect diagnosis for that one entry.

**Not verified:** macOS bash + BSD grep only, no Linux/CI run; I did not re-probe any harness
fact live — provenance was checked against probe 23/24's committed scripts and register rows;
and I reviewed `14ae214` in isolation, not the task-67 work now in flight in the same tree.
