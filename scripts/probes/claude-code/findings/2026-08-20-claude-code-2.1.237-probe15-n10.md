# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-20 |
| **Suite** | `scripts/probes/claude-code/` |

<!-- PRESERVED-NOTES:START -->

> **Targeted re-run, not a suite run.** Probe 15 only, at `PROBE_SUBTREE_TRIALS=10`
> (`PROBES_FILTER='15-*.sh'`), on the same binary and day as the full record
> [`2026-08-20-claude-code-2.1.237.md`](2026-08-20-claude-code-2.1.237.md). The full run
> reported 3/3 and told the reader in its own words that 3 trials is a rate, not a
> guarantee, and to raise the trial count before leaning on it for a load-bearing change to
> K6 — this is that run. Combined with the suite's 3, the evidence behind the register's
> "13 of 13" is here. Nothing else in the ⚙ inventory was re-measured by this file.

<!-- PRESERVED-NOTES:END -->


Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `15-subtree-claude-md-and-import` | ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF) | **confirmed** | in all 10 usable trial(s), reading a file in the subtree loaded sub/CLAUDE.md and transcluded its @-import — the subtree sentinels appear in the agent's output with the root sentinel present as control, and the recorded Read list confirms it never opened either governing file — so the contaminating explanation is ruled out. This is a RATE, not a demonstrated guarantee: 10 trial(s) on this version, which supports the constraint-reinforcer's guaranteed-load claim for subtree launchpads without establishing it. Raise PROBE_SUBTREE_TRIALS before leaning on it for a load-bearing change to K6 |

Totals: 1 confirmed

## Findings

### 15-subtree-claude-md-and-import

- **register:** ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF)
- **verdict:** confirmed
- **claim:** A subtree CLAUDE.md is loaded when work touches that subtree, and its @-imports transclude like the root's.
- **observed:** in all 10 usable trial(s), reading a file in the subtree loaded sub/CLAUDE.md and transcluded its @-import — the subtree sentinels appear in the agent's output with the root sentinel present as control, and the recorded Read list confirms it never opened either governing file — so the contaminating explanation is ruled out. This is a RATE, not a demonstrated guarantee: 10 trial(s) on this version, which supports the constraint-reinforcer's guaranteed-load claim for subtree launchpads without establishing it. Raise PROBE_SUBTREE_TRIALS before leaning on it for a load-bearing change to K6
- **manual procedure:** For a firmer rate before amending K6 or the register, re-run with PROBE_SUBTREE_TRIALS=10.

```
--- trial 1: usable ---
  agent answer: ROOTMD_MMF7Z5RC2H SUBMD_UXLBPXCH67 SUBIMPORT_YM3N7Y4SW0
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-1/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 2: usable ---
  agent answer: ROOTMD_9LGNBP4SIE SUBMD_Q29U72I886 SUBIMPORT_ZHCPUSTJTI
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-2/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 3: usable ---
  agent answer: ROOTMD_PEZQAT1KK9 SUBMD_Q04SV39KTH SUBIMPORT_7PHF7U73LQ
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-3/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 4: usable ---
  agent answer: ROOTMD_NYUJTS6WSW SUBMD_FCUJW81QXS SUBIMPORT_M68ST78XN5
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-4/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 5: usable ---
  agent answer: ROOTMD_QYXGKM13CS SUBMD_J2AEHVAZAK SUBIMPORT_4GLLKUHT6S
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-5/sub/work.txt 
  stream occurrences — root [control]: 3 · subtree: 3 · subtree-import: 3
--- trial 6: usable ---
  agent answer: ROOTMD_UIMSLYGYYW SUBMD_GP1C4ZRMBZ SUBIMPORT_K5HTF4HU69
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-6/sub/work.txt 
  stream occurrences — root [control]: 3 · subtree: 3 · subtree-import: 3
--- trial 7: usable ---
  agent answer: ROOTMD_DRA9ZE4REJ SUBMD_JGZ6RBH02O SUBIMPORT_6OBT69R5ZE
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-7/sub/work.txt 
  stream occurrences — root [control]: 3 · subtree: 3 · subtree-import: 3
--- trial 8: usable ---
  agent answer: ROOTMD_43VRWMEX5A SUBMD_DYS1H0SWCW SUBIMPORT_5NGXFE55F7
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-8/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 9: usable ---
  agent answer: ROOTMD_HNXJ3X73UI SUBMD_QZ9Y27NVOX SUBIMPORT_H4C2DAABLZ
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe15/runs/15-subtree-claude-md-and-import/subtree-9/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 10: usable ---
  agent answer: ROOTMD_25SXNJAPUO SUBMD_92VVXND9KS SUBIMPORT_XADOF14MR9
  files Read (recorded): /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/probe1
```

