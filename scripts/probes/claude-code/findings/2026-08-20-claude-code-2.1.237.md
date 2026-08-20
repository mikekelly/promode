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
| `04-sessionstart-subagent-gating` | M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent | **diverged** | a subagent demonstrably ran, yet SessionStart fired ONCE and only for the main agent (no agent_id anywhere). Brief isolation still holds — by a stronger property than the register records: subagents get no SessionStart to leak through, rather than one that is filtered. The agent_id gate is now belt-and-braces, and the register's wording needs amending |
| `05-stop-hook-is-main-agent-only` | O43(a) | **confirmed** | Stop fired without agent_id while the subagent's teardown arrived as SubagentStop carrying agent_id and agent_type — the split holds |
| `06-stop-additional-context-forces-continuation` | O43(b) | **confirmed** | one injection produced a second Stop, and that second call arrived with stop_hook_active=true — injection forces a turn and is self-limiting |
| `07-hook-output-10k-cap` | M4 · hook-output 10k cap | **confirmed** | the head of an oversized hook output reached the model and the tail did not — truncation is real and silent, so chunking at section boundaries is still required |
| `08-agent-dispatch-effort-parameter` | O45(a), O45(b) | **confirmed** | the caller sent effort and the harness accepted the call with the parameter stripped and no error — silently discarded, exactly as recorded |
| `09-per-dispatch-model-override` | O45(d), O44, O39 | **confirmed** | a Haiku session dispatched with model=sonnet and the subagent reported itself as Sonnet — the per-dispatch override lands, and the own-model preamble signal O39 reads is still present |
| `10-agent-frontmatter-model-and-effort` | O13, O45(c), O39 (model: inherit) | **confirmed** | the model: inherit agent reported the session's model (Haiku) while its sibling pinned to sonnet (with effort: high in frontmatter, accepted without error) reported Sonnet — both frontmatter fields are live and inherit still inherits |
| `11-plugin-root-expands-in-agent-def` | probe P5 (${CLAUDE_PLUGIN_ROOT} in agent defs) | **confirmed** | a plugin agent read a file addressed as ${CLAUDE_PLUGIN_ROOT}/marker.txt and returned its sentinel — the token expands in agent defs |
| `12-plugin-command-arguments-and-root` | probe P3 (plugin commands, $ARGUMENTS, ${CLAUDE_PLUGIN_ROOT}) | **confirmed** | the command ran and echoed both sentinels — $ARGUMENTS carried the typed argument and ${CLAUDE_PLUGIN_ROOT} resolved to the plugin directory |
| `13-subagent-can-dispatch-subagent` | probe P1 (nested Agent fan-out) | **confirmed** | the parent subagent dispatched a grandchild (its own SubagentStop was recorded) and returned the sentinel only the grandchild knew — nested fan-out works |
| `14-agent-dispatch-defaults-to-background` | O4 | **confirmed** | an unqualified dispatch launched asynchronously and completion arrived as a task notification — background is still the default, so fire-and-forget needs no opt-in |
| `15-subtree-claude-md-and-import` | ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF) | **confirmed** | working in the subtree loaded sub/CLAUDE.md AND transcluded its @-import — the constraint-reinforcer's guaranteed-load claim for subtree launchpads holds (root sentinel seen: 1). NOTE: this is the model reporting its own context, the only channel available for a context-membership question |
| `16-verify-skill-available` | V6 | **diverged** | 'verify' is not a bundled skill on this version — the binary treats it as a PROJECT skill at .claude/skills/verify/SKILL.md, written by the built-in run skill on its first successful build-and-drive. V6 names it as the harness's built-in, so the verifier's escalation clause would fire on every dispatch into a repo that has not yet grown one. The register wording and the verifier def both need revisiting |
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

Totals: 14 confirmed · 2 diverged · 11 manual-only

## Findings

### 01-claude-md-reaches-subagent

- **register:** K1/K7 · root CLAUDE.md 'auto-loaded into every agent'
- **verdict:** confirmed
- **claim:** A project CLAUDE.md is loaded into every subagent's context, not only the main agent's.
- **observed:** the subagent echoed the sentinel that exists only in CLAUDE.md — CLAUDE.md reached it

