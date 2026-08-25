# Task 95 — Consumer-safe inlining: copied docs must resolve in the consumer's tree

## Brief
- **Orient** — the field audit's opinionate-side findings: `docs/audits/2026-08-24-overlay-mono-first-field-audit.md` (copied docs carry relative links and 37 citations to upstream-only nodes that cannot resolve in a consumer — a class hash-matching structurally cannot see); the install machinery: `INSTALL.md`, `scripts/inline-methodology.sh`, `.claude/README.md`, `docs/opinionate/alignment-node.md`; the staged consumer tree for real examples: /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/overlay-mono-opinionate (READ-ONLY there).
- **Specify** — make the delivered copies consumer-resolvable, TDD: (1) enumerate the link/citation classes in the delivered set (methodology docs, defs, brief chunks, register) that reference paths existing only in the opinionate repo; (2) decide per class: rewrite to an upstream URL-or-pinned-SHA citation, carry the cited node into the delivered set, or annotate as upstream-only — judgement, recorded in the task doc; (3) implement in the inline/install machinery so a consumer install produces resolvable copies, with a failing test first (a fixture consumer tree; assert no delivered file cites a path absent from the delivered set unless annotated); (4) the check crystallising this must be able to fail on the real defect (T2: plant one of the 37 real cases).
- **Why** — F3 (the consumer repo must be self-describing; a link is not a load) and the audit's finding that hash-matching cannot see this class. First field audit, first fix on our side.
- **Verified vs assumed** — *Verified:* the audit's finding + the 37-citation count (re-derive, don't trust). *Assumed:* class disposition is yours to propose.
- **Not / exit** — no edits in any overlay-mono tree; no register content changes; pathspec commits; re-inline + manifest; guard suite green; Outcome with the per-class disposition + count re-derivation.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — read-only on overlay-mono (honoured; no write, no git op) · **Established facts** — audit finding 2026-08-24, count re-derived both ways (below) · **Pending goals / next step** — DONE; task 96 (reconcile) is unblocked and will pick up the new banner format on its re-inline

## Outcome

**Done 2026-08-25** — commit `8fb8897`.

### Count re-derivation (verified, not trusted)

The audit's "37 backtick citations to 12 upstream-only `docs/decisions|design/…` nodes"
**reproduces exactly** against the staged consumer tree using its own pattern: 37 refs, 12
distinct nodes. The same pattern at upstream HEAD gives 45 / 15 (the pin is 249 commits behind).

Widening to the real class — fence-aware extraction of markdown-link targets *and* backticked
path tokens across the whole delivered set, resolved against the delivered set and the whole
upstream file list rather than one `docs/` prefix — gives **104 unresolvable citations in 11 of
the 46 delivered files**, 71 of them in the copied opinion register alone, and the audit's 3
hard-broken relative links are 3 of those 104. The audit's narrower pattern was a floor, not the
class.

Classes 1–5 below sum to exactly those 104 (56 + 12 + 23 + 10 + 3); class 6 is one citation drawn
from class 3, dispositioned differently, not an additional one. Counted at HEAD before the fix;
re-counted after, the guard reports 0 across all 46 delivered files.

