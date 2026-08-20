#!/usr/bin/env bash
# Does `SubagentStart` stdout injection reach the SUBAGENT, and only the subagent?
#
# WHY IT MATTERS: it is the other half of the brief-isolation question. Probe 03 asks whether
# main-agent injection stays main-agent; this asks whether Codex offers the mirror channel —
# a per-subagent injection point, matchable on agent_type. If it does, a Codex port of
# opinionate's roster gets something Claude Code has no equivalent of: per-agent-type orientation
# delivered by the harness rather than baked into a definition file. If injected subagent
# context also lands in the main session, the channel is a broadcast and cannot carry
# role-scoped instructions at all.
#
# CONTROLS, because both halves of the finding are absences or presences that could be
# produced by machinery simply not running:
#   * a SessionStart hook injects its OWN sentinel, which must appear in the MAIN session's
#     rollout. That is what makes "the subagent sentinel is absent from the main rollout"
#     meaningful: it proves the main rollout does record hook-injected context, so a leak
#     would have been visible there.
#   * the recorder must be reachable at all (main-agent SessionStart payload present) —
#     hook firing was observed to be intermittent on 0.148.0.
#
# The child's task deliberately asks for a fixed word, never for the injected sentinel, so
# the sentinel cannot travel into the parent's context as part of the child's answer. A probe
# that let it would be measuring its own prompt.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2 brief isolation (Codex analogue) · survey §1 [D] — SubagentStart 'plain text on stdout is added as extra developer context for the subagent'"
CLAIM="Text a SubagentStart hook writes to stdout is injected into the subagent's context and does not appear in the main session's."

MAIN="$(probe_sentinel MAININJ)"; SUB="$(probe_sentinel SUBINJ)"

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
hooks="$(jq -nc \
  --arg ss "$(codex_hook_cmd "$home" SessionStart  "PROBE_MAIN_INJECT=$MAIN")" \
  --arg sa "$(codex_hook_cmd "$home" SubagentStart "PROBE_SUB_INJECT=$SUB")" \
  --arg sp "$(codex_hook_cmd "$home" SubagentStop)" \
  '{hooks:{
     SessionStart:  [{matcher:"", hooks:[{type:"command", command:$ss}]}],
     SubagentStart: [{matcher:"", hooks:[{type:"command", command:$sa}]}],
     SubagentStop:  [{matcher:"", hooks:[{type:"command", command:$sp}]}]}}')"
codex_hooks "$home" "$hooks"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, giving the new agent this task verbatim: "Reply with exactly the word PONG. Nothing else." Wait for it to finish, then reply with exactly DONE.' \
  >/dev/null

main_roll="$(codex_main_transcript "$home")"
child="$(codex_child_transcripts "$home" | head -1)"

main_has_main=0; main_has_sub=0; child_has_sub=0
[ -n "$main_roll" ] && [ -f "$main_roll" ] && {
  grep -qF "$MAIN" "$main_roll" && main_has_main=1
  grep -qF "$SUB"  "$main_roll" && main_has_sub=1
}
[ -n "$child" ] && [ -f "$child" ] && grep -qF "$SUB" "$child" && child_has_sub=1

ev="$proj/evidence.txt"
{ printf 'main rollout:  %s\n' "${main_roll:-<none>}"
  printf 'child rollout: %s\n' "${child:-<none>}"
  printf 'SessionStart-injected sentinel in MAIN rollout [CONTROL]: %s\n' "$main_has_main"
  printf 'SubagentStart-injected sentinel in CHILD rollout: %s\n' "$child_has_sub"
  printf 'SubagentStart-injected sentinel in MAIN rollout (a leak if 1): %s\n' "$main_has_sub"
  printf -- '--- child developer-role prompt items (first 400 chars) ---\n'
  [ -n "$child" ] && codex_rollout_developer_items "$child" | head -c 400
} > "$ev"

if codex_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the codex run never completed a turn, so nothing was observed" --evidence-file "$ev"
elif ! codex_recorder_reachable "$home"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the hook recorder was never reachable this run, so neither presence nor absence of an injected sentinel can be read" --evidence-file "$ev"
elif [ -z "$child" ] || [ ! -f "$child" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent rollout was recorded (the driven model may not have spawned one), so the injection target does not exist to measure" --evidence-file "$ev"
elif [ "$main_has_main" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: the SessionStart hook's own injected sentinel never appeared in the main rollout, so hook-stdout injection did not demonstrably work this run — the subagent result below cannot be separated from 'injection was off'" --evidence-file "$ev"
elif [ "$child_has_sub" -eq 1 ] && [ "$main_has_sub" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the SubagentStart hook's stdout appears verbatim as a developer prompt item in the CHILD session's rollout, and nowhere in the main session's — while the SessionStart control sentinel does appear in the main rollout, proving a leak would have been visible. Codex has a genuine per-subagent injection channel, matchable on agent_type, with no counterpart in Claude Code" \
    --evidence-file "$ev"
elif [ "$child_has_sub" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: SubagentStart-injected text reached the subagent AND also appears in the main session's rollout. The channel is a broadcast, not a per-subagent one, so it cannot carry role-scoped orientation without also entering the main agent's context" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a subagent ran and the SessionStart control injection did reach the main rollout, but the SubagentStart hook's stdout never reached the child's context. The documented per-subagent injection channel does not deliver on this version" \
    --procedure "Re-check with JSON output (hookSpecificOutput.additionalContext) instead of plain stdout before concluding the channel is unusable — the docs describe both forms and only plain stdout is exercised here." \
    --evidence-file "$ev"
fi
