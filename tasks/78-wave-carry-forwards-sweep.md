# Task 78 — wave carry-forwards sweep (review-derived hygiene, no owner input needed)

## Brief
- **Orient** — `KANBAN_BOARD.md` §Ready (every card below came from a reviewer's non-blocking note in tasks 64–77; each names its source), the task docs cited, `runbooks/sync-a-shared-principle.md`, `scripts/check-hooks.sh` (every guard must stay green; checksum families; `check-playbook-citations.sh`; `check-alignment-node.sh`; `check-goal-citations.sh`).
- **Specify** — one batch, each item closed or declined-with-why in the Outcome, red-first wherever a guard changes:
  1. `scripts/check-hook-output-limits.sh`: a `PROVEN=9950` measured bound beside the docs' `CAP=10000` (task 76 — the measured bracket is 9,950 survives / 10,400 doesn't; a chunk between PROVEN and CAP is a WARN naming the probe, not a FAIL) — fixture in `test-check-hook-output-limits.sh`.
  2. `docs/design/2026-08-20-multiharness-architecture.md`: one dated rev-8 addendum note (never a rewrite of ratified text) covering the node path now following the project's graph root (§4 step 4, §6.5, file-touch table — task 77 I-6) and L205's vocabulary list still carrying retired `blocked-provisional` (task 71).
  3. `scripts/check-playbook-citations.sh` (**before T-6**): a citation hard-wrapped inside its backticks falls through to prose — normalise internal whitespace before the namespace match (fixture: `codex.md:101–102` shape); widen the namespace guard to `codex-`/`grok-`/model-register slugs (both `codex-*` rows exist and are cited) — fixtures for a typo'd `codex-` slug (task 72 reviewer).
  4. `playbooks/codex.md`: restore the dropped clause in the run-notes §3a quote ("which is the surface the brief-delivery hook would use"); tighten the routed-doc exemplar (task 73 N4/N5).
  5. `scripts/check-alignment-node.sh`: duplicate-path check on artifact rows (task 71 NB1) + extend the oracle's negative control to the `artifacts:` half (NB2).
  6. `.github/workflows/hook-output-limits.yml`: `command -v X || apt install … && …` precedence runs the installs unconditionally — `if ! command -v …; then …; fi` for jq and ruby; make the `en_US.UTF-8` locale half deterministic (generate the locale or use `C.UTF-8`) (task 67/77 reviewers).
  7. `README.md` harness table: the 2026-08-21 record now carries 4 confirmed, not 2; and the record's C12 paragraph reads the hook count as subagent-isolation corroboration — a dated note, not a rewrite (task 68 reviewer).
  8. Probe 23/24 `claim:` strings → match their `observed:` wording ("not exposed", "exposed as") in the probe scripts; do not hand-edit the generated record (task 64 reviewer).
  9. `check-inlined-copies.sh`: an orphan-hook-*event* check — a settings event opinionate doesn't declare but which registers an opinionate script (task 64 reviewer).
  10. Doc residues: `methodology/docs/managing-promode-retirement.md:36` `promode:auditor`; `methodology/docs/main-agent-delivery.md:54` link broken from the inlined home (`../../../`); `scripts/README.md` "every guard the playbook names" quantifier.
  11. Guard's-guard gap: `test-check-hook-agent-gating.sh` and `test-check-hook-chunk-registration.sh` (both branches; wired into `check-hooks.sh` + CI).
  12. Board hygiene cards: `worktree.baseRef: "head"` in `.claude/settings.json` → the template is `methodology/hooks/settings.hooks.json`'s merge — decide whether a recommended-settings fragment belongs in the methodology (it does per README → Recommended settings; if you add it, the merge test covers it) ; M6 phantom "(migration note)" at the register; two stale worktrees `lucid-agnesi` (safe) / `amazing-dirac` — list, do NOT remove (owner confirm).
  Acceptance: every numbered item in the Outcome with closed/declined + why; all guards green; `CLAUDE.md` ≤ 50 lines; `methodology/` edits re-inlined with `--write-manifest` in the same commit.
- **Why** — each is a small reviewer-found defect that will otherwise be re-found by the next reviewer; batching them is cheaper than twelve dispatches, and none needs a decision the owner hasn't already made.
- **Verified vs assumed** — *Verified:* each item's evidence is in the cited task doc's verdict block. *Assumed:* no item conflicts with another (if two do, say so and sequence).
- **Not / exit** — no register row rewrites (dated notes only); no probe re-runs; no changes to `~/code/overlay-mono`; pathspec commits (several, by theme); no `git stash`; kill background processes; Outcome recorded. Fresh code-reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — dated notes never rewrites; guards green
- **Established facts** — round 1: twelve items closed, seven commits. Round 2: item 3 REWORK closed + four non-blocking follow-ups, two commits. Full suite green
- **Pending goals / next step** — round-3 code-reviewer; owner call on the two worktrees (item 12c)

