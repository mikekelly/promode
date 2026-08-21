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
