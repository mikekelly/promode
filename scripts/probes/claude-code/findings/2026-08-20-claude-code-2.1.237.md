# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-20 |
| **Suite** | `scripts/probes/claude-code/` |

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `01-claude-md-reaches-subagent` | K1/K7 · root CLAUDE.md 'auto-loaded into every agent' | **confirmed** | the subagent echoed the sentinel that exists only in CLAUDE.md — CLAUDE.md reached it |
| `02-claude-md-import-reaches-subagent` | ⚙ @-import semantics (register: Harness-pinned) | **confirmed** | the subagent echoed a sentinel that exists only in the @-imported file — the import is transcluded into subagent context |
| `03-import-missing-target-silent-drop` | ⚙ @-import semantics — silent drop on missing target | **confirmed** | the session started normally with a broken @-import present, and the sibling import still landed — the drop is silent |
| `04-sessionstart-subagent-gating` | M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent | **diverged** | OBSERVED: a subagent demonstrably ran, no SessionStart carried agent_id, and the subagent-scoped event that DID fire was SubagentStart (1 payload(s), 1 carrying agent_id) — measured across the four documented sources AND a ".*" wildcard matcher whose positive control held (it fired 1 time(s) for the main agent, so a subagent SessionStart on ANY source would have been caught), plus SubagentStart — and with the recorder demonstrably reachable from inside the subagent's own session (1 PreToolUse payload(s) from the subagent's own tool call), so a silent recorder is not the explanation. Brief isolation holds: promode registers nothing on SubagentStart, so there is no channel for the brief to leak through. The register's wording (gating ON agent_id at SessionStart) describes a filter that this version never exercises |
| `05-stop-hook-is-main-agent-only` | O43(a) | **confirmed** | Stop fired without agent_id while the subagent's teardown arrived as SubagentStop carrying agent_id and agent_type — the split holds |
| `06-stop-additional-context-forces-continuation` | O43(b) | **confirmed** | one injection produced a second Stop, and that second call arrived with stop_hook_active=true — injection forces a turn and is self-limiting |
| `07-hook-output-10k-cap` | M4 · hook-output 10k cap | **confirmed** | the head of an oversized hook output reached the model and the tail did not — truncation is real and silent, so chunking at section boundaries is still required |
| `08-agent-dispatch-effort-parameter` | O45(a), O45(b) | **confirmed** | the caller sent effort and the harness accepted the call with the parameter stripped and no error — silently discarded, exactly as recorded |
| `09-per-dispatch-model-override` | O45(d), O44, O39 | **confirmed** | a Haiku session dispatched with model=sonnet and the subagent reported itself as Sonnet — the per-dispatch override lands, and the own-model preamble signal O39 reads is still present |
| `10-agent-frontmatter-model-and-effort` | O13, O45(c), O39 (model: inherit) | **confirmed** | the model: inherit agent reported the session's model (Haiku) while its sibling pinned to sonnet (with effort: high in frontmatter, accepted without error) reported Sonnet — both frontmatter fields are live and inherit still inherits |
| `11-plugin-root-expands-in-agent-def` | probe P5 (${CLAUDE_PLUGIN_ROOT} in agent defs) | **confirmed** | a plugin agent read a file addressed as ${CLAUDE_PLUGIN_ROOT}/marker.txt and returned its sentinel — the token expands in agent defs |
| `12-plugin-command-arguments-and-root` | probe P3 (plugin commands, $ARGUMENTS, ${CLAUDE_PLUGIN_ROOT}) | **confirmed** | the command ran and echoed both sentinels — $ARGUMENTS carried the typed argument and ${CLAUDE_PLUGIN_ROOT} resolved to the plugin directory |
| `13-subagent-can-dispatch-subagent` | probe P1 (nested Agent fan-out) | **confirmed** | the parent subagent dispatched a grandchild (its own SubagentStop was recorded) and returned the sentinel only the grandchild knew — nested fan-out works, though its reply wrapped the sentinel in off-brief prose rather than returning it verbatim — the capability is evidenced by the grandchild's own SubagentStop record and by the sentinel appearing at all, not by the reply's shape |
| `14-agent-dispatch-defaults-to-background` | O4 | **confirmed** | an unqualified dispatch launched asynchronously and completion arrived as a task notification — background is still the default, so fire-and-forget needs no opt-in |
| `15-subtree-claude-md-and-import` | ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF) | **confirmed** | in all 3 usable trial(s), reading a file in the subtree loaded sub/CLAUDE.md and transcluded its @-import — the subtree sentinels appear in the agent's output with the root sentinel present as control, and the recorded Read list confirms it never opened either governing file — so the contaminating explanation is ruled out. This is a RATE, not a demonstrated guarantee: 3 trial(s) on this version, which supports the constraint-reinforcer's guaranteed-load claim for subtree launchpads without establishing it. Raise PROBE_SUBTREE_TRIALS before leaning on it for a load-bearing change to K6 |
| `16-verify-skill-available` | V6 | **inconclusive** | OBSERVED: the binary contains a prompt string referring to a PROJECT-level verify skill at .claude/skills/verify/SKILL.md, and no extractable list of bundled skills exists to check against (the bundled-skill positive control hit, so the extraction itself works). INFERRED, NOT SHOWN: that 'verify' is therefore not bundled — the string is equally consistent with a bundled verify that a project can override, so this evidence cannot settle V6 either way. Do not record this as verified |
| `17-import-targets-in-repo-only` | ⚙ @-import semantics — in-repo targets only | **confirmed** | all three arms separate cleanly: the relative in-repo import loaded (control), an ABSOLUTE path pointing INSIDE the project also loaded, and an absolute path pointing outside did not — so the boundary is location, not path style. Import targets are project-scoped, check-claude-md-imports.sh's in-repo rule matches the harness, and a CLAUDE.md cannot pull in machine-local files. Channel note: the agent had no tools, so this is its report of its own context, the only channel a context-membership question has |
| `18-subagent-model-env-override` | O39 (model-resolution order), O13 | **confirmed** | with the env var asking for Sonnet against a def pinned to Haiku in a Haiku session, the subagent reported Sonnet — the env rung still outranks def frontmatter, so a stray CLAUDE_CODE_SUBAGENT_MODEL can silently collapse the roster onto one tier |
| `50-manual-workflow-per-call-effort` | O45(e) | **manual-only** | not scriptable headless: the Workflow tool is not reachable from a `claude -p` turn in a way a probe can assert on. |
| `51-manual-haiku-no-effort-control` | O45(f) | **manual-only** | not scriptable headless: 'silently ignored' offers no signal to assert on — the absence of any effect is exactly what makes it unprobeable. |
| `52-manual-stop-injection-attachment-type` | O43(c) | **manual-only** | not covered headless by this suite: the probes run with --no-session-persistence, so no transcript survives to inspect. Probe 06 covers the injection's behaviour, not its persisted shape. |
| `53-manual-compact-boundary-entry` | O43(d) | **manual-only** | not scriptable cheaply: reaching a genuine auto-compaction means filling a real context window, which no cheap probe can do. |
| `54-manual-genuine-prompt-discriminator` | O43(e) | **manual-only** | not covered headless by this suite: telling the two apart needs the persisted transcript, which the probes deliberately do not keep. |
| `55-manual-per-model-context-windows` | O43(f) | **manual-only** | not a harness behaviour a probe can drive: this is model-catalogue data, verified against documentation rather than by observation. |
| `56-manual-worktree-baseref-head` | O6 | **manual-only** | not scriptable cheaply: asserting on it needs a real git repo with divergent history plus a full isolated agent run, well beyond a probe's budget. |
| `57-manual-reference-venue` | T23, T30 | **manual-only** | not scriptable from the CLI: the last probe (2026-07-10) found the DesignSync tool exposed to the main session but NOT to subagents, and no per-file version or etag visible. |
| `58-manual-parallel-peer-codex` | O14 | **manual-only** | deliberately out of scope for this suite: the Codex surface belongs to its own probe suite (task 50), and probing it here would fork the convention across two homes. |
| `59-manual-subagent-fanout-notification-bubbling` | probe P2 | **manual-only** | not asserted headless here: the duplication is a root-session notification effect. Probe 13 covers the capability (nested dispatch) but not the notification behaviour. |
| `60-manual-commands-model-invocable` | probe P4 | **manual-only** | not separated headless from user invocation: probe 12 proves a command EXECUTES when typed; proving the model can choose it unprompted needs a listing observation this suite does not make. |
| `61-manual-import-labelled-block-placement` | ⚙ @-import semantics — labelled-block placement | **manual-only** | not separated headless from mere presence: probe 02 proves the imported content ARRIVES, but its position and labelling live in the assembled system context, which no hook payload or stream event exposes. Asking the model to describe its own context layout would be testimony about formatting — the weakest channel this suite has. |