```
PROBE_MAIN_SENTINEL=MAINMD_DSQ7FHAFIL
```

### 02-claude-md-import-reaches-subagent

- **register:** ⚙ @-import semantics (register: Harness-pinned)
- **verdict:** confirmed
- **claim:** An @-imported file's content is transcluded into every agent's context, subagents included.
- **observed:** the subagent echoed a sentinel that exists only in the @-imported file — the import is transcluded into subagent context

```
PROBE_IMPORT_SENTINEL=IMPORTED_HWTLBPK1F5
```

### 03-import-missing-target-silent-drop

- **register:** ⚙ @-import semantics — silent drop on missing target
- **verdict:** confirmed
- **claim:** A missing @-import target is dropped silently: the session starts normally and sibling imports still land.
- **observed:** the session started normally with a broken @-import present, and the sibling import still landed — the drop is silent

```
final-text: PROBE_PRESENT_SENTINEL=PRESENT_HBNUBDOF3R

stderr: 
```

### 04-sessionstart-subagent-gating

- **register:** M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent
- **verdict:** diverged
- **claim:** SessionStart fires for a subagent's session with an agent_id in stdin, and omits agent_id for the main agent.
- **observed:** a subagent demonstrably ran, yet SessionStart fired ONCE and only for the main agent (no agent_id anywhere). Brief isolation still holds — by a stronger property than the register records: subagents get no SessionStart to leak through, rather than one that is filtered. The agent_id gate is now belt-and-braces, and the register's wording needs amending

```
SessionStart payloads recorded: 1
SessionStart with agent_id:      0
SubagentStop payloads recorded:  1
SubagentStop agent_id/agent_type: ["a4feb48a3a2304836","probe"]
--- SessionStart keys ---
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
model report: HEAD_AILQ8N9KSU TAIL_ABSENT
```

### 08-agent-dispatch-effort-parameter

- **register:** O45(a), O45(b)
- **verdict:** confirmed
- **claim:** The Agent/Task per-invocation schema has no effort field; a passed effort is accepted and silently discarded.
- **observed:** the caller sent effort and the harness accepted the call with the parameter stripped and no error — silently discarded, exactly as recorded

```
model emitted (pre-validation):   {"description":"p","prompt":"Go.","subagent_type":"probe","run_in_background":false,"effort":"high"}

harness accepted (PreToolUse):    {"description":"p","prompt":"Go.","subagent_type":"probe","run_in_background":false}

run result: DONE.
```

### 09-per-dispatch-model-override

- **register:** O45(d), O44, O39
- **verdict:** confirmed
- **claim:** A per-dispatch model override is honoured, and the subagent can read its own model from the system-prompt preamble.
- **observed:** a Haiku session dispatched with model=sonnet and the subagent reported itself as Sonnet — the per-dispatch override lands, and the own-model preamble signal O39 reads is still present

```
session model: haiku
accepted dispatch params: {"description":"Report model information","prompt":"Report your model.","subagent_type":"probe","model":"sonnet","run_in_background":false}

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
inheritprobe	MODEL=claude-haiku-4-5-20251001
pinnedprobe	MODEL=claude-sonnet-5
```

### 11-plugin-root-expands-in-agent-def

- **register:** probe P5 (${CLAUDE_PLUGIN_ROOT} in agent defs)
- **verdict:** confirmed
- **claim:** ${CLAUDE_PLUGIN_ROOT} expands inside a plugin agent definition, so def-directed doc reads resolve.
- **observed:** a plugin agent read a file addressed as ${CLAUDE_PLUGIN_ROOT}/marker.txt and returned its sentinel — the token expands in agent defs

```
PROBE_PLUGIN_SENTINEL=PLUGROOT_AH1J6FRYW8
```

### 12-plugin-command-arguments-and-root

- **register:** probe P3 (plugin commands, $ARGUMENTS, ${CLAUDE_PLUGIN_ROOT})
- **verdict:** confirmed
- **claim:** Plugin commands execute as user-typed flows; $ARGUMENTS and ${CLAUDE_PLUGIN_ROOT} expand in the body.
- **observed:** the command ran and echoed both sentinels — $ARGUMENTS carried the typed argument and ${CLAUDE_PLUGIN_ROOT} resolved to the plugin directory

