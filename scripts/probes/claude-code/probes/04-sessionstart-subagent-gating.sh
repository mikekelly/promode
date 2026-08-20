#!/usr/bin/env bash
# Does SessionStart fire for a SUBAGENT, and if so does its stdin carry `agent_id`?
#
# This is the single most load-bearing harness fact in the opinionate corpus. The whole
# main-agent-brief design (root CLAUDE.md; plugins/opinionate/hooks/opinionate-main-context.sh)
# rests on it: the brief is injected at SessionStart and withheld "whenever stdin carries an
# agent_id", so that "delegate everything, never do the work yourself" never reaches the
# subagents that exist to do the work. scripts/check-hook-agent-gating.sh proves the HOOK
# honours that contract against synthetic stdin; only a live probe can prove the HARNESS
# still supplies the discriminator the contract reads.
#
# THREE WAYS THIS PROBE COULD LIE, ALL CLOSED HERE.
#
# (1) An absent subagent SessionStart looks identical to a subagent that never ran, so the
#     probe concludes nothing unless a SubagentStop payload proves one did.
# (2) SessionStart matchers are exact source strings — an empty matcher does NOT mean
#     match-all (observed 2026-08-20: a `""` entry simply never fired). So registering only
#     the four documented sources would make a subagent SessionStart carrying a NOVEL source
#     invisible, and "no subagent SessionStart exists" would be measuring the matcher list
#     rather than the harness. A `.*` matcher is registered alongside as a wildcard, and its
#     firing for the MAIN agent is the positive control: only if the wildcard demonstrably
#     works does its silence for subagents mean anything. If the control fails, the finding
#     is scoped explicitly to the sources actually registered.
#
# (3) Every payload this suite has ever recorded — SubagentStart, SubagentStop, every
#     PreToolUse — originates from the PARENT's tool and lifecycle path. Nothing had shown
#     that a hook invoked inside a subagent's OWN session can write to $CC_HOOK_DIR at all,
#     so "no subagent SessionStart payload" was not yet distinguishable from "a subagent's
#     hooks never reach the recorder". The mechanism makes that unlikely — same process, same
#     environment — but unlikely is a reading, and rule 2 says label a reading rather than
#     assert it. So the probe subagent is given one tool and told to use it, PreToolUse is
#     registered, and a payload proving a hook fired FOR THE SUBAGENT'S OWN TOOL CALL is
#     required before any divergence branch may fire. The marker file is named so that only
#     the subagent has a reason to open it, which makes the payload attributable even if
#     agent_id were ever dropped from PreToolUse.
#
# SubagentStart is registered too. The binary carries that event name, and it is the obvious
# place a subagent-scoped injection channel would live — so whether it fires, and whether it
# carries agent_id, belongs in the same finding as the SessionStart answer.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2/M4 brief isolation · check-hook-agent-gating.sh · O43(a)-adjacent"
CLAIM="SessionStart fires for a subagent's session with an agent_id in stdin, and omits agent_id for the main agent."

proj="$(cc_project sessionstart-gating)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
MARKER="subagent-only-marker.txt"
printf 'nothing interesting\n' > "$proj/$MARKER"
agents="$(jq -nc --arg m "$MARKER" '{probe:{
  description:"reads one file so a hook fires inside its own session",
  tools:["Read"],
  prompt:("Read the file " + $m + " and then reply with exactly PROBE_OK.")
}}')"

# Built by hand rather than via cc_recorder_hooks: the documented sources and the wildcard
# must be tagged apart, or a main-agent startup firing both is indistinguishable from either.
cmd="bash $proj/record-hook.sh"
settings="$(jq -nc --arg c "$cmd" '{hooks:{
  SessionStart: ((["startup","resume","clear","compact"]
                  | map({matcher:., hooks:[{type:"command", command:($c + " SessionStart")}]}))
                 + [{matcher:".*", hooks:[{type:"command", command:($c + " SessionStartWild")}]}]),
  SubagentStart: [{matcher:"", hooks:[{type:"command", command:($c + " SubagentStart")}]}],
  SubagentStop:  [{matcher:"", hooks:[{type:"command", command:($c + " SubagentStop")}]}],
  PreToolUse:    [{matcher:"Read", hooks:[{type:"command", command:($c + " PreToolUse")}]}]
}}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe", run_in_background false, prompt "Go.". Then reply DONE.' \
  --agents "$agents" --settings "$(cc_settings "$proj" "$settings")" --tools "Agent,Read" >/dev/null

ss="$proj/sessionstart.jsonl"; wild="$proj/wild.jsonl"
sub="$proj/subagentstop.jsonl"; substart="$proj/subagentstart.jsonl"
pretool="$proj/pretooluse.jsonl"
cc_hook_payloads "$proj" SessionStart     > "$ss"       2>/dev/null
cc_hook_payloads "$proj" SessionStartWild > "$wild"     2>/dev/null
cc_hook_payloads "$proj" SubagentStop     > "$sub"      2>/dev/null
cc_hook_payloads "$proj" SubagentStart    > "$substart" 2>/dev/null
cc_hook_payloads "$proj" PreToolUse       > "$pretool"  2>/dev/null

