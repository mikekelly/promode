# Task 97 — overlay-mono: the audit's non-install Now items

## Brief
- **Orient** — audit `docs/audits/2026-08-24-overlay-mono-first-field-audit.md` §plan (Now items excluding the install ones taken by task 96); target worktree /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/overlay-mono-opinionate. Read each finding's evidence lines before acting.
- **Specify** — staged, never committed, in the target worktree: bind `tools/preview-server.mjs` to loopback (E1); restore the disabled CI gate job (2026-06-24) or, where a gate is opinion-conformance under F11, stage the honest alternative and say so; pin design-conformance reports to a reference version so stale-approval can fire (T30); the deck's honesty qualifier moved on-slide so publish keeps it; the Overlay dev log format + `traceparent` at the two adapters (P9) **only if** achievable as small, obviously-correct diffs — else write the finding up for engineer re-dispatch and skip; land the park ruling in V1.md; repair NanoEMV's parent citations; the design-mirror DOWN-sync rule hoisted into a nearest-orientation `CLAUDE.md` (K6 — you may do this directly rather than a separate constraint-reinforcer dispatch).
- **Why** — six Criticals are cheap, reviewable fixes; the owner's staged-diff review is the gate.
- **Verified vs assumed** — *Verified:* the audit's evidence citations. *Assumed:* each fix's exact shape — smallest change that closes the finding (P5).
- **Not / exit** — NO commit/push/stash under overlay-mono; nothing in `.claude/`/`.codex` (task 96's surface); skip any item needing a suite run you cannot do read-only — list skips. Exit: items staged or explicitly skipped with why; Outcome recorded in this doc.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — staged-only; disjoint from 96's surface · **Established facts** — audit 2026-08-24 · **Pending goals / next step** — DONE, awaiting the owner's staged-diff review in overlay-mono

## Outcome

**Done 2026-08-25.** Eight of the nine briefed items staged in the overlay-mono worktree; one
skipped on the brief's own escape clause. **Nothing committed, pushed or stashed there** — the
staged diff is the owner's review gate. Nothing under `.claude/`/`.codex/` touched (task 96's
surface). 18 files, +252/−39, disjoint from task 74's staged install.

| Item (audit finding) | Disposition |
|---|---|
| Preview server → loopback (S-1, `E1`) | **Staged.** `tools/preview-server.mjs` binds `127.0.0.1`, matching all seven siblings. Verified live: `lsof` shows `127.0.0.1:45321`, loopback 200, LAN IP refused. |
| CI gate (T-1, A-1, `P11`/`P7`) | **Staged as the honest alternative, and said so.** `structural-gates` job running `npm run validate` added to `ci.yml`; header's "Three required checks" corrected; dated note names *what is currently ungated*, in full. **The triggers stay off** — they were removed 2026-06-24 for an account-level billing block, and restoring them without verified billing manufactures the misleading red the authors correctly refused (`P1`'s negative-result clause). Not an `F11` case: `validate` gates mechanical facts about the project's own code, not opinion-conformance. |
| Conformance reports pinned to a reference version (D-1(b), `T30`) | **Staged, TDD.** RED first (`json.reference` undefined), then `buildReportJson` emits `reference: {dir, contentHash}` — always present, `null` when unresolvable so an unpinned run is loud. Caller computes it via `hashDesignDir(entry.dir).hash`. 10/10 green in `tools/lib/conformance-run.test.mjs`. D-1(a) (annotate + `--accept` the lock) and D-3 (`design:provenance` check) are **out of brief** and still open. |
| Deck's A2 qualifier moved on-slide (M-1) | **Staged.** Slide 8's card panel now reads "every credit-card cup" and the on-slide fine print carries the debit-cap qualifier; notes copy kept (A3's pattern). Verified by replaying `build-share.mjs`'s own `stripSelector` over the file: strip counts unchanged (11/2/2 = manifest `expect`), qualifier survives, no new tripwire token. `DECK_ALIGNMENT_PLAN.md` records why it moved. |
| Overlay dev log format (O-2, `P9`) | **Staged.** `config/dev.exs`'s `format:` override deleted so `config.exs`'s `$metadata` + `metadata: [:request_id]` apply in dev. Elixir parse confirmed. |
| `traceparent` at the two OB adapters (O-1, `P9`) | **SKIPPED — for engineer re-dispatch.** The audit's "already threaded there" does not hold: `OpenBankingPort` (`tinytill-shared/src/operations/ports.ts:582-590`) carries **no** `trace` parameter, so joining the rail means changing a shared money-path contract plus `tinytill-engine/src/api/getPaid.ts`, both adapters, `FakeOpenBankingPort` + spec, and the Elixir side to honour an inbound `traceparent` — multi-package, `P16`, and needing a Jest + Elixir run not available read-only. A per-adapter self-minted id was rejected: it correlates with nothing, which is worse than honest absence (`V5`). |
| Park ruling → scope layer (F-2, `PD5`) | **Staged.** `V1.md` gains the IN-v1 park/open-ticket row (2026-07-22 ruling, cross-till within venue) + a provenance bullet naming the drift; `PRODUCT_SPEC.md` gains the `parking-and-resuming.feature` index line (it was the only one of 74 unindexed). All link targets resolved. The third chain break — a `knowledge/product/` feature-definition node for park — is **still open**. |
| NanoEMV parent citations (F-3, `PD5`/`F8`) | **Staged.** `nano-emv/docs/GOALS.md` **and** `docs/product/PERSONAS.md` (same defect, same directory): four bad path prefixes rewritten to the real homes, every `:<line>` anchor dropped, citation-form statement corrected with a dated note. All seven cited parent paths verified to resolve. |
| Mirror-wipe landmine hoisted (K-1, `K6`) | **Staged.** New `tinytill/design-reference/CLAUDE.md` and `overlay/design-reference/CLAUDE.md` (Non-negotiables + Landmines shape), each with an `AGENTS.md -> CLAUDE.md` symlink, plus a one-sentence pointer on `tinytill/CLAUDE.md`'s design-reference bullet. Placed **above** the mirror roots — a file inside one is exactly what the rule forbids; confirmed `tinytill-main`'s hash is byte-identical before and after. |

**Checks run (all green):** `check-max-file-lines` (3194 files), `check-design-drift` (still
`0 pins` — D-1(a), untouched by this task), `check-engine-core-runtime-agnostic`,
`check-harness-no-dynamic-import`, `check-knowledge` (116 files), `node --test
tools/lib/conformance-run.test.mjs`.

**Not verified.** The `structural-gates` job never ran — GitHub Actions is billing-blocked and
`npm ci` for the monorepo is not available here; it is declarative YAML mirroring three sibling
jobs, parse-checked only. `npm run validate`, the Jest suites and the Elixir suite were not run
(no installed deps). The conformance-report pin was proven at the unit seam and by resolving a
real mirror dir to a hash — `design:conformance` itself needs an emulator and did not run.
`share:build` was not run; the strip was replayed with the tool's own `stripSelector`, not the
whole pipeline. Everything else in the audit's Now list (items 1, 2, 5, 7 — the install
reconcile, the alignment-check blind spot, the fast-signal runners, the install's own
self-counts) was out of this brief.

