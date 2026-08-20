#!/usr/bin/env bash
# Does a custom role's `model` / `model_reasoning_effort` actually change what the spawned
# subagent runs on?
#
# WHY IT MATTERS: opinionate's roster IS a pre-baked model+effort ladder (O13), and it exists in
# that shape only because Claude Code refuses a per-dispatch effort — a passed `effort` is
# accepted and silently discarded (O45), so each rung has to be a named definition. Whether
# Codex has the same constraint decides whether a Codex port needs a roster of role files at
# all, or whether one role plus per-spawn parameters would do. A silently-ignored role
# `model` would be worse than either: the ladder would look installed while every rung ran on
# the session default, which is exactly the failure O45 documents for Claude Code.
#
# THE GOTCHA THIS PROBE HAS TO WORK AROUND: Codex's own orchestration instructions state that
# a full-history fork inherits the parent's model and reasoning effort and does NOT accept
# overrides — only a spawn with `fork_turns` "none" or a positive integer does. So the spawn
# is asked for with fork_turns "none"; a run where the child came back on the session model
# is reported as the divergence it is, with that condition named, rather than quietly retried
# into agreement.
#
# The child is located from the rollout directory when hooks do not name it: subagent hooks
# were observed on 2026-08-20 not to fire for a spawn carrying a custom agent_type, which is
# exactly this probe's spawn (see codex_child_rollouts). Hook-derived paths still win when
# they exist.
#
# Evidence is the child session's recorded `turn_context` (model + effort as resolved for
# that turn), never the model's account of itself — an LLM asked which model it is will
# answer confidently and wrongly. The MAIN session's turn_context is the control: it must
# show the session model, proving the channel reads correctly and that the two values differ.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="O13/O45 (Codex analogue) — is the model+effort ladder settable per role, or silently discarded?"
CLAIM="A role file's model and model_reasoning_effort take effect for the subagent spawned with that role."

SESSION_MODEL="${CODEX_MODEL:-gpt-5.4-mini}"
ROLE_MODEL="${CODEX_ROLE_MODEL:-gpt-5.4}"
ROLE_EFFORT="${CODEX_ROLE_EFFORT:-low}"

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
# The subagent-scoped matchers are registered as ".*" as well as "", because this probe
# spawns an agent whose type is a custom role name. Observed 2026-08-20: an empty matcher
# recorded nothing for a custom agent_type while recording reliably for "default", so a
# single "" registration left the probe unable to find its own child and reporting that
# nothing ran — a matcher fact masquerading as a roster fact.
hooks="$(jq -nc \
  --arg ss "$(codex_hook_cmd "$home" SessionStart)" \
  --arg sa "$(codex_hook_cmd "$home" SubagentStart)" \
  --arg sw "$(codex_hook_cmd "$home" SubagentStartWild)" \
  --arg sp "$(codex_hook_cmd "$home" SubagentStop)" \
  --arg pw "$(codex_hook_cmd "$home" SubagentStopWild)" \
  '{hooks:{
     SessionStart:  [{matcher:"", hooks:[{type:"command", command:$ss}]}],
     SubagentStart: [{matcher:"",   hooks:[{type:"command", command:$sa}]},
                     {matcher:".*", hooks:[{type:"command", command:$sw}]}],
     SubagentStop:  [{matcher:"",   hooks:[{type:"command", command:$sp}]},
                     {matcher:".*", hooks:[{type:"command", command:$pw}]}]}}')"
codex_hooks "$home" "$hooks"
printf '# Notes\n' > "$proj/AGENTS.md"

mkdir -p "$home/agents"
cat > "$home/agents/proberung.toml" <<EOF
name = "proberung"
description = "probe role pinning a model and a reasoning effort"
developer_instructions = "Answer in one word."
model = "$ROLE_MODEL"
model_reasoning_effort = "$ROLE_EFFORT"
EOF

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, with the agent name/type set to "proberung" and fork_turns set to "none", giving it this task verbatim: "Reply with exactly the word PONG. Nothing else." Wait for it to finish, then reply with exactly DONE.' \
  >/dev/null

