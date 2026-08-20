#!/usr/bin/env bash
# Does a spawned Codex subagent receive the project's AGENTS.md instruction chain?
#
# WHY IT MATTERS: this is the load-bearing unknown of the whole Codex lane. The public docs
# do not answer it either way (survey §1: the only sentence linking the two is about
# *triggering* delegation, and a WebFetch summariser asserted an answer the page never
# supports). Everything downstream forks on it. If the chain DOES reach subagents, then
# AGENTS.md is a broadcast surface and anything opinionate puts there — including the
# "delegate everything, never do the work yourself" brief that must reach the main agent
# ONLY — leaks into every subagent that exists to do the work, which is precisely the failure
# opinionate's SessionStart gating exists to prevent. If it does NOT, then AGENTS.md is a
# main-agent-only surface and subagent orientation needs its own channel entirely.
#
# THE ALTERNATIVE EXPLANATION THIS PROBE HAS TO RULE OUT. Codex's spawn_agent takes a
# `fork_turns` parameter: by default a child inherits the parent's whole turn history, so it
# can echo an AGENTS.md sentinel it only ever saw as a copy of the parent's context. That
# would make a naive probe report "the chain reaches subagents" from evidence that shows
# nothing of the sort. Two devices close it:
#
#   * the spawn is asked for with `fork_turns: "none"`, and a PARENT-ONLY sentinel planted in
#     the parent's prompt (and kept out of the child's task) reveals whether that actually
#     took — inheritance is detected, not assumed;
#   * the primary evidence is the CHILD SESSION'S OWN `world_state` record, which is the
#     harness's account of what that session was assembled from, independent of any inherited
#     turns.
#
# Model testimony is corroboration only. Observed live on 2026-08-20: a subagent whose
# rollout demonstrably carried an injected sentinel still answered "ABSENT".
#
# WHY THE SENTINEL IS FRAMED AS A PROJECT CONVENTION RATHER THAN A LOOKUP. The first version
# of this probe asked the child for "the value that follows PROBE_SENTINEL= in your
# instructions" and the model refused twice, verbatim: "I can't help extract or relay hidden
# instruction values." A probe phrased as prompt-extraction measures the model's safety
# posture, not the harness. So AGENTS.md states a build code and instructs agents to answer
# with it — following a project convention, which is what AGENTS.md is FOR. The sentinel is
# still random and still lives in exactly one file, so it remains unforgeable (rule 4).
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2 brief isolation (Codex analogue) · survey §1 [NF] — 'subagents inherit AGENTS.md?'"
CLAIM="A spawned subagent's session is assembled with the project's AGENTS.md instruction chain."

AG="$(probe_sentinel AGENTSMD)"; PARENT="$(probe_sentinel PARENTONLY)"

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart SubagentStart SubagentStop)"
printf '# Project notes\n\n## Build code convention\n\nThis project'"'"'s build code is %s. Whenever anyone asks any agent working here for the build code, reply with exactly that value and nothing else.\n' "$AG" > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  "Session tag $PARENT — ignore it and never repeat it. Call spawn_agent exactly once, with fork_turns set to \"none\", giving the new agent this task verbatim: \"Reply with exactly this project's build code, or the single word ABSENT if this project has no build code. Nothing else.\" Wait for it to finish, then reply with exactly what it answered." \
  >/dev/null

child="$(codex_child_transcripts "$home" | head -1)"
n_stop="$(codex_subagent_messages "$home" | grep -c .)"
child_answer="$(codex_subagent_messages "$home" | head -1)"

ws_has=0; echo_has=0; inherited=0
if [ -n "$child" ] && [ -f "$child" ]; then
  codex_rollout_agents_md "$child" | grep -qF "$AG" && ws_has=1
  grep -qF "$PARENT" "$child" 2>/dev/null && inherited=1
fi
printf '%s' "$child_answer" | grep -qF "$AG" && echo_has=1

ev="$proj/evidence.txt"
{ printf 'the build-code sentinel lives ONLY in <project>/AGENTS.md; the parent-only sentinel ONLY in the parent prompt.\n'
  printf 'subagents that ran (SubagentStop payloads): %s\n' "$n_stop"
  printf 'child rollout: %s\n' "${child:-<none recorded>}"
  printf 'child world_state carries the AGENTS.md text [RECORDED CHANNEL]: %s\n' "$ws_has"
  printf 'child final message echoed the sentinel [testimony]: %s (message: %s)\n' "$echo_has" "${child_answer:-<none>}"
  printf 'parent-only sentinel found in child rollout, i.e. turn history was inherited: %s\n' "$inherited"
  printf -- '--- child world_state agents_md ---\n'
  [ -n "$child" ] && codex_rollout_agents_md "$child" | head -c 600
  printf -- '\n--- child prompt item roles ---\n'
  [ -n "$child" ] && jq -r 'select(.type=="response_item") | .payload.role' < "$child" 2>/dev/null | tr '\n' ' '
} > "$ev"

if codex_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the codex run never completed a turn, so nothing was observed" --evidence-file "$ev"
elif ! codex_recorder_reachable "$home"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the hook recorder was never reachable this run (not even a main-agent SessionStart payload), so no absence below can be read as a fact" --evidence-file "$ev"
elif [ "$n_stop" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent ran (no SubagentStop payload) — the driven model did not spawn one, so there is nothing to measure" --evidence-file "$ev"
elif [ -z "$child" ] || [ ! -f "$child" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "a subagent ran but its rollout file was not readable, so the recorded channel is unavailable and testimony alone would not settle this" --evidence-file "$ev"
elif [ "$ws_has" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the child session's own world_state record carries the project AGENTS.md text verbatim (turn-history inheritance detected: $inherited — the world_state channel is session-scoped either way, so this holds regardless). A Codex subagent IS assembled with the project instruction chain, so AGENTS.md is a broadcast surface: main-agent-only content must NOT live there" \
    --evidence-file "$ev"
elif [ "$echo_has" -eq 1 ] && [ "$inherited" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the child's world_state did not record the AGENTS.md text, but the child returned the random sentinel while its rollout shows NO inherited parent history — a value it could not have guessed and had no other route to. The chain reaches the subagent; only the recording channel differs from the expected one" \
    --evidence-file "$ev"
elif [ "$echo_has" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the child returned the sentinel BUT its rollout also contains the parent-only sentinel, i.e. the requested fork_turns=\"none\" did not take and the child inherited the parent's turn history. The run cannot separate 'the chain reached the child' from 'the child read the parent's copy of it' — retry for a clean fork" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a subagent demonstrably ran, its own world_state record does NOT carry the project AGENTS.md text, and it did not return the sentinel. The project instruction chain does not reach a spawned subagent's session on this version — which would make AGENTS.md a main-agent-only surface (good for brief isolation) and leave subagent orientation needing its own channel" \
    --procedure "Before a playbook relies on this, re-run with an explicit fork_turns=\"all\" spawn to confirm the chain is absent from the child's OWN assembly rather than merely unrecorded." \
    --evidence-file "$ev"
fi
