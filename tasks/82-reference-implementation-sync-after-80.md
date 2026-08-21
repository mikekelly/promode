# Task 82 — reference-implementation sync after task 80 (ruling 4 scope): M2(a) gains its homes; Components lines re-read as reference-implementation facts

## Brief
- **Orient** — task 80's Outcome round-2 *Flagged, not done* items 1–2 (the M2(a) home list and the by-id inventory of Components lines that now diverge from generalised rows), the ratified register (M2's two halves + the smell test; O13 without model names; V6/M6 legacy-slug notes), `runbooks/sync-a-shared-principle.md` (§M2 carries only half (b) + the old mechanism), `methodology/OPINIONATE_MAIN_AGENT.md` header (M2's brief home — chunk 1 has ~41 chars of measured headroom: any addition there needs a new `<!-- CHUNK -->` at a section boundary, registered in every matcher — M4), the defs the register's M2 homes column names (`CRF c` + re-derive the full set from the runbook §M2, as 80's not-verified line asked), `scripts/check-shared-principle-checksums.sh` (families must stay byte-identical across homes), ruling 4 (reference implementations are compiled for the Claude Code point and may name mechanics — this sync adds the *opinion* M2(a), it does not strip harness terms).
- **Specify** — (1) M2(a) — distinct prompts per role, overlap of role content is a design smell, with the cross-cutting inline exception as (b) — lands in every M2 home: runbook §M2 (both halves + the smell test + why), the brief header (if chunk 1 can't take it, a new chunk boundary — never a trimmed rationale), the defs carrying M2 (same wording family; if a family is byte-identical, update every member and re-verify the checksum); (2) the Components tables in the register: each line 80 inventoried by id is re-read as a *reference-implementation* fact — either re-worded to cite the row's generalised opinion + "realised on Claude Code as …", or left with a one-line dated note at the block head stating that Components entries describe the reference implementations (mechanics allowed) — choose one convention, state why, apply it consistently; (3) re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit; (4) O16 inventory for any replaced passage. Acceptance: `check-hooks.sh` green incl. checksum families, hook output limits, chunk registration, inlined copies, register integrity; root `CLAUDE.md` ≤ 50 lines if touched.
- **Why** — task 80 generalised the register's M2 and the reviewer found half (a) indexed with no instantiating home; an opinion the register asserts but no prompt carries is exactly the "tracked but not applied" failure M0 names.
- **Verified vs assumed** — *Verified:* M2(a) ratified (task 80, `07b2cb9`). *Assumed:* the runbook's §M2 home list is complete — re-derive; the brief's chunk headroom figure (41 chars) is as of task 76 — re-measure.
- **Not / exit** — no register row statements change (Components tables only); no playbook edits; pathspec commits; no `git stash`; task 83 is concurrently editing `scripts/inline-methodology.sh`, `scripts/check-playbook-citations.sh`, probe lib — not yours; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — M4 chunk discipline (chunk 1 is full: 9909/9950 measured — see Outcome); checksum families; ruling 4
- **Established facts** — home list re-derived and recorded in the Outcome; Components convention = one dated block-head note
- **Pending goals / next step** — fresh `code-reviewer`

## Outcome

**Done 2026-08-22.** M2(a) landed in every derived M2 home; the register's inventory blocks gained one dated
reference-implementation-naming convention. No register row *statement* changed.

### Home list derived for M2 (and how)

Re-derived from `runbooks/sync-a-shared-principle.md` (§which-files-hold-which-principles + §byte-identical-families)
and cross-checked by grep for M2's live wording (`doc link`, `inline copy is load-bearing`, `plain link`,
`carries its own`) — the register's homes column proved complete:

| home | file | where |
|---|---|---|
| RB | `runbooks/sync-a-shared-principle.md` | §Why multiple homes (rewritten: both halves + smell test + why); §Steps step 3 (smell-test pointer); §See also (stale CM quote corrected) |
| B-header | `methodology/OPINIONATE_MAIN_AGENT.md` | the maintainer comment — new "WHY THERE IS A SEPARATE PROMPT PER ROLE" block |
| CM | `CLAUDE.md` | the "Principles are deliberately duplicated" paragraph — licence narrowed to cross-cutting + smell test |
| CRF | `methodology/agents/constraint-reinforcer.md` | §guardrails (new broadcast-safety bullet, generalised past the brief); §what-counts "Not constraints" widened to role-scoped content |

Plus the inlined copies (`.claude/opinionate/OPINIONATE_MAIN_AGENT.md`, `.claude/opinionate/docs/opinion-register.md`,
`.claude/agents/constraint-reinforcer.md`) via `scripts/inline-methodology.sh`.

**CRF is in no byte-identical family** (`check-shared-principle-checksums.sh` pins engineer body ×2, worker body ×4,
§reporting ×7, §behavioural-authority ×5, §TDD ×3, "Maintaining orientation" ×4 — CRF in none), so no family sync was
owed; the script is green regardless.

**Candidate home deliberately NOT edited, flagged:** `methodology/docs/main-agent-delivery.md` is not in M2's homes
column but already carries (a)'s fullest why ("Why the brief can't just go in CLAUDE.md" — orchestration reaching an
implementing agent is *actively wrong*). Left unchanged; RB and the brief header now cite it as the fullest telling.
Whether the register's homes column should name it is a register edit outside this task's "no row changes" bound.

### Chunk sizes — before and after (identical)

| chunk | before | after |
|---|---|---|
| 1 additionalContext | 9909 | 9909 |
| 1 systemMessage | 136 | 136 |
| 2–6 additionalContext | 6960 / 8098 / 9085 / 1707 / 8067 | 6960 / 8098 / 9085 / 1707 / 8067 |

**No new `<!-- CHUNK -->` was needed, and the 41-char headroom was never spent.** Task 76's figure re-measured
exactly: 9909 chars leaves 41 to the 9,950 *measured* bound and 91 to the 10,000 documented cap. The reason the
addition is free is structural, not lucky: **M2's brief home ("B-header") is the maintainer comment**, and the
delivering hook strips it (`sed '/^<!--/,/-->/d'` in `opinionate-main-context.sh`) before emitting — the comment says
so itself ("stripped before delivery, so it costs no output budget"). Re-ran `check-hook-output-limits.sh` after the
edit to confirm rather than assume.

**Constraint a later agent must honour:** anything added to that header reaches *readers of the file*, not the
delivered prompt. If M2(a) is ever wanted as delivered main-agent text (e.g. operative in §prompting-subagents),
chunk 1 cannot absorb it — that needs a new CHUNK at a section boundary registered in every matcher of
`methodology/hooks/settings.hooks.json` (M4).

### Components convention chosen — one dated note at the block head

Chosen: a single dated note (2026-08-22) at the head of §Components, scoped explicitly to **three** inventory blocks —
the Home keys legend, Components, and Documented calibrations — with one-line back-pointers added at the other two so
a reader landing there finds it. Rejected: re-wording each of the ~14 inventoried lines with "realised on Claude Code
as …". Why:

1. **Ruling 4 already licenses it.** Reference implementations are compiled for the Claude Code point and may name
   their mechanics. The defect task 80 found is a missing *scope statement*, not fourteen wrong lines — so the fix is
   one statement.
2. **K5.** Fourteen hedges restate one boundary fourteen times, in a block whose entries are already long — and would
   still leave Home keys and Documented calibrations needing the sentence a third and fourth time.
3. **Re-wording would lose precision.** `opus/high` is the *name of a rung*, and O13's ladder is defined as a set of
   named rungs; paraphrasing it into harness-free prose makes the entry less accurate, not more neutral.
4. **The note keeps a tooth.** It explicitly does *not* excuse an entry that names a mechanic **without citing the row
   it serves** — then the mechanic is all there is. So the convention still fails a genuinely opinion-free entry.

### O16 inventory — every replaced passage, rule by rule

**P1 — RB §Why multiple homes, old lines 7–22 (rewritten).**
| rule the cut text carried | surviving home |
|---|---|
| the split is deliberate, stated in `CLAUDE.md` + the brief's design notes | §See also (CM cited for both halves, live wording) + the brief header's own M2 block |
| two *sides* — brief side and definition side; several agent homes possible | RB intro (l.4–5, untouched) + the realisation bullets |
| main agent gets principles from the hook-delivered brief; self-contained because a pointer may not be read | realisation bullet 1, verbatim |
| subagents get nothing from brief/`CLAUDE.md`; each carries its own inline | realisation bullet 2, verbatim |
| the shared-principle list (TDD, evidence, crystallise, operator seam, runbooks/capture) | half (b), same list + "commit before reporting" |
| "A doc link won't do — the inline copy is load-bearing in each home." | half (b), same sentence, why extended (prompts don't share; a link is never read at the moment of use) |
| *(retired, not lost)* the quoted phrase "Principles live in two places by design" | `CLAUDE.md` no longer carries that wording; §See also records the correction with its date (M3) |

**P2 — CRF §guardrails, tail of the "Orientation is aligned, not fenced" bullet (split out and generalised).**
| rule | surviving home |
|---|---|
| broadcast-safety is the one hard limit | its own §guardrails bullet, now stated as the general rule |
| the main-agent brief never goes into an orientation file; delivery is the harness binding's job | same bullet, kept as "the sharpest case" |
| because orientation reaches every subagent | same bullet, generalised to "the one prompt every role loads" + the behavioural why |

**P3 — CRF §what-counts, "Not constraints" tail (widened).**
| rule | surviving home |
|---|---|
| the main-agent brief is not a constraint to hoist (harness-delivered, main-agent-only) | same sentence, now "the sharpest case" of the wider rule |
| the why ("orientation reaches every subagent") | moved to the §guardrails bullet and pointed to — one idea, one home (K5) |

**Additive only, nothing replaced:** RB §Steps step 3 (smell-test clause appended); `CLAUDE.md` l.45 (clause inserted;
"When you change one" → "When you change a copy" for antecedent clarity after the insertion); the register's three
inventory-block notes.

### Verification

`./scripts/check-hooks.sh` green end-to-end after `./scripts/inline-methodology.sh` +
`./scripts/check-alignment-node.sh --write-manifest` — including `check-hook-output-limits.sh`,
`check-hook-chunk-registration.sh`, `check-shared-principle-checksums.sh` (6/6 families), `check-register-integrity.sh`
(41 rows), `check-goal-citations.sh` (119 citations), `check-inlined-copies.sh`, `check-alignment-node.sh`.
`CLAUDE.md` = 49 lines (cap 50).

### Code-reviewer round 1 — 2026-08-21 — **APPROVED**

Reviewed from a clean detached worktree of `7dddfd4` (task 83's `scripts/*` WIP absent), so every
green below is the commit's own.

**Spec (R1).** All four brief items met. M2(a) lands in all four derived homes in one wording family
(RB / brief header / CRF share "what one role does … how every role behaves" and the *actively wrong*
why; CM carries the rule + smell test). The Components convention is one dated block-head note with
back-pointers at Home keys and Documented calibrations. Re-inline + manifest in the same commit.
No register row *statement* changed.

**Standards (R1).** Ruling 4 honoured (the runbook names harness mechanics deliberately and says why);
M3 rationale travels into every new copy; M1 respected — opinions and the non-derivable why, no
mechanics tutorial; O16 inventory verified row by row.

**Re-derived, not taken on trust**

- *Home list.* Independent grep of `methodology/ CLAUDE.md runbooks/ docs/` for M2's live wording
  surfaces exactly CM, RB, B-header, CRF. No missed home. `playbooks/codex.md` cites M2 but is
  excluded by the task's own Not-do.
- *O16 P1–P3.* Every rule the replaced RB/CRF text carried has a real surviving home. The clause the
  table sends to "RB intro (l.4–5, untouched)" — the two *sides* and several agent homes — is genuinely
  there. Provenance of the retired quote confirmed: **task 08 / commit `f82bb81`, 2026-07-07** replaced
  "Principles live in two places by design" with the current wording, so the §See also citation had been
  stale for six weeks and the dated correction is right (M3).
- *Chunk sizes.* Re-measured in codepoints on both the pre-image and the commit: 9909 / 6960 / 8098 /
  9085 / 1707 / 8067 — identical, exactly as recorded. Strip verified end-to-end: no line of the new
  header block appears in any delivered chunk. The inlined copy's chunk 1 delivers at **9853** (the real
  stamp is shorter than the placeholder), also inside the 9,950 measured bound.
- *Checksum families.* `check-shared-principle-checksums.sh`'s explicit membership lists confirm CRF is
  in none — it is named as a deliberate non-member of §reporting. No family sync was owed.
- *Components tooth.* All 22 entries across the three Components tables cite at least one row slug.
  No line violates the tooth the note keeps.
- *Guards.* Full `check-hooks.sh` green in the clean worktree: output limits (7 outputs, no WARN),
  chunk registration 1..6, checksums, register integrity (41 rows), goal citations (119), derivations
  (244 rows / 424 edges, DAG), inlined copies (46, banner-modulo), alignment node (82 claims). The three
  manifest sha256s match the files byte-for-byte. `CLAUDE.md` = 49 lines. Ten files, none under
  `scripts/` — no task-83 leakage.

**Correction to the Outcome's recorded constraint (O46 — a wrong rule in the durable record is worse
than none; corrected here rather than sent back).** The stripped-header half is right and load-bearing.
The second half misnames the chunk: **§prompting-subagents is in chunk 2** (6,960 chars, ~2,990 to the
measured bound), and §agent-knowledge — the more natural delivered home — is chunk 3 (8,098, ~1,850).
Chunk 1 is not involved, and **no new `<!-- CHUNK -->` would be needed** to make M2(a) delivered
main-agent text. Read the constraint as: *anything added to the maintainer header reaches readers of the
file, not the delivered prompt; delivering it is a separate edit to a body section, and chunks 2 and 3
have room for it.*

**Non-blocking findings**

1. **Broadcast-safety now has two homes at different scopes** (M2(a), M3, K1). CRF §guardrails was
   generalised past the brief this commit; the *delivered* brief's §agent-knowledge bullet still carries
   only the narrow case — "the main-agent brief never goes into `CLAUDE.md` or any orientation file,
   because orientation reaches every subagent". The main agent is the role that bootstraps and integrates
   `CLAUDE.md`, so the narrower rule is the operative one exactly where it bites: nothing in the delivered
   prompt forbids hoisting *one role's execution method* into orientation. ~20 words in chunk 3 closes it.
   Not blocking — the brief's line is true and CRF is the agent that actually hoists.
2. **`main-agent-delivery.md` in M2's homes column — recommend NOT adding.** The flag was right to raise.
   On the merits: M2 is harness-free after task 80, and a `w:` pointing at a Claude-Code delivery doc
   re-imports harness specificity into the row; the row already routes the mechanism to G1. Note the
   *stated* reason for declining ("outside this task's no-row-changes bound") does not hold — the homes
   column **was** edited for CRF — so the main agent should settle this on the merits, not on the bound.

**Considered, not blocking (R5).** CRF l.48's narrow "Never put the brief in an orientation file" sits
inside the §inline-format fenced *example* of a hoisted constraint — correctly left as-is. CM l.45 carries
(a)'s rule and smell test but not (a)'s behavioural why; the 50-line cap binds and the runbook is linked
in the same paragraph — accepted. The 2026-08-22 dating of notes in a 2026-08-21 commit matches tasks
80/81's existing convention in this repo, so it is not introduced here. CM l.16 and README l.82 restate
the delivery split factually and are not M2 homes.

**Not verified.** No live Claude Code session was driven — delivery was exercised by running the hook
scripts directly, not by a real `SessionStart`. The 9,950 measured bound is the repo's recorded probe
figure, taken as given. `playbooks/codex.md`'s M2 citations were not reviewed (out of scope per the
task's Not-do).
