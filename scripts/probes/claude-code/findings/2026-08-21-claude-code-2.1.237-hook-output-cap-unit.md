# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-21 |
| **Suite** | `scripts/probes/claude-code/` |

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `25-hook-output-cap-unit-bytes-or-chars` | M4 · cc-hook-output-10k-truncation (the unit the cap counts in) | **confirmed** | OBSERVED: the discriminator (9600 chars / 10300 bytes) arrived WHOLE — head and tail — while the over-cap control (10400 chars / 10400 bytes) lost its tail in the same session. The cap therefore counts CHARACTERS, not bytes: a payload over 10,000 bytes but under 10,000 characters is delivered intact. Measured bracket, in additionalContext characters: 9600 survives, 10400 does not |

Totals: 1 confirmed

## Findings

### 25-hook-output-cap-unit-bytes-or-chars

- **register:** M4 · cc-hook-output-10k-truncation (the unit the cap counts in)
- **verdict:** confirmed
- **claim:** The ~10,000 hook-output cap counts CHARACTERS: a SessionStart additionalContext under 10,000 characters is delivered whole even when its UTF-8 encoding is over 10,000 bytes.
- **observed:** OBSERVED: the discriminator (9600 chars / 10300 bytes) arrived WHOLE — head and tail — while the over-cap control (10400 chars / 10400 bytes) lost its tail in the same session. The cap therefore counts CHARACTERS, not bytes: a payload over 10,000 bytes but under 10,000 characters is delivered intact. Measured bracket, in additionalContext characters: 9600 survives, 10400 does not

```
payloads built (additionalContext, as measured before the run):
  multi: 9600 chars / 10300 bytes
  under: 9600 chars / 9600 bytes
  over: 10400 chars / 10400 bytes
additionalContext lengths the harness recorded as EMITTED (chars, pre-truncation): 9600 9600 10400 
evidence channel used: model testimony (the harness records no post-truncation copy of the injected context)
model reply (verbatim): MULTIHEAD_NT5XTNP9T6 MULTITAIL_XLKA7Q6O25 UNDERHEAD_V1Z77605AN UNDERTAIL_8CKHJV8X0L OVERHEAD_5B7X4DL9VN ABSENT
sentinel survival (1 = present, 0 = absent):
  multi   (9600 chars / 10300 bytes, registered 1st): head=1 tail=1
  under   (9600 chars / 9600 bytes, registered 2nd): head=1 tail=1
  over    (10400 chars / 10400 bytes, registered 3rd): head=1 tail=0
```