*(**Corrected 2026-08-25 — review blocker B1.** This section first said **106 across 12 files**,
class 1 = 58. Re-measured with the shipped guard against the pre-fix tree (`8fb8897^`) under both
the pre-fix and the HEAD upstream file lists: **104 / 11 either way**, class 1 = 56, classes 2–5
unchanged. The wrong number came from the ad-hoc classifier used while the class was still being
scoped — it counted seven `.claude/settings.json` hits as upstream-only, and the file count
inherited a twelfth file whose only hits were those — and the total was then reached by arithmetic
rather than re-measured once the guard existed to settle it. That is `P1` clause (i) exactly, in a
task doc whose previous commit `f690f9e` was itself a `P1`(i) correction; the shape is recorded in
the decision node, not just the number, because the recurrence is the more useful finding. The
landing commit `8fb8897` carries 106 and is immutable — the node is the correction's home.)*

### Per-class disposition

| # | Class | Count | Disposition | Why |
|---|---|---|---|---|
| 1 | Backtick citations to upstream rationale nodes (`docs/decisions|design|audits|research/`, `docs/model-performance-sources.md`, `docs/opinionate/alignment-node.md`) | 56 | **Annotate at the banner** — the C8 stamp names the upstream origin; the bare path resolves as `<origin>/blob/<sha>/<path>` | Provenance, not a read-directive. One machine-written line per file beats ~7KB of URL boilerplate through the corpus's densest prose (F9, M8), and it is *loaded* with the file rather than linked from it (K6) |
| 2 | `goals/GOALS.md` | 12 | same as 1 | same |
| 3 | Upstream dev-loop machinery + task docs (`scripts/`, `scripts/probes/`, `runbooks/`, `tasks/`) | 23 | same as 1 | A consumer must *not* run these; naming them as upstream is the correct outcome |
| 4 | `methodology/…` — the fork surface | 10 | same as 1 | The cited node has a delivered counterpart, but the *fork surface* genuinely is upstream's `methodology/` tree; the banner points at the fork, a baked URL would not |
| 5 | Hard-broken relative links `../../../docs/…` (`main-agent-delivery.md:5,7,54`) | 3 | **Rewrite to backticked node names**, covered by class 1 | A rendered link that 404s is the actively-misleading form the banner cannot rescue; the other ~100 provenance refs are already written this way |
| 6 | The **brief's** citations | 1 (already counted in class 3) | **Rewrite to an absolute upstream URL** | The delivery hook strips HTML comments, so the brief is the one delivered file whose banner never reaches its reader — no rule-3 rescue |
| 7+8 | **Not flagged, by design**: consumer-owned prescriptive paths (`docs/product/…`, `docs/marketing/…`, `.claude/settings.json`, `.claude/opinionate/…`, `CLAUDE.md`, `.opinionate/memory`) and illustrative non-paths (`src/checkout.ts`, `.../abm-playbook.md`, fenced examples) | **not counted** | **Leave** | The consumer-owned ones name the tree the install creates; the illustrative ones name no file in the upstream repo, so the guard's membership test excludes them by construction — no hand-kept allowlist to go stale. Previously given as "60 combined", carried over from the same ad-hoc classifier that produced B1's wrong headline. The guard reports only findings, so it cannot settle this number, and it never has to make the distinction — rather than build a second instrument to count something nothing turns on, it is left uncounted (`P1`(i): do not state what you have not measured) |

**"Carry the cited node into the delivered set" was not needed for any class:** every upstream-only
citation was checked and none is an actionable read-directive. The def-directed reads all point at
`.claude/opinionate/docs/…`, which resolves.

### Machinery

- `scripts/inline-methodology.sh` — the stamp gains ` — upstream <origin> ; repo-relative paths
  cited here are upstream's, not this project's`, origin derived from the checkout's own `origin`
  remote (M0: a fork's copies point at the fork). **An old-format stamp on an unchanged body is
  upgraded in place, tag/SHA/date intact** — without it the clause reaches only files whose bodies
  changed (3 of 46 on this reconcile).
- `methodology/hooks/opinionate-main-context.sh` — trims the clause out of the human-facing session
  line, which is unchanged from before.
- `scripts/check-consumer-resolvable-citations.sh` + its guard's guard, both in `check-hooks.sh`
  and CI. **Framework-dev-only** (it stops *upstream* shipping unresolvable copies), recorded in
  `scripts/README.md` alongside the other two.

### Decision node

`docs/decisions/2026-08-25-consumer-resolvable-citations.md` — carries the two rejected
alternatives, including the audit's own suggested disposition (rewrite all 104 to inline URLs) and
why it lost on cost, fork-incorrectness and a standing authoring tax — plus, since the review, the
corrected count with its root cause, the narrowed fork-correctness claim (N2), the fork-incorrectness
rule 2 itself carries at 1/104 scale (N3), the `F11` admission argument for shipping a 20th guard
(N4), and the `-dirty` limit of the `<origin>/blob/<sha>/<path>` recipe (N5).

## Review verdict — REWORK (2026-08-25, code-reviewer)

Machinery, dispositions and decision node are sound and independently verified. **One blocker: the
Outcome's own count does not reproduce** — the `P1(i)` class this task's own second commit
(`f690f9e`) set out to close.

### Blocker

**B1 · `P1`(i), `F8` — the headline count is wrong: 104 across 11 files, not 106 across 12.**
Two independent instruments agree. (a) A separately-written Python extractor implementing the
guard's stated rules; (b) **the shipped guard itself**, run against the pre-fix delivered tree
(`CLAUDE_DIR=<8fb8897^ .claude>`), with the pre-fix *and* the HEAD upstream file list — both give
**104 findings across 11 of the 46 delivered files**:

```
71 opinion-register.md · 9 model-register.md · 7 main-agent-delivery.md (3 links + 4 citations)
 6 harness-register.md · 3 agent-knowledge-wiki.md · 2 managing-promode-retirement.md
 2 reference-conformance.md · 1 auditor.md · 1 OPINIONATE_MAIN_AGENT.md · 1 gherkin-style.md
 1 opinionate-main-context.sh
```

Classes 2–5 reproduce exactly (12 / 23 / 10 / 3); **class 1 is 56, not 58**, so the table sums
`56 + 12 + 23 + 10 + 3 = 104`. Fix `tasks/95:25-26,29-31,37` and
`docs/decisions/2026-08-25-consumer-resolvable-citations.md:16`. The commit message carries the
same number and is immutable — the decision node is the place to record the correction. (Context,
not a finding: the audit's consumer-tree "37" counts 38 fence-aware refs / 12 distinct nodes under
a plain pattern; the gap is one anchored duplicate, i.e. pattern choice, so "reproduces exactly"
is defensible there.)

### Non-blocking

- **N1 · `M3`, `P1` — stale self-description.** `methodology/docs/main-agent-delivery.md:56` (and
  its delivered copy) still carries *"Relative links in this file resolve from its inlined home…
  This one said `../../`… corrected 2026-08-21"*. This commit removed all three relative links from
  that file; the note now explains a rule the file no longer exercises. Rewrite as a superseded
  note or drop it.
- **N2 · `F8`, `M0` — the fork-correctness claim is narrower than stated.** Verified in a scratch
  clone with `origin` repointed at a fork: only copies whose **bodies** change take the fork's
  origin; the other 45 keep `https://github.com/mikekelly/promode`, because the upgrade-in-place
  path adds the clause only when absent and never rewrites an existing one. So the node's rejection
  ground 2 (`:52-54`, "the banner's remote-derived origin follows the fork") holds for changed
  files only. The decision still stands on grounds 1 and 3 — narrow the claim.
- **N3 · `M0` — the accepted rule-2 repairs bake in the origin repo.** The brief's
  `https://github.com/mikekelly/promode/blob/main/…` (`methodology/OPINIONATE_MAIN_AGENT.md:161`)
  and the guard's standing prescription that any *future* markdown link to an upstream node be an
  absolute URL are the same fork-incorrectness the 106-rewrite option was rejected for, at 1/106
  the scale. Fine as a trade; worth naming in the node rather than leaving the reader to notice.
- **N4 · `F11` — the new gate does not argue its own admission.** This is the repo's 20th
  `check-*.sh`, landing days after ruling 14 and task 94's retirement of judged rules from
  `check-register-derivations.sh`. The F11 argument is available and I judge it passes — the
  destination tree does not exist upstream, so no upstream agent can observe the class, and the
  audit that did observe it ran downstream after shipping — but neither the node nor the guard
  header states it, and the guard also encodes two *judgements* (a link earns no rule-3 rescue; the
  brief gets none) a reader would otherwise take as mechanical. One paragraph in the node.
- **N5 · minor** — the node's `<origin>/blob/<sha>/<path>` recipe is not literally usable for the
  copies whose recorded sha is `…-dirty` (most of them); a reader must strip the suffix or browse
  the default branch. Pre-existing `-dirty` behaviour, but the recipe as written overstates.

### Verified by this review (not taken on narration)

- Guard reds on the **real** tree, not just a fixture: 104 findings pre-fix; a real citation planted
  into the live `.claude` brief reds (`OPINIONATE_MAIN_AGENT.md:242`), and the **same citation inside
  a code fence does not** — fence-awareness confirmed by control pair, `T2` subject-of-red satisfied.
- No-remote path is honest, not silent: the stamp reads `upstream (no git remote configured)` and
  the guard would fail rather than invent an address.
- Banner upgrade preserves provenance on real files: `verifier.md` `62d3e64-dirty, 2026-08-21`,
  `opinion-register.md` `0f78a29-dirty, 2026-08-23`, `context-monitor.sh`, `audit.md` — tag/SHA/date
  intact, 3 of 46 bodies actually changed as claimed.
- Brief chunks 6743–9615 chars, all under cap; 5 `<!-- CHUNK -->` markers → chunks 1..6 registered,
  unmoved. `check-hooks.sh` **rc=0** end to end; `ALIGNMENT.md` manifest hash spot-checked against
  the file. Dates match `date '+%F'` = 2026-08-25. Register content untouched; working tree clean.
- Consumer tree read-only honoured: reads only, no write, no git operation.

**Not verified / assumptions:** the reachability of `https://github.com/mikekelly/promode` for a
consumer agent was not network-checked — if the repo is private, rule 3 resolves to a 404 for
everyone outside the org, which would be a disposition-level issue rather than a defect in this
diff. Guard fence toggling is line-anchored (a ``` inside an inline code span would flip state); no
such case exists in the corpus today.

## Rework — 2026-08-25 (answers the REWORK verdict above)

**B1 — fixed, by re-measurement.** Re-ran the shipped guard against the pre-fix tree (`8fb8897^`)
under both the pre-fix and the HEAD upstream file lists: **104 findings across 11 files, class 1 =
56**, classes 2–5 exact — the reviewer's number, arrived at independently before reading theirs.
Corrected in this doc (§count re-derivation + the class table) and in
`docs/decisions/2026-08-25-consumer-resolvable-citations.md:16`. The root cause is recorded in the
node as well as the number: an ad-hoc classifier from the scoping phase, plus arithmetic instead of
re-measurement once the real instrument existed. A third self-count (`class 7+8`, "60 combined")
came from the same source and is now withdrawn rather than re-derived.

**N1 — taken.** `methodology/docs/main-agent-delivery.md:56` rewritten as a superseded note (M3):
it kept the old reasoning, which was right about the two homes and wrong only in assuming the
destination existed — the consumer's repo root has no `docs/decisions/` from *any* number of `../`.
Re-inlined; manifest rewritten.

**N2 — taken, claim narrowed.** The node's rejection ground 2 now says the fork's origin reaches
only copies whose bodies change on a given reconcile, because the upgrade path adds the clause and
never rewrites one. It also says why rewriting on every run was not chosen (it re-opens the churn
the keep-the-stamp rule exists to prevent) and that a bulk re-point is a deliberate one-off.

**N3 — taken, named as a trade.** The node now states that the brief's hardcoded
`blob/main` URL and the standing rule-2 prescription carry the same fork-incorrectness the
104-rewrite was rejected for, at 1/104 the scale, accepted rather than resolved — and that the
guard cannot police it, because "is this the right repo" is a judgement.

**N4 — taken, in both homes.** The `F11` admission argument (the class is silent *and* unobservable
upstream, because the failing tree does not exist here) is now a section of the node and a header
block in the guard. The two judgement-encoding rules are labelled as judgements at the point each
appears in the guard, with what is deliberately *not* gated named alongside.

**N5 — taken.** The node records that `<origin>/blob/<sha>/<path>` is exact only for clean shas, and
what a reader must do for the `…-dirty` majority.

**Reviewer's own not-verified, carried forward, not closed:** the reachability of
`https://github.com/mikekelly/promode` for a consumer agent is still un-network-checked. If the repo
is private, rule 3 resolves to a 404 for everyone outside the org — a disposition-level question
(does the banner want a URL at all, or a repo name plus a path?) rather than a defect in this diff,
and one only the owner can settle. Flagged, not decided.

## Review verdict — round 2: APPROVED (2026-08-25, code-reviewer)

`f929e12` · `b5e7011` · `6e56bee`. B1 closed and N1–N5 all landed as meant. Re-measured and
re-verified rather than read.

### B1 — closed, and the root cause verified independently

The corrected **104 / 11 / class 1 = 56** is what both my instruments give. The stated root cause is
not merely plausible — I reproduced it: re-running my extractor with the four install-created paths
un-exempted yields **exactly 7 `.claude/settings.json` hits** (`opinionate-main-context.sh` ×4,
`auditor.md` ×2, `context-monitor.sh` ×2 — one of the auditor pair being a second hit on the same
line), and the twelfth file is `context-monitor.sh`, whose **only** hits are those two. That is the
node's account, line for line. Recording the *shape* (arithmetic instead of re-measurement, in the
commit after a P1(i) correction) is the right call — the recurrence is the finding.

Withdrawing the classes-7+8 "60 combined" rather than re-deriving it is the correct application of
the same clause: the guard reports findings only, nothing turns on the split, and building a second
instrument to count it would be work bought to retire a sentence.

### N1–N5

- **N1 · landed, and better than asked.** Superseded in place with the reason the old note was
  wrong in a *second* way (the question "which home does `../` resolve from" had no right answer —
  the destination exists in neither). Re-inlined; delivered copy body-identical; `ALIGNMENT.md`
  hash `8b3ef8b6…` matches the file.
- **N2 · landed.** The ground now states the verified scope (clause added where absent, never
  rewritten → only bodies-changed copies take a fork's origin) and says why rewriting every run was
  not chosen. Accurate to what I measured in the scratch clone.
- **N3 · landed.** Named as a trade at 1/104 scale, including the part I did not ask for — that the
  guard structurally cannot police it, "is this the right repo" being a judgement.
- **N4 · landed in both homes.** The F11 argument (silent: byte-perfect copies, hash guards green;
  unobservable upstream: the failing tree does not exist here) sits in the node and the guard
  header, and the two judgement-encoding rules are labelled at their point of use with the
  not-gated set named alongside. This is the half that was missing, not a restatement.
- **N5 · landed.** The `-dirty` limit is recorded honestly, including that stripping the suffix
  lands near but not on the state described.

### Re-verified this round

`check-hooks.sh` **rc=0**, 662 `ok`. Chunk sizes unchanged (6743–9412) and under cap, markers
unmoved. Guard green on the real tree; guard's guard 6/6. Discrimination re-confirmed *after* the
header edits by planting into the live tree: a fenced citation is ignored, the real
`../../../docs/decisions/…` link two lines below it reds. Re-inline body-identical, manifest
rewritten, working tree clean. Consumer tree untouched (reads only).

### Residual nits — no action required, recorded so they are not re-found

- `~110` in two header comments (`scripts/check-consumer-resolvable-citations.sh:20`,
  `scripts/inline-methodology.sh:114`) rounds a now-exact 104 *upward*, and is the only number a
  reader of those headers sees.
- The task doc's "45 / 15" at HEAD (`:21`) reproduces the audit's own narrower pattern one ref low
  against a plain fence-aware backtick sweep — I measure 46 / 15 pre-fix. Same single anchored
  duplicate (`…context-monitor.md#Per-model windows…`) behind the consumer tree's 37-vs-38. This is
  the sentence faithfully doing what it says (reproducing *that* pattern), not a measurement error.
- Three guard header comment lines now run past 110 chars where the judgement labels were spliced
  in mid-sentence.

## Main-agent ratification (2026-08-25)

Ratified after the round-2 APPROVED (`c743b95`). The delivered copies are consumer-resolvable via the banner-origin clause, the guard is planted red on the real defect class with its F11 admission stated, and the rejected inline-URL rewrite is recorded with its fork-correctness ground. The B1 recurrence (arithmetic instead of re-measurement, one commit after a P1(i) fix) is recorded in the node as the shape to watch. Carried to the owner: whether the banner carries a URL at all if the upstream repo stays private (rule 3 404s outside the org) — folds into Decision 1. Closed to DONE; task 96 dispatches now.