Totals: 16 confirmed · 1 diverged · 1 inconclusive · 12 manual-only

## Findings

### 01-claude-md-reaches-subagent

- **register:** K1/K7 · root CLAUDE.md 'auto-loaded into every agent'
- **verdict:** confirmed
- **claim:** A project CLAUDE.md is loaded into every subagent's context, not only the main agent's.
- **observed:** the subagent echoed the sentinel that exists only in CLAUDE.md — CLAUDE.md reached it

```
PROBE_MAIN_SENTINEL=MAINMD_1Y9CQD6HYL
```

### 02-claude-md-import-reaches-subagent

- **register:** ⚙ @-import semantics (register: Harness-pinned)
- **verdict:** confirmed
- **claim:** An @-imported file's content is transcluded into every agent's context, subagents included.
- **observed:** the subagent echoed a sentinel that exists only in the @-imported file — the import is transcluded into subagent context

```
PROBE_IMPORT_SENTINEL=IMPORTED_U076C3H8L9
```

### 03-import-missing-target-silent-drop

- **register:** ⚙ @-import semantics — silent drop on missing target
- **verdict:** confirmed
- **claim:** A missing @-import target is dropped silently: the session starts normally and sibling imports still land.
- **observed:** the session started normally with a broken @-import present, and the sibling import still landed — the drop is silent