## Review verdict — APPROVED (2026-08-25, `code-reviewer`, read-only in overlay-mono)

**APPROVED.** All eight staged items close the finding they cite, at the smallest change that
closes it (`P5`); the ninth is a genuine skip. Four non-blocking notes below. Nothing was fixed
by this review.

**Scope is clean.** 69 files staged; 51 are task 74's install (`.claude/**` 46 copies +
`settings.json`, root `CLAUDE.md`, `docs/opinionate/ALIGNMENT.md`,
`tools/check-opinionate-alignment.sh`, `system-tests/AGENTS.md` — matching that task's own
51-file diffstat and the node's 46-copied + 3-derived manifest), leaving **exactly the 18
claimed files**, disjoint. No unstaged or untracked residue. `HEAD` is still `b2ecbd61`, zero
commits, zero stashes — the staged-diff-as-review-gate constraint held.

**Load-bearing claims re-derived, not taken on narration (`R3`, `P1`).**

| Claim | How it was checked |
|---|---|
| Preview server binds loopback | `server.listen(PORT, '127.0.0.1', …)`, one line + why-comment; matches the audit's disposition, correctly scoped (no extension allowlist — S-1 asked only for the bind). |
| CI deviation is honest | YAML parses; `structural-gates` is a shape-faithful clone of `unit-tests` (same `needs`/`if`/checkout/setup-node/`npm ci`). `npm run validate` exists and its chain matches the job comment's enumeration **exactly** against `tinytill/package.json`. |
| T30 pin works | `hashDesignDir` exists, returns `{hash}`, is import-safe (`isMain()` guard); `entry` is in scope and non-null by `:384`'s guard; `path.join(REPO_ROOT, entry.dir)` matches the existing convention at `:407`. Tests assert hardcoded literals, not values recomputed the code's way (no `T7` breach), and read as spec incl. the null case. `node --test` → **10/10 green**, re-run here. |
| Deck qualifier survives the strip | Replayed the publish transform with the tool's **own** `stripSelector`/`stripCssSection` over HEAD vs staged `pitch/index.html`: counts identical (11/2/2/1 = manifest `expect`), qualifier **absent** from HEAD's published output and **present** in staged, tripwire hit set unchanged. |
| Dev log format | `config.exs` configures the *same* key (`:logger, :default_formatter`) with `$metadata` + `metadata: [:request_id]`; deleting the dev override is exactly the audit's one-line fix. |
| K6 placement | Both new `CLAUDE.md`s sit **above** every mirror root — all 16 `dir:` entries in `tools/design-areas.mjs` and all five `PROVENANCE.md`-marked roots are strictly deeper — so they *cannot* enter any drift hash. Structurally stronger than the Outcome's before/after-hash claim. Mirror-root enumerations match the tree; the five named hash exclusions match `design-hash.mjs` exactly; the "`menu/` is a live provenance fork" claim is true (recorded `0f19c788…` vs live `360f779f…`). |
| `F-3` citations | All seven parent paths resolve; **zero** `overlay-mono:docs/` prefixes and **zero** `:<line>` anchors remain. Quoted claims land in the new targets ("processor-agnostic seam", "which markets first", "wedge device = the upsell device", nano-emv in `IMPLEMENTATION_PLAN.md`, Bookkeeper in `customers-and-personas.md`). |
| `F-2` links | All six V1/PRODUCT_SPEC link targets exist, `parking-and-resuming.feature` included. |

