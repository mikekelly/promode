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

**Measured 2026-08-21 on claude-code 2.1.237 — the cap counts CHARACTERS, not bytes.** Probe
`25-hook-output-cap-unit-bytes-or-chars` (record
[`2026-08-21-…-hook-output-cap-unit.md`](../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md)),
verdict **confirmed**:

> OBSERVED: the discriminator (9600 chars / 10300 bytes) arrived WHOLE — head and tail — while
> the over-cap control (10400 chars / 10400 bytes) lost its tail in the same session. The cap
> therefore counts CHARACTERS, not bytes: a payload over 10,000 bytes but under 10,000
> characters is delivered intact. Measured bracket, in additionalContext characters: 9600
> survives, 10400 does not

Three payloads on one paid session, each `{hookSpecificOutput:{additionalContext:…}}`-wrapped
exactly as the delivery hook wraps the brief, each bracketed by a random HEAD/TAIL sentinel:
the multibyte discriminator (em dashes — the brief's own multibyte character) at 9,600 chars /
10,300 bytes, an ASCII control at the *same* 9,600 characters, and an over-cap ASCII control at
10,400. The discriminator was registered **first**, so the later control arriving whole rules
out the rival reading (an aggregate per-session budget). The over-cap control losing its tail
in the same reply is what makes the discriminator's surviving tail mean something: the
observation channel demonstrably reports absence when there is absence. Channel: model
testimony — the stream carries no post-truncation copy of the injected context (only
`hook_response`, which is pre-truncation by construction), so the probe looked for a recorded
channel first, did not find one, and says so in its evidence.

**Consequence — the chars branch, so NO chunk split.** Chunk 1 measured at HEAD: template
9,909 chars / 10,075 bytes, inlined copy 9,853 chars / 10,017 bytes. Over 10k in bytes, under
in characters — i.e. delivered whole, and `check-hook-output-limits.sh` was already counting
the right unit (jq `length` = codepoints). Task 74's **P-5 is closed**: the two readings of the
cap no longer disagree, and the "already over for every consumer" hazard did not materialise.
No `<!-- CHUNK -->` marker added, no `settings.hooks.json` change, no re-inline of the brief.

**What did change.** (1) The register row `cc-hook-output-10k-truncation` now states the unit
as measured and cites the new record — the earlier wording's "~10,000 chars" was the docs' word
carried through probe 07's ASCII-only filler, which could not distinguish the units.
(2) `check-hook-output-limits.sh` now names its unit in its own output and comments, and counts
the *same* unit on both branches: its plain-stdout branch used `wc -m`, which counts bytes
under `LC_ALL=C` (demonstrated: `a—b` reads 4 under `en_US.UTF-8`, 6 under `C`) — so the guard's
unit silently depended on the environment, in the one file whose whole job is now to assert a
unit. Both branches use jq `length`.

**Residual, named rather than closed.** The probe does not settle *which* string the harness
measures (raw stdout vs the parsed `additionalContext`); it does not need to, because the JSON
envelope is pure ASCII and shifts both units equally — every payload keeps its verdict either
way. The threshold is bracketed (9,600 survives, 10,400 does not), not pinned.
