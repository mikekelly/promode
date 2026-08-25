# Field audit — overlay-mono, first opinionate consumer audit

**Date:** 2026-08-24 · **Auditor:** `auditor` (9 parallel read-only assessors, foreground batch — O36)
**Target:** `overlay-mono` @ `b2ecbd61`, branch `opinionate/first-reconcile`, **plus task 74's staged,
uncommitted opinionate install** (49 artifact rows; the staged diff is part of the subject).
**Audited against:** this repo's corpus at HEAD (`methodology/docs/opinion-register.md`, `goals/GOALS.md`).
**Mode:** assessment only. No reconciliation, no proposed-diff application, no writes to any overlay-mono tree.

## Why this record exists

This is the **first field-findings record** under `M8 minimum-description-length`, whose 2026-08-22
restatement made field findings — not ablation-free reading — the instrument by which a register row's
*effect* is measured. It is also the first audit of opinionate against a repo that is not opinionate.
Two things it establishes that the framework repo could not: which rows a real consumer's practice
already satisfies without being told, and which rows bit only because the consumer was pinned to a
corpus that predated them.

**Headline.** The install is structurally complete and unusually honest — 46/46 copies byte-identical to
the pinned upstream, every delivery goal realised, nothing claimed as verified that was not. What it is
not is *current*: the pin sits 249 commits behind, and the register clause that would have caught this
node's own four false self-counts (`P1` (i), minted 2026-08-21) is absent from the copy the project runs on.
That is the audit's sharpest single result, and it is evidence *for* `P1`'s new clause, obtained in the field.

**Overall alignment:** Framing **Strong** · Tests **Strong** · Knowledge **Partial** · Architecture
**Partial** · Observability **Partial** · Design **Strong** · Marketing **Partial** · Autonomy **Strong** ·
Install **Partial**.

## Column key

`Sev` = Critical / High / Medium / Low. `Disposition` is **proposed**, never applied — every row is the
owner's to accept, defer or reject. Paths are relative to the overlay-mono worktree unless marked
`[upstream]`. Findings recurring across assessors are marked **(×N)** and stated once.

---

## Pre-flight setup check (inline, no assessor)

| # | Check | Result |
|---|---|---|
| S0.1 | Stale retired-delivery leftovers in `.claude/` | **Clean.** `enabledPlugins: {"promode@promode": true}` removed in the staged diff; no `PROMODE_MAIN_AGENT.md`, no `promode-main-context.sh`, no promode `SessionStart` entry. |
| S0.2 | `worktree.baseRef: "head"` (O6/G12) | **Present**, `.claude/settings.json`. |
| S0.3 | `autoMemoryEnabled` + in-repo, non-gitignored `autoMemoryDirectory` (O35) | **Present**, `./.opinionate/memory`; `git check-ignore` returns not-ignored. Directory not yet created — no finding, nothing has run. |
| S0.4 | Chunk registration (M4) | **Correct.** 5 `<!-- CHUNK -->` markers → 6 chunks; all 4 SessionStart matchers register 1–6. Longest chunk 9847 chars — under the 10k cap, at 98.5% of it. |
| S0.5 | Manifest integrity | **49/49 rows hash-match on-disk content.** 46 `copied` + 3 `derived`, and all 46 are byte-identical to `upstream@0a8a6736` modulo the `opinionate-source:` stamp line. |

---

## I — Install realisation & alignment-node claims (Partial)

