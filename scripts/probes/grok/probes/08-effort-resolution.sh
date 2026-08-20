#!/usr/bin/env bash
# Where does a subagent's REASONING EFFORT come from — the parent session, or its own agent
# definition?
#
# Opinionate's roster is a pre-baked model+effort ladder (O13), and it exists in that shape
# because of a harness fact: on Claude Code effort can only be set per DEFINITION — a
# per-dispatch effort is accepted and silently discarded (O45). Whether Grok has the same
# constraint decides whether an opinionate-for-Grok roster needs the same named-rung design or
# could set effort at spawn time. So the question here is not "what is the default", it is
# "can a definition pin it, and does a child otherwise inherit".
#
# OBSERVABLE, RECORDED BY THE HARNESS: every session — child sessions included — writes a
# `summary.json` carrying `reasoning_effort` and `current_model_id` for that session. No
# model testimony, no timing heuristics.
#
# THE FIXTURE: the primary runs at `low` (a value nothing else in the fixture uses, so any
# `low` downstream can only have come from inheritance), and three children are spawned:
#
#   probe-inherit       no effort key          → CONTROL: must come out `low`, which is what
#                                                proves the fixture propagates anything at all
#   probe-snake-effort  reasoning_effort: high → the spelling the bundled definitions use
#   probe-camel-effort  reasoningEffort:  high → the spelling probe 07 found to be the parsed
#                                                one for a DIFFERENT key; testing a second key
#                                                is what turns that probe's single-key
#                                                observation into something generalisable
#
# SCOPE LIMIT, stated because it bounds the finding: the model half of the resolution ladder
# (spawn override → role → persona → parent) is NOT measured here. This account is entitled
# to exactly one model, so a model override cannot be distinguished from a model default —
# `grok models` is the check, and probe 52 carries the manual procedure.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="O13/O45 analogue on Grok (pre-baked rungs) · survey §2 'Resolution of model/effort: spawn override → role → persona → parent'"
CLAIM="A subagent inherits the parent session's reasoning effort unless its own agent definition pins one."

proj="$(grok_project effort-resolution)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'Answer questions directly.\n' > "$proj/AGENTS.md"
mkdir -p "$proj/.grok/agents"
def() {
  { printf -- '---\nname: %s\ndescription: probe agent %s\nprompt_mode: extend\n' "$1" "$1"
    [ -n "$2" ] && printf '%s\n' "$2"
    printf -- '---\nComplete the assigned task. Reply with exactly what was asked.\n'
  } > "$proj/.grok/agents/$1.md"
}
def probe-inherit      ''
def probe-snake-effort 'reasoning_effort: high'
def probe-camel-effort 'reasoningEffort: high'

grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" SubagentStop

grok_run "$proj" \
  'Spawn exactly three subagents with the task tool, one of each subagent_type: "probe-inherit", "probe-snake-effort", "probe-camel-effort". Give every one of them exactly this prompt: "Reply with the single word PONG." Then reply with exactly the word OK.' \
  --reasoning-effort low >/dev/null

sstop="$proj/subagentstop.jsonl"; grok_hook_payloads "$proj" SubagentStop > "$sstop" 2>/dev/null
home="$(_grok_home_for "$proj")"

# effort_of <subagent-type> — the effort the harness recorded for that child's own session.
effort_of() {
  local id d
  id="$(jq -r --arg t "$1" 'select(.subagentType==$t) | .sessionId' < "$sstop" 2>/dev/null | head -1)"
  [ -n "$id" ] || return 0
  d="$(find "$home/sessions" -mindepth 2 -maxdepth 2 -type d -name "$id" 2>/dev/null | head -1)"
  [ -n "$d" ] || return 0
  jq -r '.reasoning_effort // empty' "$d/summary.json" 2>/dev/null
}
primary_dir="$(grok_session_dirs "$proj" primary | head -1)"
p_effort=""; p_model=""
if [ -n "$primary_dir" ]; then
  p_effort="$(jq -r '.reasoning_effort // empty' "$primary_dir/summary.json" 2>/dev/null)"
  p_model="$(jq -r '.current_model_id // empty' "$primary_dir/summary.json" 2>/dev/null)"
fi
inherit="$(effort_of probe-inherit)"
snake="$(effort_of probe-snake-effort)"
camel="$(effort_of probe-camel-effort)"

ev="$proj/evidence.txt"
{ printf 'primary session: effort=%s model=%s (invoked with --reasoning-effort low)\n' "${p_effort:-<none>}" "${p_model:-<none>}"
  printf 'child efforts, from each child session summary.json:\n'
  printf '  probe-inherit      (no key)                [CONTROL]: %s\n' "${inherit:-<no child ran>}"
  printf '  probe-snake-effort (reasoning_effort: high)         : %s\n' "${snake:-<no child ran>}"
  printf '  probe-camel-effort (reasoningEffort: high)          : %s\n' "${camel:-<no child ran>}"
  printf 'SubagentStop payloads: %s\n' "$(jq -rc '[.subagentType, .sessionId]' < "$sstop" 2>/dev/null | tr '\n' ' ')"
  printf 'models available to this account (model-half scope limit): %s\n' \
    "$( ( cd "$proj" && GROK_HOME="$home" HOME="$(_grok_fakehome_for "$proj")" "${GROK_BIN:-grok}" models 2>&1 | tr '\n' ' ' ) | head -c 300)"
  printf "main agent's answer: %s\n" "$(grok_final_text "$proj" | head -c 200)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

pinned=""
[ "$snake" = "high" ] && pinned="reasoning_effort (snake_case)"
[ "$camel" = "high" ] && pinned="${pinned:+$pinned and }reasoningEffort (camelCase)"

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ -z "$inherit" ] || [ -z "$snake" ] || [ -z "$camel" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "not all three children ran or not all recorded an effort (inherit=${inherit:-none} snake=${snake:-none} camel=${camel:-none}), so the definition-pin and the inherited value could not be compared in one run" \
    --evidence-file "$ev"
elif [ "$p_effort" != "low" ] || [ "$inherit" != "low" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the control failed: the primary recorded effort '${p_effort:-none}' despite being invoked with --reasoning-effort low, and the un-pinned child recorded '${inherit:-none}' — so this run cannot tell an inherited value from a default and nothing about resolution was established" \
    --evidence-file "$ev"
elif [ -n "$pinned" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "effort resolves parent-then-definition, and a definition CAN pin it: the primary ran at low, the un-pinned child inherited low (control), and the child whose definition set high recorded high — the working key being $pinned (the other spelling did not take effect). An opinionate-for-Grok roster can pre-bake effort rungs as agent definitions exactly as O13 does on Claude Code. NOT MEASURED: the model half of the ladder — this account is entitled to a single model, so no model override could be distinguished from the default (see the manual probe)" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: children inherit the parent's effort (primary low → un-pinned child low, control held), but NEITHER spelling of an effort key in the agent definition changed it (reasoning_effort→$snake, reasoningEffort→$camel). INFERRED: on this version an agent definition cannot pin reasoning effort, so a Grok roster cannot pre-bake effort rungs the way opinionate's Claude Code roster does — effort would have to be set per session at invocation, which is a materially different orchestration design" \
    --procedure "Try the remaining surfaces one at a time — [subagents.roles.<name>] reasoning_effort in the scratch config.toml, a .grok/roles/*.toml file, and a persona's reasoning_effort — reading each child's summary.json for the recorded value." \
    --evidence-file "$ev"
fi
