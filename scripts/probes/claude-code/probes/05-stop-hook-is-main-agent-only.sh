#!/usr/bin/env bash
# Is `Stop` main-agent-only, with subagents firing `SubagentStop` instead?
#
# O43 fact (a). The context-pressure advisory (plugins/promode/hooks/context-monitor.sh) is
# registered on `Stop` alone and does no agent gating of its own — its main-agent-only
# behaviour is *structural*, inherited entirely from this harness fact. If `Stop` ever began
# firing inside subagents, every subagent would start receiving context-occupancy advisories
# written for an orchestrator, and the hook has no filter to stop it.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="O43(a)"
CLAIM="Stop fires for the main agent only (no agent_id in stdin); subagents fire SubagentStop, which carries agent_id."

proj="$(cc_project stop-main-only)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
agents="$(jq -nc '{probe:{description:"trivial", tools:[], prompt:"Reply with exactly PROBE_OK."}}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe", run_in_background false, prompt "Go.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" Stop SubagentStop)")" \
  --tools Agent >/dev/null

stop="$proj/stop.jsonl"; sub="$proj/subagentstop.jsonl"
cc_hook_payloads "$proj" Stop > "$stop" 2>/dev/null
cc_hook_payloads "$proj" SubagentStop > "$sub" 2>/dev/null

ev="$proj/evidence.txt"
{ printf 'Stop payloads: %s (with agent_id: %s)\n' \
    "$(cc_count_lines "$stop")" "$(cc_count_matching "$stop" 'select(.agent_id != null) | .agent_id')"
  printf 'SubagentStop payloads: %s (with agent_id: %s)\n' \
    "$(cc_count_lines "$sub")" "$(cc_count_matching "$sub" 'select(.agent_id != null) | .agent_id')"
  printf -- '--- Stop keys ---\n'; jq -rc 'keys' < "$stop" 2>/dev/null | head -2
  printf -- '--- SubagentStop keys ---\n'; jq -rc 'keys' < "$sub" 2>/dev/null | head -2
} > "$ev"

n_stop="$(cc_count_lines "$stop")"
n_sub="$(cc_count_lines "$sub")"
stop_with_id="$(cc_count_matching "$stop" 'select(.agent_id != null) | .agent_id')"
sub_with_id="$(cc_count_matching "$sub" 'select(.agent_id != null) | .agent_id')"

if [ "$n_stop" -eq 0 ] || [ "$n_sub" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "did not observe both events (Stop=$n_stop, SubagentStop=$n_sub) — nothing can be concluded about the split" \
    --evidence-file "$ev"
elif [ "$stop_with_id" -eq 0 ] && [ "$sub_with_id" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "Stop fired without agent_id while the subagent's teardown arrived as SubagentStop carrying agent_id and agent_type — the split holds" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the Stop/SubagentStop split did not hold as recorded (Stop-with-agent_id=$stop_with_id, SubagentStop-with-agent_id=$sub_with_id) — context-monitor.sh's structural main-only guarantee needs re-examining" \
    --evidence-file "$ev"
fi
