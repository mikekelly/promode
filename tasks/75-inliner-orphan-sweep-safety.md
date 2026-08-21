# Task 75 — `inline-methodology.sh` must never delete a project-owned file (task 74 finding P-1)

## Brief
- **Orient** — `scripts/inline-methodology.sh` (`INLINE_OWNED_DIRS` includes `agents`; the orphan sweep `rm -f`s every file in an owned dir that `scripts/inline-map.sh` does not name), `scripts/check-inlined-copies.sh` + `test-check-inlined-copies.sh`, `scripts/test-inline-methodology-merge.sh` (the existing harness that drives the real inliner via `METHODOLOGY_DIR`/`CLAUDE_DIR` overrides — extend it), the C8 banner (`opinionate-source: …`) every copy carries, `INSTALL.md` §7 rule 4 + Rollback rule 2 (never discard non-conflicting project content; owner ruling 2), task 74's Outcome P-1 (sandbox evidence: `agents/argent-environment-inspector.md` and `agents/references/quality-control-checklist.md` removed), `playbooks/claude-code.md` wherever it points a consumer at the map/inliner.
- **Specify** — TDD, red-first in `test-inline-methodology-merge.sh`: a consumer fixture with a project-owned def in `agents/` (no opinionate banner) and a nested `agents/references/x.md` must survive a run untouched; a stale *opinionate* copy (carries the banner, no longer mapped) is still removed; a file that carries the banner but was hand-edited is reported, not deleted (the drift guard's job). Rule: the sweep may remove only files that carry the opinionate source banner — ownership is the banner, never the directory. Update the script header (it currently scopes itself to "this repo's own `.claude/`" while being the only executable realisation of the map consumers are pointed at — say what it is safe for now) and the playbook/INSTALL.md sentence that points consumers at it, if any, to state the banner rule. Acceptance: new fixtures red then green; `check-hooks.sh` green; this repo's own re-inline still idempotent (0 written, manifest unchanged).
- **Why** — the first real-consumer run found the reference tooling would have deleted a project's own agent definitions; the whole conduct rule (change what conflicts, never discard non-conflicting knowledge) is void if the copy rung's script ignores it.
- **Verified vs assumed** — *Verified:* the deletion in a sandbox copy of overlay-mono (task 74 Outcome). *Assumed:* no consumer has run the script yet (this repo is the only consumer; provenance for `agents` being map-owned: none found — task 74 searched).
- **Not / exit** — pathspec commits; don't touch `playbooks/` beyond the one pointing sentence; `.claude/` via the inliner only; kill background processes; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — ownership = banner
- **Established facts** — see P-1
- **Pending goals / next step** — fixtures → rule → header/docs → Outcome

## Outcome
