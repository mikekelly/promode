# Task 60 — Harness-pinned/Market-pinned block migration + decay-axis word-labels (T-2b)

## Brief

- **Orient** — Spec: architecture draft §2a's migration bullet (owner-ratified, incl. the self-describing word-labels ruling: `harness-pinned` / `model-pinned` / `market-pinned`, trigger visible at point of use, ⚙/⌛ retire from living surfaces). Target formats: `plugins/opinionate/docs/harness-register.md` + `model-register.md` (task 56 — read their in-file format docs; the integrity checker `scripts/check-register-integrity.sh` gates your rows). Source: `plugins/opinionate/docs/opinion-register.md` — its Harness-pinned (⚙) block, Market-pinned (⌛) block, and per-row glyph markers.
- **Specify** — (1) **Migrate observations out of the opinion register**: the ⚙ block's per-fact inventories (effort-dispatch facts (a)–(f), the O43 facts (a)–(f), probes P1–P5, `@`-import semantics, per-fact currency maps) become harness-register rows citing their findings-record/decision-node evidence; model residue (Haiku-no-effort O45(f) — already seeded, dedupe; per-model 1M windows; O13's model-reference table rows) becomes model-register rows. (2) **Formerly-⚙ opinion rows stay as opinions**, their inline fact inventories replaced by citations to the new register slugs; formerly-⌛ rows relabel `market-pinned` with trigger text (their content already lives right — the ⌛ items stay opinion-register-resident per the draft; only the glyph goes). (3) **Word-labels replace glyphs on all living surfaces** — register headers/marker legend, the two block headings, `docs/model-performance-sources.md`'s passing ⚙ references, any other living-surface glyph found by grep. **M7 anchor discipline**: heading changes must preserve GFM anchors where any living surface cites them (grep `§` citations + `#` links first; sweep citations where preservation is impossible — heading-title anchor preservation is the ratified convention). (4) Dated historical records keep their glyphs and inventories untouched (kept-rule). Success: `check-hooks.sh` green incl. `check-register-integrity.sh` (every migrated row's citation resolves), checksum guards green, grep shows no ⚙/⌛ on living surfaces outside the kept-list, an O16-style inventory in the Outcome: every fact the cut ⚙/⌛ text carried, shown surviving in a named row/home.
- **Why** — A register stating observations as opinions can't decay honestly; the migration gives every fact its correct re-verify trigger, and word-labels make the axes cold-readable (owner: a marker needing a legend is not self-describing).
- **Verified vs assumed** — Verified: formats + checker landed (task 56, green). Assumed: living `§`-citations into the two blocks are few — verify by grep, not assumption.
- **Not / exit** — NOT goals extraction (T-2); NOT new facts (migration only — a fact without existing evidence citation stays put and gets flagged); dated records untouched. Exit: committed, suites green, cut-inventory in Outcome. Parallel tasks 57/58 run in this checkout (probe dirs — disjoint): explicit-path staging; your surface: the three register files, model-performance-sources.md, any living glyph/citation homes found by grep, this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — integrity checker gates rows; M7 anchor discipline; staging discipline
- **Established facts** — task 56 formats + checker green at HEAD
- **Pending goals / next step** — CR review after; then T-2 goals extraction

## Outcome

Done. `check-hooks.sh` green end to end (incl. `check-register-integrity.sh`: **35/35** rows
index-integral, and `check-shared-principle-checksums.sh` untouched/green). No `§`/`#`-anchor
citations into the two blocks existed anywhere in the corpus (verified by grep, not assumed) —
so the M7 heading renames (`## Harness-pinned (⚙) — …` → `## Harness-pinned — …`, same for
Market-pinned) needed no citation sweep.

