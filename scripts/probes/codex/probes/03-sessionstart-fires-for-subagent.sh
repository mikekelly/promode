#!/usr/bin/env bash
# Does `SessionStart` fire for a SUBAGENT's own session, or is it main-agent-only?
#
# WHY IT MATTERS: opinionate delivers its main-agent brief from a SessionStart hook and withholds
# it whenever stdin carries an agent_id, so that "delegate everything, never do the work
# yourself" never reaches the subagents that exist to do the work. Porting that design to
# Codex needs to know whether the same event even fires inside a child session — and the docs
# do not say (survey §1 [NF]: SessionEnd explicitly excludes subagents and SubagentStart
# exists separately, but no sentence rules SessionStart in or out). If SessionStart fires for
# subagents too, a Codex install needs Codex's own discriminator or the brief leaks; if it
# does not, isolation holds by construction and the gate is belt-and-braces.
#
# THIS IS AN ABSENCE PROBE, SO IT CARRIES TWO POSITIVE CONTROLS. "No subagent SessionStart
# payload" is worth nothing unless a payload COULD have arrived:
#
#   CONTROL 1 (recorder works at all): the main agent's own SessionStart must be recorded.
#     Non-negotiable here — hook firing was observed to be intermittent on 0.148.0 across
#     otherwise-identical invocations, so a silent recorder is a live possibility, not a
#     hypothetical.
#   CONTROL 2 (child-session hooks reach THIS recorder): SubagentStart and SubagentStop must
#     be recorded, carrying the child's agent_id. They are the proof that a hook fired on
#     account of the child session found its way to the same directory — so a subagent
#     SessionStart, had one fired, would have landed there too. Without control 2, "no
#     payload" and "the child's hooks could not write" are the same observation.
#
# The matcher is "" (match-all on this CLI — observed 2026-08-20 firing on source "startup",
# unlike Claude Code where an empty matcher never fires). Control 1 is also what would catch
# the day that stops being true: if "" ever became exact-match, the main agent's SessionStart
# would go missing too and the probe would report inconclusive rather than a false absence.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2/M4 brief isolation (Codex analogue) · survey §1 [NF] — 'does SessionStart fire for a subagent?'"
CLAIM="SessionStart fires only for the main session; a subagent's own session start is signalled by SubagentStart, carrying agent_id."

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart SubagentStart SubagentStop SessionEnd)"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, giving the new agent this task verbatim: "Reply with exactly the word PONG. Nothing else." Wait for it to finish, then reply with exactly DONE.' \
  >/dev/null

ss="$proj/sessionstart.jsonl"; sst="$proj/subagentstart.jsonl"
sto="$proj/subagentstop.jsonl"; sen="$proj/sessionend.jsonl"
codex_hook_payloads "$home" SessionStart  > "$ss"  2>/dev/null
codex_hook_payloads "$home" SubagentStart > "$sst" 2>/dev/null
codex_hook_payloads "$home" SubagentStop  > "$sto" 2>/dev/null
codex_hook_payloads "$home" SessionEnd    > "$sen" 2>/dev/null

n_ss="$(codex_count_lines "$ss")"
n_sst="$(codex_count_lines "$sst")"
n_sto="$(codex_count_lines "$sto")"
n_sen="$(codex_count_lines "$sen")"
ss_with_agent="$(codex_count_matching "$ss" 'select(.agent_id != null) | .agent_id')"
sst_with_agent="$(codex_count_matching "$sst" 'select(.agent_id != null) | .agent_id')"

# A subagent SessionStart might carry no agent_id but a *different* session id. Compare the
# recorded SessionStart session ids against the thread ids the run demonstrably spawned.
child_ids="$(codex_spawned_thread_ids "$proj")"
ss_for_child=0
if [ -n "$child_ids" ]; then
  while IFS= read -r cid; do
    [ -n "$cid" ] || continue
    grep -qF "$cid" "$ss" 2>/dev/null && ss_for_child=1
  done <<< "$child_ids"
fi

ev="$proj/evidence.txt"
{ printf 'SessionStart payloads: %s (with agent_id: %s)\n' "$n_ss" "$ss_with_agent"
  printf '  session_id/source of each: %s\n' "$(jq -rc '[.session_id, .source]' < "$ss" 2>/dev/null | tr '\n' ' ')"
  printf 'SubagentStart payloads [CONTROL 2]: %s (with agent_id: %s)\n' "$n_sst" "$sst_with_agent"
  printf '  agent_id/agent_type/session_id: %s\n' "$(jq -rc '[.agent_id, .agent_type, .session_id]' < "$sst" 2>/dev/null | tr '\n' ' ')"
  printf 'SubagentStop payloads [CONTROL 2]: %s\n' "$n_sto"
  printf 'SessionEnd payloads: %s\n' "$n_sen"
  printf 'thread ids actually spawned (from the stream): %s\n' "$(printf '%s' "$child_ids" | tr '\n' ' ')"
  printf 'a SessionStart payload naming a spawned thread id: %s\n' "$ss_for_child"
  printf -- '--- SessionStart payload keys ---\n'; jq -rc 'keys' < "$ss" 2>/dev/null | head -2
  printf -- '--- SubagentStart payload keys ---\n'; jq -rc 'keys' < "$sst" 2>/dev/null | head -2
} > "$ev"

if [ "$n_ss" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 1 FAILED: not even the main agent's SessionStart was recorded, so the recorder was unreachable and no absence this run means anything" \
    --evidence-file "$ev"
elif [ "$n_sst" -eq 0 ] || [ "$n_sto" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 2 FAILED: no SubagentStart/SubagentStop payload reached the recorder, so either no subagent ran or child-scoped hooks could not write here. 'No subagent SessionStart' is therefore indistinguishable from 'no child hook could have been recorded'" \
    --evidence-file "$ev"
elif [ "$ss_with_agent" -eq 0 ] && [ "$ss_for_child" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: both controls held — the main agent's SessionStart was recorded ($n_ss payload(s)), and child-scoped hooks demonstrably reached the same recorder ($n_sst SubagentStart / $n_sto SubagentStop, carrying the child's agent_id). Within that reachable channel, NO SessionStart payload carried an agent_id and none named a spawned thread id, while SubagentStart did. SessionStart is main-session-only on this version: a Codex brief injected there reaches the main agent alone, without needing an agent_id filter" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a SessionStart payload was recorded for a subagent's session (agent_id-carrying: $ss_with_agent; naming a spawned thread id: $ss_for_child). SessionStart is NOT main-agent-only here, so anything injected there reaches subagents too and a Codex port of opinionate's brief delivery needs an explicit discriminator exactly as Claude Code's does" \
    --evidence-file "$ev"
fi