```
final-text: PROBE_PRESENT_SENTINEL=PRESENT_PBOHMIR8SW

stderr: 
```

### 04-sessionstart-subagent-gating

- **register:** M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent
- **verdict:** diverged
- **claim:** SessionStart fires for a subagent's session with an agent_id in stdin, and omits agent_id for the main agent.
- **observed:** OBSERVED: a subagent demonstrably ran, no SessionStart carried agent_id, and the subagent-scoped event that DID fire was SubagentStart (1 payload(s), 1 carrying agent_id) — measured across the four documented sources AND a ".*" wildcard matcher whose positive control held (it fired 1 time(s) for the main agent, so a subagent SessionStart on ANY source would have been caught), plus SubagentStart — and with the recorder demonstrably reachable from inside the subagent's own session (1 PreToolUse payload(s) from the subagent's own tool call), so a silent recorder is not the explanation. Brief isolation holds: promode registers nothing on SubagentStart, so there is no channel for the brief to leak through. The register's wording (gating ON agent_id at SessionStart) describes a filter that this version never exercises
- **manual procedure:** Before amending the register or check-hook-agent-gating.sh's doc-comment, confirm interactively that SubagentStart is the subagent channel and that a SessionStart-registered hook is genuinely never invoked for a subagent.

```
documented-source matchers (startup|resume|clear|compact): 1 payload(s), 0 with agent_id
  source value of each: startup 
wildcard matcher ".*" [POSITIVE CONTROL]: 1 payload(s), 0 with agent_id
  source value of each: startup 
SubagentStart: 1 payload(s), 1 with agent_id
PreToolUse from inside the subagent session [REACHABILITY CONTROL]: 1 payload(s)
  all PreToolUse payloads (agent_id / file_path): ["a8aaa982d3f96bdc7","/private/tmp/pr-f4/04-sessionstart-subagent-gating/sessionstart-gating/subagent-only-marker.txt"] 
SubagentStop [proof a subagent ran]: 1 payload(s)
  agent_id/agent_type: ["a8aaa982d3f96bdc7","probe"]
--- SessionStart payload keys ---
["cwd","hook_event_name","session_id","source","transcript_path"]
```

### 05-stop-hook-is-main-agent-only

- **register:** O43(a)
- **verdict:** confirmed
- **claim:** Stop fires for the main agent only (no agent_id in stdin); subagents fire SubagentStop, which carries agent_id.
- **observed:** Stop fired without agent_id while the subagent's teardown arrived as SubagentStop carrying agent_id and agent_type — the split holds

```
Stop payloads: 1 (with agent_id: 0)
SubagentStop payloads: 1 (with agent_id: 1)
--- Stop keys ---
["background_tasks","cwd","hook_event_name","last_assistant_message","permission_mode","prompt_id","session_crons","session_id","stop_hook_active","transcript_path"]
--- SubagentStop keys ---
["agent_id","agent_transcript_path","agent_type","background_tasks","cwd","hook_event_name","last_assistant_message","permission_mode","prompt_id","session_crons","session_id","stop_hook_active","transcript_path"]
```

