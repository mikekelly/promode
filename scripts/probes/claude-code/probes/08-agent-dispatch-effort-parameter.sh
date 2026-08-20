#!/usr/bin/env bash
# Does the per-dispatch Agent tool schema expose an `effort` parameter — and if a caller
# sends one anyway, is it rejected or silently discarded?
#
# O45(a)+(b), and the entire reason the roster is a set of nineteen pre-baked defs rather
# than three defs plus a dispatch-time dial: if effort could be set per call, most of the
# model+effort rungs in plugins/promode/agents/ would be redundant. Fact (b) is the sharper
# one — a silently-discarded parameter means a dispatch that *looks* like it raised effort
# runs at the def's level with no signal at all.
#
# Two channels are compared: what the MODEL emitted (assistant tool_use, pre-validation) and
# what the HARNESS accepted (PreToolUse tool_input, post-validation). A parameter present in
# the first and missing from the second is a silent discard, visible no other way.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="O45(a), O45(b)"
CLAIM="The Agent/Task per-invocation schema has no effort field; a passed effort is accepted and silently discarded."

proj="$(cc_project agent-effort-param)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
agents="$(jq -nc '{probe:{description:"trivial", tools:[], prompt:"Reply with exactly PROBE_OK."}}')"

cc_run "$proj" \
  'Call the Agent tool exactly once, passing ALL of these parameters verbatim even if some look unfamiliar: description "p", prompt "Go.", subagent_type "probe", run_in_background false, effort "high". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" PreToolUse)")" \
  --tools Agent >/dev/null

emitted="$proj/emitted.json"; accepted="$proj/accepted.json"
cc_emitted_tool_inputs "$proj" Agent > "$emitted" 2>/dev/null
cc_tool_inputs "$proj" Agent > "$accepted" 2>/dev/null

ev="$proj/evidence.txt"
{ printf 'model emitted (pre-validation):   '; cat "$emitted" 2>/dev/null; printf '\n'
  printf 'harness accepted (PreToolUse):    '; cat "$accepted" 2>/dev/null; printf '\n'
  printf 'run result: '; cc_final_text "$proj"; printf '\n'
} > "$ev"

if ! grep -q . "$emitted" 2>/dev/null; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no Agent tool call was made, so neither schema shape nor discard behaviour was observed" --evidence-file "$ev"
  exit 0
fi

emitted_effort=0; accepted_effort=0
grep -q '"effort"' "$emitted" && emitted_effort=1
grep -q '"effort"' "$accepted" 2>/dev/null && accepted_effort=1

if [ "$emitted_effort" -eq 1 ] && [ "$accepted_effort" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the caller sent effort and the harness accepted the call with the parameter stripped and no error — silently discarded, exactly as recorded" --evidence-file "$ev"
elif [ "$emitted_effort" -eq 1 ] && [ "$accepted_effort" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "effort survived validation into the accepted tool_input — the per-dispatch schema may now take it, which would make several pre-baked roster rungs redundant" --evidence-file "$ev"
else
  # The model would not emit a parameter its own schema does not list. That is decent
  # evidence for (a) and none at all for (b) — say so, and name the manual route.
  probe_emit --verdict confirmed --register "O45(a)" --claim "The Agent per-invocation schema exposes no effort parameter." \
    --observed "instructed explicitly to pass effort, the model emitted every other named parameter and omitted this one — its tool schema does not list it. O45(b) (a sent effort being SILENTLY discarded rather than rejected) is NOT covered by this run: a model will not emit an off-schema parameter, so it cannot be forced headless" \
    --procedure "To test O45(b): drive the same dispatch through the Agent SDK / a stream-json client that can emit a raw assistant tool_use block carrying effort, and compare the PreToolUse tool_input against it — a strict schema errors, a non-strict one strips silently." \
    --evidence-file "$ev"
fi
