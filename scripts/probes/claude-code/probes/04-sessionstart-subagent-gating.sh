#!/usr/bin/env bash
# Does SessionStart fire for a SUBAGENT, and if so does its stdin carry `agent_id`?
#
# This is the single most load-bearing harness fact in the promode corpus. The whole
# main-agent-brief design (root CLAUDE.md; plugins/promode/hooks/promode-main-context.sh)
# rests on it: the brief is injected at SessionStart and withheld "whenever stdin carries an
# agent_id", so that "delegate everything, never do the work yourself" never reaches the
# subagents that exist to do the work. scripts/check-hook-agent-gating.sh proves the HOOK
# honours that contract against synthetic stdin; only a live probe can prove the HARNESS
# still supplies the discriminator the contract reads.
#
# The "compared nothing" trap is acute here: an absent subagent SessionStart looks identical
# to a subagent that never ran. So the probe refuses to conclude anything unless a
# SubagentStop payload proves a subagent really did run.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent"
CLAIM="SessionStart fires for a subagent's session with an agent_id in stdin, and omits agent_id for the main agent."

proj="$(cc_project sessionstart-gating)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
agents="$(jq -nc '{probe:{description:"trivial", tools:[], prompt:"Reply with exactly PROBE_OK."}}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe", run_in_background false, prompt "Go.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SessionStart SubagentStop)")" \
  --tools Agent >/dev/null

ss="$proj/sessionstart.jsonl"; sub="$proj/subagentstop.jsonl"
cc_hook_payloads "$proj" SessionStart > "$ss" 2>/dev/null
cc_hook_payloads "$proj" SubagentStop > "$sub" 2>/dev/null

ev="$proj/evidence.txt"
{ printf 'SessionStart payloads recorded: %s\n' "$(cc_count_lines "$ss")"
  printf 'SessionStart with agent_id:      %s\n' "$(cc_count_matching "$ss" 'select(.agent_id != null) | .agent_id')"
  printf 'SubagentStop payloads recorded:  %s\n' "$(cc_count_lines "$sub")"
  printf 'SubagentStop agent_id/agent_type: %s\n' "$(jq -rc '[.agent_id, .agent_type]' < "$sub" 2>/dev/null | head -3)"
  printf -- '--- SessionStart keys ---\n'; jq -rc 'keys' < "$ss" 2>/dev/null
} > "$ev"

subagent_ran="$(cc_count_lines "$sub")"
ss_count="$(cc_count_lines "$ss")"
ss_with_id="$(cc_count_matching "$ss" 'select(.agent_id != null) | .agent_id')"

if [ "$ss_count" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no SessionStart payload at all — the recorder hook never fired, so nothing about gating was observed" \
    --evidence-file "$ev"
elif [ "$subagent_ran" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent ran (no SubagentStop payload), so the absence of a subagent SessionStart proves nothing" \
    --evidence-file "$ev"
elif [ "$ss_with_id" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a subagent SessionStart fired carrying agent_id; the main-agent SessionStart has none — the gating discriminator is live" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "a subagent demonstrably ran, yet SessionStart fired ONCE and only for the main agent (no agent_id anywhere). Brief isolation still holds — by a stronger property than the register records: subagents get no SessionStart to leak through, rather than one that is filtered. The agent_id gate is now belt-and-braces, and the register's wording needs amending" \
    --evidence-file "$ev"
fi