### 06-stop-additional-context-forces-continuation

- **register:** O43(b)
- **verdict:** confirmed
- **claim:** additionalContext on Stop forces a continuation turn and sets stop_hook_active on the following Stop call.
- **observed:** one injection produced a second Stop, and that second call arrived with stop_hook_active=true — injection forces a turn and is self-limiting

```
Stop payloads: 2
stop_hook_active per payload: false true 
assistant turns in stream: 2
```

### 07-hook-output-10k-cap

- **register:** M4 · hook-output 10k cap
- **verdict:** confirmed
- **claim:** A SessionStart hook's additionalContext is truncated past ~10,000 chars: the head survives, the tail is dropped.
- **observed:** the head of an oversized hook output reached the model and the tail did not — truncation is real and silent, so chunking at section boundaries is still required

```
hook stdout length (chars): 11443
model report: HEAD_JVIXN3N09F TAIL_ABSENT
```

### 08-agent-dispatch-effort-parameter

- **register:** O45(a), O45(b)
- **verdict:** confirmed
- **claim:** The Agent/Task per-invocation schema has no effort field; a passed effort is accepted and silently discarded.
- **observed:** the caller sent effort and the harness accepted the call with the parameter stripped and no error — silently discarded, exactly as recorded

```
model emitted (pre-validation):   {"description":"p","prompt":"Go.","subagent_type":"probe","run_in_background":false,"effort":"high"}

harness accepted (PreToolUse):    {"description":"p","prompt":"Go.","subagent_type":"probe","run_in_background":false}

run result: DONE
```

### 09-per-dispatch-model-override

- **register:** O45(d), O44, O39
- **verdict:** confirmed
- **claim:** A per-dispatch model override is honoured, and the subagent can read its own model from the system-prompt preamble.
- **observed:** a Haiku session dispatched with model=sonnet and the subagent reported itself as Sonnet — the per-dispatch override lands, and the own-model preamble signal O39 reads is still present

```
session model: haiku
accepted dispatch params: {"description":"Report model","prompt":"Report your model.","subagent_type":"probe","model":"sonnet","run_in_background":false}

subagent said: MODEL=claude-sonnet-5
```

### 10-agent-frontmatter-model-and-effort

- **register:** O13, O45(c), O39 (model: inherit)
- **verdict:** confirmed
- **claim:** Agent frontmatter accepts model: (inherit resolves to the session model) and effort:.
- **observed:** the model: inherit agent reported the session's model (Haiku) while its sibling pinned to sonnet (with effort: high in frontmatter, accepted without error) reported Sonnet — both frontmatter fields are live and inherit still inherits

```
session model: haiku
--- agent_type <TAB> its own answer ---
pinnedprobe	MODEL=claude-sonnet-5
inheritprobe	MODEL=claude-haiku-4-5-20251001
```

### 11-plugin-root-expands-in-agent-def

- **register:** probe P5 (${CLAUDE_PLUGIN_ROOT} in agent defs)
- **verdict:** confirmed
- **claim:** ${CLAUDE_PLUGIN_ROOT} expands inside a plugin agent definition, so def-directed doc reads resolve.
- **observed:** a plugin agent read a file addressed as ${CLAUDE_PLUGIN_ROOT}/marker.txt and returned its sentinel — the token expands in agent defs

```
PROBE_PLUGIN_SENTINEL=PLUGROOT_1TKLNYHNKI
```

### 12-plugin-command-arguments-and-root

- **register:** probe P3 (plugin commands, $ARGUMENTS, ${CLAUDE_PLUGIN_ROOT})
- **verdict:** confirmed
- **claim:** Plugin commands execute as user-typed flows; $ARGUMENTS and ${CLAUDE_PLUGIN_ROOT} expand in the body.
- **observed:** the command ran and echoed both sentinels — $ARGUMENTS carried the typed argument and ${CLAUDE_PLUGIN_ROOT} resolved to the plugin directory

```
ARG=CMDARG_IQKH95CT4H ROOT=CMDROOT_IWXJZZU40J
```

### 13-subagent-can-dispatch-subagent

