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
