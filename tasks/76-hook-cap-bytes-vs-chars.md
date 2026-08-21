# Task 76 — probe 25: is the 10k hook-output cap bytes or chars? (task 74 finding P-5) + chunk-1 consequence

## Brief
- **Orient** — harness-register row `cc-hook-output-10k-truncation` (probe `07-hook-output-10k-cap`, 2.1.237 — worded "~10,000 chars"; re-read the probe and its record to see what it actually emitted — ASCII only?), `scripts/probes/claude-code/` conventions (lib, sentinels, harness-recorded evidence, verdict vocabulary, `runbooks/re-probe-the-harness.md`), `scripts/check-hook-output-limits.sh` (counts chars or bytes? — check), `methodology/OPINIONATE_MAIN_AGENT.md` chunk 1 (9,909 chars / 10,011 bytes per task 74 — em dashes and arrows are multibyte), `methodology/hooks/settings.hooks.json` (6 chunks × 4 matchers), M4 (split at section boundaries, never trim rationale), task 62's precedent for adding a chunk.
- **Specify** — (1) **Probe 25**: emit SessionStart `additionalContext` payloads that straddle the cap in both units — e.g. 9,990 chars / 10,020 bytes of multibyte text with a sentinel in the tail, and a 10,005-char ASCII control — and record from the harness stream whether the tail sentinel survives; verdict + findings record (dated, version-stamped) + register row update (the current row's wording becomes precise: chars or bytes, and the threshold observed). (2) **Consequence**: if bytes — split chunk 1 at a section boundary into a 7th chunk, register it in every matcher, re-inline, update `check-hook-output-limits.sh` to count bytes, and make the check red-first against the current chunk 1 before the split; if chars — update the check to state its unit explicitly and close P-5 with the evidence. Either way the register row and the record say what was measured. Acceptance: probe committed with its record; row updated; `check-hooks.sh` green; `check-alignment-node.sh --write-manifest` in the same commit as any re-inline.
- **Why** — the brief's first chunk — the role, the delegation rules — is the most load-bearing 10k in the product; if the harness truncates by bytes, every consumer today gets a preview + file path instead, silently (the exact failure M4 exists for).
- **Verified vs assumed** — *Verified:* 9,909 chars / 10,011 bytes for chunk 1 at task 74's read (re-measure at HEAD). *Assumed:* the original probe 07 used ASCII, so it could not distinguish the units — confirm from the script.
- **Not / exit** — one paid probe run, minimal; no other brief edits than the split; pathspec commits; kill background processes; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — minimal paid runs; M4
- **Established facts** — see P-5
- **Pending goals / next step** — read probe 07 → probe 25 → consequence

## Outcome

**Measured 2026-08-21 on claude-code 2.1.237 — the cap counts CHARACTERS, not bytes.** Probe
`25-hook-output-cap-unit-bytes-or-chars` (record
[`2026-08-21-…-hook-output-cap-unit.md`](../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md)),
verdict **confirmed**:

> OBSERVED: the discriminator (9600 chars / 10300 bytes) arrived WHOLE — head and tail — while
> the over-cap control (10400 chars / 10400 bytes) lost its tail in the same session. The cap
> therefore counts CHARACTERS, not bytes: a payload over 10,000 bytes but under 10,000
> characters is delivered intact. Measured bracket, in additionalContext characters: 9600
> survives, 10400 does not

Three payloads on one paid session, each `{hookSpecificOutput:{additionalContext:…}}`-wrapped
exactly as the delivery hook wraps the brief, each bracketed by a random HEAD/TAIL sentinel:
the multibyte discriminator (em dashes — the brief's own multibyte character) at 9,600 chars /
10,300 bytes, an ASCII control at the *same* 9,600 characters, and an over-cap ASCII control at
10,400. The discriminator was registered **first**, so the later control arriving whole rules
out the rival reading (an aggregate per-session budget). The over-cap control losing its tail
in the same reply is what makes the discriminator's surviving tail mean something: the
observation channel demonstrably reports absence when there is absence. Channel: model
testimony — the stream carries no post-truncation copy of the injected context (only
`hook_response`, which is pre-truncation by construction), so the probe looked for a recorded
channel first, did not find one, and says so in its evidence.

**Consequence — the chars branch, so NO chunk split.** Chunk 1 measured at HEAD: template
9,909 chars / 10,075 bytes, inlined copy 9,853 chars / 10,017 bytes. Over 10k in bytes, under
in characters — i.e. delivered whole, and `check-hook-output-limits.sh` was already counting
the right unit (jq `length` = codepoints). Task 74's **P-5 is closed**: the two readings of the
cap no longer disagree, and the "already over for every consumer" hazard did not materialise.
No `<!-- CHUNK -->` marker added, no `settings.hooks.json` change, no re-inline of the brief.

**What did change.** (1) The register row `cc-hook-output-10k-truncation` now states the unit
as measured and cites the new record — the earlier wording's "~10,000 chars" was the docs' word
carried through probe 07's ASCII-only filler, which could not distinguish the units.
(2) `check-hook-output-limits.sh` now names its unit in its own output and comments, and counts
the *same* unit on both branches: its plain-stdout branch used `wc -m`, which counts bytes
under `LC_ALL=C` (demonstrated: `printf 'a—b' | wc -m` reads 3 under `en_US.UTF-8`, 5 under `C` — round-1 text said 4 and 6, which counted a trailing newline the guard's own `printf '%s'` never emits; corrected in round 2) — so the guard's
unit silently depended on the environment, in the one file whose whole job is now to assert a
unit. Both branches use jq `length`.

**Residual, named rather than closed.** The probe does not settle *which* string the harness
measures (raw stdout vs the parsed `additionalContext`); it does not need to, because the JSON
envelope is pure ASCII and shifts both units equally — every payload keeps its verdict either
way. The threshold is bracketed (9,600 survives, 10,400 does not), not pinned.

### Code-reviewer round 1 — 2026-08-21 — REWORK (narrow; no re-probe needed)

Reviewed from a clean archive checkout of `a31a6da` (plus a detached git worktree at the same
SHA, because `check-alignment-node.sh` needs a real `.git`). **`check-hooks.sh` green at
`a31a6da`** (exit 0); `check-register-integrity.sh` (41 rows), `check-playbook-citations.sh`
(122 assertions), `check-goal-citations.sh` (119 citations), `check-inlined-copies.sh` (46
files) all green; `scripts/inline-methodology.sh` re-run leaves the tree clean (idempotent
re-inline, manifest in the same commit); both commits pathspec-clean; the 2026-08-20 record
still stands with its probe-07 entry intact.

**What is right, and must not be re-done.** The probe design is the strongest thing here.
Rule 6 ordering is **sound**: registering the 9,600-char discriminator first means an aggregate
per-session budget would have eaten the two later payloads' heads, and both arrived whole — the
rival reading is genuinely excluded, not waved at. Fixture validity is asserted **before** the
paid turn (four straddle assertions plus the settings-file check, all ahead of `cc_run`, each
`probe_abort`ing to `inconclusive` per rule 1) — so a bad fixture can never be reported as a
harness fact. Five `inconclusive`/`diverged` branches cover the ways the run could lie. The
`ascii_run` locale note and the same-character-length control are real rigour. **`confirmed` is
the right verdict word for a model-testimony channel**: rule 3 explicitly sanctions testimony
where the question is context membership, probe 07 set that precedent on this exact question,
and probe 25 improves on it — it searches for a recorded channel first and emits which channel
answered, and the over-cap control keeps a lazily-reported ABSENT honest. The **chars branch /
no chunk split** is the right call. The `wc -m` → `jq -Rs 'length'` fix is correct and I
reproduced its red (`printf 'a—b'`: `wc -m` = 3 under UTF-8, 5 under `LC_ALL=C`; `jq` = 3 in
both).

**Blocking — the inference from "the unit is characters" to "the threshold is 10,000" is
unlabelled, and the row lost the hedge that carried it.** All three fixes are text; none needs
another paid run.

1. **Probe 25's `confirmed` branch breaks rule 2 where its own `diverged` branch honours it.**
   The `diverged` branch says `INFERRED (not measured here): the threshold lies between … ; this
   probe brackets it rather than pinning it`. The `confirmed` branch — the one that fired —
   puts two unlabelled inferences inside its `OBSERVED:` span: *"The cap therefore counts
   CHARACTERS, not bytes"* (a byte cap anywhere in (10,300, 10,400] fits the same three
   observations) and *"a payload over 10,000 bytes but under 10,000 characters is delivered
   intact"* (generalised to the whole sub-10,000 range from a single 9,600-char sample). Rule 2:
   *"if the evidence is consistent with both the claim holding and the claim failing, the verdict
   is `inconclusive` no matter how strongly it leans … label the two apart."* The verdict word
   stays `confirmed` — the load-bearing half (a 10,000-**byte** cap is refuted) is directly
   observed — but the branch must carry an `INFERRED:` label like its sibling.
2. **The register row dropped `~` from a number that is still bracketed, not pinned.** The row
   now opens *"truncated past 10,000 CHARACTERS — not bytes"*. What probe 25 measured is the
   **unit**; the **threshold** is still the docs' figure, bracketed 9,600–10,400 by measurement.
   The commit message says the wording *"becomes the measured statement"*, but the tilde was
   hedging the number, and the number did not become measured. The cell does quote the bracket
   in its second sentence, so this is imprecision rather than concealment — but this is the
   harness-pinned row feeding M4, the chunking architecture and the guard's `CAP`, and it now
   reads flatter than its predecessor on the one quantity that did not move. Restate so the row
   says which half is measured (unit) and which is inherited-and-bracketed (threshold).
3. **Chunk 1 sits inside the never-measured band, and nothing says so.** Chunk 1 is 9,909 chars
   (template) / 9,853 (copy). The measured survival ceiling is **9,600**. So *"delivered whole"*
   — asserted flatly in the Outcome and in task 74's P-5 closure — rests on the docs' 10,000
   figure, not on probe 25. (The byte residual is fine: 10,075 bytes < the 10,300 shown to
   survive. It is the *character* axis where 9,909 is unmeasured.) The Outcome names the bracket
   as a residual but never connects it to the 309-char margin it leaves on the artifact the task
   exists to protect. `check-hook-output-limits.sh` already models exactly this honesty in its
   pre-existing **"WHAT THIS DOES *NOT* PROVE"** note; the new header should carry the same for
   the threshold. Add the residual to the Outcome, to the P-5 closure, and to the guard header —
   or mint a follow-up to pin the threshold and cite it.

**Considered, not blocking (R5).**
- *Rule 3 places the channel disclosure in the `observed` line; probe 25 puts it in the evidence
  block.* The record's summary table renders only `observed`, so a table-scanner sees `confirmed`
  with no channel caveat. Not blocking: the disclosure exists, is machine-emitted and adaptive
  (it flips if a recorded channel is found), which is better engineering than hardcoded prose,
  and it is stronger than the probe-07 precedent. Worth folding into fix 1 while that string is
  being edited.
- *No test harness for `check-hook-output-limits.sh`; the plain-stdout branch is unreachable.*
  Verified: the guard iterates every hook, and the only non-JSON emitter is the `Stop`
  context-monitor, which is legitimately empty on synthetic stdin — where `wc -m` and `jq` both
  return 0. So the fix changes no reachable behaviour today and cannot regress. The missing
  guard-guard is **pre-existing across all three hook checks** (`output-limits`, `agent-gating`,
  `chunk-registration` have no `test-check-*` sibling, unlike the other nine), so blocking this
  task for it would scope-creep the review (P5, T18). Honest ceiling, correctly named by the
  author. Recommend minting it (or folding into task 77): a `test-check-hook-output-limits.sh`
  driving both branches under both locales would have caught the `wc -m` bug as red.
- *Probe 07 is now cited by no register row.* `check-register-integrity.sh` only checks
  row→record, so this is not a check failure, and probe 25's over-cap control subsumes probe
  07's question. Flagging only so the next suite run's un-cited probe-07 entry is not read as
  rot; retire-or-keep is a separate call.
- *The guard header's `a—b` illustration reads "4 and 6".* Those numbers include a trailing
  newline (`echo`); with `printf` it is 3 and 5. Cosmetic, in an explanatory comment.
- *M3 / sharpened-not-flipped:* satisfied. The old `"~10,000 chars"` text is quoted in the row
  with the reason it changed (probe 07's ASCII-only filler), the citation moves to the new record
  which carries both halves of the claim, and the old record is untouched. Form differs slightly
  from the `(Currency note, DATE, …)` parenthetical other rows use — not worth a change.

**Not verified / assumptions.** I did not re-run probe 25 (paid, and the recorded evidence is
internally consistent) — the sentinel survival table is taken as recorded. I did not
independently confirm the harness truncates at exactly 10,000 characters; that is finding 3's
point. `check-hooks.sh` was run at `a31a6da` only, not at the concurrent tree HEAD (`dc5acff`).
Tasks 75 and 77 were out of scope and not reviewed.

**Register slugs:** M4 (principle-complete brief / the cap), M3 (rationale travels), P1
(evidence over assumptions), P7 (crystallise discovery), P14 (assumptions noted), R1 (two-axis),
R2 (judged by reading, not running the probe), R3 (narration weighted zero against the diff),
R5 (dismissed findings stated), T7 (independent oracle), T18 (proportionality).


## Outcome — round 2 (2026-08-21, after code-reviewer REWORK `c6121bd`)

The verdict did not change; the *evidence for it* did. All three findings were one family: the
step from "the unit is characters" (measured) to "the threshold is 10,000" (the documentation's
figure) was unlabelled.

**1 · Probe 25 rebuilt — three payloads became four, and the inferences are labelled.** Round 1
put two inferences inside its own `OBSERVED:` clause while its `diverged` branch honoured rule 2
with `INFERRED (not measured here)`. Both are now labelled, and the evidence channel is stated
in the verdict line itself (rule 3), so the record's summary table cannot read as a recorded
measurement. Two substantive strengthenings, not just wording:

- **The byte reading is now ELIMINATED, not argued against.** Round 1's discriminator straddled
  10,000 at 10,300 bytes, which left a byte threshold in (10,300, 10,400] fitting every
  observation — the reviewer's point. The discriminator is now 9,600 chars / **12,600 bytes**,
  past the over-cap control's byte length, so a byte threshold would have to exceed 12,600 (it
  survived) *and* be at most 10,400 (the control did not): a contradiction. One assumption
  remains and is named in the verdict — that the cap is a single threshold in a single unit.
- **Chunk 1's delivery is measured, not inferred.** A fourth `ceiling` payload was added at
  9,950 field chars / 10,150 field bytes. Building it showed the gap was *wider* than the review
  stated: chunk 1's **raw stdout** is 10,223 chars / 10,391 bytes, because the delivery hook also
  emits a `systemMessage` — so a bare 9,950-char ceiling (~10,051 raw chars) would still have sat
  BELOW chunk 1 on the raw reading, leaving chunk 1 open on exactly the which-string-is-capped
  residual this probe declines to close. `ceiling` therefore mirrors the delivery hook's own
  two-field shape and pads its systemMessage until it dominates chunk 1 on **all four** measures
  (9,950 / 10,150 field; 10,575 / 10,774 raw), asserted as floors before the paid turn.

**2 · The measured bracket, verbatim from the record:**

> INFERRED: nothing here pins the threshold — it is BRACKETED at 9950 characters survives /
> 10400 does not, and '10,000' remains the documentation's figure, not this probe's. What that
> licenses concretely: C was built to dominate a real brief chunk-1 emission on all four
> measures (field chars, field bytes, raw stdout chars, raw stdout bytes), so a ~9.9k-character
> chunk is delivered whole whichever of those strings the harness counts

`ceiling` arrived head-and-tail intact (model reply carried seven of eight sentinels; only
`OVERTAIL_` came back ABSENT). **No chunk-1 split**: the split branch was live — the probe
returns `diverged` and says "split at a section boundary" if `ceiling` loses its tail — and did
not fire. So no 7th `<!-- CHUNK -->`, no `settings.hooks.json` change, no brief edit.

**3 · The register row keeps its tilde.** Round 1 dropped it, promoting the docs' quantity to a
measured one in the row's first sentence. It now reads "truncated past a cap of ~10,000 that
counts CHARACTERS, not bytes", and separates the two explicitly: unit measured (by elimination),
threshold bracketed at 9,950 / 10,400 and never pinned.

**Non-blocking, done.** The guard header's `wc -m` illustration read "4 and 6" (a trailing
newline the guard's own `printf '%s'` never emits); it now reads `printf 'a—b' | wc -m` → 3 and
5, and the round-1 Outcome text above is corrected in place with the reason. The findings record
carries a note that probe 07 is now cited by **no** register row and why — the row's citation
moved because probe 25 measures both halves of its claim while probe 07's ASCII-only filler
measures only the truncation half — so a future suite run does not read an un-cited entry as
index rot. `test-check-hook-output-limits.sh` was routed to task 77 and landed there (`caa228b`).

**Cost:** one additional paid session (four payloads, one turn, no retry), as authorised.

**Concurrency note.** Task 77 committed `scripts/check-hook-output-limits.sh` in `0541e87` /
`caa228b` while this rework was in flight, sweeping in the uncommitted round-2 header edits to
that file (the `a—b` fix and the bracket wording). The content is correct and in the tree; it is
simply attributed to 77's commits rather than to a task-76 one. Nothing was lost or reverted.

### Code-reviewer round 2 — 2026-08-21 — APPROVED

Reviewed from a clean detached worktree of `ff9d684`. **All guards green there**:
`check-hooks.sh` exit 0, plus `check-register-integrity.sh`, `check-inlined-copies.sh`,
`check-goal-citations.sh`, `check-playbook-citations.sh`; `scripts/inline-methodology.sh`
re-run leaves the tree clean.

**All three round-1 findings closed, two of them with real substance rather than wording.**

1. **The byte reading is eliminated, and I re-derived it from the record's four payload sizes
   rather than taking the prose.** A heavy 9,600c/12,600b survived; D over 10,400c/10,400b lost
   its tail. A byte threshold T must satisfy T ≥ 12,600 (A survived) and T < 10,400 (D did not)
   — contradiction, so the byte reading dies outright. The character reading survives with
   T ∈ [9,950, 10,400), which is exactly the bracket reported. The one remaining assumption —
   a single threshold in a single unit — is named in the verdict line, not buried. This is a
   genuine upgrade on round 1, where a byte threshold in (10,300, 10,400] still fitted.
2. **Chunk 1's delivery is now measured, and the author found the gap was wider than my review
   stated.** I had reasoned only about the `additionalContext` field; chunk 1's *raw stdout* is
   10,223 chars / 10,391 bytes because the hook also emits a `systemMessage`, so a bare
   9,950-char ceiling (~10,051 raw) would still have sat below chunk 1 on the raw reading and
   left it open on precisely the which-string-is-capped residual the probe declines to close.
   The `ceiling` payload mirrors the hook's two-field shape and pads until it dominates on all
   four measures. **I measured chunk 1 independently at `ff9d684` and confirmed every margin**:
   field 9,909c/10,075b, raw 10,223c/10,391b, against ceiling 9,950/10,150 field and
   10,575/10,774 raw — dominated on all four (margins 41 / 75 / 352 / 383). Ceiling arrived
   head-and-tail intact, so chunk 1 is delivered whole whichever string the harness counts.
   Correctly caught that this is what licenses "no split", and the split branch (`ct != 1` →
   `diverged`, "split at a section boundary and re-measure") is live in the script and did not
   fire — the no-split outcome is a result, not a default.
3. **Both inferences carry `INFERRED (not measured here)`, `CHANNEL:` is in the verdict line of
   every branch** (so the summary table can no longer read as a recorded measurement), and the
   row keeps the tilde on the quantity that did not move: *"truncated past a cap of ~10,000 that
   counts CHARACTERS, not bytes"*, unit measured by elimination, threshold bracketed and never
   pinned. **"10,000" reads as the documentation's figure in every home** I checked — row,
   record verdict line, probe header, guard header (*"the CAP constant below is still the
   documentation's 10,000, bracketed by measurement at 9,950 (survives) / 10,400 (does not) and
   not pinned"*), task doc. Nothing laundered.

**Follow-up, not blocking — the dominance floors are hardcoded and the probe never reads the
real brief.** `CEIL_CHARS=9950`, `CEIL_BYTES=10150`, `CEIL_RAW_CHARS_MIN=10400`,
`CEIL_RAW_BYTES_MIN=10600` are constants commented *"measured on this repo at HEAD 2026-08-21"*
— dated, but with no stated re-check trigger and no runtime derivation. Every fixture assertion
checks the ceiling against those constants, never against the artifact it claims to dominate.
So the CLAIM's parenthetical — *"longer than the brief's longest chunk"* — would silently become
false if chunk 1 grew past 9,950, and the probe would still return `confirmed`. The exposure is
real but narrow: **41 characters of headroom on the binding measure**, while
`check-hook-output-limits.sh` permits growth to `CAP=10000`. So the brief can enter the
9,950–10,000 band with *both* guards green and the dominance claim stale. The suite's own
exemplar rules against this — probe 21: *"Every number is derived from the tree under test,
never hardcoded, so this keeps measuring the binding across the next reshuffle instead of
failing as a stale constant."*

Not blocking, because: every claim on the record **today** is true and I verified all four
margins myself; the guard header already discloses that `CAP` is the docs' figure and states the
measured bracket beside it, so the gap is documented rather than hidden; and closing it inside
the probe would need another paid run, which is disproportionate to a future-drift risk (P5,
T18). **Cheapest durable fix is in the guard, not the probe**, and it needs no paid run: the
guard already runs the real hook every CI run and knows chunk 1's true size, so give it a
`PROVEN=9950` bound alongside `CAP=10000` and fail (or warn) when a brief chunk exceeds the
*measured-safe* ceiling, commented with "re-run probe 25 with a higher ceiling to lift this".
That converts the drift from silent to caught, and `test-check-hook-output-limits.sh`
(`caa228b`) now exists to hold it. Route to task 77's guard batch.

**Considered, not blocking (R5).**
- *Attribution: task 77's `0541e87`/`caa228b` swept in this author's header edits to
  `check-hook-output-limits.sh`.* Content verified correct — the header carries the 9,950/10,400
  bracket matching the record, and the corrected `printf 'a—b' | wc -m` → 3 and 5, which I
  reproduced. **It does not matter materially**: both commits cross-reference (`caa228b` says
  "From task 76's reviewer"; `ff9d684` says the file "was swept into task 77's `caa228b`
  mid-flight, so the fix is committed there, not here"), and under O19/O20 the task doc — not
  the commit graph — is the canonical state, which both task docs now carry. The only cost is
  that `git log --follow` on that file lands a future reader on a task-77 message for a
  task-76 rationale; the cross-references pay that back.
- *Probe 07 now cited by no row.* Round 1's flag is answered directly in the record's preamble,
  with the reason (probe 25 measures both halves of the row's claim, probe 07 only the
  truncation half) and an explicit instruction not to read the un-cited entry as index rot.
  Probe 07 stays in the suite and its 2026-08-20 record still stands. Better than retiring it.
- *`test-check-hook-output-limits.sh` landed in task 77, not here.* Correct routing — it guards
  the guard, not this probe, and round 1 recommended exactly that.
- *"a byte threshold would have to exceed 12,600"* is very slightly loose (survival at 12,600
  licenses "at least 12,600"). Immaterial: either reading contradicts "at most 10,400".
- *Single-probe record, not a suite run.* Stated in the preamble with the reproduce command and
  an explicit note that the 2026-08-20/21 records are not superseded. Right call.

**Not verified / assumptions.** I did not re-run the paid probe — the sentinel-survival table,
the model's verbatim reply and the emitted-length line are taken as recorded, and I checked them
only for internal consistency against the four built sizes (they agree). The harness's exact
threshold remains unmeasured by design; I confirmed no home claims otherwise. Guards were run at
`ff9d684` only, not at branch HEAD (`0418a06`). Task 77's own diff (`0541e87`/`caa228b`) was read
only where it touches `check-hook-output-limits.sh`; it is under separate review.

**Register slugs:** M4 (the cap / principle-complete brief), P1 (evidence over assumptions — the
contradiction and all four margins re-derived, not taken from prose), P7 (crystallise discovery —
the basis of the follow-up), P14 (assumptions noted), R1, R2, R3, R4 (consensus-audit: attacked
the elimination and the dominance claim independently before approving), R5, T18
(proportionality), O19/O20 (task doc is canonical state — the attribution dismissal).
