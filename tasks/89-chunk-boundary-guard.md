# Task 89 — deterministic chunk-boundary check (M4's "split only at section boundaries" half)

## Brief
- **Orient** — M4 `principle-complete-brief` (split at section boundaries so the unordered SessionStart merge can't garble chunks), `scripts/check-hook-chunk-registration.sh` + `check-hook-output-limits.sh` (size and registration are guarded; boundary placement is review-enforced only — task 88's reviewer, `9901554`), the hook's extraction logic in `methodology/hooks/opinionate-main-context.sh` (how `<!-- CHUNK -->` splits the brief), `methodology/OPINIONATE_MAIN_AGENT.md` (five markers today, each immediately before a `## ` heading), the existing guard-guard pattern (`test-check-hook-chunk-registration.sh`).
- **Specify** — red-first: a check (extend `check-hook-chunk-registration.sh` or add `check-hook-chunk-boundaries.sh`, wired into `check-hooks.sh` + CI with a test companion) asserting that every extracted chunk's first non-blank line is a `## ` heading (chunk 1 may begin with the maintainer comment/banner the hook strips — replay the hook's own strip before asserting), and that no marker sits inside a fenced block. Fixtures: a marker mid-section (red), a marker inside a code fence (red), the real brief (green). Acceptance: red then green; `check-hooks.sh` green.
- **Why** — P7: a rule a reviewer has to re-check by hand each time is a rule that will eventually be missed; task 88 moved five markers by hand correctly — the next move may not.
- **Not / exit** — no brief edits; pathspec commits; `date` before dating; kill background processes; Outcome recorded. Fresh reviewer after.

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — red-first · **Established facts** — five markers, all on boundaries today · **Pending goals / next step** — dispatch

## Outcome
