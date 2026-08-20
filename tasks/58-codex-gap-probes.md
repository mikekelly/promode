# Task 58 — Codex gap probes: hook-trust persistence, Stop injection, skills surface (T-5a)

## Brief

- **Orient** — Spec: architecture draft §9 T-5a. Home suite: `scripts/probes/codex/` (follow its lib incl. `codex_abort` guard + placement assertion, scratch-`$CODEX_HOME` isolation with credential scrub, `test-codex-lib.sh`). Evidence base: its findings record (probe 12 = the open hook-trust question) + run notes.
- **Specify** — Extend the Codex suite with: (1) **persisted hook-trust act** — where does the interactive trust review store its decision (candidate: files under `$CODEX_HOME`)? Can that state be pre-written so command hooks run headless in a fresh session *without* `--dangerously-bypass-hook-trust`? Method hint: run one interactive-equivalent trust flow if a non-interactive path exists, else diff `$CODEX_HOME` before/after the documented trust act reproduced minimally; if it genuinely requires the interactive binary, land `manual-only` with the exact procedure — that answer makes the CC playbook's C1 asymmetry the Codex playbook's too, which is a legitimate outcome. (2) **Stop-hook injection semantics** (draft's G8 dependency): does Codex's `Stop` event deliver `additionalContext` to the model like Claude Code's, and main-only? (3) **skills surface**: do `~/.codex/skills` / project skills actually register and surface headless (the survey's facts here were second-hand)? (4) Optional, if budget allows: the probe-07 N-trial nesting settle (exemplar: the claude-code probe15-n10 companion). Findings-record rows per convention.
- **Why** — These are the last undocumented facts the Codex playbook binds on; hook-trust decides whether a Codex install is complete-by-file-write or honestly ends in a user step.
- **Verified vs assumed** — Verified: suite conventions; codex-cli version at last run 0.148.0 (re-stamp at run time). Assumed: the trust store is file-based and diffable — challenge if not.
- **Not / exit** — NOT the Codex playbook (T-5b); ~/.codex untouched (scratch homes; credential copy scrubbed); minimal paid runs; escalate on entitlement blocks. Exit: probes + record rows committed, suite green, Outcome recorded. Parallel tasks 56/57/59 in this checkout: explicit-path staging; your surface is `scripts/probes/codex/**` + this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — staging discipline; token cost
- **Established facts** — probe 12's finding: only headless lever found so far is the per-invocation bypass flag
- **Pending goals / next step** — T-5b Codex playbook gates on this

## Outcome

(filled by the agent on completion)
