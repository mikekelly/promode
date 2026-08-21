# Task 76 — probe 25: is the 10k hook-output cap bytes or chars? (task 74 finding P-5) + chunk-1 consequence

## Brief
- **Orient** — harness-register row `cc-hook-output-10k-truncation` (probe `07-hook-output-10k-cap`, 2.1.237 — worded "~10,000 chars"; re-read the probe and its record to see what it actually emitted — ASCII only?), `scripts/probes/claude-code/` conventions (lib, sentinels, harness-recorded evidence, verdict vocabulary, `runbooks/re-probe-the-harness.md`), `scripts/check-hook-output-limits.sh` (counts chars or bytes? — check), `methodology/OPINIONATE_MAIN_AGENT.md` chunk 1 (9,909 chars / 10,011 bytes per task 74 — em dashes and arrows are multibyte), `methodology/hooks/settings.hooks.json` (6 chunks × 4 matchers), M4 (split at section boundaries, never trim rationale), task 62's precedent for adding a chunk.
- **Specify** — (1) **Probe 25**: emit SessionStart `additionalContext` payloads that straddle the cap in both units — e.g. 9,990 chars / 10,020 bytes of multibyte text with a sentinel in the tail, and a 10,005-char ASCII control — and record from the harness stream whether the tail sentinel survives; verdict + findings record (dated, version-stamped) + register row update (the current row's wording becomes precise: chars or bytes, and the threshold observed). (2) **Consequence**: if bytes — split chunk 1 at a section boundary into a 7th chunk, register it in every matcher, re-inline, update `check-hook-output-limits.sh` to count bytes, and make the check red-first against the current chunk 1 before the split; if chars — update the check to state its unit explicitly and close P-5 with the evidence. Either way the register row and the record say what was measured. Acceptance: probe committed with its record; row updated; `check-hooks.sh` green; `check-alignment-node.sh --write-manifest` in the same commit as any re-inline.
- **Why** — the brief's first chunk — the role, the delegation rules — is the most load-bearing 10k in the product; if the harness truncates by bytes, every consumer today gets a preview + file path instead, silently (the exact failure M4 exists for).
- **Verified vs assumed** — *Verified:* 9,909 chars / 10,011 bytes for chunk 1 at task 74's read (re-measure at HEAD). *Assumed:* the original probe 07 used ASCII, so it could not distinguish the units — confirm from the script.
- **Not / exit** — one paid probe run, minimal; no other brief edits than the split; pathspec commits; kill background processes; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — minimal paid runs; M4
- **Established facts** — see P-5
- **Pending goals / next step** — read probe 07 → probe 25 → consequence

## Outcome