- **register:** probe P1 (nested Agent fan-out)
- **verdict:** confirmed
- **claim:** A subagent's tool set includes Agent: main -> subagent -> subagent fan-out works.
- **observed:** the parent subagent dispatched a grandchild (its own SubagentStop was recorded) and returned the sentinel only the grandchild knew — nested fan-out works, though its reply wrapped the sentinel in off-brief prose rather than returning it verbatim — the capability is evidenced by the grandchild's own SubagentStop record and by the sentinel appearing at all, not by the reply's shape

```
child	GRANDCHILD_IBR88FKTOE
parent	GRANDCHILD_IBR88FKTOEagentId: a7f77631270208719 (use SendMessage with to: 'a7f77631270208719', summary: '<5-10 word recap>' to continue this agent)
```

### 14-agent-dispatch-defaults-to-background

- **register:** O4
- **verdict:** confirmed
- **claim:** An Agent dispatch that does not specify run_in_background runs asynchronously and notifies on completion.
- **observed:** an unqualified dispatch launched asynchronously and completion arrived as a task notification — background is still the default, so fire-and-forget needs no opt-in

```
emitted dispatch params: {"description":"p","prompt":"Go.","subagent_type":"probe"}

tool_result text: Async agent launched successfully. (This tool result is internal metadata — never quote or paste any part of it, including the agentId below, into a user-facing reply.)
agentId: aaf1ef8e46a169e4b (internal ID - do not mention to user. Use SendMessage with to: 'aaf1ef8e46a169e4b', summary: '<5-10 word recap>' to continue this agent.)

task lifecycle events: task_started task_summary task_updated task_notification task_summary 
```

### 15-subtree-claude-md-and-import

- **register:** ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF)
- **verdict:** confirmed
- **claim:** A subtree CLAUDE.md is loaded when work touches that subtree, and its @-imports transclude like the root's.
- **observed:** in all 3 usable trial(s), reading a file in the subtree loaded sub/CLAUDE.md and transcluded its @-import — the subtree sentinels appear in the agent's output with the root sentinel present as control, and the recorded Read list confirms it never opened either governing file — so the contaminating explanation is ruled out. This is a RATE, not a demonstrated guarantee: 3 trial(s) on this version, which supports the constraint-reinforcer's guaranteed-load claim for subtree launchpads without establishing it. Raise PROBE_SUBTREE_TRIALS before leaning on it for a load-bearing change to K6
- **manual procedure:** For a firmer rate before amending K6 or the register, re-run with PROBE_SUBTREE_TRIALS=10.

```
--- trial 1: usable ---
  agent answer: ROOTMD_FZKD6177TB SUBMD_Q0K7CTE4LY SUBIMPORT_H3F7L4HOEP
  files Read (recorded): /private/tmp/pr-f4/15-subtree-claude-md-and-import/subtree-1/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 2: usable ---
  agent answer: ROOTMD_I0ARL621XG SUBMD_2OHRHYJ6CK SUBIMPORT_5D1JP0II3G
  files Read (recorded): /private/tmp/pr-f4/15-subtree-claude-md-and-import/subtree-2/sub/work.txt 
  stream occurrences — root [control]: 4 · subtree: 3 · subtree-import: 3
--- trial 3: usable ---
  agent answer: ROOTMD_6LG2L8KRNI SUBMD_OVPHOESOOR SUBIMPORT_UIA05SBWCO
  files Read (recorded): /private/tmp/pr-f4/15-subtree-claude-md-and-import/subtree-3/sub/work.txt 
  stream occurrences — root [control]: 3 · subtree: 3 · subtree-import: 3
--- distribution over 3 trial(s): 3 usable · subtree loaded in 3 · its @-import transcluded in 3 ---
```

### 16-verify-skill-available

- **register:** V6
- **verdict:** inconclusive
- **claim:** The harness ships a built-in 'verify' skill for driving the running app from the outside.
- **observed:** OBSERVED: the binary contains a prompt string referring to a PROJECT-level verify skill at .claude/skills/verify/SKILL.md, and no extractable list of bundled skills exists to check against (the bundled-skill positive control hit, so the extraction itself works). INFERRED, NOT SHOWN: that 'verify' is therefore not bundled — the string is equally consistent with a bundled verify that a project can override, so this evidence cannot settle V6 either way. Do not record this as verified
- **manual procedure:** Open an interactive session and read the skills listing directly: is a bundled 'verify' offered in a project that has no .claude/skills/verify/SKILL.md? Only that answer should drive any change to V6 in plugins/promode/agents/verifier.md or the register.
- **attempts:** 2 (re-run after an inconclusive first attempt)