**The CI deviation, judged on its merits — sound.** The agent took neither briefed option and
instead landed A-1's disposition (add the job) plus T-1's stated fallback (a dated note naming
what is ungated). With Actions billing-blocked, restoring the triggers produces a *start*-failure
red — the fake signal the 2026-06-24 authors explicitly refused three lines above, and `P1`'s
negative-result clause: a red from a broken instrument is not evidence. `F11` was correctly **not**
invoked — `validate` gates mechanical facts about the project's own code, not opinion-conformance.

**The `O-1` skip is genuine, and the audit was wrong.** `OpenBankingPort.beginConnection(args:
{ institutionId: string })` (`tinytill-shared/src/operations/ports.ts:582+`) carries **no** trace
parameter, and `rnOpenBanking.ts` contains **zero** occurrences of `trace`/`traceparent`, posting
only `content-type`. The audit's "the codec and `TraceContext` … are already threaded there" does
not hold, so the fix crosses a shared money-path contract plus both adapters, the fake, and the
Elixir side — `P16`, multi-package, outside a read-only pass. Correctly bounced under the brief's
own escape clause, and rejecting a per-adapter self-minted id (correlates with nothing) is right
under `V5`.

**Notes — none blocking, none requiring rework of this diff.**

1. **`ci.yml` header still frames four "required checks for merge"** while none can fire. The
   *count* was corrected; the *framing* T-1 flagged survives. The adjacent dated NOTE says so
   plainly, so no reader is misled — recorded rather than blocked.
2. **The ungated list omits `check:system-gate:probe` and `check:e2e-gate:probe`**, both in the
   `validate` chain. A completeness nit in a note whose value is completeness.
3. **`M-1`'s second half is neither staged nor listed as open.** The audit asked for the *class*
   to be crystallised (a `share:build` check failing when a claim-qualifying phrase lives **only**
   inside a stripped selector). Out of brief — but `D-1(a)`, `D-3` and `F-2`'s third chain break
   were each named as still-open, and this one was not (`P7`, disclosure).
4. **`overlay-mono:README.md` is cited twice for "0.5% vs 2.5%" figures README no longer
   contains** (neither string appears; the originally-cited lines 3 and 15 carry wedge/upsell
   prose). The *path* resolves — all the Outcome claimed — but `F-3` exists to make the upward
   trace **re-verifiable**, and this citation does not re-verify. Pre-existing, not introduced
   here, so not a regression; worth a follow-up since it survived the task that made the rest
   followable.

**Consensus-audit (`R4`).** Approving 18 files across a payments monorepo with no blocker deserves
one adversarial pass. The uncontested assumption is the CI job, judged by reading and never run:
it is a clone of a job that ran historically, its only novel line is a `validate` script I
confirmed exists, and while the triggers stay off its blast radius is zero — a mistake surfaces
loudly on the first run after billing returns, never silently. That is why it does not block.

**Not verified by this review.** No suite was run beyond `node --test
tools/lib/conformance-run.test.mjs` (`R2` — the implementer owns the suite). The
`structural-gates` job has still never executed. `design:conformance`, `share:build`, Jest and
the Elixir suite were not run. Whether a subtree `CLAUDE.md` at `design-reference/` is actually
loaded when an agent writes *below* it rests on the harness fact `cc-subtree-claude-md-transclusion`,
not on anything measured here.

## Main-agent ratification (2026-08-25)

Ratified after the round-1 APPROVED (`35e555a`). The reviewer re-derived every load-bearing claim (deck strip replayed with the tool's own selector; K6 placement proven stronger than claimed; the O-1 skip confirmed genuine — the audit overstated the trace rail's readiness). The four non-blocking notes stay as known residuals for the owner's staged-diff review rather than another staged round: ci.yml's "required checks" header framing, the ungated list omitting the two gate probes, M-1's crystallisation half not listed as open, and the audit doc citing README figures that no longer re-verify (noted in the audit record). Closed to DONE; the staged 18-file delta awaits the owner's diff review alongside the install.