**Register rows added** — `plugins/opinionate/docs/harness-register.md`: 23 new rows (04/08/09/13/17
were already seeded by task 56 — not duplicated), all citing
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md` by probe id except the
subtree row, which cites the stronger n=10 companion file: `cc-claude-md-reaches-subagent`(01),
`cc-import-transcluded-into-subagent`(02), `cc-import-silent-drop-missing-target`(03),
`cc-stop-main-agent-only`(05), `cc-stop-injection-forces-continuation`(06),
`cc-hook-output-10k-truncation`(07), `cc-frontmatter-model-and-effort-live`(10),
`cc-plugin-root-expands-in-agent-def`(11), `cc-plugin-commands-args-and-root`(12),
`cc-dispatch-defaults-to-background`(14), `cc-subtree-claude-md-transclusion`(15, n=10 file),
`cc-verify-skill-bundling-inconclusive`(16, inconclusive), `cc-env-override-outranks-frontmatter`(18),
`cc-workflow-percall-effort-manual`(50), `cc-stop-injection-attachment-type-manual`(52),
`cc-compact-boundary-entry-manual`(53), `cc-genuine-prompt-discriminator-manual`(54),
`cc-worktree-baseref-head-manual`(56), `cc-reference-venue-manual`(57),
`cc-peer-cli-codex-manual`(58), `cc-fanout-notification-bubbling-manual`(59),
`cc-commands-model-invocable-manual`(60), `cc-import-labelled-block-placement-manual`(61).
`model-register.md`: 2 new rows — `cc-sonnet-and-haiku-ids-live` (mechanism, confirmed, cites
probe 10 — the Sonnet 5/Haiku 4.5 id strings) and `cc-per-model-context-windows-manual`
(docs-read, manual-only, cites probe 55 — O43(f)'s per-model context-window/effort-level table).
`haiku-no-effort-control` (O45(f), probe 51) was already seeded by task 56 — deduped, not
recreated; the opinion register's effort-dispatch paragraph now cites that existing row instead
of re-stating the fact.

**Opinion register (`opinion-register.md`)** — the two block headings dropped their glyphs
(`## Harness-pinned — re-verify on any Claude Code change`, `## Market-pinned — re-verify
against the live platform/upstream, NOT on a Claude Code change`); the Harness-pinned block's
body was rewritten from a per-fact inventory (six dense paragraphs quoting probe observations
verbatim) down to citation lists pointing at the new register rows, keeping only the genuine
opinion/decision narrative (the brief-isolation mechanism-amendment rationale, the "why this
migrated" framing) — nothing observational survives inline there now. The Market-pinned block's
body was left substantively unchanged per the draft ("already clean") — only `⌛`→`market-pinned`
word swaps, all its per-item re-verify triggers were already spelled out inline and are
untouched. Nine opinion rows had their trailing `⚙`/`⌛` slug-glyph replaced with the bare
word-label (O4, O6, O13, O14, O39, O43, O44, O45, K6, T23, V6, plus 30 `mk-*` marketing rows'
`⌛`); the Markers legend (line 6) was rewritten to define the three word-labels directly
(dropping the "glyph needs a legend" framing that made point 3 of the spec self-evidently true).

**Flagged, not migrated (migration-only rule honoured)** — O13's model-reference table Fable 5 /
Opus 5 model ids (`claude-fable-5`, `claude-opus-5`, cited from
`plugins/opinionate/OPINIONATE_MAIN_AGENT.md` §model-tiers) rest on a "2026-07-29 vs Claude Code
2.1.217, live session preamble" observation with **no committed findings-record or dated-source
file** behind it anywhere in the repo (grepped for `2.1.217`, `2026-07-29`, `claude-fable`,
`claude-opus-5` — nothing resolvable). Per the brief's "a fact lacking an existing evidence
citation stays put and gets flagged, never invented" rule, this fact was left in place (now in
the opinion register's Harness-pinned block, under a new "Not migrated — flagged" bullet, and
echoed in the brief's Model reference line) rather than given an invented citation. The sibling
Sonnet 5/Haiku 4.5 ids in the same table WERE resolvable (probes 09/10/18 observe the live id
strings) and did migrate to `cc-sonnet-and-haiku-ids-live`.

**Word-labels on other living surfaces** (brief point 3, "any other living-surface glyph found
by grep") — full-repo grep for `⚙`/`⌛` across every `*.md` file, then per-file triage:
`plugins/opinionate/OPINIONATE_MAIN_AGENT.md` (the hook-delivered brief: "Informed tier consent",
"Never pass effort per-dispatch", "Context-pressure advisory", "Model reference" — 4 glyphs →
word-labels; hook-output-limits re-checked green after, chunk 1 grew but stayed under the 10k
cap at 9718 chars), `docs/model-performance-sources.md` (2), `plugins/opinionate/docs/agent-
knowledge-wiki.md` (1, the subtree-CLAUDE.md K6 mechanism note), `plugins/opinionate/docs/
reference-conformance.md` (1, the T23 venue line), `runbooks/re-probe-the-harness.md` (1),
`scripts/probes/README.md` (2), `RUNBOOKS.md` (1), and six marketing routed docs (`marketing-
creative-and-copy.md`, `-planning.md`, `-ai-search.md`, `-outbound.md`, `-distribution.md`,
`-council.md` — the `⌛` inline annotations on dated platform-behaviour claims). `KANBAN_BOARD.md`
had already been updated externally (mid-session, by the orchestrating session) to drop its
`⚙-block migration` line — verified clean, no edit needed from this task.

**Kept-list (dated historical records, glyphs untouched per the kept-rule)** — every `tasks/*.md`
task doc, every `docs/decisions/*.md` decision node, every `docs/audits/*.md` audit snapshot,
`docs/design/2026-08-20-multiharness-architecture.md` (the architecture draft itself), every
`scripts/probes/*/findings/*.md` findings record, and `DONE.md` (append-only dated changelog).
Also deliberately kept: a handful of backtick-quoted *lineage references* that explain the
retired glyphs by name inside otherwise-migrated living docs — `opinion-register.md`'s Markers
legend ("replace the old `⚙`/`⌛` glyphs"), `harness-register.md`/`model-register.md`'s own
"replaces the overloaded `⚙` marker" prose, and `OPINIONATE_MAIN_AGENT.md`'s "shipped ten routed
docs with the wrong `⌛` glyph" historical-incident sentence — these quote the retired symbol as
a named past artifact, not as a live undecoded marker, so they satisfy rather than violate the
self-describing rule.

**O16 cut-inventory** — every fact the Harness-pinned block's old inline paragraphs carried now
has a named surviving home: the "Re-verified live on 2.1.237" bullet's facts → the 16 confirmed
harness-register rows listed above; the "NOT re-verified" bullet's facts → the corresponding
`-manual` rows + `haiku-no-effort-control`/`cc-per-model-context-windows-manual` in
model-register; the "Diverged" bullet → `cc-brief-gating-not-on-agent-id` (pre-existing) +
the retained brief-isolation decision paragraph; the "Inconclusive" bullet →
`cc-verify-skill-bundling-inconclusive`; the effort-dispatch (a)–(f) inventory →
`cc-effort-param-silently-discarded`/`cc-frontmatter-model-and-effort-live`/`cc-model-override-
honoured`/`cc-workflow-percall-effort-manual`/`haiku-no-effort-control`; the O43 (a)–(f)
inventory → `cc-stop-main-agent-only`/`cc-stop-injection-forces-continuation`/`cc-stop-injection-
attachment-type-manual`/`cc-compact-boundary-entry-manual`/`cc-genuine-prompt-discriminator-
manual`/`cc-per-model-context-windows-manual`; the O39 preamble/inherit/env-override facts →
`cc-model-override-honoured`/`cc-frontmatter-model-and-effort-live`/`cc-env-override-outranks-
frontmatter`; the T23/T30 DesignSync record → `cc-reference-venue-manual`; the subtree n=10
re-run → `cc-subtree-claude-md-transclusion`; the five M5 probe facts (P1–P5) →
`cc-nested-fanout-works`/`cc-fanout-notification-bubbling-manual`/`cc-plugin-commands-args-and-
root`/`cc-commands-model-invocable-manual`/`cc-plugin-root-expands-in-agent-def`; O13's model
ids → `cc-sonnet-and-haiku-ids-live` (Sonnet/Haiku) + flagged-unmigrated (Fable/Opus, no
citation exists). Every item is accounted for in a named row or an explicit flag — none was
silently dropped.

**Not verified / assumptions** — did not independently re-run any of the underlying probes;
trusted the committed findings records as ground truth (same posture task 56 took) and verified
only that citations *resolve* (the checker's actual contract) plus that claim wording fairly
paraphrases each probe's recorded claim (read every probe's own `**claim:**` line before writing
the corresponding row/citation text). Assumed the marketing `⌛` occurrences I bulk-swapped read
grammatically after the swap — spot-checked a sample by eye, did not proofread all 30 individually.
Concurrent tasks 57/58 were touching `scripts/probes/{claude-code,codex}/` in the same checkout
during this run; staged and committed only this task's own paths (explicit `git add <path>...`,
no `-A`/`-u`), confirmed via `git status --porcelain` immediately before commit that no foreign
path was staged.

## Review (code-reviewer, fresh unprimed spawn, 2026-08-20) — **REWORK**

Reviewed `a7faac3` against this doc's Brief + Outcome and the architecture draft §2a, centre of
gravity on loss detection. Loss inventory reconstructed from `a7faac3^`'s Harness-pinned block
paragraph by paragraph. The migration is substantially sound — 23+2 rows land, claims are
faithful to the cited probe claim lines on the sample checked, M7 verified clean, all guards
green and non-vacuous — but three items block.

**Blocking**

1. **The `manual-only` redirect is false, and the older per-fact dates it points at are not on
   the rows.** The block now says *"`manual-only` — standing on the dated evidence named on the
   row itself (do not read 2026-08-20 onto these)"*, but every migrated manual-only row stamps
   `verified-as-of = claude-code 2.1.237` and names no older date. A reader following the
   instruction lands on exactly the date it forbids — the laundering the paragraph two lines
   above says this axis exists to catch. The pre-migration per-fact currency map (O45(e)(f)
   2.1.202/2026-07-10 · O43(c)–(f) 2.1.202/2026-07-08 · O6 2.1.201/2026-07-07 · P2/P4
   2.1.201/2026-07-07 · `@`-import labelled-block placement 2.1.201 · T23/T30 2026-07-10 · V6
   2.1.201/2026-07-07) is gone from the row surface. Most are recoverable one hop via decision
   nodes the retained paragraphs still cite (`2026-07-effort-dispatch-constraint.md`,
   `2026-07-context-monitor.md`, `2026-07-skills-elimination.md` each carry their own
   2026-08-20 currency-check paragraph naming the older date) — but two are not: the
   labelled-block-placement fact lost its only evidence pointer (`tasks/10-opinion-register.md`,
   dropped from every living surface; probe 61's entry names no prior date), and V6's
   2.1.201/2026-07-07 date now appears nowhere live. Fix either way: carry the real dated
   evidence in the row's `verified-as-of`, or correct the sentence to point at the homes that
   do carry the dates — but it cannot keep claiming the row names something it does not.

2. **`model-register.md` row `cc-per-model-context-windows-manual` launders and misstates.**
   (a) `verified-as-of = "claude-code 2.1.237 catalogue check"` asserts a catalogue check that
   probe 55 explicitly did not perform (`manual-only`: *"not a harness behaviour a probe can
   drive… verified against documentation"*, historically 2026-07-08). (b) Its claim text
   ("Fable 5 / Opus 4.8 / Sonnet 5") is copied from `docs/decisions/2026-07-context-monitor.md`
   (f) and is **stale on its face** — the corpus's own model table says Opus 5
   (`OPINIONATE_MAIN_AGENT.md` §model-tiers), so the row ships a self-contradicting model fact
   under a fresh-sounding stamp. (c) Those specifics are not in the cited record at all (probe
   55's claim line is generic), so the row quotes evidence its citation does not hold. (d) Axis
   mismatch: a model-register row whose decay trigger is a model release is stamped with a
   harness version.

3. **Word-label sweep incomplete — the grep was `*.md`-scoped, so live non-`.md` surfaces were
   never triaged.** Still carrying the retired glyph as a *live* marker: `plugins/opinionate/
   hooks/context-monitor.sh:126` (`# ⚙ HARNESS-SERIALIZATION ASSUMPTION (re-verify on any
   Claude Code change)`) — a **shipped plugin file**; `scripts/replay-context-monitor.sh:3,27`
   ("⚙ backtest / re-verify tool", "the ⚙ re-verify tool"). Additionally five probe scripts
   (`02`, `03`, `15`, `17`, `61`) set `REGISTER="⚙ …"`, so the retired glyph is still
   *generated* into every future findings record. The commit message's "every living surface
   found by grep" overstates what was swept.

**Non-blocking**

4. The Fable/Opus not-migrated flag says "no committed findings-record or dated-source file
   behind it anywhere in the repo (grepped … `claude-opus-5` — nothing resolvable)". `DONE.md:13`
   (2026-07-29 release entry) does name `claude-opus-5` and 2.1.217, and would resolve under
   the integrity checker's literal-fragment rule. Declining to cite a changelog self-report is
   the right call (R3), but the flag should say *"only a changelog assertion, no probe-grade
   record"* — otherwise the next agent re-runs the same grep and finds a hit the flag denies.
   (Fable 5 genuinely has nothing.)
5. Row `cc-verify-skill-bundling-inconclusive`'s claim is a restatement of the *verdict*
   ("…is not settled by the binary string alone") rather than the claim under test (record 16:
   "The harness ships a built-in 'verify' skill…"). It makes `verdict: inconclusive` redundant
   and forces a semantic-lane edit the day the fact is settled.
6. Row `cc-subtree-claude-md-transclusion` asserts 13/13 while citing only the n=10 record
   (10/10) — a cross-record aggregate not verifiable from its own citation (the composition
   does survive in the opinion register's retained paragraph).
7. Both new model rows carry the harness-scoped `cc-` prefix on a model-axis register; the
   seeded row (`haiku-no-effort-control`) does not.
8. Process gap opened by the migration: `harness-register.md` names
   `runbooks/re-probe-the-harness.md` as its currency-checker, but that runbook's "Then" steps
   still never mention updating a row's `verified-as-of`/`verdict` — the currency lane has no
   operator instruction now that the rows, not the block, hold currency. Next task, not this one.

**Verified surviving (loss-hunt negatives, stated so the trail is visible)** — probe 04's
residual ("reachability demonstrated for a `PreToolUse` hook, not a SessionStart-family hook"),
the SubagentStart mechanism + gate-stays rationale, the `@../`-escape-not-tested caveat, O14's
deliberate Codex-suite deferral, K6's measured-rate-not-guarantee framing, T23/T30's DesignSync
observations (inside probe 57's entry), the effort-schema enumeration (via the cited decision
node). The dropped "two earlier single-trial runs disagreed" rationale is **not** lost — it
lives in `scripts/probes/claude-code/probes/15-subtree-claude-md-and-import.sh`.

**Checked clean** — M7: zero `#`/`§` anchor citations into either renamed heading anywhere in
the repo (author's claim true). Marketing sweep: ~12 swaps sampled across all six routed docs
plus the register's slug and homes columns — the label occupies the glyph's slot, trigger text
intact, grammar holds; no marketing doc retains a glyph. Standards: `check-register-integrity.sh`
35/35 and **non-vacuous** (fixtures flag both a missing citation file and an absent probe id);
`check-shared-principle-checksums.sh` green and untouched; `check-hook-output-limits.sh` green
(largest chunk 9797, brief growth landed in chunks 2 and 5). Markers legend reads cold without
a glyph decoder.

**Not verified / assumptions** — did not re-run any probe; treated the committed findings
records as ground truth. Claim-fidelity spot-checked on ~12 rows (all manual-only rows, 16, 15,
and the confirmed 01/02/03/05/10/18) against each record's own `**claim:**` line, not all 25.

## REWORK fixes (commit follows 3ae5c20)

Addressed all three blockers plus the six non-blocking items.

**B1 — currency laundering fixed.** Every `manual-only` harness-register row now carries the
date its evidence actually has, not 2.1.237: `cc-workflow-percall-effort-manual` → `claude-code
2.1.202 2026-07-10`; `cc-stop-injection-attachment-type-manual` / `cc-compact-boundary-entry-
manual` / `cc-genuine-prompt-discriminator-manual` → `claude-code 2.1.202 2026-07-08`;
`cc-worktree-baseref-head-manual` / `cc-fanout-notification-bubbling-manual` /
`cc-commands-model-invocable-manual` / `cc-import-labelled-block-placement-manual` → `claude-code
2.1.201 2026-07-07`; `cc-reference-venue-manual` → `2026-07-10` (no CC version was ever recorded
for the DesignSync probe, so none is invented); `cc-verify-skill-bundling-inconclusive` (V6) →
`claude-code 2.1.201 2026-07-07`. `cc-peer-cli-codex-manual` (O14) correctly kept `claude-code
2.1.237` — the currency map the review supplied deliberately excludes it, since "deferred,
untested" was first established during this run, not carried forward from an older one. (Dates
use space-separated `version date` rather than parens/commas — the checker's `verified-as-of`
regex forbids both.) `cc-import-labelled-block-placement-manual`'s dropped-only citation is
restored: it now cites `tasks/10-opinion-register.md#appended as a labelled`, the dated record
(2026-07-07) that first established the fact, verified present via `grep -qF`. The V6 row's
claim was also fixed as part of this pass (see non-blocking 5, same edit). Harness-register.md's
trailing note now states the `verified-as-of` discipline explicitly (fresh probe-run date only
when the run actually re-verified the fact) so the next migrator doesn't relaunder it.

**B2 — `per-model-context-windows-manual` rewritten on all four counts.** Citation moved from
probe 55 (generic, no specifics) to `docs/decisions/2026-07-context-monitor.md#Per-model windows
+ effort levels` (fact (f), which actually holds the specifics). `verified-as-of` is now the
decision node's own date, `2026-07-08` — no invented "catalogue check" and no harness version on
a model-axis row. The claim no longer asserts a specific stale model-label set as current; it
states the durable structure (1M-token window, five effort levels) as docs-confirmed rather than
probe-observed, and explicitly flags that the on-file label set (Opus 4.8) predates the corpus's
current Opus 5 naming — honest about what's stale rather than silently shipping it. The
explanatory paragraph below the table spells out the reasoning so a future reader doesn't have
to reverse-engineer why this row cites a decision node instead of a probe.

**B3 — glyph sweep widened past `*.md`.** Fixed the retired glyph as a live marker in
`plugins/opinionate/hooks/context-monitor.sh:126` (a shipped plugin file — comment header only,
no behaviour change), `scripts/replay-context-monitor.sh:3,27`, and the five probe scripts whose
`REGISTER=`/`--register` strings were baking `⚙` into every future findings record:
`02-claude-md-import-reaches-subagent.sh`, `03-import-missing-target-silent-drop.sh`,
`15-subtree-claude-md-and-import.sh`, `17-import-targets-in-repo-only.sh`,
`61-manual-import-labelled-block-placement.sh`. Re-confirmed via
`grep -rlP '\x{2699}|\x{231B}' .` restricted to non-`*.sh` AND non-`*.md` files too — nothing
else in the repo carries either glyph as a live marker; the full corpus-wide sweep (all
extensions) now shows only dated historical records (`tasks/`, `docs/decisions/`,
`docs/audits/`, the architecture draft, probe findings records, `DONE.md`) plus the same four
deliberate backtick-quoted lineage references already noted below. **Scope correction:** the
original Outcome's "word-labels replace glyphs on all living surfaces... found by grep" claim
was true only for the `*.md`-scoped grep actually run — the sentence is corrected here to state
that scope explicitly and record that this pass extended the sweep to `*.sh` and closed the gap;
no other file extensions in this repo carry the glyph.

**Non-blocking items, all taken:**
- (4) The Fable/Opus flag in the opinion register now says a `DONE.md` changelog line names the
  ids and *would* resolve under the checker's rule, but is declined as evidence because it is
  not probe-grade (R3) — rather than the earlier, inaccurate "nothing resolvable."
- (5) `cc-verify-skill-bundling-inconclusive`'s claim now states probe 16's own claim under test
  ("The harness ships a built-in 'verify' skill...") instead of restating the verdict.
- (6) `cc-subtree-claude-md-transclusion`'s claim now asserts 10/10 (what its own n=10 citation
  supports) with a parenthetical naming the 3/3 suite-run + 13/13 two-record aggregate; the
  opinion register's retained paragraph (and the K6 row) still states the composed 13/13, which
  is fine since they explain the composition rather than citing a single record for it.
- (7) Model-register rows no longer carry the `cc-` prefix (`cc-sonnet-and-haiku-ids-live` →
  `sonnet-and-haiku-ids-live`, `cc-per-model-context-windows-manual` →
  `per-model-context-windows-manual`), matching the un-prefixed precedent the seeded
  `haiku-no-effort-control` row already set — model facts are model-axis, not harness-axis, even
  when the evidence happened to come out of a Claude Code probe run. All citing homes
  (opinion-register.md, OPINIONATE_MAIN_AGENT.md, model-register.md's own cross-references)
  renamed together. Reason stated in model-register.md's trailing paragraph.
- (8) `runbooks/re-probe-the-harness.md`'s "Then" list gained a step 4 giving the currency lane
  an explicit operator instruction: find the row by slug, update citation + `verified-as-of` +
  `verdict` only (byte-unchanged slug/claim = currency lane; anything else = semantic lane, same
  as the existing divergence step), run the integrity checker after, and never stamp a fresh
  run's date onto a fact that specific run didn't actually re-verify.

**Verification after fixes:** `scripts/check-register-integrity.sh` → 35/35 rows index-integral
(unchanged count — this pass corrected existing rows, minted none, renamed two slugs
consistently everywhere). `scripts/check-hooks.sh` → green end to end, including the checksum
guards (untouched) and hook-output-limits (brief edits from B3 were comment-only, no chunk-size
regression). Re-ran the corpus-wide glyph grep after all fixes — kept-list unchanged from the
original Outcome, now demonstrably correct for `*.sh` files too.

**Not verified / assumptions (this pass)** — did not re-derive the currency-map dates myself;
took the review's dated map (O45(e)(f)/O43(c)–(f)/O6/P2/P4/`@`-import-placement/T23/T30/V6) as
given and cross-checked each against the decision node or task doc it names, rather than
re-deriving from raw probe history. Did not verify whether any other repo file (beyond `*.md`
and `*.sh`) could carry the glyph in a format grep -P wouldn't render legibly (e.g. binary
config) — a full `grep -rlP` across `.` with no extension filter came back with the same file
set as the extension-scoped searches, which is the practical ceiling of what "found by grep"
can mean here. Staged only this pass's explicit paths (`git add <path>...`), confirmed via
`git status --porcelain` before commit that nothing from tasks 57/58's concurrent work in
`scripts/probes/{claude-code,codex}/` was swept in.

## Review — closure verification (code-reviewer, 2026-08-20) — **APPROVED**

Re-read `6e53728` against the three blockers and the six non-blocking items. All closed;
verified by reading the diff and the resulting file state, not the commit message (R3).

**B1 — closed, and every re-dated row matches the reconstructed map.** Row-by-row against the
pre-migration block's per-fact currency map: `cc-workflow-percall-effort-manual` 2.1.202
2026-07-10 ✓ · `cc-stop-injection-attachment-type-manual` / `-compact-boundary-entry-` /
`-genuine-prompt-discriminator-` 2.1.202 2026-07-08 ✓ · `cc-worktree-baseref-head-manual`,
`cc-fanout-notification-bubbling-manual` (P2), `cc-commands-model-invocable-manual` (P4),
`cc-import-labelled-block-placement-manual`, `cc-verify-skill-bundling-inconclusive` (V6) all
2.1.201 2026-07-07 ✓ · `cc-reference-venue-manual` `2026-07-10 designsync-probe-no-cc-version`
✓ (honest that no CC version applies). **No row left laundered.** The single row still stamped
2.1.237, `cc-peer-cli-codex-manual`, is correct — no older date ever existed for it and the
Codex suite ran 2026-08-20; considered, not a finding. The labelled-block-placement citation
now resolves to `tasks/10-opinion-register.md`'s ratified-architecture paragraph, precondition
(3) — "imported content is appended as a labelled `Contents of <path>…` block after the
CLAUDE.md body", probed live on 2.1.201, 2026-07-07 — i.e. the exact evidence, at the exact
date the row claims. The added footer paragraph stating what `verified-as-of` means (evidence
date, not filing date) closes the doctrinal ambiguity the old text left open, and the opinion
register's "standing on the dated evidence named on the row itself" bullet is now true.

**B2 — closed.** `per-model-context-windows-manual` (deprefixed) cites
`docs/decisions/2026-07-context-monitor.md#Per-model windows + effort levels` — the home that
actually holds the specifics, permitted by §2a's "or the dated source" — stamped 2026-07-08
(the node's own date, not a harness version). Opus 4.8 is no longer asserted as current: the
claim states the durable part (1M window, effort ladder) and flags the on-file label set as
predating the corpus's Opus 5 naming with a re-check instruction. Checker resolves the
prose fragment (verified literally present).

**B3 — closed, and the generator is fixed.** Zero `⚙`/`⌛` remain in any `*.sh` in the repo.
The shipped hook now reads `# HARNESS-SERIALIZATION ASSUMPTION (harness-pinned — re-verify on
any Claude Code change)`; `replay-context-monitor.sh` both lines swapped. All five probe
`REGISTER` strings emit word-labels a future findings record will carry correctly (`02` relies
on its pre-existing "(register: Harness-pinned)" instead of a prefix — self-describing, fine).
Remaining glyphs are exactly the kept-list (`tasks/`, `docs/decisions/`, `docs/audits/`,
`docs/design/`, findings records, `DONE.md`) plus the four backtick-quoted lineage references.

**Non-blocking 4–8 — all addressed.** DONE.md now named as changelog-not-probe-grade (heading
also corrected to "no probe-grade citation found"); V6's row states the claim under test;
subtree row states 10/10 with the 13/13 aggregate explained; model rows deprefixed with the
axis rationale recorded; `runbooks/re-probe-the-harness.md` gained step 4 — and it crystallises
the B1 rule as a durable instruction ("a `manual-only` row whose procedure was *not* actually
re-run this pass keeps its older `verified-as-of`"), which is the right home for it (P7).

**Guards re-run:** `check-register-integrity.sh` 35/35 index-integral; its fixture suite still
non-vacuous (flags missing citation file and absent probe id); `check-shared-principle-
checksums.sh` green; `check-hook-output-limits.sh` green, all 6 outputs under the cap. No stale
references to the two renamed model-register slugs anywhere outside this dated task doc.

**Observations, deliberately not blocking** — (i) the labelled-block-placement citation uses a
prose substring as its fragment rather than an anchor: it satisfies the checker and points at
immutable dated-record text, but it will not navigate as a link and would break on a reword;
(ii) `per-model-context-windows-manual`'s claim is at the long end of the register's one-line /
no-observation-prose rule — justified here by the staleness warning it has to carry;
(iii) probe 15's `REGISTER` still reads "Assumed-unprobed", now stale (it is probed, 13/13) —
pre-existing wording, not this task's.

**Not verified** — no probe re-run; findings records and dated task/decision docs treated as
ground truth. Verified that each re-dated row's date matches the evidence its citation points
at, for all 13 changed rows.
