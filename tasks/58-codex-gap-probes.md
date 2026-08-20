# Task 58 — Codex gap probes: hook-trust persistence, Stop injection, skills surface (T-5a)

## Brief

- **Orient** — Spec: architecture draft §9 T-5a. Home suite: `scripts/probes/codex/` (follow its lib incl. `codex_abort` guard + placement assertion, scratch-`$CODEX_HOME` isolation with credential scrub, `test-codex-lib.sh`). Evidence base: its findings record (probe 12 = the open hook-trust question) + run notes.
- **Specify** — Extend the Codex suite with: (1) **persisted hook-trust act** — where does the interactive trust review store its decision (candidate: files under `$CODEX_HOME`)? Can that state be pre-written so command hooks run headless in a fresh session *without* `--dangerously-bypass-hook-trust`? Method hint: run one interactive-equivalent trust flow if a non-interactive path exists, else diff `$CODEX_HOME` before/after the documented trust act reproduced minimally; if it genuinely requires the interactive binary, land `manual-only` with the exact procedure — that answer makes the CC playbook's C1 asymmetry the Codex playbook's too, which is a legitimate outcome. (2) **Stop-hook injection semantics** (draft's G8 dependency): does Codex's `Stop` event deliver `additionalContext` to the model like Claude Code's, and main-only? (3) **skills surface**: do `~/.codex/skills` / project skills actually register and surface headless (the survey's facts here were second-hand)? (4) Optional, if budget allows: the probe-07 N-trial nesting settle (exemplar: the claude-code probe15-n10 companion). Findings-record rows per convention.
- **Why** — These are the last undocumented facts the Codex playbook binds on; hook-trust decides whether a Codex install is complete-by-file-write or honestly ends in a user step.
- **Verified vs assumed** — Verified: suite conventions; codex-cli version at last run 0.148.0 (re-stamp at run time). Assumed: the trust store is file-based and diffable — challenge if not.
- **Not / exit** — NOT the Codex playbook (T-5b); ~/.codex untouched (scratch homes; credential copy scrubbed); minimal paid runs; escalate on entitlement blocks. Exit: probes + record rows committed, suite green, Outcome recorded. Parallel tasks 56/57/59 in this checkout: explicit-path staging; your surface is `scripts/probes/codex/**` + this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — staging discipline; token cost
- **Established facts** — hook trust IS headless: `[hooks.state."<key>"] trusted_hash = "<currentHash>"` in `$CODEX_HOME/config.toml`, both values read back from `codex app-server` → `hooks/list` (never computed), re-run after any `hooks.json` edit. Stop = main-only but not a model-visible channel. Skills = ungated file-write surface at three paths. Probe 07 nesting remains `inconclusive` — a playbook may not build on the lean.
- **Pending goals / next step** — T-5b Codex playbook is unblocked (its hook-delivery step needs no user step)

## Outcome

**Done, 2026-08-20, codex-cli 0.148.0 re-stamped at run time.** Three probes added, one
corrected, all four rows merged into the committed record (`14 confirmed · 1 inconclusive ·
1 manual-only`). Suite green; `scripts/check-hooks.sh` passes.

**(1) The persisted hook-trust act — answered, and it is NOT manual-only.** `13-hook-trust-persisted-act`:
**confirmed**. The store is `$CODEX_HOME/config.toml`, key
`[hooks.state."<hook key>"] trusted_hash = "<currentHash>"`. Writing it by hand flipped the
harness's own reported status `untrusted → trusted` and made a user-level hook fire with **no**
`--dangerously-bypass-hook-trust` (arm A untrusted/no-flag = 0 payloads, arm B trusted/no-flag =
1). Two constraints an installer inherits: the act is **two-step** — neither value is derivable
offline (the key is Codex's hook identity `<hooks.json path>:<event>:<block>:<index>`; the hash
is over the resolved spec, not the file, whose sha256 differs), so both are read back from
`codex app-server` → `hooks/list`; and it is **content-bound** — editing `hooks.json` flips
`trustStatus` to `modified`, so an updater re-runs the read-then-write pair.
**Consequence for the design draft: the Codex playbook does NOT inherit the CC playbook's C1
asymmetry.** A Codex install can finish by file write; the hook-delivery step needs no user step.
Probe 12's `--procedure` was corrected (it published this as unidentified) and probe 12 re-run so
the record matches the script.

**(2) Stop-hook semantics** — `14-stop-hook-injection-semantics`: **confirmed**, both halves with
controls. Stop fires once, main-session-only (no payload carried `agent_id`; `SubagentStop` did),
carrying `stop_hook_active` + `last_assistant_message`. Its stdout reached **neither** the rollout
nor a continuation, while the same recorder's `SessionStart` stdout appeared as a developer item
in the same run. So O43's once-per-orchestrator property ports; its *delivery* does not — a Codex
advisory must reach the user another way (the wire's `systemMessage` is the untested candidate).

**(3) Skills surface** — `15-skills-surface-headless`: **confirmed**, and **free** (no API call).
`$CODEX_HOME/skills` → scope `user`; **both** `<project>/.codex/skills` and
`<project>/.agents/skills` → scope `repo`; all three land in the model-visible prompt of a
headless render, and the repo ones do so with the project **untrusted** — unlike `.codex/config.toml`
(cx 10) and `.codex/hooks.json` (cx 11). A clone's skill descriptions therefore enter the context
window on the first `codex` run in it. Nothing here touches M5's argument (voluntary *invocation*),
but it does mean skills are a real, ungated delivery surface with a standing context cost.

**(4) probe-07 N-trial — deliberately NOT run.** It strengthens child *testimony*, the channel this
suite has caught being wrong in this exact direction; N samples of it give a rate, not a
discriminator. Two candidate structural discriminators were tried against rollouts already on disk
and **both are dead ends** (parent-vs-child `spawn_agent` mentions are circular; `collaboration_mode`
/ `multi_agent_mode` / `base_instructions` are identical parent and child). One **live lead** is
recorded in the run notes: the parent's `tool_search_call` / `tool_search_output` pair is the
harness's own record of what a session's tool search returned — a one-turn, non-testimony settle.
Probe 07 stays `inconclusive`; the playbook still may not build on the lean.

**New capability the suite gained (reusable):** `codex app-server --listen stdio://` as a second
**free** structural channel — `hooks/list` (key/hash/trustStatus/source) and `skills/list`
(scope/path), honouring `$CODEX_HOME`, needing no credentials, with the protocol generatable from
the binary (`codex app-server generate-json-schema --out <dir>`). Lib: `codex_app_server`,
`codex_parse_response`, `codex_hooks_list`, `codex_skills_list`, `codex_hook_trust_write`; each
with negative controls in `test-codex-lib.sh` (moved response envelope must FAIL, not return
empty; a missing binary must not block on the FIFO; the trust writer must refuse an empty or
quote-bearing key and must emit valid TOML). `codex_hook_trust_write` was added to the
guard-placement invariant's abort-capable list.

**Isolation:** `~/.codex` untouched (read once for `auth.json`; its `config.toml` mtime unchanged);
no staged credential left under any run dir; no stray watchdog processes. **Cost:** 5 paid
`codex exec` turns total — 2 for probe 13's arms, 1 for 14, 0 for 15 (free), 2 for the probe-12
re-run; `PROBES_RETRIES=0` on every targeted run, so no retry spend.
