# Task 85 — sync the CTO def's A2 paragraph to the re-worded row (+ two cosmetic nits)

## Brief
- **Orient** — register row A2 `reversibility-weighted-depth` as re-worded by task 84 (`30152fc`: at design-draft altitude — every decision in a draft is tagged with its reversibility class; depth and tier follow the tag; the tag is part of the deliverable; `derives-from: F10`); `methodology/agents/chief-technology-officer.md:14` still carries the pre-hierarchy text ("Weigh reversibility explicitly: spend depth on genuine one-way doors…"); the brief's A2 home (B§execution — "ratify against the rejected"; check whether it carries the old A2 or only A3); `runbooks/sync-a-shared-principle.md`; ruling 4 (reference implementations are compiled for Claude Code — this sync carries the *opinion's* increment, nothing else); checksum families (`scripts/check-shared-principle-checksums.sh` — CTO's §test-driven-development is in a family; its A2 paragraph is not — confirm).
- **Specify** — (1) CTO def: the A2 paragraph carries the re-worded increment (tag every decision with its reversibility class; depth and tier follow the tag; the tag is part of the deliverable) with its why (F10), in the def's own voice — no restated register prose; if the brief's §execution also carries A2, sync it the same way (re-measure the chunk with `check-hook-output-limits.sh`). (2) A2's statement: drop the duplicated "never assumed" clause (F10 carries it) — one-line edit, dated note (M3). (3) README: replace the unguarded "244 rows" with a count-free phrasing. Re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit. Acceptance: guards green (checksums, derivations, output limits, inlined copies, register integrity); `CLAUDE.md` untouched.
- **Why** — an opinion re-worded in the register but not in the def that acts on it is tracked-not-applied (M0); the other two are rot prevention.
- **Verified vs assumed** — *Verified:* reviewer's finding at `d168522`. *Assumed:* the CTO paragraph is the only def home of A2 — grep `reversib` across `methodology/agents/` and the brief.
- **Not / exit** — no other rows/defs; pathspec commits; task 83's round-3 review is read-only; kill background processes; Outcome recorded. Fresh reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — ruling 4; checksum families
- **Established facts** — see `d168522`
- **Pending goals / next step** — dispatch

## Outcome

Done. All three items landed in one pathspec commit.

1. **CTO def synced** (`methodology/agents/chief-technology-officer.md:14`) — replaced "Weigh reversibility explicitly: spend depth on genuine one-way doors, decide cheap-to-reverse things quickly, and say which is which." with: tag every decision with its reversibility class (the tag is part of the deliverable, not a private judgement call), because depth and tier follow the tag — spend real reasoning on genuine one-way doors, decide cheap-to-reverse things fast, let the tag show which is which — with the why inline (F10: the scarce budgets of context and the human's attention are wasted if spent uniformly, starved where a decision is genuinely permanent). Own voice, no restated register prose.
   - **Other A2 homes:** grepped `reversib` across `methodology/agents/` and `methodology/OPINIONATE_MAIN_AGENT.md`. Found near-identical "Weigh reversibility explicitly…" phrasing in `chief-product-officer.md:14` and `chief-marketing-officer.md:14` too — but register row A2 lists its homes as `CTO; B routes (knowledge twin: K3)` only. CPO/CMO's phrasing is their own independent instantiation of F10 (not a cited A2 home), so left untouched — in scope only if the register's homes column is amended, which this task didn't ask for. The brief (`OPINIONATE_MAIN_AGENT.md`) carries no A2 prose at all — its only nearby text is A3's "ratify against the rejected" — confirming the assumption that B only routes.
   - Confirmed via `check-shared-principle-checksums.sh`: CTO's edited paragraph (in §your-role) is not part of any checksum family — §test-driven-development and §behavioural-authority (the families CTO participates in) are separate sections. Safe to edit in isolation.
2. **Register A2 statement** (`methodology/docs/opinion-register.md:153`) — dropped the duplicated ", never assumed" clause (F10 already carries "the reversibility class is named, never assumed"); appended a dated M3 note: "Edited 2026-08-21 (M3, task 85): dropped the duplicated 'never assumed' clause — F10 already carries it." Slug unchanged.
3. **README** (`README.md:140`) — replaced "hunting through 244 rows for the right one to edit" with "hunting through the whole register for the right one to edit" (count-free).

Then: `./scripts/inline-methodology.sh` (2 files re-stamped: CTO def + register, 44 already current) and `./scripts/check-alignment-node.sh --write-manifest` (rewrote `docs/opinionate/ALIGNMENT.md`), same commit.

**Guards run, all green:** `check-hook-output-limits.sh` (7/7 within cap — brief unaffected, no re-chunking needed), `check-hooks.sh` (full suite), `check-shared-principle-checksums.sh`, `check-register-integrity.sh` (41 rows), `check-inlined-copies.sh` (46 files aligned), `check-register-derivations.sh` (244 rows, DAG intact).

`CLAUDE.md` untouched (confirmed via `git diff --stat -- CLAUDE.md`, empty). No `git stash` used. No background processes started, so none to kill. Task 83's reviewer files not touched (git status shows only the 6 files listed below).

**Commit:** see `git log -1` after this commit — pathspec commit covering `.claude/agents/chief-technology-officer.md`, `.claude/opinionate/docs/opinion-register.md`, `README.md`, `docs/opinionate/ALIGNMENT.md`, `methodology/agents/chief-technology-officer.md`, `methodology/docs/opinion-register.md`.

**Not verified / assumptions:** did not independently re-derive F10's own wording beyond reading it once; assumed CPO/CMO's parallel "Weigh reversibility explicitly" phrasing is deliberately out of scope because the register's A2 homes column doesn't cite them (rather than a missed sync) — flagging this for the fresh reviewer to confirm, since it's a judgement call about register-homes coverage, not a mechanical fact.
