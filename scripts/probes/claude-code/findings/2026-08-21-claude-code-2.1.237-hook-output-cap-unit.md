# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-21 |
| **Suite** | `scripts/probes/claude-code/` |

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

<!-- PRESERVED-NOTES:START -->

> **Single-probe run, not a suite run.** Probe 25 only, added by task 76, on the same binary as
> the 2026-08-20 and 2026-08-21 records — which predate it and are not superseded by this file.
> Nothing else was re-measured here. Reproduce with
> `PROBES_FILTER='25-*.sh' PROBES_RECORD=… scripts/probes/claude-code/run.sh`.
>
> **Round 2 (2026-08-21).** The first run of this probe used three payloads and reported the
> unit answer with two inferences sitting inside its `OBSERVED:` clause — the step from "the
> unit is characters" (measured) to "the threshold is 10,000" (the documentation's figure) went
> unlabelled, and a byte threshold in (10,300, 10,400] fitted the same three observations. A
> review caught it. The probe now (a) pushes the discriminator to 12,600 bytes so the byte
> reading is *eliminated* by contradiction rather than argued against, (b) adds a fourth
> `ceiling` payload built to dominate a real chunk-1 emission on all four measures (field chars,
> field bytes, raw stdout chars, raw stdout bytes), so chunk 1's delivery is measured instead of
> resting on the docs' number, and (c) labels every inference and states the evidence channel in
> the verdict line itself. Only the corrected run is recorded here.
>
> **Probe 07 is now cited by no register row, and that is deliberate — not index rot.** Row
> `cc-hook-output-10k-truncation` moved its citation here, because probe 25 measures both halves
> of that row's claim (truncation happens, head survives, tail dropped — *and* the unit), while
> probe 07's ASCII-only filler measures only the first. Probe 07 remains in the suite and still
> runs; its record (`2026-08-20-claude-code-2.1.237.md#07-hook-output-10k-cap`) stands as the
> earlier dated evidence for the truncation half. A future run finding an un-cited probe-07
> entry should read this rather than conclude the index drifted.

<!-- PRESERVED-NOTES:END -->


## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `25-hook-output-cap-unit-bytes-or-chars` | M4 · cc-hook-output-10k-truncation (the unit the cap counts in, and where the threshold brackets) | **confirmed** | OBSERVED: of four payloads on one session (A heavy 9600 chars/12600 bytes, B ascii 9600/9600, C ceiling 9950/10150 (emitted whole, incl. a padded systemMessage, at 10575 raw chars/10774 raw bytes), D over 10400/10400), A, B and C arrived head-and-tail intact and D arrived head-only; A was registered FIRST and B arrived whole after it, which rules out an aggregate per-session budget. CHANNEL: model testimony — the harness records no post-truncation copy of the injected context (hook_response is pre-truncation by construction), so a sentinel reported PRESENT is unforgeable while an ABSENT is testimony, kept honest by the over-cap control failing in the same reply. INFERRED (not measured here), under the stated assumption that the cap is a single threshold in a single unit: the cap counts CHARACTERS, not bytes — a byte threshold would have to exceed 12600 (A survived) and be at most 10400 (D did not), a contradiction, which eliminates the byte reading rather than merely arguing against it. INFERRED: nothing here pins the threshold — it is BRACKETED at 9950 characters survives / 10400 does not, and '10,000' remains the documentation's figure, not this probe's. What that licenses concretely: C was built to dominate a real brief chunk-1 emission on all four measures (field chars, field bytes, raw stdout chars, raw stdout bytes), so a ~9.9k-character chunk is delivered whole whichever of those strings the harness counts |

Totals: 1 confirmed

## Findings

### 25-hook-output-cap-unit-bytes-or-chars

- **register:** M4 · cc-hook-output-10k-truncation (the unit the cap counts in, and where the threshold brackets)
- **verdict:** confirmed
- **claim:** The ~10,000 hook-output cap counts CHARACTERS, not bytes, and a SessionStart additionalContext of ~9,950 characters — longer than the brief's longest chunk — is delivered whole even when its UTF-8 encoding is over 10,000 bytes.
- **observed:** OBSERVED: of four payloads on one session (A heavy 9600 chars/12600 bytes, B ascii 9600/9600, C ceiling 9950/10150 (emitted whole, incl. a padded systemMessage, at 10575 raw chars/10774 raw bytes), D over 10400/10400), A, B and C arrived head-and-tail intact and D arrived head-only; A was registered FIRST and B arrived whole after it, which rules out an aggregate per-session budget. CHANNEL: model testimony — the harness records no post-truncation copy of the injected context (hook_response is pre-truncation by construction), so a sentinel reported PRESENT is unforgeable while an ABSENT is testimony, kept honest by the over-cap control failing in the same reply. INFERRED (not measured here), under the stated assumption that the cap is a single threshold in a single unit: the cap counts CHARACTERS, not bytes — a byte threshold would have to exceed 12600 (A survived) and be at most 10400 (D did not), a contradiction, which eliminates the byte reading rather than merely arguing against it. INFERRED: nothing here pins the threshold — it is BRACKETED at 9950 characters survives / 10400 does not, and '10,000' remains the documentation's figure, not this probe's. What that licenses concretely: C was built to dominate a real brief chunk-1 emission on all four measures (field chars, field bytes, raw stdout chars, raw stdout bytes), so a ~9.9k-character chunk is delivered whole whichever of those strings the harness counts

```
payloads built (additionalContext, as measured before the run):
  heavy: 9600 chars / 12600 bytes
  ascii: 9600 chars / 9600 bytes
  ceiling: 9950 chars / 10150 bytes
  over: 10400 chars / 10400 bytes
additionalContext lengths the harness recorded as EMITTED (chars, pre-truncation): 9600 9600 9950 10400 
evidence channel used: model testimony — the harness records no post-truncation copy of the injected context (hook_response is pre-truncation by construction), so a sentinel reported PRESENT is unforgeable while an ABSENT is testimony, kept honest by the over-cap control failing in the same reply
model reply (verbatim): HEAVYHEAD_IYK95RI4V7 HEAVYTAIL_03CZT74GDM ASCIIHEAD_DU3SETK9LD ASCIITAIL_72RAPJZY3I CEILHEAD_NQP085GQHW CEILTAIL_3E95S7DVBC OVERHEAD_TSZ8LZWQEI ABSENT
sentinel survival (1 = present, 0 = absent):
  heavy   (9600 chars / 12600 bytes, registered 1st): head=1 tail=1
  ascii   (9600 chars / 9600 bytes, registered 2nd): head=1 tail=1
  ceiling (9950 chars / 10150 bytes, registered 3rd): head=1 tail=1
    ceiling emission incl. its padded systemMessage: 10575 raw chars / 10774 raw bytes — dominates a chunk-1 emission (10223 raw chars / 10391 raw bytes at HEAD) on the raw-stdout reading too
  over    (10400 chars / 10400 bytes, registered 4th): head=1 tail=0
```