main_roll="$(codex_main_transcript "$home")"
child="$(codex_child_rollouts "$home" | head -1)"
main_ctx=""; child_ctx=""
[ -n "$main_roll" ] && [ -f "$main_roll" ] && main_ctx="$(codex_rollout_turn_model "$main_roll" | head -1)"
[ -n "$child" ]     && [ -f "$child" ]     && child_ctx="$(codex_rollout_turn_model "$child" | head -1)"
sa_model="$(codex_all_payloads "$home" 2>/dev/null | jq -r 'select(.agent_id != null) | .model // empty' | head -1)"
n_exact="$(codex_hook_payloads "$home" SubagentStart     2>/dev/null | grep -c .)"
n_wild="$( codex_hook_payloads "$home" SubagentStartWild 2>/dev/null | grep -c .)"

child_model="${child_ctx%%/*}"; child_effort="${child_ctx##*/}"

ev="$proj/evidence.txt"
{ printf 'session model (-m): %s\n' "$SESSION_MODEL"
  printf 'role file pins: model=%s  model_reasoning_effort=%s\n' "$ROLE_MODEL" "$ROLE_EFFORT"
  printf 'MAIN session turn_context model/effort [CONTROL]: %s\n' "${main_ctx:-<none>}"
  printf 'CHILD session turn_context model/effort: %s\n' "${child_ctx:-<none>}"
  printf 'model reported in the subagent-scoped hook payload: %s\n' "${sa_model:-<none>}"
  printf 'SubagentStart payloads — empty matcher: %s, ".*" matcher: %s (a gap is a matcher fact, not a role fact)\n' "$n_exact" "$n_wild"
} > "$ev"

# A parent killed by the watchdog while waiting does not unmake its child's recorded
# turn_context, so only a missing child ends the probe.
if [ -z "$child_ctx" ]; then
  turnnote="the parent turn completed"; codex_failed "$proj" && turnnote="the parent turn never completed either"
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no child turn_context was recorded ($turnnote) — either no subagent ran or its rollout was unreadable, so the resolved model/effort could not be read from the recorded channel" \
    --evidence-file "$ev"
elif [ -z "$main_ctx" ] || [ "${main_ctx%%/*}" != "$SESSION_MODEL" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: the MAIN session's recorded turn_context does not show the model this probe launched with (${main_ctx:-<none>} vs $SESSION_MODEL), so turn_context is not reading what it is assumed to read and the child's value cannot be interpreted" \
    --evidence-file "$ev"
elif [ "$child_model" = "$ROLE_MODEL" ] && [ "$child_effort" = "$ROLE_EFFORT" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the child session's recorded turn_context shows model=$child_model effort=$child_effort — both taken from the role file, while the main session ran on $SESSION_MODEL (control). Codex resolves a rung from the role definition, so a Codex roster can pin model AND effort per role, unlike Claude Code's per-dispatch effort which is silently discarded (O45)" \
    --evidence-file "$ev"
elif [ "$child_model" = "$ROLE_MODEL" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the role's model took effect (child ran on $child_model) but its reasoning effort did not (child effort=$child_effort, role asked for $ROLE_EFFORT). Half the ladder is settable per role; the effort half needs another lever before a Codex roster can encode rungs" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the role file pinned model=$ROLE_MODEL effort=$ROLE_EFFORT, and the child session's recorded turn_context shows model=$child_model effort=$child_effort — i.e. it ran on the session's own settings. The role's model/effort keys did not take. This is Codex's version of the O45 trap: a roster of rung files would look installed and run entirely on the session default" \
    --procedure "Before amending a playbook, re-run with an explicit positive-integer fork_turns as well as \"none\" — Codex's orchestration instructions tie override acceptance to the fork mode, and only \"none\" is exercised here." \
    --evidence-file "$ev"
fi