```
binary: /Users/mike/.local/share/claude/versions/2.1.237
positive control (bundled skill "security-review" present): 1
bare "verify" token present: 1
project-skill convention string:  If this repo has no project verify skill (`.claude/skills/verify/SKILL.md`), that is a reason to run `/
```

### 17-import-targets-in-repo-only

- **register:** ⚙ @-import semantics — in-repo targets only
- **verdict:** confirmed
- **claim:** @-import targets resolve only inside the project; an out-of-repo target does not load.
- **observed:** all three arms separate cleanly: the relative in-repo import loaded (control), an ABSOLUTE path pointing INSIDE the project also loaded, and an absolute path pointing outside did not — so the boundary is location, not path style. Import targets are project-scoped, check-claude-md-imports.sh's in-repo rule matches the harness, and a CLAUDE.md cannot pull in machine-local files. Channel note: the agent had no tools, so this is its report of its own context, the only channel a context-membership question has

```
CLAUDE.md imports, three arms:
  1. @inside-notes.md               relative, inside the project  [POSITIVE CONTROL]
  2. @/tmp/pr-f4/17-import-targets-in-repo-only/import-scope/abs-inside-notes.md        absolute, inside the project
  3. @/tmp/pr-f4/17-import-targets-in-repo-only/outside/outside-notes.md           absolute, outside the project