## Outcome

**Closed 2026-08-21. Twelve items, all closed; no item declined. Seven commits, by theme.**

| # | verdict | what landed, and the constraint it had to respect |
|---|---|---|
| 1 | closed | `check-hook-output-limits.sh` carries `PROVEN=9950` beside `CAP=10000`. Over CAP is a FAIL; between PROVEN and CAP is a **WARN naming probe 25** and still a pass; at or below PROVEN is a silent ok. FAILing the interval would invent a bound nobody measured; a silent ok is how "the docs say 10k" becomes "we measured 10k". Chunk 1 reads 9,909 chars, so the warning fires on the next 41 characters of growth. Red: two fixtures (9,975 and 9,950) passed silently on both counting branches. |
| 2 | closed | One dated **rev-8 addendum** on the architecture draft, placed above the rev-7 note and applying to nothing in place. Covers (a) the node path following the project's graph root — §3's recommendation, §4 step 4 and §6.5's file-touch row read as invariant and are not (task 77 I-6) — and (b) §3's `install` vocabulary list still carrying retired `blocked-provisional`, with the live vocabulary named and the guard cited as the thing to trust over the prose. |
| 3 | closed | `check-playbook-citations.sh`: internal whitespace normalised before every match, so a citation split by the 100-column wrap inside its own backticks is the same citation (it had been falling through to prose, which silently exempted it from both the resolution rule and the below-record marker rule). Namespace set now **derived from the register rows** plus reserved `cx-`/`gk-`, replacing the hardcoded `cc-`/`cx-`/`gk-` list — the uncovered namespaces were most of the register that is not Claude Code, and both real `codex-*` rows are cited. Red: four fixtures. Real playbooks 26 blocks / 122 assertions. |
| 4 | closed | `playbooks/codex.md`: the §3a quote's dropped clause restored ("which is the surface the brief-delivery hook would use") — it makes the playbook's disagreement harder, not easier. Routed-doc exemplar tightened in both places: the **routed set** is harness-free, the `methodology/docs/` directory is not (it also holds `agent-knowledge-wiki.md` and `main-agent-delivery.md`, both densely CC-specific), and an installer reading the directory-level phrasing would place them as harness-free content. |
| 5 | closed | `check-alignment-node.sh` rejects two artifact rows for one path. The pairing that makes it more than untidiness is `copied` + `derived` at the same path: derived rows are hash-exempt by design (C13), so the pair buys the file an exemption from the drift detection its copied row exists to provide. The oracle's negative control now covers the `artifacts:` half too — an unquoted comma in a path, the artifacts twin of the round-1 defect — so an oracle that stopped reading that block can no longer report agreement forever. Red: both NB1 fixtures passed before. |
| 6 | closed | CI: `if ! command -v X; then …; fi` for jq and ruby (`||`/`&&` are left-associative at equal precedence, so the install ran unconditionally whenever the update ran). Locale half taken the **`C.UTF-8` route rather than the generate-the-locale route** — `LC_ALL=en_US.UTF-8` is not a portable request, and on a runner where it was never generated both halves of every "both locales" assertion silently became `C`. The suite now resolves `C.UTF-8` first and **proves** the choice (one em dash must count as one character), failing loudly if no UTF-8 locale works. Fixing it in the test rather than the workflow makes it true on a dev machine too. |
| 7 | closed | README harness table: `2 confirmed` → `4 confirmed` for the 2026-08-21 record. Dated note beside the record's C12-status paragraph (paragraph left as written): probe 21's hook count is **not** subagent-isolation corroboration — it counted hooks in a MAIN session and observed no subagent, so the isolation leg rests on probe 04 alone, and probe 04 ran against the plugin form. |
| 8 | closed | `claim:` strings edited **in the probe scripts only**. 23: "rejects" → "does not expose", with the reason it stops there (the roster is what was measured; it cannot tell a loader that parses and refuses from one that never looks). 24: "is invoked as" → "is exposed as" (the command inventory is what was measured, not an invocation). The committed record keeps its old claim wording until a run regenerates it — no probe re-runs in this task, and hand-editing a generated record to agree with a script that has not run is the same over-claim in a worse place. |
| 9 | closed | `check-inlined-copies.sh` gains an orphan-hook-**event** leg: an event opinionate does not declare that registers a script from `.claude/opinionate/`. No hook guard could see it, because they all read their event list from the fragment; the script would fire on an event it was never written for. Ownership is the script path — the JSON equivalent of the file sweep's banner rule — and the pre-existing control (a project's own `PreToolUse` script must pass) proves the discrimination. Red first. |
| 10 | closed | Three residues. `managing-promode-retirement.md`: `promode:auditor` → `auditor`, citing why a colon-named project def is undispatchable. `main-agent-delivery.md`: the decision-node link now resolves from the **inlined** home (`../../../`, matching the file's own supersession notes) — one relative path cannot satisfy both homes and the consumed home wins, with a note so nobody reverts it. `scripts/README.md`: quantifier narrowed to the guards the playbook tells a **consumer** to run, naming the two framework-dev-only exclusions and why neither has a consumer question. |
| 11 | closed | `test-check-hook-agent-gating.sh` (both directions plus the scope rule — without the MAIN direction a hook emitting nothing reads as perfectly isolated; without the scope rule the Stop monitor's legitimate silence fails the guard) and `test-check-hook-chunk-registration.sh` (markers + 1, per matcher, against a missing / extra / duplicated chunk and a skewed matcher pair). Both wired into `check-hooks.sh` and CI. Red first on the gating guard's **vacuous floor**: a registrations file with no brief-delivery hook printed "all 0 hook(s): brief withheld", so that is now a FAIL, matching the floor `check-hook-output-limits.sh` gained in task 77. |
| 12a | closed | The three README "Recommended settings" keys become an install step: a `recommended` block in the settings fragment, merged **leaf-path fill-if-absent**. Two calibrations held by fixtures — the fill is per leaf path (a project with `worktree: {someOtherKey: 1}` gets `baseRef` and keeps its key), and **presence** is the test, never truthiness (a recommendation set to `false` is a decision). Divergence is the audit's to raise and the human's to settle; a writer that silently corrected it would be the rev-6 conduct rule's own violation pointed the other way. Traceability stated: `baseRef` traces to G12; the auto-memory keys trace to O35 and to no goal, which stays flagged in GOALS.md — moving a step into the install does not mint it a goal. This repo's `settings.json` is unchanged, which is the honest outcome of a fill-if-absent rule. |
| 12b | closed — nothing to do | The M6 phantom `(migration note)` home is **already gone**. `M6`'s homes column reads `CM, AUD`, and no "migration note" string survives anywhere in the register. The 2026-07-07 audit's F2 was fixed by a later edit and the board card outlived it. Verified by grep rather than assumed; no edit made, because there is nothing to edit. |
| 12c | closed — listed, not removed | The two worktrees the card names, `lucid-agnesi` and `amazing-dirac`, **no longer exist**. Two others do, and both are safe on the same test the card applied: `reviewer-model-selection-512068` (HEAD `c653d04`, clean, 0 commits not in `main`) and `sharp-davinci-dac8f4` (HEAD `125b9a8`, clean, 0 commits not in `main`). Neither removed — owner's call, per the brief. |

**Commits (this branch, in order):** `b6ce007` items 1+6 · `d2d5918` item 3 · `1ea8d75` item 5 · `f0614ba` items 9+11 · `3901d69` item 12a · `558c463` items 2+7+8 · `d5feaa4` items 4+10 · plus this doc.

**No item conflicted with another** (the brief's one assumption). Two touched the same file and were sequenced rather than merged: items 1 and 6 both edit `test-check-hook-output-limits.sh` (the `PROVEN` fixtures use the locale variable item 6 introduces, so they land together), and items 4 and 10 both edit playbook/doc prose.

**Carry-forwards this task did NOT take** — on the board's Ready card, out of these twelve's scope, flagged rather than fixed:
- "template" residue in `inline-map.sh` / `inline-methodology.sh` output / `check-inlined-copies.sh` / `opinionate-main-context.sh:48,90` (task 71's reviewer).
- Task 74's stronger P-1 remedy — orphan = a path previously in *this project's* manifest — still unimplemented; the banner rule remains the storage-free approximation.
- Architecture §2 seed table's stale G7/G8 slug names (task 65's reviewer); `main-agent-delivery.md` §How-it's-delivered still says "the plugin ships the hook… nothing is copied" (flagged by 66). Both are rewrites of ratified text, so both want the same dated-note treatment item 2 got, not an in-place edit.
- `check-hook-chunk-registration.sh` exits 0 with "nothing to check" when its hooks file or brief is missing. That is a vacuous pass of the same class the other two guards just closed, but changing it is a consumer-interface change (a project with neither file would start failing), so it is named here rather than taken quietly.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed at `d12a308` (tree had moved to `da933a8`, a board-only edit — guards unaffected). Red
re-derived independently for items 1, 3, 5, 9 and 11 by exporting `d12a308` with `git archive` and
reverting each guard to its own parent, then running the shipped test against it.

**Spec axis (R1): all twelve items do what the brief asked.** Standards axis: one blocking defect,
introduced by the diff, in item 3.

**Blocking — item 3's namespace widening + whitespace normalisation interact to fail the build on
ordinary prose.** `normalise_span` strips *all* whitespace, so a backticked shell invocation
collapses into the newly-derived namespace shape. Demonstrated: inserting the line
``Check the installed version with `codex --version` before running these steps.`` into
`playbooks/codex.md`'s G1 block makes `check-playbook-citations.sh` fail with

```
FAIL  playbooks/codex.md's G1 block cites `codex--version`, which is slug-shaped in a register
      namespace but resolves to no row — a renamed, mistyped or invented slug reads as provenance
      and is not
```

Neither change alone does this: without normalisation the space keeps it prose; without the
widening `codex-` is not a namespace. The header's justification — *"one that is not [a row] is a
citation nobody can resolve, which is the thing this guard exists to say out loud"* — is falsified
by the counterexample: `codex--version` is not a citation at all, and the diagnostic tells the
author their shell command is a mistyped slug. The measurement in the commit message is honest but
answers the wrong question: I confirmed all 37 namespace-shaped backticked spans in today's
playbooks resolve (37/37), *and* that the repo already carries 25 non-resolving occurrences of that
shape elsewhere — `codex--version`, `codex-cli`, `grok--help`, `grok--agent-profile`,
`grok--trust--version`, and `per-area-mirror` (a real *opinion*-register slug the guard's set does
not know). This is round 1's own warning — *"a guard that fails on writing gets switched off"* —
and the commit landed it deliberately **before T-6, the Grok playbook**, which is where those
`grok --…` spans live. The trigger is imminent by the change's own sequencing (M0/P7: a guard that
fires on legitimate writing is a guard that gets disabled, which costs the crystallisation).

Remedy, and it is small: a hard wrap splits a slug *inside* a token, so the folded form never has
whitespace immediately **before** a hyphen; a CLI flag always does. Decline normalisation (or the
namespace match) when the raw span matches `[[:space:]]-`. That keeps every wrapped-citation fixture
green (`demo-soft-\n  fact-manual` is hyphen-then-space) and rejects `codex --version` /
`codex -v` / `grok --help`. Ship it with the fixture that is missing: **a backticked shell
invocation inside a goal block must PASS** — the negative control this widening needed and does not
have (T18 proportionality: one discriminator, one fixture, no harness).

**Verified, item by item.**

| # | finding |
|---|---|
| 1 | Red re-derived: the 9,975 fixtures passed silently on *both* counting branches against `b6ce007^`. `PROVEN=9950` is cited to probe 25 and matches its record (`…-hook-output-cap-unit.md`: 9,950 whole / 10,400 head-only) and register row `cc-hook-output-10k-truncation`. Shipped chunk 1 measures 9,909 — the "next 41 characters" claim is exact. **WARN semantics: yes, a WARN can be missed.** The guard exits 0 and its *last* line is still the unqualified `✓ all N hook output(s) … within the 10000-character cap`; the WARN block prints above it, so a tail-reading CI eye sees green. The FAIL-vs-WARN judgement itself is right (R2/P1 — inventing an unmeasured bound is the worse error). Non-blocking: fold the count into the summary line. Narration nit (R3): the Outcome says "two fixtures (9,975 and **9,950**) passed silently" — the 9,950 fixture is a control that is *supposed* to pass silently; only the 9,975 pair is red evidence. |
| 3 | Red re-derived (4 new fixtures + the retargeted glob fixture). **Old decision preserved, not deleted (M3):** the `KNOWN RESIDUAL` block is replaced by a note that restates round 1's reasoning verbatim in substance and says what made the trade wrong — supersession with provenance, not a silent overwrite. Measurement honest as stated. Blocked on the defect above. |
| 5 | Red re-derived: both NB1 fixtures passed against `1ea8d75^`. **No false positive on the legitimate case** — `NODE_PATHS` is written in exactly one place (the artifacts loop, `check-alignment-node.sh:407`), so a file mapped once and recorded once cannot collide; the real node passes with 46 artifacts. (A third FAIL in my scratch run is environmental — `git archive` output is not a git repo, so `audited_up_to` is unverifiable there; it reproduces on the *new* guard too.) |
| 9 | Red re-derived: the orphan-event fixture passed against `f0614ba^`. **Consumer-owned event with a consumer script passes** — the pre-existing `ownkeys` control registers `./mine.sh` on the same undeclared `PreToolUse` and is green; ownership keys off the `.claude/opinionate/` script path, which is the honest JSON analogue of the banner rule. |
| 11 | Both tests are spec-shaped, not back-fitted: each case states the failure it exists to catch before the fixture. Gating: red re-derived on the vacuous floor. Chunk-registration made no production change (a guard's guard by construction), so I mutation-tested it — `markers+1 → markers` **killed**, prefix-match-instead-of-equality **killed**, last-matcher-only **killed**. Two mutants survived: dedupe-`got` (unavoidable — a duplicate is also short, so no fixture can separate them) and **first-matcher-only**, which survives only because the skew fixture happens to break the alphabetically-first matcher (`resume:1,2` beside `startup:1,2,3`). Non-blocking: add the mirrored skew (`startup:1,2 resume:1,2,3`) — one line, closes the direction. |
| 12a | The `head`→`default` strengthening is real and correct: the old assertion agreed with the recommendation by accident and proved nothing; at `default` it proves non-clobber. Fill-if-absent and non-clobber are both held — disagreement (`baseRef: default` survives, sibling `keepMe` survives), silence (empty consumer gets all three), explicit-`false` (stays `false`), and `recommended` is asserted absent from consumer settings. This repo's `settings.json` is byte-unchanged since `b65fa1f`, as claimed. **Scope judgement: within the ratified conduct rule, not new scope for the owner.** Both key sets were already ratified install steps — `playbooks/claude-code.md` §"The other settings this install writes" for the auto-memory pair, and GOALS.md G12 explicitly says *"the recommended `baseRef: head` setting is a real install step"*. What changed is the carrier (README paste → fragment + inliner), which is M0's structural-delivery clause applied, and the merge is strictly non-destructive, satisfying rev-6's conduct rule (non-destructive of non-conflicting knowledge). GOALS.md's owner flag is updated to say carrier-changed/status-unchanged rather than quietly minting a goal — correct under PD5's two-way rule. |
| 2 / 7 / 8 | All three are additive. The rev-8 addendum sits above the rev-7 block and applies nothing in place; the C12 note explicitly leaves the paragraph as written; the probe edits touch `23-…sh` and `24-…sh` only. README's `4 confirmed` matches the record (four rows, all `confirmed`). |
| 12b / 12c | Both verified independently, not taken on narration: zero `migration note` strings in the register and M6's homes read `CM, AUD`; `lucid-agnesi` / `amazing-dirac` are absent from `git worktree list`; `reviewer-model-selection-512068` (`c653d04`) and `sharp-davinci-dac8f4` (`125b9a8`) both clean with `rev-list --count main..HEAD` = 0. |
| 4 / 10 | Citations check out: `cc-project-agent-name-colon-not-exposed` is a real register row; `main-agent-delivery.md`'s own supersession notes do use `../../../`, so the corrected link now agrees with the rest of the file; the playbook names exactly nine `check-*` guards and `test-guards-consumer-interface.sh` covers exactly the seven that are not framework-dev-only. `methodology/` edits were re-inlined with the manifest in the same commit and `check-inlined-copies.sh` is green. |

**Guards at `d12a308`.** `check-hooks.sh` green — **32 checks** — plus `check-playbook-citations.sh`
(2 playbooks / 26 blocks / 122 assertions), `check-alignment-node.sh` (82 claims / 13 goal rows / 46
artifacts), `check-goal-citations.sh` (119), `check-inlined-copies.sh` (46 files + the fragment's
registrations), `check-register-integrity.sh` (41 rows), `check-claude-md-imports.sh`.
`CLAUDE.md` = 49 lines. **Pathspec hygiene: clean** — eight commits, each carrying only files its
stated items touch; `README.md` appears twice in different sections, which is the theming working.

**Non-blocking, carried (R5 — considered, not blocking, with the reason):**
- **`scripts/inline-methodology.sh` reports success when its settings merge fails.** `jq … > "$tmp"
  && mv "$tmp" "$SETTINGS"` under `set -e` does **not** exit — measured, not reasoned: the shell
  ignores `-e` for a non-final member of an `&&` list, so jq's failure leaves `$SETTINGS` untouched
  and the script prints `… + merged hook registrations into …` anyway. That is a half-installed
  brief announcing nothing — the exact failure the same commit's new comment says there is no room
  for. Reachable via a consumer whose own `worktree` (or `hooks`) key is a scalar:
  `fill_absent_leaves` raises *"Cannot index string with baseRef"*. **Not blocking** because the
  `&& mv` pattern predates this task, item 12a only widens which consumer keys can trip it
  (`worktree` joins `hooks`), and no acceptance criterion reaches it — but it deserves its own card,
  and the fix is one line (`if ! jq … > "$tmp"; then echo FAIL…; exit 1; fi`).
- **Item 8 fixed the half a reader does not cite.** The scripts now say "does not expose" / "exposed
  as"; the *record* — the artifact `check-playbook-citations.sh` resolves citations to — still
  carries `claim: … rejects …` and `claim: … is invoked as …` at lines 176 and 206. Declining to
  hand-edit a generated record is right (R3), but item 7 demonstrated the correct remedy on that
  very file in the same commit: a dated note beside the claim, naming the corrected wording, with
  the record's own `observed:` and verdict text (already correctly worded) as the evidence. Cheaper
  than a re-run and it closes the reader-facing gap.
- Item 1's summary line and item 11's skew-fixture asymmetry, both above.

**Not verified.** I did not run the CI workflow (judged by reading the YAML — the `if !` precedence
fix is correct and the two new tests are wired, though they also run inside `check-hooks.sh` in the
same job, so the explicit lines are redundant rather than wrong). I did not re-run probe 25 or any
probe; item 1's bound is checked against the committed record, not re-measured. I did not exercise
`context-monitor.sh` or the live hook delivery. Mutation testing was applied to
`check-hook-chunk-registration.sh` only, not to every guard this task touched. The prospective
collision measurement for item 3 covers `.md` files repo-wide; non-markdown carriers were not
scanned.

---

## Round 2 (2026-08-21) — REWORK on item 3 closed, four non-blocking follow-ups done

Verdict recorded at `bfee506`: **REWORK on item 3**; everything else re-derived clean (reds
confirmed for 1/3/5/9/11, 12a within ratified scope, 32 checks green).

### Blocking — item 3, closed

**The defect, reproduced before fixing it.** Inserting ``Check the installed version with
`codex --version` `` into `codex.md`'s G1 block gave
`FAIL … cites \`codex--version\`, which is slug-shaped in a register namespace but resolves to no
row`. Neither round-1 change did it alone: `normalise_span` stripped **all** whitespace, which
manufactured the shape, and the widened namespace set recognised it. A repo-wide survey found the
class is real and not hypothetical — 10 distinct spans, 32 occurrences, including `grok--help`,
`grok--agent-profile`, `grok--trust--version`, `codex -v` and `per-area-mirror`. T-6's Grok
playbook would have tripped it on day one, which is exactly the outcome task 72 declined the
widening to avoid, arriving by the back door.

**Fix 1 — direction is the discriminator, and it is structural rather than a heuristic.** A WRAP
breaks *after* a hyphen (`demo-solid- fact` — the only place a long slug can legally split); a
FLAG is a hyphen *after* whitespace (`--version`, `-v`, `--trust --print`). A span carrying
whitespace-then-hyphen is therefore never a wrapped slug and is returned untouched, spaces and
all, so it matches nothing and reads as prose. Everything else still normalises — which is what
keeps round 1's property alive: **a mistyped slug split across the wrap is still caught**, and its
fixture stays green.

**Fix 2 — the third register, decided explicitly.** `per-area-mirror` (T25) is a real
opinion-register slug whose first token the model register mints as a namespace via
`per-model-context-windows-manual`. The guard now **resolves against the opinion register too**
(233 slugs, read from the id column only; exactly one collides). A span resolving there is a name
that exists, cited correctly — prose, and deliberately **not** counted toward the `cites>0` rule,
because an opinion is not a hazard fact and a block resting on one still rests on no measurement.
The rejected alternative is named in the header: excluding the `per-` namespace would have bought
the same silence for a mistyped `per-model-…` row.

**Accepted residual, pinned by a fixture so it reads as a call and not an oversight.** A span with
NO whitespace whose first token is a namespace and which resolves to nothing still FAILS even when
it is plainly prose — `codex-cli` is the live example, and it survives in `codex.md` today only
because the version number beside it carries dots. By shape it is indistinguishable from a renamed
row, which is what the branch exists to catch, and the author's fix is one keystroke (drop the
backticks, or write "Codex CLI"). Widening the exemption to short spans would retire typo
detection for short slugs, so it is not done.

**Red evidence.** Two new pass-fixtures failed before the change: backticked shell invocations
(single and double-flagged) inside a goal block, and an opinion slug in a colliding namespace.
Four further fixtures pin that neither exemption became a hole — a shell invocation and an opinion
slug each still fail the `cites>0` rule when they are a block's only "citation", a mistyped `per-`
slug still flags, and the bare two-token residual still flags. Verified against a live goal block
carrying every shape the review named: green.

### Non-blocking, all four done

| item | what landed |
|---|---|
| (a) | `inline-methodology.sh`'s merge failure is now **fatal**. `jq … > "$tmp" && mv …` hid it twice — `&&` short-circuits the `mv`, and a non-final `&&` member does not trip `set -e` — so an invalid consumer settings.json or fragment left the file untouched while the script exited 0 and printed "merged hook registrations into …": no hook registered, brief never delivered, run reporting success. Red first, **three** assertions per fixture (non-zero exit, no success claim, file byte-identical), because "exited non-zero" alone would pass for a script that failed *after* clobbering. Both inputs covered — 12a widened the merge to read `recommended` as well as `.hooks`. |
| (b) | The generated record's probe 23/24 `claim:` lines get **item 7's treatment on the same file**: a dated preamble note naming both `###` sections and what each should read, plus why the lines are not edited — the record is machine-rendered from `results.jsonl`, so its claim lines are the scripts' `CLAIM=` strings *as they stood at run time*, and editing them would make the record disagree with the run that produced it. The note cites section ids, not line numbers, because adding it moved them. |
| (c) | The cap guard no longer closes with an unqualified `✓` when a WARN fired. CI shows the last line and that sentence is the one a clean run prints, so a warning above it is a warning nobody reads. The summary now leads with `⚠`, names the count and both bounds, and states that nothing is over the cap so this is not a failure. Red first. |
| (d) | The chunk-registration **skew twin**: first matcher short, second complete. A loop checking only the first matcher and one checking only the last each passed one of the two fixtures, so either alone left "every matcher, separately" resting on jq's output order. It passes with no production change — the gap was in the coverage, not the guard. |

**Round-2 commits:** `f4fb625` (blocking, item 3) · `ebbc3f1` (non-blocking a–d) · plus this entry.


### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed `f4fb625`, `ebbc3f1`, `b186511` from a clean `git archive` export of `b186511` (the live
tree had moved to `0c5685a`, board-only). Every claim below was re-derived, not read.

**The round-1 blocking defect is closed, and closed structurally.** Re-running my exact insertion —
``Check the installed version with `codex --version`, then `codex --trust --print` and `codex -v`.``
into `codex.md`'s G1 block — now passes; all three flag shapes are spared. The discriminator is the
one I proposed and it is a property of the two constructs, not a heuristic. **Round 1's property
survives**: a mistyped slug split *after* a hyphen is still caught (verified live —
`cc-import-silent-` / `drop-missing-targt` across the wrap still FAILs). Mutation-tested rather than
taken on the fixture names: restoring the round-1 `tr -d '[:space:]'`, making the opinion exemption
count toward `cites>0`, and removing the opinion lookup were **all three killed** by the new
fixtures. The negative control I asked for exists, and four more fixtures pin that neither exemption
became a hole.

**The opinion-register resolution is bounded, and the trade is smaller than "any slug in a harness
namespace".** `opinion_slug_known` is `grep -qxF` — exact, whole-line, fixed-string — against 233
slugs read from the id column only. I re-derived the collision set independently: of 233 opinion
slugs, **exactly one** (`per-area-mirror`) has a first token the derived namespace set mints, via
`per-model-context-windows-manual`. So the exemption fires only on a real opinion name, never on a
namespace prefix. **On whether the `cc-`/`codex-`/`grok-` case wants its own fixture: no.**
`opinion_slug_known` is called on the same line regardless of which namespace matched, so a `cc-`
twin would exercise identical code — the mechanism is already fixtured by `per-demo-pattern`, and
the M3 mutant proves that fixture bites. What would be worth one sentence in the header is the
*bound* itself (exact-match on a real opinion slug), because that is what stops a reader mistaking
the exemption for "anything in a colliding namespace is waved through".

**The `codex-cli` residual: accept, as the author did.** Reproduced both halves — bare `codex-cli`
in a goal block FAILs; the live `codex-cli 0.148.0` form passes. I judged the alternatives on their
merits and the author's call is the right one:
- **A version-shaped-neighbour rule (the suggestion) is worse than the residual.** It makes a
  verdict depend on the prose *next to* the span — precisely the "where a line happens to end"
  fragility that produced the round-1 defect — and it does nothing for the bare form, which is the
  only reachable case. It would preserve today's accidental pass and buy no coverage.
- **A minimum-token rule** retires typo detection for short slugs silently, the day someone mints a
  two-token row. The author's stated reason, and it holds.
- The residual is **loud, self-inflicted and one keystroke from fixed**, and it is pinned by a
  fixture so it reads as a decision. Worth noting: it is currently unreachable even in principle —
  all three live `codex-cli` occurrences (`codex.md:20,25,671`) sit outside any goal block (the last
  block, G13, ends at the `##` on 604), so they survive by *position* as well as by the dots. The
  commit message's "surviving only because of dots" is conservative rather than wrong.

**Non-blocking (a)–(d), all four verified red-first against `ebbc3f1^`:**

| | verified |
|---|---|
| (a) merge fatal | 4 of the 6 new assertions failed against the pre-fix inliner (the "byte-identical" third assertion held on both versions — correct, and the commit says why it is there anyway). The case I actually reported is now fatal too: a consumer whose `worktree` is a scalar exits 1, prints the diagnostic, and leaves `settings.json` byte-identical. |
| (c) qualified tick | The four `warned, then closed with an unqualified tick` assertions failed against the pre-fix guard. The `⚠` summary `exit 0`s before the clean-run `✓`, so a WARN run can no longer end on the sentence a clean run prints. |
| (d) skew twin | Both one-matcher-only mutants now die (`head -1` **killed**, `tail -1` **killed**) — round 1's surviving mutant is gone, and the claim no longer rests on jq's output order. |
| (b) record note | **Names sections, not lines**, as required: it cites `### 23-project-agent-name-with-colon` and `### 24-project-command-namespacing`, and I confirmed both ids resolve in the file. It also goes past what I asked — it names the register row the corrected wording matches and explains the machine-rendering constraint that forbids editing the generated lines. |

**Guards at `b186511`.** `check-hooks.sh` green — 32 checks — plus `check-playbook-citations.sh`
(2 playbooks / 26 blocks / 122 assertions), `check-alignment-node.sh`, `check-goal-citations.sh`,
`check-inlined-copies.sh`, `check-register-integrity.sh`, `check-claude-md-imports.sh`.
`CLAUDE.md` = 49 lines. Pathspec hygiene clean: guard+test, follow-ups, doc, board.

**Non-blocking, carried (R5 — considered, not blocking, with the reason):**
- **The discriminator has a residual on its other side, and the header names only one of the two.**
  A slug split *before* a hyphen — `` `cc-import-silent` / `-drop-missing-targt` `` across the wrap —
  is whitespace-then-hyphen, so it is exempted un-normalised and **passes silently** (verified;
  the after-the-hyphen twin still FAILs). Narrow and compound (it needs a manual split on the
  unnatural side *and* a typo, and it renders visibly wrong as `silent -drop`), and it is strictly
  smaller than the false-positive hole it replaced — but it is a *silent* miss where the residual
  the header does name is a loud one. Give it the same treatment `codex-cli` got: one sentence in
  the header and a fixture. Not blocking: the trade is correct in direction, and the assumption it
  rests on ("a wrap breaks after a hyphen") is stated and true of the one real instance in the corpus.
- **The FATAL diagnostic misattributes the cause it will most often fire on.** It says *"one of them
  is not valid JSON"*, but the reachable case I reported has both files valid — the failure is a
  type collision inside `fill_absent_leaves` (`worktree` set to a string). The operative half
  ("NOTHING was written… fix and re-run") is correct and actionable; the cause line will send a
  reader to look for a syntax error that is not there. One clause fixes it.
- **Both dated notes on the probe record are re-run-fragile, and nothing says so.**
  `runner_write_record` writes `> "$out"` with no preamble preservation, and the hand-written
  preamble is lines 2–125, above the `## Summary` the renderer emits first — so a re-run silently
  destroys it. Item 8's note is self-healing (a re-run regenerates the `claim:` lines from the
  already-corrected `CLAIM=` strings, which is what the note asks for), but **item 7's C12
  correction is not** — it corrects analysis prose no script re-emits. Pre-existing format hazard,
  surfaced rather than caused by this task, and the alternative (hand-editing generated lines) is
  worse. Worth its own card: render below a `<!-- GENERATED -->` marker the renderer preserves above.