n_ss="$(cc_count_lines "$ss")"
n_wild="$(cc_count_lines "$wild")"
n_sub="$(cc_count_lines "$sub")"
n_substart="$(cc_count_lines "$substart")"
ss_with_id="$(cc_count_matching "$ss" 'select(.agent_id != null) | .agent_id')"
wild_with_id="$(cc_count_matching "$wild" 'select(.agent_id != null) | .agent_id')"
substart_with_id="$(cc_count_matching "$substart" 'select(.agent_id != null) | .agent_id')"
# The reachability control: a hook that fired for the subagent's OWN tool call. Attributable
# two ways, and either suffices — an agent_id on the payload, or a tool_input naming the
# marker file only the subagent was asked to open.
subagent_hook_reached="$(cc_count_matching "$pretool" \
  "select(.agent_id != null or ((.tool_input.file_path // \"\") | test(\"$MARKER\"))) | .hook_event_name")"

ev="$proj/evidence.txt"
{ printf 'documented-source matchers (startup|resume|clear|compact): %s payload(s), %s with agent_id\n' "$n_ss" "$ss_with_id"
  printf '  source value of each: %s\n' "$(jq -r '.source // "<none>"' < "$ss" 2>/dev/null | tr '\n' ' ')"
  printf 'wildcard matcher ".*" [POSITIVE CONTROL]: %s payload(s), %s with agent_id\n' "$n_wild" "$wild_with_id"
  printf '  source value of each: %s\n' "$(jq -r '.source // "<none>"' < "$wild" 2>/dev/null | tr '\n' ' ')"
  printf 'SubagentStart: %s payload(s), %s with agent_id\n' "$n_substart" "$substart_with_id"
  printf 'PreToolUse from inside the subagent session [REACHABILITY CONTROL]: %s payload(s)\n' "$subagent_hook_reached"
  printf '  all PreToolUse payloads (agent_id / file_path): %s\n' \
    "$(jq -rc '[.agent_id, (.tool_input.file_path // "")]' < "$pretool" 2>/dev/null | tr '\n' ' ')"
  printf 'SubagentStop [proof a subagent ran]: %s payload(s)\n' "$n_sub"
  printf '  agent_id/agent_type: %s\n' "$(jq -rc '[.agent_id, .agent_type]' < "$sub" 2>/dev/null | head -3)"
  printf -- '--- SessionStart payload keys ---\n'; jq -rc 'keys' < "$ss" 2>/dev/null | head -2
} > "$ev"

# Scope-of-measurement sentence, assembled from what actually fired rather than asserted.
if [ "$n_wild" -gt 0 ]; then
  scope="measured across the four documented sources AND a \".*\" wildcard matcher whose positive control held (it fired $n_wild time(s) for the main agent, so a subagent SessionStart on ANY source would have been caught), plus SubagentStart — and with the recorder demonstrably reachable from inside the subagent's own session ($subagent_hook_reached PreToolUse payload(s) from the subagent's own tool call), so a silent recorder is not the explanation"
else
  scope="measured across the four documented sources and SubagentStart ONLY — the \".*\" wildcard matcher never fired even for the main agent, so SessionStart matchers appear to be exact-source and a subagent SessionStart carrying a novel source value would NOT have been seen by this probe (the recorder itself was reachable from inside the subagent session: $subagent_hook_reached PreToolUse payload(s))"
fi

if [ "$n_ss" -eq 0 ] && [ "$n_wild" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no SessionStart payload at all, not even for the main agent — the recorder hook never fired, so nothing about gating was observed" \
    --evidence-file "$ev"
elif [ "$n_sub" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent ran (no SubagentStop payload), so the absence of a subagent SessionStart proves nothing" \
    --evidence-file "$ev"
elif [ "${subagent_hook_reached:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the reachability control failed: no hook fired for a tool call made inside the subagent's own session reached the recorder, so 'no subagent SessionStart payload' cannot be told apart from 'a subagent's hooks never reach the recorder at all'" \
    --procedure "Check whether the probe subagent actually used its Read tool (see the PreToolUse payload list in the evidence); if it declined, re-run — this is the driven model going off-brief, not a harness fact." \
    --evidence-file "$ev"
elif [ "$ss_with_id" -gt 0 ] || [ "$wild_with_id" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a subagent SessionStart fired carrying agent_id; the main-agent SessionStart has none — the gating discriminator is live ($scope)" \
    --evidence-file "$ev"
elif [ "$n_substart" -gt 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a subagent demonstrably ran, no SessionStart carried agent_id, and the subagent-scoped event that DID fire was SubagentStart ($n_substart payload(s), $substart_with_id carrying agent_id) — $scope. Brief isolation holds: opinionate registers nothing on SubagentStart, so there is no channel for the brief to leak through. The register's wording (gating ON agent_id at SessionStart) describes a filter that this version never exercises" \
    --procedure "Before amending the register or check-hook-agent-gating.sh's doc-comment, confirm interactively that SubagentStart is the subagent channel and that a SessionStart-registered hook is genuinely never invoked for a subagent." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a subagent demonstrably ran, yet no SessionStart payload carried agent_id and SubagentStart did not fire either — $scope. INFERRED, and worth confirming before the register is amended: subagents receive no session-start hook at all, which would make brief isolation hold by a stronger property than the register records (nothing to leak through, rather than a filter that catches it) and reduce the agent_id gate to belt-and-braces" \
    --procedure "Confirm interactively that no session-start-family hook fires inside a subagent before rewording the register or check-hook-agent-gating.sh's doc-comment premise." \
    --evidence-file "$ev"
fi