The node separates `binding` (upstream's grade) from `install` (this project's state), refuses to claim
`install: verified` anywhere, labels its Q1 answer an unconfirmed inference, flags rather than deletes
another harness's install, and prints "NOT evidence that anything fired" on a green run. **Every one of
those claims held under test.** The defects below are counts and instrument coverage, not spin — and that
distinction is itself the finding worth carrying forward.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| I-1 | `P1`(ii), `T2` | `tools/check-opinionate-alignment.sh:44-49` — `while read < <(jq -r '.hooks.SessionStart[] \| …')`: with the key absent, jq exits 5 to stderr, the loop body never runs, `fail` stays 0, **exit 0**. Deleting the entire `SessionStart` registration — the total form of the defect this check exists to catch — passes green. Reproduced against a synthetic settings file in scratch, never against the target. | **Critical** | Assert the jq expression produced ≥1 line before trusting the loop; plant the real defect to confirm red (`T2`'s subject-of-red clause). |
| I-2 | `F2`, `M6` | `docs/opinionate/ALIGNMENT.md:11` pins `upstream.sha: 0a8a6736`; upstream HEAD is **249 commits ahead**, 43 touching `methodology/`. Nothing in the project can report the distance — the check verifies hashes against the *manifest* (local drift), not against upstream. | **High** | Add a currency check reporting commit distance + changed `methodology/` files, then reconcile (see I-3). |
| I-3 | `F2`, `M6` | Absent from the copied register (0 grep hits each): **`P1` clauses (i)+(ii)**, **`T2`** subject-of-red, the whole **Foundations block F1–F11** and `derives-from`, **`F11 conformance-is-judged`**, **`M8`**, **`O48`**, **`O49`**; `AN1`/`T28` still carried as live rows; **`O5`/`O6`/`O30`/`O38`/`O43` restatements** missing — the installed brief still reads worktree isolation as *permitted* rather than the default (O6) and still says "advise" where upstream says "instruct" (O43). `.claude/opinionate/docs/main-agent-delivery.md:54` carries a dangling link upstream has since fixed. | **High** | Reconcile to HEAD. Measured cost: 22 files, **no re-chunking** (markers unchanged at 5), no settings owed, and chunk 1 *drops* 9847 → 7844. This is upside, not a migration. |
| I-4 | `P1`(i) | `docs/opinionate/ALIGNMENT.md:25` — "19 defs each declare **model+effort**". 19 declare `model:`; **8** declare `effort:`. Faithful to upstream — the claim is wrong, the install is right. | Medium | Correct to "19 declare `model:`, 8 declare `effort:`", measured at writing. |
| I-5 | `P1`(i) | `ALIGNMENT.md:26` — "28 subtree launchpads". 28 `CLAUDE.md` files exist, **one of which is the root** → 27 subtree. | Low | Correct to 27. |
| I-6 | `P1`(i) | `ALIGNMENT.md:148` — "`.codex/promode/docs/` (7 docs)". There are **8**. The adjacent claims (11 `.toml` defs, `promode_product_design_expert` and `promode_fast_worker` both present) hold. | Low | Correct to 8. |
| I-7 | `P1`(i), `M5` | `ALIGNMENT.md:157-161` — "roughly fifty skills… about a dozen overlapping". `.claude/skills/` holds **66** (`.agents/skills/` 65); ~**35** are marketing-domain against 10 routed marketing docs. All 13 named skills do exist. The owner is being asked to rule on a duplication a third larger than stated. **(×3 — also Knowledge K-5, Marketing M-10)** | Medium | Correct the counts before putting the question to the owner. |
| I-8 | `P1`(ii), G8 | G8's entire realisation is the `Stop` registration; `tools/check-opinionate-alignment.sh:44` reads only `.hooks.SessionStart`. Deleting the `Stop` matcher passes green. | Medium | Add a `Stop`-registration check for `context-monitor.sh`. |
| I-9 | `P1`(ii) | `tools/check-opinionate-alignment.sh:20-22,44-49` — checks 1/3/4 exercise `$H`/`$B` directly; check 2 reads only `args[2]` (the chunk index). A matcher pointing at a **different or nonexistent** script or brief path passes all six checks. | Medium | Cross-check each matcher's `args[0]`/`args[1]` against `$H`/`$B`. |
| I-10 | `M6` | `tools/check-opinionate-alignment.sh:59-61` greps only `.claude/settings.json` for `enabledPlugins`; `.claude/settings.local.json:10` carries `"enabledPlugins": {}` — harmless today, invisible to the guard if repopulated. | Low | Widen the grep to both settings files. |
| I-11 | `K5` | 3 hard-broken relative links in `.claude/opinionate/docs/main-agent-delivery.md:5,7,54`, plus 37 backtick citations to 12 upstream-only `docs/decisions\|design/…` nodes absent in a consumer. Hash-matching structurally cannot see this. | Low | Rewrite to absolute upstream URLs, or drop at inline time. **Upstream-side fix** — this is a defect in opinionate's inlining, not in the consumer. |
| I-12 | `V5` | `ALIGNMENT.md:28` (G6) does not carry forward upstream G6's named open gap: `$ARGUMENTS` expansion is measured **only on the retired plugin form**, and is live in the shipped audit command. | Low | Carry the gap into the node's G6 note. |

**Goal realisation (Part A):** all 13 goals realised; `copied` is the correct `P6` rung-4 call for all 46
(the project's harness/model point — Claude Code 2.1.237, opus/sonnet/haiku — is the point the references
were compiled for); all 3 derivations (`check-opinionate-alignment.sh`, `CLAUDE.md`, `system-tests/AGENTS.md`)
are correctly derived rather than copied. **No goal carries external verification**, and the node says so up front.

---

## K — Agent knowledge & orientation (Partial)

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| K-1 | `K6` | The design-reference **mirror-wipe landmine** — a DOWN sync replaces mirror dirs wholesale, destroying any hand-written file and tripping the drift gate — exists only as a plain link in `knowledge/conventions.md:133-136`, `knowledge/engineering/design-asset-sync.md:130-131`, `tinytill/design-reference/index.md:57-59`. The two mirror trees hold **338 files / 9.0MB and contain no `CLAUDE.md`**; `tinytill/CLAUDE.md:67`'s only design-reference line carries no warning; root `CLAUDE.md` has none (grep `wipe\|hand-edit\|wholesale` → empty). | **Critical** | Dispatch `constraint-reinforcer`. Preferred: a short `CLAUDE.md` at each `design-reference/` root carrying the rule inline. **Subtree, not a root `@import`** — the rule is local, so the root should not pay the tax. |
| K-2 | `P1`, `F8` | `design/` was deleted in `ce443125`, yet root `CLAUDE.md:78-79` still describes it as a live "deprecated monolithic lookbook" and links `design/CLAUDE.md` — **the only broken link in root**. The **staged** mapping table certifies the same dead rule as a satisfied non-conflict, and `docs/opinionate/ALIGNMENT.md:134-135` repeats it under "Judged and found NOT in conflict". **(×3 — also A-6, Design assessor)** | **High** | Delete the bullet, the mapping-table row, and the ALIGNMENT clause. The audit read a stale line and promoted it to a verified non-conflict in two artifacts — this is `P1` clause (i) in the field, on opinionate's own output. |
| K-3 | `K6`, `M2` | The staged mapping table certifies `` subtree CLAUDE.md + AGENTS.md symlink → `K1`, `K6` ``. Symlinks and subtree files satisfy **K1** only; K6 asserts that *critical rules are mirrored into* them, and K-1 is a live counterexample in the same repo. Certifying K6 satisfied is what would stop a later reconcile ever looking. | **High** | Narrow the row to `K1`; optionally add "K6: partial — see open finding". |
| K-4 | `F1`, `K5` | 553KB of orientation across 28 files. `tools/CLAUDE.md` — 105 lines, **59KB**, longest line 4,723 chars (one paragraph-length bullet per script, with regression essays). `tinytill/packages/tinytill-backend/CLAUDE.md` 75KB · `tinytill-shared` 55KB · `tinytill-engine` 50KB · `overlay/backend/CLAUDE.md` 40KB at 440 bytes/line (an API-surface manual reconstructible from the router). Touching one file in `tools/` costs 59KB. | **High** | Split each into a ~40-line launchpad + a linked reference doc. Apply the reconstruction test. |
| K-5 | `M5`, `M1` | 66 skills / 17,345 lines / 788KB, all symlinks into `.agents/skills/`; 63 vendored (47 from `coreyhaines31/marketingskills`), **only `sync-design-assets` is the project's own** — and it is the good kind (`SKILL.md:316` carries a dated incident with blast radius, a necessary check, and an explicit statement that it is not sufficient). 375 lines of distilled routed doc now sit beside 3,725 lines of the undistilled upstream on a *voluntary* surface; `.claude/skills/marketing-council/` and `.claude/opinionate/docs/marketing-council.md` share a name. **No skill teaches TDD, review or verification** — the engineering core is not duplicated. **(×3)** | Medium | **Report, do not delete** — the skills are the project's own and may serve non-agent uses. Put it to the owner as one decidable choice alongside Q1, with I-7's corrected counts. |
| K-6 | `K1`, `F3` | `knowledge/CLAUDE.md` contains **zero markdown links** — every reference (`index.md`, `conventions.md`, `gaps.md`, five area indexes at `:33-48`) is a bare code span. The orientation root of a 116-doc corpus is a traversal dead end. Otherwise this is the repo's *best* launchpad: 58 lines, mirroring the frontmatter rule, `last_verified` semantics and the validation command inline. | Medium | Convert code spans to links. **S.** |
| K-7 | `K1`, `K6` | Substantial subsystems with no orientation: `nano-emv/crates/` — **294** Rust files, and `nano-emv/CLAUDE.md` (48 lines) never mentions `crates` at all; `nano-emv/tests/` 119 · `overlay/wallet/` 79 · `overlay/system-tests/` 55. NanoEMV is one of the three named top-level systems and is the thinnest-covered. | Medium | Add a concise `nano-emv/crates/CLAUDE.md` on `tinytill/CLAUDE.md`'s `## Non-Negotiables` + `## Landmines` shape — that pattern is this repo's strongest asset and should be the house template. |
| K-8 | `P1` | `CLAUDE.md:46` claims `legacyCeilings` holds "~36 files"; it holds **32**. Neighbouring claims verify (`globalCap = 800`; `--tighten`/`--repin` retired with `exit 2` at `tools/check-max-file-lines.mjs:217,225`). **(×2 — also A-11)** | Medium | Fix to 32, or drop the number so it cannot rot. |
| K-9 | `O20` | **12 of 163** task docs carry a `Status:` line, several live rather than terminal — `tasks/provisioning-seam-design.md:3` "BUILD IN PROGRESS", `tasks/authority-model-reconciliation.md:3` "DRAFT for owner ratification", `tasks/refunds-arc-open-order-ruling.md:3`. The staged mapping table certifies O20 satisfied; it is ~96% satisfied. | Low | Fix the ~4 live exceptions, or footnote the mapping row. |
| K-10 | `K1`, `K4` | `knowledge/index.md` omits `gaps.md` and `tags.md`; `gaps.md` — the register of known missing coverage — is **3 hops** away via an incidental prose link, despite `knowledge/CLAUDE.md:48` advertising it as an entry point. `RUNBOOKS.md` is a code span at `CLAUDE.md:82`, not a link; its only inbound *link* is from `tools/CLAUDE.md`. Three files reachable but unindexed. | Low | Index the four; make `RUNBOOKS.md` a link. |
| K-11 | `F3` | Two more broken links: `tinytill/packages/tinytill-node-adapters/CLAUDE.md:45` (off-by-one `../../../../`), `tinytill/hermes-smoke/CLAUDE.md` → a nonexistent workflow. | Low | Fix. |
| K-12 | supply chain | `debugging-react-native` and `outside-in-testing-ios-apps` are **absent from `skills-lock.json`** yet ship executable Python invoked at `SKILL.md:14-22`. No `computedHash`, no recorded upstream — nothing detects drift or tampering on the only executable skill content in the tree. | Medium | Add both to the lockfile. Independent of the M5 question. |
| K-13 | `K2`,`K3`,`K4` | **Strength, recorded so a reconcile does not mistake it for a gap.** 116 knowledge docs with enforced frontmatter and a structural validator (`npm run knowledge:check`), explicit ADR nodes, a `gaps.md` register, a `known-source-conflicts.md`, 163 task docs, a 97KB `RUNBOOKS.md`, and the `screen:<ID>` weave (`conventions.md:100-160`) with four mandated bidirectional link directions. | — | None. Capture is strong. |

### K1 conflict candidates — proposed, **not applied**

| Project rule | Evidence | Register row | Proposed disposition |
|---|---|---|---|
| Source-authority hierarchy ranks **code above design docs** | `knowledge/conventions.md:73-80` | `P11 behavioural-authority` (specs in `docs/` outrank code) | **The one genuine conflict.** Both orderings are coherent; they disagree on which wins. Supersede with a pointer to `P11`, preserving the project's finer-grained `kind:` provenance list. **Owner's call — do not auto-apply.** |
| `design/` certified as a satisfied `T21→T23–T30` non-conflict | staged `CLAUDE.md` mapping row 3 | `P1` | Not a K1 conflict — a **stale fact**. Remove the row (see K-2). |
| `subtree CLAUDE.md + AGENTS.md → K1, K6` | staged `CLAUDE.md` mapping row 5 | `K6` | Narrow to `K1` (see K-3). |
| `column owns status → O20` | staged `CLAUDE.md` mapping row 1 | `O20` | Qualify or fix the 4 task docs (see K-9). |
| Mandatory YAML frontmatter on every knowledge page | `knowledge/conventions.md:29-46` | `K1`, `K5` | **No conflict.** The wiki's "no mandated frontmatter" is a floor, not a prohibition. Leave. |
| `DESIGN_SYSTEM.md` advisory · 800-line cap · branch-backup rule | staged mapping rows | `T24`, `P15`, `P12` | **Correct as written** (modulo K-8's count). |

**Verdict on the staged mapping table:** 5 of 7 rows hold. Its *purpose* — stopping a later reconcile
re-litigating settled content — is sound and worth keeping; it needs three corrections before it hardens.

---

## T — Tests & feedback loops (Strong)

The most test-mature consumer repo audited against this corpus. Recorded strengths, because a reconcile
must not mistake them for gaps: `tinytill/packages/tinytill-engine/src/types/engine.ts:47-57` defines the
operator seam as "the type the GUI, the harness, and (later) agent tools all program against" — **`T13`'s
one-seam-two-operators prediction, arrived at independently**; RN app and headless tests call the same
`createEngine` factory; the legacy parallel `HeadlessClient` was deleted; persistence is real Postgres, not
stubbed; **11 deliberate-failure probes**, with `tinytill/system-tests/system-gate.probe.mjs:14` stating
"a gate that cannot go RED is worse than no gate" — `T2`'s 2026-08-21 clause, already implemented; zero
`retryTimes`, zero `.skip`, zero snapshot tests across 689 test files; 63 `id:` selectors vs 0 coordinate
selectors in Maestro flows.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| T-1 | `D1`, `T20` | **All three CI workflows disabled since 2026-06-24** — every `push:`/`pull_request:` trigger commented out (`.github/workflows/ci.yml:22-27`, `android-harness.yml:19-22`, `nano-emv.yml:9-14`), account-level billing block. No git hooks, no `core.hooksPath`. `ci.yml:5-8` still asserts "Three required checks for merge", which cannot fire. For ~2 months the only gate has been a human remembering to run a bash script. **(×2 — also A-1)** The *reasoning* is right and should be preserved (`ci.yml:18-19`: better no signal than a fake green — `P1`'s negative-result clause done well); the finding is the uncovered gap. | **Critical** | Restore an automated gate (self-hosted runner or pre-push hook); failing that, add a dated staleness note naming *what is currently ungated*. |
| T-2 | `T6` | **512 of 772 `jest.mock` calls (66%) target the repo's own internal modules.** Worst: `../../keys` at **103 sites** — the app's own key-manager façade, when the real boundary is already separately mocked. `tinytill/packages/tinytill-backend/src/handlers/__tests__/chainAppend.test.ts:78` stubs `verifyAppKeySignature`/`verifyUserKeySignature` — the money-path verifier — across 21 handler test files. `.../agent/__tests__/agentSocket.test.ts:36` mocks a peer function in the same directory. **Bounded by counter-evidence:** `tinytill-engine` (42 test files) and `tinytill-shared` (91) contain **zero** `jest.mock`; `tinytill-node-adapters` mocks only `node:crypto`. This is a legacy-layer problem, not a house style. | **High** | Convert to constructor/context injection package by package, using `tinytill-engine`/`tinytill-shared` as the target shape. Start with the 21 money-path files. **L** — sequence behind T-4, which cheaply restores real-DB coverage underneath. |
| T-3 | `T7` | Content-hash assertions recompute the expectation with the production function and pass by construction: `tinytill/packages/tinytill-shared/src/section/__tests__/section.test.ts:58` asserts `expect(section.version).toBe(computeSectionVersion({}))` against production `section.ts:70`; the comment at `:57` even states the real oracle. Same class at `approvals/__tests__/create.test.ts:51`, `nodeEngine.nodeConfig.test.ts:110,119`, `nodeEngine.menu.test.ts:60`. The repo has already solved this exemplarily at `tinytill-shared/src/__tests__/coseGoldenVector.test.ts:1-40` (frozen wire bytes, regeneration forbidden, corroborated against a second crypto stack). | Medium | Apply the existing frozen-literal pattern to the four functions. **S.** |
| T-4 | `T12` | Four `.dbtest.ts` files driving real store functions against live Postgres — the DB-layer defence the handler mocks (T-2) cannot cover — are excluded from the root suite (`tinytill/jest.config.js:31`) and referenced by **zero** runner scripts or workflows. The highest-value mitigation for T-2 never executes. | **High** | Wire into `run_all_tests` (they need only the `migrate` service, already in Group B's compose). **S.** |
| T-5 | `P7`, `D1` | The four `smoke:hermes-*`/`smoke:metro-resolution` runners (`tinytill/package.json:32-35`) are Docker-free, emulator-free, deterministic, and honest about skips — targeting the Hermes/Metro divergence class `tsc` and Jest are structurally blind to. **In no gate**: absent from `run_all_tests`, `run_slow_gui_tests`, and the `validate` chain. | Medium | Add to `run_all_tests`. **S.** |
| T-6 | `D1`, `F1` | **No fast one-command gate.** `run_all_tests:233-241` calls `require_command docker` (plus `mix`, `cargo`, `python3`, `make`) unconditionally before any group runs — yet `:6` documents Group A as "no Docker; fully disjoint". No `--fast`/`--group` flag. **No root `package.json` at all.** `tinytill/package.json:17` `validate` chains twelve guards before typecheck/lint/test, two of which `cd system-tests`. An agent wanting a 10-second answer must hand-assemble `npx tsc --noEmit && npx jest`. | **High** | Add `run_all_tests --fast` (Group A, no Docker prereq) plus a root `package.json` delegating `test`/`typecheck`/`lint`. **S.** |
| T-7 | `T2`, `T15` | `run_slow_gui_tests:139-144` — `run_ios_native_tests()` prints a message and `return 0` unconditionally; `:153` then prints "All slow GUI test steps completed". Compounding: `.../merchant-app/ios/run_native_tests.swift:10-12` re-declares `SecureSigningModule` inside the test file — 291 lines asserting against a **duplicate** of the production module, which could pass while the shipped module is broken. | Medium | Make the step fail loudly or report SKIPPED in the tally; point the Swift test at the real module. A step that cannot go red should not print into a success line. |
| T-8 | `K1`, `P1` | `tinytill/system-tests/CLAUDE.md:9` states "Tests exercise the same `useCases` functions the merchant app calls" — stale; the suite converged on `createEngine` and the `useCases`-era `HeadlessClient` was deleted. `:26` gives `curl http://localhost:3001/` as a health precondition; **nothing binds 3001** (`docker-compose.yml` binds `${TT_SERVER_PORT:-3000}`). A loaded orientation file handing agents a false precondition and a wrong seam model. | Medium | Fix both lines. **S.** |
| T-9 | `T22`, `V5` | **276 of 544 scenarios (51%) are `@todo`** and excluded by the default profile (`tinytill/system-tests/cucumber.js:105`); 18 feature files are `@todo` at feature level. This is **documented and deliberate** (`features/PRODUCT_SPEC.md:11-14`, spec-ahead with a `full` parse profile) and the spec-ahead scenarios cite their source docs, which is the good form. The risk is that a corpus this good-looking reads as *coverage*. | Medium | Have the `full` profile emit live-vs-`@todo` counts per feature, so the 51% is a tracked number rather than one each reader re-derives. |
| T-10 | `T20` | `tinytill/docs/DEV_WORKFLOW.md:57` calls `docker-compose.test.yml` the "source of truth" for the full suite; it is referenced by **no runner** (`run_all_tests` uses `docker-compose.yml`) and survives only in prose and two paths-filter globs in the disabled CI. | Medium | Delete it and correct the doc, or wire it in. |
| T-11 | `T14` | Two independently-maintained GUI drivers cover the same fresh-onboarding journey with no documented division of labour — `tinytill/qa-playbooks/playbooks/fresh-onboard.ts` vs `.../gui-tests/maestro/flows/onboard.yaml`. `qa-playbooks/README.md:5-9` never mentions Maestro; `docs/qa/QA_PLAYBOOKS.md` has zero occurrences of it. Only Maestro is gated. | Low | Document the split, or retire the overlap from the ungated tier. |
| T-12 | `T22`, `T10` | `system-tests/features/getting-paid-cross-product.feature:18` — `Given the Overlay backend and fake OB bank are running` is exactly what `tinytill/system-tests/features/GHERKIN_STYLE.md:41` forbids. There is **no style doc at all** under `overlay/system-tests/features/` or `system-tests/features/` — the style is followed by imitation. | Low | Add a one-line pointer to `GHERKIN_STYLE.md` from both trees; move the step into a `Before` hook. |
| T-13 | `P7` | Four dead `mobile:detox:*` scripts (`tinytill/package.json:71-74`) delegate to merchant-app targets that no longer exist; no detox config remains. `run_slow_gui_tests` labels Maestro `STUB — not yet wired to CI` at `:13,26` while `:86` says `REAL`, `:98-132` implements it and `:150` runs it unconditionally. | Low | Delete the dead scripts; fix the contradiction. |
| T-14 | `T15` | `.../merchant-app/__harness__/pricing-engine.harness.ts:38` gates a pure-arithmetic check behind an emulator boot; `tinytill/docs/qa/GUI_TEST_STRATEGY.md:27-29` forbids exactly this. **Low, not a clean violation:** the header gives a legitimate device-only reason (proving the domain core runs under the real Hermes VM). The narrow finding is that the emulator-free `hermes-smoke` tier (T-5) already proves that, so it could move down a tier. | Low | Move down a tier once T-5 is gated. |

---

## A — Architecture & navigability (Partial) + change hygiene (Strong)

Verified strengths: the declared dependency direction holds exactly (`tinytill-shared` zero internal deps;
every `tinytill-node-adapters` import inside engine source is under `__tests__/`); **the TinyTill/Overlay
org-identity boundary is held** — no Overlay org-model term appears anywhere in TinyTill source, and Overlay's
org tree crosses only as a typed DTO with a single behavioural read of one capability flag; three excellent
crystallised gates, each with a `.probe.mjs` companion proving it can fail — including
`check-engine-ambient.mjs`, which runs a real engine journey under **poisoned globals** to catch transitive
ambient reach a static gate cannot see; 32 `TODO\|FIXME\|HACK` across all product source, zero in `overlay/`;
28 `CLAUDE.md` / 28 `AGENTS.md`, all symlinks, none missing.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| A-1 | `P11`, `P7` | Root `CLAUDE.md:42` asserts the 800-line cap is "repo-wide, **gate-enforced**". No workflow invokes `validate`, `check:max-file-lines`, or `lint`; `npm test` is bare `jest` with no `pretest`; no husky/lint-staged. **Five structural gates plus ESLint are honour-system only.** The authors already fixed this failure mode three lines away — `ci.yml:175-179` reasons about "a gate by convention only" for the journey spine — and never applied it to `validate`. **(×2 — see T-1)** | **Critical** | Add a `structural-gates` job running `npm run validate`. Highest value per unit effort in this audit. **S.** |
| A-2 | `P15`, `F1` | `tools/lib/file-size-ratchet-config.mjs:24-27` — `SOURCE_EXTENSIONS` omits **`.py`, `.sh`, `.sql`**, so those files are never listed. `nano-emv/tools/check-kb.py` is **7,728 lines** (9.7× the cap), hand-authored, 97 top-level defs, and its own docstring at `:3-4` calls it "intentionally lightweight". It is agent-facing KB tooling — exactly the context tax the gate exists to prevent. Also unseen: 959, 703, 624, 617, 514-line files. | **High** | Add the three extensions, `--sync` once to grandfather, then split `check-kb.py`. **S** to scope, **M** to split. |
| A-3 | `P16` | `tinytill/packages/tinytill-backend/db/schema.sql:2` — "Pre-launch: full replacement, not a migration." One `.sql` file, no migration runner; `:681-691` documents that `migrate` runs `psql -f` and **continues (exit 0)** on every error — "there is no migration engine and no drift detection." Already bitten: commit `062f1b5e` — `invitations_role_check` never learned the `junior_manager` tier, `POST /v1/invitations` → 500, and the commit body states the tiers structurally could not catch it because handler tests run against a mocked pool. The sanctioned remedy is a hand-written "healing" block — a prose convention in a SQL comment, not a check. `schema.sql:688` already refers to a **pilot** volume. | **High** | Add schema-drift detection to `migrate` — even a checksum against a `schema_meta` row that fails loudly. **M.** |
| A-4 | `A1`, `P7` | `tinytill/packages/tinytill-engine/src/overlayPayments.ts` is a hand-maintained structural-subset copy of `overlay/react-native-sdk/src/index.ts` (247 vs 368 lines, 190 diff lines). The design is deliberate and mutually acknowledged — but **it has already drifted**: `OverlayRefundSubmitted` exists only in the TinyTill copy, self-labelled at `:160` "unused by TinyTill today". `overlay/react-native-sdk/` has **zero test files**, while its sibling `wallet-react-native-sdk/` has three wire-vector assignability suites. **The cross-system seam — the higher-stakes of the two — is the one without the guard**, and the only place the type sets meet is the 20-minute Docker Cucumber tier. | **High** | Give `overlay/react-native-sdk` a wire-vector suite copying the proven sibling pattern; pin the engine's subset at the fast tier. Delete the dead type. **M.** |
| A-5 | `K6`, `P11` | `CLAUDE.md:17-34` presents TinyTill and Overlay as separate with exactly two seams — but `tinytill/package.json` declares `workspaces: ["packages/*", …]` and **three of the eight packages under `tinytill/packages/` are Overlay's** (`@overlay/fake-ob-uae-demo-links`, `overlay-fake-bank-app`, `overlay-wallet-app`), hoisted into TinyTill's `node_modules` and lockfile. Documented only at `knowledge/architecture/system-map.md:82`, one link away from the file every agent loads. **Not a model leak** — those three depend only on other `@overlay/*` packages. | Medium | Mirror the fact inline next to the two-seam claim. **S.** |
| A-6 | `P1` | Root `CLAUDE.md:76-77` documents the deleted `design/` directory — the only broken link in root. **(×3 — see K-2)** | Medium | See K-2. |
| A-7 | `P1` | `tools/file-size-ratchet.json` `_comment` instructs agents to run `--tighten` to regenerate `"baseline"`; `_comment_rework` points a stuck agent at `--repin`. Both are false — `tools/check-max-file-lines.mjs:217-220` retires all three flags with **exit 2**, and the `baseline` key no longer exists (it is `legacyCeilings`). Root `CLAUDE.md:51` states it correctly — but the file an agent opens *when the gate fails* is the wrong one. | Medium | Rewrite the two `_comment`s. **S.** |
| A-8 | `P1`, `K1` | `knowledge/engineering/build-test-and-qa.md:65` describes `npm run validate` as "Typecheck plus unit tests." It is fourteen steps including four structural gates and two probe suites. An agent orienting via the KB cannot learn where the structural gates live — which is also why nobody noticed they are absent from CI (A-1). | Medium | Correct the description. **S.** |
| A-9 | `K1`, `F3` | Root `CLAUDE.md` has **zero** mentions of `tasks/` (163 docs, 3.5MB), `system-tests/`, or `reports/`. `system-tests/` carries the **only** cross-system Gherkin suite and the sole runtime proof of the TinyTill↔Overlay seam; it has its own `CLAUDE.md` + symlink, and nothing links to it. | Medium | Link all three from root. **S.** |
| A-10 | `P5`, `F9` | `tinytill/packages/tinytill-engine/src/index.ts` — 334 lines exporting **261 symbols**, every one a compatibility surface. *Counter-evidence weighed:* the verb families behind it are genuinely deep (`api/orders/refunds.ts` 730, `core.ts` 599, `lifecycle.ts` 588), so this is a wide-interface finding, not a shallow-module one. | Medium | Split runtime API from types, or re-export types under a `/types` subpath. **M.** |
| A-11 | `P1` | `CLAUDE.md:47` "~36" vs 32 actual. **(×2 — see K-8)** | Low | See K-8. |
| A-12 | `V5` | `engine.overlay` is production code with no production caller — `adapters.overlayPayments` is supplied only by test wiring; the device app deliberately does not wire it (`appEngineOptions.ts:85`, `observeSettlementEnabled: async () => false`, fail-closed). Honestly declared and fail-closed, so **Low** — recorded only so the audit does not mistake `api/overlay.ts` for exercised device code. | Low | None. |
| A-13 | `P7`, `A1` | The dependency-direction invariant that `system-map.md:100` calls "an architectural boundary, not just build hygiene" has **no gate**, while visual design drift has three. | Medium | Crystallise a ~40-line gate over `package.json` deps + import scanning. **S–M.** |

**Change hygiene — Strong.** 55 of 60 non-merge commits carry a ≥3-line body (median 23 lines); subjects
state the behavioural claim, not the file touched. **20 of 23** `fix|feat` commits carry tests in the same
commit; the three that do not are defensible. Commit `062f1b5e` is a model of `P4`+`V1`: root cause, why each
test tier structurally could not see it, the RED→GREEN live-Postgres proof, live end-to-end verification, and
a sweep of every other role-bearing CHECK. Only concern (`P5`, Low): two wave merges at 247 and 201 files —
deliberate and consistent with `O6`, not scope creep.

---

## O — Observability & runtime traceability (Partial)

**Four unrelated id schemes exist and none survives more than one hop.** No single filter follows a
settlement or a refund — the repo's money paths — across the systems it is built from. Not Weak, because the
RN→Node corridor is real, production-wired and *crystallised*
(`.../gui-tests/support/failureReport.ts:103-117` writes a trace-filtered `backend-trace.log` on every GUI
failure; `gui-tests/unit/traceEvidence.unit.test.ts:23-44` pins id-extraction against a dirty multi-run
logcat buffer — `P7` done properly). **Progress since the repo's own 2026-06-15 audit**
(`knowledge/engineering/promode-methodology-audit-2026-06-15.md:177-187`): its "successful settle is not
filterable" finding is **fixed**; its other three persist ~2 months.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| O-1 | `P9` | **The one sanctioned cross-system rail is untraceable end-to-end.** Client: `.../rnOpenBanking.ts:120-122` and `.../nodeOpenBanking.ts:120-122` send only `content-type` — no `traceparent` — while the *same app* attaches it correctly to its own backend at `rnBackendGateway.ts:221-222`. Server: the money-moving unknown-outcome paths carry no correlation id — `overlay/backend/lib/overlay_backend/settlement/rail.ex:144,156,444` ("rail unreachable; instruction for invoice … left initiated"), `refunds/rail_money_back.ex:95`. `worked_queue/scheduler.ex:44` is the **only `Logger.error` in the entire Overlay backend** and carries no id and no queue item. | **Critical** | Attach `traceparent` at the two adapters (the codec and `TraceContext` already exist and are already threaded there) and have `Plug.RequestId` honour it. **S** — this single change joins the two systems. |
| O-2 | `P9`, `F1` | `overlay/backend/config/dev.exs:75` — `format: "[$level] $message\n"`, commented "Do not include metadata nor timestamps in development logs". Prod is correct (`config/config.exs:51-53`, `metadata: [:request_id]`) and `endpoint.ex:59` mounts `Plug.RequestId`. **The id is minted and then discarded precisely where local debugging happens.** | **High** | Delete the `format:` override. One line; highest leverage-to-effort in this dimension. |
| O-3 | `P9` | `grep -rn "Logger" overlay/backend/lib/overlay_backend_web/` → **0 hits**; `Logger.metadata` across `overlay/backend/lib` → **0 hits**. No controller, channel or LiveView logs anything, so `request_id` decorates only Phoenix telemetry — filterable to "a request happened", never to what it did or why it failed. | **High** | Add `request_id`-bearing log lines to the settlement/refund error paths, reusing the existing `trace_id/2` token from `merchant_up_events.ex:719`. **S.** |
| O-4 | `P9` | `tinytill/packages/tinytill-backend/src/agent/agentSocket.ts` — **0** `console.*` and **0** `traceTag` across the whole `src/agent/` directory. `server.ts:80` mounts `traceLoggerMiddleware()` on Express HTTP only, so the WS upgrade bypasses it. A `conversation_id` exists in the protocol (`agentSocket.ts:16`, threaded at `:86`) and is never logged. A long-lived, tool-dispatching device↔backend seam, completely dark. | **High** | Mint/read a trace at handshake, bind `conversation_id`, log arrival/outcome per frame. **M.** |
| O-5 | `P9` | **Architectural block, not an omission.** `overlay/core/src/ports.rs:77-82` — `trait HttpClient { post_json(path, body_json); get(path) }` has no header parameter, so the engine holds a real per-request id (`till-sdk/src/event_interface.rs:273`, `wallet/src/event_interface.rs:154`) and **physically cannot pass it to the transport**. Same at both UniFFI seams. **No Overlay production crate depends on `tracing` or `log`** — zero log statements in `core/`, `wallet/`, `till-sdk/`, `tap-apdu/`, and both bridges. No call-site discipline fixes this. | **High** | Add a header parameter to `HttpClient` and both `BridgeHttpClient` traits; adopt `tracing`. **L** — the architectural unblock for O-5 and O-9. |
| O-6 | `P9` | `nano-emv/crates/platform-bridge/src/coordinator/coordinator.rs:42-46` defines a greppable per-transaction `txn_id` threaded into ~20 log lines — but `:38-40` records it was retired from the public UniFFI surface, and `TerminalEvent`, whose doc-comment at `terminal/state.rs:52` calls it a "structured event for logging/diagnostics", has `{timestamp_ms, kind, msg}` and **no id**. `AndroidTerminalObserver.kt:21-26` therefore emits Kotlin lines that cannot be joined to the Rust lines from the same tap. | **High** | Add a correlation field to `TerminalEvent`. **M** — small record change, unblocks the whole mobile tier. |
| O-7 | `P9` | `overlay/backend/lib/overlay_backend_web/channels/onboarding_channel.ex:35-36` accepts and faithfully echoes a client `request_id` on every down-event including the rejection path — genuinely good propagation — but the file has **0** `Logger` calls. The correlation exists on the wire and in no log on either side. | Medium | Log the echoed id on both ends. **S.** |
| O-8 | `P9` | `nano-emv/crates/tms-cli/src/http.rs:53-58,101-108,153,197-200` sends no id; `:59-80` reads `status()` and `bytes()` and **never touches `headers()`**, discarding the `x-request-id` TMS echoes (`tms/lib/tms/endpoint.ex:13`, pinned by `tms/test/tms/endpoint_test.exs:34`). The server side of this join is built and tested; the client throws it away. | Medium | Read and set it. **S.** |
| O-9 | `P9` | The stdio actor envelope's `id` is `String(++this.seq)` — a per-child-process counter (`overlay/react-native-sdk/src/node.ts:198-199`) — and `overlay/system-tests/src/bin/overlay_wallet_actor/wire.rs:56-62` (`without_type_and_request_id`) **deletes** the engine's real `request_id` from the down-event. Two error paths emit an empty id (`overlay_till_actor/main.rs:40,51`, `overlay_wallet_actor/main.rs:42,53`), which also hangs the Node host's `pending` map — a correlation defect that is simultaneously a liveness bug. | Medium | Carry the engine id through the envelope; fix the empty-id error paths. |
| O-10 | `P9`, `D3` | Adoption is otherwise good — 87 `traceTag` sites, 43 of 53 `console.error/warn` in `handlers/`+`routes/` tagged. The 10 untagged are one coherent cluster: `handlers/loyalty-pass-registration.ts:63`, `loyalty-metrics.ts:29`, `loyalty-join.ts:54`, `loyalty-redeem.ts:45,96`, `loyalty-pass-get.ts:43`, `activation-metrics.ts:45`, `chainAppendHooks.ts:103` (the chain-append failure path — load-bearing), `status.ts:51`, `routes/devDataRoutes.ts:164`. | Medium | Tag them; the helper exists and 43 siblings use it. **S.** |
| O-11 | `P9` | NanoEMV 401s log nothing (`tms/lib/tms/plugs/http_signature.ex:62-65`, `api_identity.ex:80-87`, `mtls_auth.ex:35-45` — three of four don't even `require Logger`). On MQTT `Plug.RequestId` does not apply: 12 id-less error sites in `tms/lib/tms/mqtt/handler.ex`. The advertised join key `ref` is logged Rust-side at `tms-client/src/lifecycle/attestation.rs:108-115` with a comment saying it exists "so an agent can join client+backend traces", but TMS logs it **only on the error arm** (`handler.ex:324`) — so the advertised join fails on every success path. | Medium | Log `ref` on the success path at `handler.ex:202`. **S.** |
| O-12 | `P9` | `nano-emv/crates/emv-core` has 8 `log::debug!` sites, none carrying an id; the kernel's real identity `TransactionLog.transaction_id` (`logging.rs:36-41`) is **never constructed in production** (`transaction/mod.rs:791` passes `None`). The sink is installed under `#[cfg(target_os = "android")]` only, so on iOS these lines go nowhere. `no_std` genuinely constrains this — **Low**, but it should be a *stated* constraint, not a silent one. | Low | State the constraint in `nano-emv` orientation. |
| O-13 | `F8`, `P7` | `tinytill/system-tests/src/overlay-refund-cross-product.test.ts:99-101` wires a `NodeLogger` with a comment saying the trace is "greppable against the backend's `[trace=…]`/`caused_by_client_seq`" — and the file contains **no `expect()` touching trace, log, `refund_ref`, or `caused_by`**. The correlation is narrated, not asserted; it can rot green. | Low | Assert the join. **M.** |
| O-14 | `K1`, `P7` | **Four id schemes, no map**: `traceparent`/`trace_id` (TinyTill), `x-request-id`/`request_id` (Overlay + TMS HTTP), `merchant:{id}#{client_seq}` (`merchant_up_events.ex:719`), `refund_ref`/`leg_idempotency_key` (the rail), plus `txn_id`, `ref`, and the actor counter. No knowledge node says which id governs which hop or how to pivot — so the pivot is rediscovered from source every time. That is exactly the `F1` cost this dimension exists to prevent. | Medium | Write the id map as a knowledge node; crystallise a boundary-inventory test that fails when a new outbound call site lacks a header. **M.** |
| O-15 | `P9` | `tinytill/packages/tinytill-merchant-app/src/api/client.ts:21-27,55-57` — legacy `ApiClient` sets no trace header. Flagged in the 2026-06-15 audit, still present; now imported nowhere. | Low | Delete it. **S.** |

**Considered, not blocking (`R5`):** `overlayRefundCore.ts:317`'s `trace_id: ''` is a considered design choice
(`nodeLogger.ts:66-74` treats `''` as "not provided"; the rail correlates on `refund_ref`); the backend's
`console` monkey-patch is stylistically poor but keeps the tag greppable; Overlay logging accept/refuse at
`Logger.warning` is documented as deliberate so success survives production log levels.

---

## D — Design references & visual conformance (Strong)

The most developed reference-conformance practice audited against this doctrine, built past what the doctrine
asks: the `claude-design` CLI speaks the wire protocol with **no LLM in the loop**
(`.claude/skills/sync-design-assets/SKILL.md:11-13`); the offline verify layer is forbidden the network
(`tools/check-design-drift.mjs:5-7`); the gate at `tools/design-conformance.mjs:1-20` is essentially the
doctrine's own spec, independently derived — content-cropped, text-masked pixelmatch + mean ΔE2000 → DFS,
named profiles, contact sheet, deliberate-failure probes proving **both** red and green, ~15 unit-test files;
tolerance is *engineered*, and the wallet profile was re-floored **tighter** when masking made the old floor
stop discriminating — the opposite of the over-strict-gate failure mode. `theme:check:strict` gates the
shipped RN theme against the **reference CSS**, not the token doc, and it **is** in `validate`. **No visual
orphan found.** The deprecated monolithic lookbook is gone, not lingering.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| D-1 | `T30` | **Nothing pins an approval — or a conformance PASS — to a reference version.** `design-pins.lock.json:4` — `"pins": {}`; zero `@design-ref` annotations exist in either scan root, so the drift gate **structurally cannot go red**. `tools/lib/conformance-run.mjs:57-88` records `area`/`profile`/`generatedAt`/`dfs`/`pass` but **no reference hash, etag or version** — a passing screen carries no record of *which* reference it passed against. When a reference moves, no screen flips to stale-approval. The repo has diagnosed this itself (`KANBAN_BOARD.md:1527` "every 'drift clean' claim since the pin file emptied is coverage-free") and ruled on it (`:1458`, owner 2026-07-29); it remains open. | **Critical** | Two halves. (b) first: add `referenceHash` to `buildReportJson` (`conformance-run.mjs:62`) — ~5 lines, and every future report becomes an approval pin. (a): execute the standing owner ruling, annotate the wallet screens and `--accept` the lock. **M.** |
| D-2 | `T25`, `T30` | **A mirrored reference has diverged from its recorded provenance, undetected.** `tinytill/design-reference/menu/PROVENANCE.md:13` records `content_hash: 0f19c788…` (2026-06-22); the live dir recomputes to `360f779f…`. Cause: `menu/lib/colors_and_type.css` was edited in-repo on 2026-06-27 (`ac1f1faf`) and 2026-07-03 (`a737d8ad`), both after the last provenance refresh, and `PROVENANCE.md` was never touched again. **Not the naive hand-edit** — the mirror-as-authoring-surface pattern is legitimate here (edits publish UP, etag-guarded). The defect is that these two edits have **no recorded UP-sync**, so truth is forked until proven otherwise — and the file is a token source. | **High** | `claude-design pull` into a scratch dir, compare, then push UP (etag-guarded) if the cloud lacks them — never revert; the edits were deliberate. Refresh `PROVENANCE.md`. **S.** |
| D-3 | `T27`, `P7` | **`PROVENANCE.md`'s `content_hash` has no consumer.** Repo-wide, it appears only in `tools/design-hash.test.mjs:139-140` (fixtures) and a comment. **No script, gate or CI job verifies a recorded provenance hash against its live dir.** The two guards are correctly *separated*, but the sync-side guard only bites at push time — nothing answers "has this mirror diverged?" on a read. This is the structural cause of D-2. | **High** | Crystallise a `design:provenance` check — `design-hash.mjs` already computes it; the check is a loop over `DESIGN_AREAS` plus a red/green probe. Offline and zero-dep, so wire into `validate`. **S.** |
| D-4 | `T26` | The conformance gate runs on **no automated tier**: `validate` (`tinytill/package.json:17`) omits `design:drift` and `design:conformance`; no workflow or `run_all_tests` invokes either. `design:conformance` needs an emulator, so its surgical/periodic placement is a defensible call — but `design:drift` is offline and sub-second, and is absent purely because it currently has nothing to check (D-1). | Medium | Add `design:drift` to `validate` once pins exist. Leave `design:conformance` on its surgical tier — that is the right call. **S**, gated on D-1. |
| D-5 | `T29`, `PD12` | `tinytill/docs/product/VOCABULARY.md` (109 lines) is excellent on **domain** vocabulary — reserved verbs, a we-say/we-don't-say table, dated per-entry rulings — and its `## Copy voice` section bans *architecture* words. **No AI-slop tell list and no detection scan exist anywhere.** The only hype-tell list in the repo is inside a marketing skill (`.agents/skills/offers/SKILL.md:134`), not applied to reference copy. The frontmatter `last_verified` dates the document, not a tell list, so the "dated" requirement is unmet in substance. Nothing auto-fixes, so the detection-only rule is not violated. | Medium | Add a dated banned machine-voice section plus a **detection-only** grep scan over reference copy and the i18n catalog. The existing probe pattern gives it a red/green proof for free. **S.** |
| D-6 | `T24`, `T29`, `K8` | Overlay has references, a design-system mirror named "the styling/token authority for Overlay" (root `CLAUDE.md:70`) and a tightened owner-ruled conformance profile — but **no `overlay/docs/product/`**, no `DESIGN_SYSTEM.md` reconciled up from it, and no `VOCABULARY.md`. `T24`/`T29` coverage is TinyTill-only while a second product is actively gated and ships consumer-facing copy through six reference canvases. | Medium | Stand up `overlay/docs/product/` with both. Transcription-with-rationale, not invention — the reference copy is already the truth. **M.** |
| D-7 | `T24`, `T23` | `tinytill/docs/product/DESIGN_SYSTEM.md:60` self-describes as "**Repo source-of-truth — to be synced UP, never down**" and calls tokens "the normative what" (`:129`). Substance is right — the authority order at `:71` is reference → doc → theme, and nothing gates on it — but for the `design-system-tinytill` area the doc **outranks its own mirrored reference**, which it declares "currently STALE… an outdated, iOS-first, reverse-engineered snapshot. Do not treat it as authority" (`:62-68`). That inverts `T23` for one registered area. Note the correct `T24` framing exists only in the **staged, uncommitted** `CLAUDE.md:130`, so the committed repo does not yet carry it. | Medium | Refresh the cloud project from the doc and re-pull, or deregister the area until it is truth again — a registered reference agents are told not to trust is worse than no entry. Then soften `:60` to match `:71`. **M** + **S.** |
| D-8 | `T23` | `tools/design-areas.mjs:14-19` states that `menu`, `external-order-channel` and `table` "still have their own per-area mirror" — but both `external-order-channel` and `table` resolve to `tinytill-main` after the 2026-08-03 convergence, and `tinytill/design-reference/table` **does not exist**. This is the file agents read to resolve a reference. | Low | Correct the header. **S.** |

*Unresolved, not asserted:* `design-systems/tinytill` recomputes `71928049…` vs recorded `b32c3769…`, but the
record's `file_count` line reads "41 text files + 4 binary `.jpg` assets" fetched out-of-band, so the recorded
hash is plausibly text-only and pre-binary. **Could not be settled from the record — which is itself evidence
for D-3.**

---

## F — Framing & traceability (Strong)

The most complete `PD5` hierarchy expected in a real codebase: all five layers exist and are named as a
hierarchy in the docs themselves (`knowledge/strategy/index.md:77-90`). **The `PD4`/`F8` discipline is a model
instance and should be cited as one:** `knowledge/strategy/index.md:75` opens with "zero customer interviews…
the thesis is presented *with its falsification tests attached*", `:140-151` gives four named falsification
metrics with consequences, and `knowledge/product/consumer-personas.md:43-44` states "no consumer research
yet — zero interviews, zero intercepts" while attaching a validation path to **every** need claim.
**No silent user-need assumption was found** — this dimension's highest-severity class is absent. `PD6` is
actively resisted (`overlay-wallet-spec-plan.md:229-230` refuses a new top-level goal in as many words); four
goals plus one sub-goal, no sprawl.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| F-1 | `PD3`, `PD5`, `A1` | **The canonical persona page contradicts its own cited research, and downstream design has already forked to the other side.** `knowledge/product/coffee-shop-operations-research.md:109` issues an explicit HIGH-confidence "Correction to apply to the persona doc" — soften Profile-A's owner-operator-on-the-floor framing for a UAE-first POS. Never applied: `knowledge/product/customers-and-personas.md:93` still reads "often owner-operator, frequently on the floor" and contains **zero** references to the research doc. Meanwhile `tinytill/docs/product/DESIGN_AGENT_OPERATIONS.md:60` has already built a seven-value-prop catalog on the research's picture ("frequently **off** the floor"). The research doc says "until integrated, treat the persona doc as canonical" — so the canonical page is authoritative while carrying the framing its own evidence disputes. The persona page states the stakes itself (`:58`): "when a persona detail is wrong, every judgment that leaned on it is suspect". | **High** | Apply the correction (three archetypes, UAE-modal off-floor), or record an owner ruling rejecting it. Link both pages bidirectionally and re-check the ~7 feature docs leaning on Profile A. **M** — highest priority in this dimension; it is the layer that propagates into the entity model. |
| F-2 | `PD5` | **A delivered, owner-ruled v1 feature is absent from the ratified scope authority.** `V1.md` contains **zero** mentions of park / open-ticket / tab, yet `DONE.md:1252` records the 2026-07-22 ADR: "park/tab IS v1, cross-till within venue, pre-tender void audit IS v1" — delivered across engine, GUI and 13 scenarios. `V1.md` is not frozen (rulings through 2026-08-04 at `:122`), so this is drift. Three chain breaks compound: `parking-and-resuming.feature` is the **only** one of 74 features not indexed in `PRODUCT_SPEC.md`; there is no `knowledge/product/` feature-definition page for park, unlike every other v1 area; and `V1.md:30-31`'s promise that every IN-v1 line traces to the wedge goal therefore does not cover it. | **High** | Not an orphaned feature — a **scope-doc regression**: the ruling landed in the ADR log and the board and never propagated up. Add the V1 row + trace, the `PRODUCT_SPEC` index line, and the feature-definition node. **S.** |
| F-3 | `PD5`, `F8` | **NanoEMV's entire upward trace cites parent paths that do not exist.** `nano-emv/docs/GOALS.md:45-52` sets the right discipline ("every non-obvious claim cites a path in the parent repo so it can be re-verified") — then cites `overlay-mono:docs/EXECUTIVE_SUMMARY.md` (`:89,93,100,218`), `docs/PRODUCT_REQUIREMENTS.md` (`:105,147,149,155,187,208,212,225`), `docs/product/DECISIONS.md` (`:101,127,220`), `docs/IMPLEMENTATION_PLAN.md` (`:152`). Repo root `docs/` holds only `docs/opinionate/ALIGNMENT.md`; the real files are `knowledge/product/executive-summary.md` and `tinytill/docs/*`. So the north-star product's upward trace is unfollowable, with stale line anchors on top. These are plain-text citations by design, so `knowledge:check` structurally cannot catch them. **(×2 — also raised by the marketing assessor)** | **High** | Rewrite the ~14 anchors to real paths and drop the `:<line>` precision in favour of section anchors — it rots silently and buys nothing. **S.** |
| F-4 | `PD5`, `P4` | **33 of ~45 docs in `knowledge/architecture/` have zero** reference to a goal, persona or strategy node. Two prove the bar is cheap and achievable: `overlay-refund-reversal-design.md:123` and `overlay-spare-connector-design.md:145` each carry a two-line "Goal (traced up)" block. The zero-link set includes the load-bearing entity-model docs — `order-payable-payment.md`, `identity-auth-and-actions.md`, `overlay-payment-state-model.md`, `event-chains-and-provenance.md` — i.e. exactly the `A1` layer where a wrong assumption is most expensive. Interpretation: a convention adopted late and applied to new docs only, not goal sprawl. | Medium | Copy the existing two-line form; scope it to the entity-model set first, let the rest accrete. **M.** |
| F-5 | `PD5`, `V5` | `overlay/system-tests/features/` has 11 feature files and **no `PRODUCT_SPEC`-equivalent index**, unlike TinyTill. Coverage is uneven as a result: `golden_ticket.feature:1` cites its persona properly; `merchant_onboarding.feature:1` opens straight at `Feature:` with no header, narrative or upward link. This matters more than the TinyTill equivalent, because Phase 2 is where the entirely unvalidated consumer assumptions live. | Medium | Add the index on the TinyTill template; backfill four headers. **M.** |
| F-6 | `PD5` | `knowledge/strategy/index.md:86` renders the FEATURE DEFINITIONS layer as `docs/PRODUCT_REQUIREMENTS.md`; the file is at `tinytill/docs/`. Same class as F-3, same blind spot — it sits inside a fenced ASCII diagram, invisible to the link checker. `KANBAN_BOARD.md:11` has the mirror-image cosmetic defect. | Low | Fix. **S.** |
| F-7 | `F8` | `knowledge/conventions.md:35` reads `last_verified: YYYY-MM-DD` (and `:41` `accessed: YYYY-MM-DD`) — the one file governing freshness metadata for 100+ knowledge pages is the only one with no freshness date. | Low | Fill it; add `YYYY-MM-DD` placeholder detection to `knowledge:check`. **S.** |

---

## M — Marketing traceability (Partial) — **dimension applies**

`knowledge/strategy/index.md:73` declares itself "the front door to the top of the document hierarchy —
*goals → marketing → feature definitions → feature tests*", `:83` names its marketing children, and
`pitch/index.html` (66KB investor deck) is externally publishable via `share/manifest.mjs:60`. The knit is
deliberately built and unusually honest: every strategy node links up (`positioning.md:192`), personas are
**cited not forked** (`positioning.md:106` "Owned by Customers And Personas — do not duplicate"), evidence is
graded with dated primary sourcing, and `go-to-market.md:41` refuses to invent a channel plan it has no
inputs for — `PD4`/`V5`/`K5` executed properly.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| M-1 | `mk-platform-doctrine-time-pinned`, `F8` | **The publish transform strips the deck's own honesty qualifier.** `DECK_ALIGNMENT_PLAN.md:30-35` records fix A2 — the blanket "~2%" claim qualified as credit-card-specific because UAE domestic debit interchange is already capped near 0.75%. That qualifier lives at `pitch/index.html:998`, inside `.yc-notes-text` → `.yc-notes-band` — and `share/manifest.mjs:82` **strips `.yc-notes-band` on publish**. The published deck ships slide 8's headline (`:961`, "Merchants pay ~0.5% instead of ~2%") with the correction that made it defensible removed. Fix A3 does *not* have this problem — it was applied on-slide as well. That asymmetry is the defect: an alignment fix landed in a layer the publish step deletes, and nothing in the pipeline could detect it. | **Critical** | Move the qualifier onto slide 8 beside the headline. Then add a `share:build` check that fails when a claim-qualifying phrase exists **only** inside a stripped selector — the class of bug, crystallised, not just this instance. **S** + **M.** |
| M-2 | `PD5`, `PD4` | **Four self-flagged deck overclaims, open 2+ months, and the flag never reaches the artifact.** `DECK_ALIGNMENT_PLAN.md:46-66` names four Phase-2 capabilities presented as live and poses an owner decision — noting at `:66` that the equivalent flag in the *prior* alignment plan "was never executed". Dated 2026-06-15, still open. All four claims remain (`pitch/index.html:516,576,578,775,833,961`) and the shipped state contradicts them on the repo's own ratified authority: `V1.md:120` "Card stays non-integrated in v1"; `card-payment.feature:7-10` "the on-phone card TENDER remains post-v1", running against a `FakeProcessor`; `taking-payment.feature:77-78` `@todo @phase2`; `V1.md:118-119` Smart Tap and the wallet explicitly OUT. The honesty framing exists only at `knowledge/strategy/pitch-deck.md:50-64` and reaches neither the HTML nor the published file. | **High** | A declared, owner-owned narrative choice — not concealment. Put it back as a **decidable** choice (keep vision voice + a data-room answer sheet, vs a phase-separation pass), each with its cost. A positioning one-way door: `chief-marketing-officer` drafts, main agent ratifies. **S** to surface. |
| M-3 | `K5` | `knowledge/strategy/index.md:198` names `pitch-deck.md` "the deck's canonical source markdown … rendered to `pitch/index.html`" — but `pitch/CLAUDE.md:23` says "Most deck content is **hardcoded HTML sections**", and `DECK_ALIGNMENT_PLAN.md:27,34,41` records every fix as applied to **both**, with no generation step. M-1 is this drift already realised. | **High** | Generate the HTML from the markdown, or demote the markdown to "narrative record" and make the HTML the single home. **M–L.** |
| M-4 | `V5`, `PD5`, `PD3` | **Upward-orphan: Goal 3 — the riskiest number in the plan — has zero marketing representation.** `knowledge/strategy/index.md:136` states it (per-venue wallet-stamp add-rate) and `:147` grades it "the load-bearing, riskiest number… Falsifies the spine". `knowledge/product/consumer-personas.md` documents the persona properly and links *up*. Nothing links back: `grep -rn "consumer-personas\|priya" knowledge/strategy/` returns **zero hits**, and `positioning.md:106` scopes marketing to merchants only. The whole consumer-acquisition thesis rests on one unexamined sentence (`index.md:166`, let the merchant's incentive do the work) with no positioning, messaging, objection set or channel thinking behind the number the strategy calls its riskiest. | **High** | Add a consumer-side positioning node citing Goal 3 and `consumer-personas.md` — **or** record the decision that consumer acquisition is wholly merchant-mediated and needs no marketing layer. Either resolves it; silence does not. **M.** |
| M-5 | `V5`, `PD5` | **Upward-orphan: Goal 4a** ("powered by Overlay" host-wallet distribution, owner-ratified 2026-07-17) is a channel-portfolio decision that appears in the goals layer and nowhere else. `go-to-market.md`'s ORB scaffold predates it by six days (`last_verified: 2026-07-11`) and has no Borrowed/partner entry. The goal is honestly graded ("third-party demand is ASSUMED", with a validation gate). | Medium | Add a Borrowed-channel line citing `index.md:138` and inheriting its evidence grade. **S.** |
| M-6 | `PD6`, `PD5`, `K5` | **NanoEMV white-labelling is asserted as a business line in three places and traces to nothing.** "Also white-labelable for SoftPOS and dedicated terminals" appears at `README.md:10`, `knowledge/product/strategy-and-phases.md:48`, `knowledge/architecture/system-map.md:96` — three homes for one claim. No goal is kernel licensing; `positioning.md` mentions NanoEMV **zero** times; `pricing-and-business-model.md:91` models no licensing revenue. Related: README/strategy bill NanoEMV "**the north-star**" while `index.md:104` demotes it ("Card volume itself is not the business… the network is the business"). The strategy index reconciles this in-line, which is why this is Medium — but a reader arriving at README:10 gets the elevated billing without the reconciliation. | Medium | Reads as **the fourth guise** — the largest engineering subtree acquiring strategic billing the goals layer never granted. Defend the goal (mint it with an ICP and pricing model) or cut the claim from all three homes. **S** to cut / **L** to defend. |
| M-7 | `mk-platform-doctrine-time-pinned`, `mk-content-decays` | Dating discipline is present and good — `competitive-landscape.md:64` "All pricing accessed 2026-06-07" with confidence flags that "must not be softened", regulatory claims genuinely refreshed 2026-07-31, and `strategy-and-phases.md:64`'s 2026-08-01 Jaywan qualifier is **exemplary** (it flags that nothing is published about the exact capability the paragraph asserts). What is missing is the **trigger**: `grep -rniE "re-verify\|recheck\|expires"` across `knowledge/strategy/` returns nothing. Every competitor price is 2.5 months old with no cadence, and these are load-bearing — `positioning.md:188` names the quantified giveaway as one of only three honest pre-launch proof points. The corpus already proves the class moves (`competitive-landscape.md:113`, Fresha shifting to paid). | Medium | Add a `re-verify:` frontmatter field with per-class cadence (competitor pricing quarterly, regulatory on CBUAE events, scheme on AEP publication). Refresh the 2026-06-07 pricing now. **S** + **M.** |
| M-8 | `PD5`, `mk-grounded-creative-inputs` | `pitch/ONE_PAGER.md` is a shipping-grade artifact with no frontmatter, no sources block, and not one link to `knowledge/strategy/` or a persona. It contradicts itself: `:7` "accepts card taps on the phone itself" vs `:35` "NanoEMV is in EMV Level 2 certification prep"; `:13` "2.5–3% of every sale" unqualified — the exact defect A2 fixed in the deck, never propagated — while `:9` gets it right; `:21` "The UAE is the first market where this exists" flat, where the strategy layer restricts it to individual-debtor VRP and names a second unmet gate. Credit: `:35` is materially more honest than the deck. | Medium | Give it the same frontmatter + sources treatment; fix `:13` and `:21`. **S.** |
| M-9 | `F8`, `P1` | `share/manifest.mjs:82-88` strips four internal banners **by class**. The banner at `pitch/index.html:1096-1098` — "Owner-supplied metrics. The headline add-rate ships real or this slide doesn't ship" — carries **no class attribute**, so no transform matches it, and its text contains none of the `TRIPWIRE_BASE` tokens at `manifest.mjs:45-54`. It ships to whoever holds the link. | Medium | Class it `.yc-internal-only` (bump `expect` 2→3); add `Owner-supplied` to `TRIPWIRE_BASE`. **S.** |
| M-10 | `V5`, `M5` | ~45 marketing skills installed, **zero** marketing artifacts produced by them, and `go-to-market.md:41` correctly explains why there is nothing to execute yet — the stub is the honest position, **not a gap to fill with campaigns**. Recorded only because the staged install adds a *second* marketing lane. **(×3 — see K-5, I-7)** | Low | Route to the owner's one duplication decision. |

---

## S — Autonomy & security, Rule of Two (Strong)

**The repo performs essentially no autonomous runs, and no agent anywhere holds all three legs.** All three
workflows are `workflow_dispatch`-only with read-only `permissions:` and **zero** `secrets.*` references. No
cron or launchd job exists (`RUNBOOKS.md:1015` explicitly forbids one). No marketing loop is instantiated —
the `marketing-loops` skill and its `loop-guardrails.md` are doctrinally excellent (two-tier model,
always-escalate list, mandatory kill switch — a clean match for `mk-two-tier-loop-actions` and
`mk-loop-anatomy-or-liability`) but nothing has been built from them. No `--dangerously-skip-permissions` or
`bypassPermissions` anywhere. Codex pins `approval_mode = "approve"` on all 72 agent entries. Both staged
hooks are read-and-emit only: no writes, no exec, no network. `tinytill/scripts/demo-reset.sh` is an
**exemplary `E1` implementation** — double localhost guard, explicit `--yes`, and it prints exactly what dies.

| # | Slug | Evidence | Sev | Disposition |
|---|---|---|---|---|
| S-1 | `E1` | **The preview server binds every interface and serves the whole payments monorepo, private keys included.** `tools/preview-server.mjs:136` calls `server.listen(PORT, cb)` with no host → binds `0.0.0.0`. `ROOT` defaults to the repo root (`:30`); the traversal guard (`:89-92`) has **no extension allowlist** and unknown extensions fall through to `application/octet-stream` (`:107`). While it runs, `http://<lan-ip>:4321/overlay/fake-spare-bank/testdata/test_private_key.pem` returns a real `-----BEGIN PRIVATE KEY-----` to anyone on the network, as does `/tinytill/system-tests/testdata/wallet-pass/signer.key`. `.env` is gitignored — meaning real local provider credentials sit inside the served root. **Three `CLAUDE.md` files instruct agents to start this server.** Every one of seven sibling tools binds explicitly to `127.0.0.1` — the inconsistency is the tell that this is an oversight. | **Critical** | Bind to `127.0.0.1`, matching the seven siblings. **S** — one line. |
| S-2 | `E1` | Distinct from the bind: even on loopback, defaulting `ROOT` to the repo root gives a design-preview tool read access to `nano-emv/`, `overlay/`, and every key and testdata fixture. The tool's own docstring (`:9-12`) names three known subtrees as the reason for the default. | Medium | Allowlist `studio/`, `pitch/` and the `design-reference/` mirrors, or 403 non-allowlisted extensions. Crystallise as a test that a `.pem` path returns 403. **S.** |
| S-3 | `O11`, `E1` | Two standing autonomy grants with no per-action gate. (a) `mcp__argent` blanket-allowed in `.claude/settings.json:4` and `settings.local.json:9`, with `.gemini/settings.json:8` setting `"trust": true` on the same server; `.claude/rules/argent.md` additionally licenses raw `xcrun`/`adb` fallback, and `gather-workspace-data` surfaces `.env` **key names** into agent context. Clears only one leg (a *local* action), so **not** a rule-of-two breach — but an unreviewed standing grant to a surface that can drive a POS app. (b) auto-memory writes into `./.opinionate/memory`, inside the tracked tree and absent from `.gitignore`; in-repo is correct per `O35`, and the gap is that nothing scrubs merchant/financial identifiers or key material from what an agent writes. | Low | (a) Narrow the grant to the read/inspect tools; drop `"trust": true`. (b) Add a scrub rule naming what must never be written — **not** a gitignore, which would fight `O35`. **S** each. |
| S-4 | `O11`, `K4` | Preventive: the workflows are safe **as written**, and their `permissions: contents: read` is what makes them so. Re-enabling triggers without a rule-of-two check on any newly-added secret or write permission is the foreseeable regression. | Low | Note it in `RUNBOOKS.md` beside the re-enable procedure. **S.** |

---

## Prioritised action plan

Ranked across all dimensions by impact × effort, leading with what most improves an agent's ability to work
this codebase. **Now** = high impact, low/medium effort. **Next** = high impact, higher effort. **Later** =
lower impact.

### Now

1. **[Now] Reconcile the install to upstream HEAD** — I-2, I-3 · `F2`, `M6` · **M** · `auditor`
   The single highest-value item, and it costs less than it looks: 22 files, no re-chunking, no settings owed,
   and chunk 1 *drops* 9847 → 7844. It buys `P1`(i)+(ii), `T2`'s subject-of-red clause, the Foundations block
   and `derives-from`, `F11`, `M8`, `O48`, `O49`, the `O5`/`O6`/`O30`/`O38`/`O43` restatements, the two
   retirements, and a link fix. It leads the plan because **every other agent dispatched in this repo runs
   without those clauses until it lands** — and this audit found four instances of exactly the defect class
   `P1`(i) exists to catch, in the install's own node.
2. **[Now] Fix the alignment check's silent-pass blind spot, then add the `Stop` and path checks** — I-1, I-8,
   I-9 · `P1`(ii), `T2` · **S** · `senior-engineer`
   Deleting the entire `SessionStart` registration currently passes green. Plant the real defect to confirm
   red, per `T2` — do not settle for a synthetic fixture. Same dispatch adds the `Stop` check and the
   matcher-path cross-check.
3. **[Now] Bind the preview server to loopback** — S-1 · `E1` · **S** · `mid-level-engineer`
   One line. Until it lands, an agent-startable command exposes real private keys to any LAN.
4. **[Now] Add a `structural-gates` CI job running `npm run validate`** — A-1, T-1 · `P11`, `P7` · **S** ·
   `environment-manager`
   Five structural gates and ESLint have been honour-system for two months while root `CLAUDE.md` asserts
   "gate-enforced". The authors' own reasoning at `ci.yml:175-179` is the argument; it was simply never
   applied to `validate`. If billing stays blocked, a pre-push hook plus a dated note naming *what is
   currently ungated*.
5. **[Now] Give agents a fast signal: `run_all_tests --fast` + a root `package.json`** — T-6 · `D1`, `F1` ·
   **S** · `environment-manager`
   Group A is documented as Docker-free and is gated behind an unconditional `require_command docker`. In the
   same dispatch, wire the four `.dbtest.ts` files and the four `smoke:*` runners into `run_all_tests` (T-4,
   T-5) — the two highest-value tiers in the repo currently never run, and the DB tier is the cheapest
   mitigation for T-2.
6. **[Now] Dispatch `constraint-reinforcer` for the mirror-wipe landmine** — K-1 · `K6` · **S** ·
   `constraint-reinforcer`
   338 files, 9MB, no orientation, and a rule that destroys work reachable only by a plain link. Subtree
   `CLAUDE.md`, not a root `@import` — the rule is local.
7. **[Now] Correct the staged install's own claims before the owner reviews the diff** — I-4…I-7, K-2, K-3,
   K-9, K-8 · `P1`(i), `K6` · **S** · `fast-worker`
   27 subtree launchpads (not 28) · 8 defs with `effort:` (not 19) · 8 codex docs (not 7) · 66 skills, ~35
   marketing-overlapping (not "fifty… a dozen") · delete the `design/` bullet, mapping row and ALIGNMENT
   clause · narrow the `K6` mapping claim to `K1` · fix `~36`→32. The staged diff is what the owner reads;
   these should be right before it hardens.
8. **[Now] Pin conformance reports to a reference version** — D-1(b), D-3 · `T30`, `T27`, `P7` · **S** ·
   `senior-engineer`
   Add `referenceHash` to `buildReportJson` (~5 lines) so every future report *is* an approval pin, and add
   the `design:provenance` check (`design-hash.mjs` already computes the hash). The second would have caught
   D-2 on the day it happened.
9. **[Now] Delete the `dev.exs` log-format override and tag the untagged error paths** — O-2, O-3, O-10 ·
   `P9`, `D3` · **S** · `mid-level-engineer`
   Overlay mints `request_id` and throws it away exactly where debugging happens. Plus 10 untagged
   `console.error` sites where 43 siblings already use the helper.
10. **[Now] Attach `traceparent` at the two open-banking adapters** — O-1 · `P9` · **S** · `senior-engineer`
    The codec and `TraceContext` already exist and are already threaded to these adapters. This one change
    joins TinyTill and Overlay across the only sanctioned money rail.
11. **[Now] Land the park/open-ticket ruling in the scope layer** — F-2 · `PD5` · **S** ·
    `senior-product-designer`
    A delivered, owner-ruled v1 feature missing from `V1.md`, from `PRODUCT_SPEC.md`, and from the feature
    definitions. Three chain breaks, one small fix.
12. **[Now] Repair NanoEMV's parent citations** — F-3 · `PD5`, `F8` · **S** · `fast-worker`
    ~14 anchors to a root `docs/` that does not exist; drop the `:<line>` precision while there.
13. **[Now] Move the deck's A2 qualifier on-slide** — M-1 · `mk-platform-doctrine-time-pinned` · **S** ·
    `senior-marketer`
    The published artifact currently ships the claim without the correction that made it defensible.

### Next

14. **[Next] Put the three owner decisions as one assembled choice** — I-7/K-5/M-10, M-2, the `P11` conflict ·
    `O49`, `M5`, `P11` · **S** to assemble · `chief-marketing-officer` (deck) + main agent
    (a) Q1 — is `.codex/` an opinionate target, and what happens to the 66 skills that duplicate the routed
    marketing docs on a voluntary surface? (b) the deck's phase-honesty decision, open since 2026-06-15 and
    already deferred once — a positioning one-way door. (c) `knowledge/conventions.md:73-80` ranks code above
    design docs where `P11` ranks the reverse; both are coherent, and this one is not auto-appliable.
    Per `O49` each arrives with its options, costs, evidence and a recommendation.
15. **[Next] Reconcile the persona fork** — F-1 · `PD3`, `A1` · **M** · `senior-product-designer`
    The research doc issued a HIGH-confidence correction that was never applied, and downstream design has
    already forked to the other side. `A1`'s propagation risk, live.
16. **[Next] Add schema-drift detection to `migrate`** — A-3 · `P16`, `P7` · **M** · `senior-engineer`
    A checksum against a `schema_meta` row turns the prose "healing block" convention into a check. The
    failure class has already shipped a 500 once.
17. **[Next] Wire-vector suite for `overlay/react-native-sdk`** — A-4 · `A1`, `P16`, `P7` · **M** ·
    `senior-engineer`
    The cross-system seam is the one without a guard, while its lower-stakes sibling has three. Copy the
    proven pattern; delete the dead `OverlayRefundSubmitted`.
18. **[Next] Execute the standing design-pin ruling** — D-1(a), D-2 · `T30`, `T25` · **M** ·
    `senior-product-designer`
    Annotate the wallet screens, `--accept` the lock, and settle whether the `menu` token edits reached the
    cloud (push UP if not — never revert; they were deliberate).
19. **[Next] Split the four oversized orientation files** — K-4 · `F1`, `K5` · **M–L** · `high-level-worker`
    `tools/CLAUDE.md` first: 59KB → ~3KB per touch is the biggest single context win in the repo.
20. **[Next] Write the correlation-id map and crystallise a boundary check** — O-14 · `K1`, `P7` · **M** ·
    `senior-engineer`
    Four id schemes, no map; the pivot is rediscovered from source every time.
21. **[Next] Extend the file-size gate to `.py`/`.sh`/`.sql` and split `check-kb.py`** — A-2 · `P15` ·
    **S**+**M** · `mid-level-engineer`
    7,728 lines of agent-facing tooling, invisible to a gate the root orientation calls repo-wide.
22. **[Next] Resolve the two upward-orphans** — M-4, M-5 · `V5`, `PD5` · **M**+**S** ·
    `chief-marketing-officer`
    Goal 3 is the plan's self-declared riskiest number with no marketing layer at all; Goal 4a needs one line.
23. **[Next] Add the missing orientation and links** — K-6, K-7, K-10, K-11, A-5, A-9, T-8, A-7, A-8 ·
    `K1`, `K6`, `P1` · **M** total · `fast-worker`
    `nano-emv/crates/CLAUDE.md` (294 Rust files, unnamed even in its parent); `knowledge/CLAUDE.md`'s code
    spans → links; `tasks/`/`system-tests/`/`reports/` linked from root; the npm-workspace fact mirrored
    beside the two-seam claim; `system-tests/CLAUDE.md`'s wrong seam and dead port; the two false `_comment`s
    in the ratchet config; `build-test-and-qa.md:65`'s description of `validate`.

### Later

24. **[Later] Convert internal-module mocking to injection** — T-2 · `T6` · **L** · `senior-engineer`
    512 of 772 mocks target the repo's own modules, concentrated in merchant-app screens and backend
    handlers. `tinytill-engine`/`tinytill-shared` (133 test files, zero mocks) are the target shape. Sequence
    behind item 5, which restores real-DB coverage underneath first.
25. **[Later] Adopt `tracing` in the Overlay crates and add a header parameter to `HttpClient`** — O-5, O-9 ·
    `P9` · **L** · `chief-technology-officer` to design, `senior-engineer` to execute
    The architectural unblock — nothing else fixes these two.
26. **[Later] `overlay/docs/product/` with `DESIGN_SYSTEM.md` + `VOCABULARY.md`; dated tell-list for
    TinyTill** — D-5, D-6 · `T24`, `T29`, `PD12` · **M** each · `senior-product-designer`
    Detection-only scan; an auto-fix tell-scan is itself a finding.
27. **[Later] Add `re-verify:` cadence to strategy frontmatter and refresh competitor pricing** — M-7 ·
    `mk-platform-doctrine-time-pinned` · **S**+**M** · `senior-marketer`
28. **[Later] Trace-up blocks on the entity-model architecture docs; `PRODUCT_SPEC` for Overlay features** —
    F-4, F-5 · `PD5`, `P4` · **M** each · `fast-worker`
29. **[Later] Decide the NanoEMV white-label line** — M-6 · `PD6` · **S** to cut / **L** to defend ·
    `chief-product-officer`
30. **[Later] Remaining tidy** — T-3, T-7, T-9…T-14, A-10, A-12, A-13, D-4, D-7, D-8, F-6, F-7, K-12, M-3,
    M-8, M-9, O-4, O-6…O-8, O-11…O-13, O-15, S-2, S-3, S-4 — each named in its dimension table with its
    disposition and effort.

---

## What this audit establishes for opinionate itself

Recorded because M8's field-findings instrument exists to feed the register, not only the consumer:

- **`P1` clause (i) earns its place, measured in the field.** Four false self-counts in the alignment node,
  and the `design/` staleness promoted to a certified non-conflict in two artifacts — all produced by an
  install pinned to a corpus *predating the clause*. This is the closest thing to an ablation arm the
  corpus has had: the arm without the row exhibited exactly the failure the row was minted to prevent.
- **`P1` clause (ii) likewise.** `tools/check-opinionate-alignment.sh` is a checker whose green cannot
  distinguish conformance from an absent key — the negative-result failure mode, in opinionate's own
  derived artifact.
- **`T13 one-seam-two-operators` was independently arrived at.** `tinytill/packages/tinytill-engine/src/types/engine.ts:47-57`
  names the seam as the thing "the GUI, the harness, and (later) agent tools all program against" — written
  by this project without the register. Weak evidence *for* the n=1 prediction; not proof.
- **`T2`'s subject-of-red clause was independently implemented.** `system-gate.probe.mjs:14` — "a gate that
  cannot go RED is worse than no gate", with 11 deliberate-failure probes, predating the upstream clause.
- **Two inlining defects are opinionate's, not the consumer's** (I-11): copied docs carry relative links and
  37 backtick citations to upstream-only nodes that cannot resolve in a consumer. Hash-matching structurally
  cannot see this class. Worth an upstream fix in the inlining map.
- **`R8` slug-tagging worked.** All nine assessors returned slug-tagged findings, and the slugs made the
  cross-dimension duplicates (`design/` ×3, skills ×3, CI ×2, `~36` ×2) visible at synthesis time rather than
  being merged by hand.

## Not verified / assumptions

- **No harness mechanism was observed firing.** The Claude Code trust gate has not been granted for this
  project, so every install claim is verified **statically only**; the node's own `install` statuses stand as
  it reports them.
- **No suite was run** (Docker-bound and slow). All speed claims are read from configuration and the repo's
  own recorded measurements.
- **The Elixir (180 `_test.exs`) and Rust (204 test files) tiers were surveyed structurally only** — mocking
  discipline and oracle independence inside them are unassessed, and given T-2's concentration in TypeScript
  that is a real coverage gap in this audit.
- **No market or platform claim was currency-checked against a live source.** M-7 is about the missing
  re-verify *trigger*, not a claim that any number is wrong.
- **`share:build` was not run**; M-1 and M-9 are derived by reading `share/manifest.mjs` transforms against
  the HTML's class attributes, not by inspecting a built output. Worth confirming against a real build.
- **F-4's "33 of ~45"** is a keyword sweep for upward-link markers; a doc tracing up in prose that did not
  pattern-match would be a false positive.
- **The jq silent-pass (I-1)** was reproduced against a synthetic settings file in scratch, never against the
  target's — whose real file does contain `SessionStart`, so the blind spot is demonstrated, not currently
  triggered.
- **Register-row absences (I-3)** were established by literal-string grep on the copied register, not by
  semantic comparison.
- **Read-only honoured.** No file was created, modified, staged, or deleted anywhere under overlay-mono. Two
  assessor reports triggered the harness's instruction-shaped-content filter — in both cases the matched text
  was `settings.json` / permissions content the assessor was legitimately quoting as evidence. No directive
  was present and none was acted on.
- **Dimensions merged or skipped:** change hygiene was merged into Architecture rather than run as its own
  assessor (the repo's commit practice is uniform enough that a separate pass would have re-read the same
  log); nothing else was skipped, and the marketing dimension's conditional applicability was settled
  affirmatively on evidence before it was assessed.

---
*Dated note (2026-08-25, task 97's reviewer):* two citations of `overlay-mono:README.md` for "0.5% vs 2.5%" figures do not re-verify — the README no longer carries them (path resolves, claim doesn't). Pre-existing at audit time; kept readable rather than silently edited (M3). Also: this audit's O-1 claim that the trace codec was "already threaded" at the adapters was disproved in execution — `beginConnection` carries no trace parameter; see tasks/97 Outcome.