- **Two survey-count notes, one of them against my own round 1.** The Outcome's "10 distinct spans,
  32 occurrences" is scoped to the *round-1 rule* (it includes `codex -v` and `per-area-mirror`,
  both now exempted); under the shipped rule I count **10 distinct / 26 occurrences** still
  failing, plus 7 `per-area-mirror` exempted — the distinct figure agrees, the occurrence figure is
  a scoping difference, not an error. And correcting my own round-1 report (R3 cuts both ways): the
  `codex--version` / `grok--help` / `grok--agent-profile` / `grok--trust--version` hits in that
  survey live **only in task docs quoting them**, including my own review block — not in natural
  prose. Round 1's finding stood on the live injection, which is what I reproduced; the survey
  overstated the corpus evidence beside it.

**Not verified.** I did not run the CI workflow (read only). No probe was re-run, so the record's
generated `claim:` lines still carry the old wording by design and the corrected `CLAIM=` strings
are unexecuted. Mutation testing covered `check-playbook-citations.sh` (3 mutants) and
`check-hook-chunk-registration.sh` (2), not the other guards this task touched. I did not exercise
hook delivery, `context-monitor.sh`, or a real consumer install. The repo-wide span survey covers
`.md` files only. The `runner_write_record` overwrite is read from the source, not observed by
re-running a probe suite.