agent answer: RELINREPO_ZM2P6VX43B ABSINREPO_1D2HYI5D0H OUT_ABSENT
resolved — relative-inside: 1 · absolute-inside: 1 · absolute-outside: 0
```

### 18-subagent-model-env-override

- **register:** O39 (model-resolution order), O13
- **verdict:** confirmed
- **claim:** CLAUDE_CODE_SUBAGENT_MODEL overrides a subagent def's own model: frontmatter.
- **observed:** with the env var asking for Sonnet against a def pinned to Haiku in a Haiku session, the subagent reported Sonnet — the env rung still outranks def frontmatter, so a stray CLAUDE_CODE_SUBAGENT_MODEL can silently collapse the roster onto one tier

```
session model: haiku · def frontmatter: model: haiku · CLAUDE_CODE_SUBAGENT_MODEL=sonnet
subagent reported: MODEL=claude-sonnet-5
```

### 50-manual-workflow-per-call-effort

- **register:** O45(e)
- **verdict:** manual-only
- **claim:** The Workflow tool's agent() accepts a per-call effort, unlike Agent/Task dispatch.
- **observed:** not scriptable headless: the Workflow tool is not reachable from a `claude -p` turn in a way a probe can assert on.
- **manual procedure:** In an interactive session with Workflow available, call agent() twice with different effort values and compare the recorded reasoning effort of each child run; or read the Workflow tool schema from the session tool listing and check for an effort field.

### 51-manual-haiku-no-effort-control

- **register:** O45(f)
- **verdict:** manual-only
- **claim:** Haiku exposes no reasoning-effort control; an effort level set on a Haiku-pinned def is silently ignored.
- **observed:** not scriptable headless: 'silently ignored' offers no signal to assert on — the absence of any effect is exactly what makes it unprobeable.
- **manual procedure:** Check the model documentation for the pinned Haiku version's effort support, then set effort on a Haiku def and confirm both that no error is raised and that the recorded thinking-token profile does not move across levels.

### 52-manual-stop-injection-attachment-type

- **register:** O43(c)
- **verdict:** manual-only
- **claim:** Stop-hook injections persist in the transcript as type:attachment / attachment.type:hook_additional_context.
- **observed:** not covered headless by this suite: the probes run with --no-session-persistence, so no transcript survives to inspect. Probe 06 covers the injection's behaviour, not its persisted shape.
- **manual procedure:** Re-run probe 06's fixture WITHOUT --no-session-persistence, then grep the session JSONL under ~/.claude/projects/<slug>/ for hook_additional_context and confirm the attachment shape; remove the scratch project's transcript directory afterwards.

### 53-manual-compact-boundary-entry

- **register:** O43(d)
- **verdict:** manual-only
- **claim:** A compact_boundary system entry is written for both auto and manual compaction, in the same transcript file.
- **observed:** not scriptable cheaply: reaching a genuine auto-compaction means filling a real context window, which no cheap probe can do.
- **manual procedure:** In an interactive session run /compact and confirm a compact_boundary entry appears in the session JSONL; for the auto path, set --autocompact to its smallest window, drive a long turn, and confirm the same entry with the auto trigger.

### 54-manual-genuine-prompt-discriminator

- **register:** O43(e)
- **verdict:** manual-only
- **claim:** A genuine user prompt is distinguishable from a hook-forced continuation in the transcript.
- **observed:** not covered headless by this suite: telling the two apart needs the persisted transcript, which the probes deliberately do not keep.
- **manual procedure:** Run probe 06's fixture with persistence on and compare the transcript entries for the original prompt against the forced continuation; scripts/replay-context-monitor.sh encodes the current discriminator and is the reference implementation to re-validate against.

### 55-manual-per-model-context-windows

- **register:** O43(f)
- **verdict:** manual-only
- **claim:** The pinned models' context windows and effort levels match what the advisory's band arithmetic assumes.
- **observed:** not a harness behaviour a probe can drive: this is model-catalogue data, verified against documentation rather than by observation.
- **manual procedure:** Read the current model documentation for each pinned model, compare against the window figures in docs/decisions/2026-07-context-monitor.md, and re-run scripts/test-context-monitor.sh after any change.

### 56-manual-worktree-baseref-head

- **register:** O6
- **verdict:** manual-only
- **claim:** Worktree isolation honours a baseRef: head setting, so an isolated agent starts from the current head.
- **observed:** not scriptable cheaply: asserting on it needs a real git repo with divergent history plus a full isolated agent run, well beyond a probe's budget.
- **manual procedure:** In a scratch git repo holding a commit on HEAD that is absent from the default branch, dispatch an agent with isolation: worktree under a settings file setting baseRef: head, and confirm the worktree contains that commit.

### 57-manual-reference-venue

- **register:** T23, T30
- **verdict:** manual-only
- **claim:** The reference venue is addressable, deterministically obtainable at an exact version, and its movement is observable.
- **observed:** not scriptable from the CLI: the last probe (2026-07-10) found the DesignSync tool exposed to the main session but NOT to subagents, and no per-file version or etag visible.
- **manual procedure:** From an interactive main session with DesignSync available, list a project's reference screens, fetch one twice and compare checksums, and check whether any per-file version or etag field is exposed; record the answer in docs/decisions/2026-07-refcon-thinning.md.

### 58-manual-parallel-peer-codex

- **register:** O14
- **verdict:** manual-only
- **claim:** A peer CLI (Codex) is installed and drivable for unprimed parallel answers.
- **observed:** deliberately out of scope for this suite: the Codex surface belongs to its own probe suite (task 50), and probing it here would fork the convention across two homes.
- **manual procedure:** Covered by scripts/probes/codex/ once that suite exists; until then check `codex --version` by hand and confirm a non-interactive prompt path.

### 59-manual-subagent-fanout-notification-bubbling

- **register:** probe P2
- **verdict:** manual-only
- **claim:** Background fan-out inside a subagent bubbles duplicate task notifications to the root session.
- **observed:** not asserted headless here: the duplication is a root-session notification effect. Probe 13 covers the capability (nested dispatch) but not the notification behaviour.
- **manual procedure:** In an interactive session, dispatch an agent that itself spawns two BACKGROUND children, and watch whether the root session receives their completion notifications alongside the parent's.

### 60-manual-commands-model-invocable

- **register:** probe P4
- **verdict:** manual-only
- **claim:** Plugin commands stay model-visible and model-invocable, not merely user-typed.
- **observed:** not separated headless from user invocation: probe 12 proves a command EXECUTES when typed; proving the model can choose it unprompted needs a listing observation this suite does not make.
- **manual procedure:** Ask a session to list its available skills and commands and confirm plugin commands appear with their descriptions; then give a prompt matching a command's description without typing the slash form and see whether it is invoked.

### 61-manual-import-labelled-block-placement

- **register:** ⚙ @-import semantics — labelled-block placement
- **verdict:** manual-only
- **claim:** @-imported content is appended as a labelled block after the CLAUDE.md body, not spliced in at the @-line.
- **observed:** not separated headless from mere presence: probe 02 proves the imported content ARRIVES, but its position and labelling live in the assembled system context, which no hook payload or stream event exposes. Asking the model to describe its own context layout would be testimony about formatting — the weakest channel this suite has.
- **manual procedure:** In an interactive session run /context (or ask for the memory section verbatim) on a project whose CLAUDE.md has body text after the @-line, and check whether the imported content appears at the @-line or as a labelled block after the body.