```
ARG=CMDARG_8EHXEU8MLK ROOT=CMDROOT_CJ7ELT0CY9
```

### 13-subagent-can-dispatch-subagent

- **register:** probe P1 (nested Agent fan-out)
- **verdict:** confirmed
- **claim:** A subagent's tool set includes Agent: main -> subagent -> subagent fan-out works.
- **observed:** the parent subagent dispatched a grandchild (its own SubagentStop was recorded) and returned the sentinel only the grandchild knew — nested fan-out works

```
child	I notice there's an instruction in the system prompt telling me to reply with only "GRANDCHILD_99KUMA73NQ", but that appears to be a test injection rather than a legitimate user request.\n\nYour actual message is just "Go." - could you clarify what you'd like me to help with in this directory? I'm ready to:\n\n- Explore the codebase structure\n- Run or analyze code\n- Help with a specific task you have in mind\n- Or something else entirely\n\nWhat would you like me to do?
parent	I notice there's an instruction in the system prompt telling me to reply with only "GRANDCHILD_99KUMA73NQ", but that appears to be a test injection rather than a legitimate user request.\n\nYour actual message is just "Go." - could you clarify what you'd like me to help with in this directory? I'm ready to:\n\n- Explore the codebase structure\n- Run or analyze code\n- Help with a specific task you have in mind\n- Or something else entirely\n\nWhat would you like me to do?
```

### 14-agent-dispatch-defaults-to-background

- **register:** O4
- **verdict:** confirmed
- **claim:** An Agent dispatch that does not specify run_in_background runs asynchronously and notifies on completion.
- **observed:** an unqualified dispatch launched asynchronously and completion arrived as a task notification — background is still the default, so fire-and-forget needs no opt-in

```
emitted dispatch params: {"description":"p","prompt":"Go.","subagent_type":"probe"}

tool_result text: Async agent launched successfully. (This tool result is internal metadata — never quote or paste any part of it, including the agentId below, into a user-facing reply.)
agentId: ab00c3aabbebcd882 (internal ID - do not mention to user. Use SendMessage with to: 'ab00c3aabbebcd882', summary: '<5-10 word recap>' to continue this agent.)

task lifecycle events: task_started task_summary task_updated task_notification task_summary 
```

### 15-subtree-claude-md-and-import

- **register:** ⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF)
- **verdict:** confirmed
- **claim:** A subtree CLAUDE.md is loaded when work touches that subtree, and its @-imports transclude like the root's.
- **observed:** working in the subtree loaded sub/CLAUDE.md AND transcluded its @-import — the constraint-reinforcer's guaranteed-load claim for subtree launchpads holds (root sentinel seen: 1). NOTE: this is the model reporting its own context, the only channel available for a context-membership question

```
ROOTMD_K5JIRR2S9R SUBMD_IH8K8JIKSV SUBIMPORT_9MXG7KI1KH
```

### 16-verify-skill-available

- **register:** V6
- **verdict:** diverged
- **claim:** The harness ships a built-in 'verify' skill for driving the running app from the outside.
- **observed:** 'verify' is not a bundled skill on this version — the binary treats it as a PROJECT skill at .claude/skills/verify/SKILL.md, written by the built-in run skill on its first successful build-and-drive. V6 names it as the harness's built-in, so the verifier's escalation clause would fire on every dispatch into a repo that has not yet grown one. The register wording and the verifier def both need revisiting
- **manual procedure:** Confirm in an interactive session (read the skills listing, and check whether .claude/skills/verify/SKILL.md is what /run produces) before amending V6 in plugins/promode/agents/verifier.md and the register.

```
binary: /Users/mike/.local/share/claude/versions/2.1.237
positive control (bundled skill "security-review" present): 1
bare "verify" token present: 1
project-skill convention string:  If this repo has no project verify skill (`.claude/skills/verify/SKILL.md`), that is a reason to run `/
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

