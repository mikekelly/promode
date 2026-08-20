#!/usr/bin/env bash
# Does `SessionStart` fire for a SUBAGENT's own session?
#
# Grok documents that it does not ("Does not fire for a subagent's own session"), and that
# asymmetry is what opinionate's Claude Code brief-isolation design has to buy with an explicit
# `agent_id` gate. If it holds here, isolation at session start is free on Grok and any
# future hook-based delivery would inherit it; if it does not, a hook registered by an opinionate
# install would fire inside every child and the isolation would have to be re-implemented.
# Either way the answer belongs in the record with a date against it, because it is exactly
# the kind of fact a harness changes without anyone noticing.
#
# THIS IS AN ABSENCE-OF-EVIDENCE PROBE, so it carries the two controls that make an absence
# mean something:
#
#   CONTROL A — the hook is registered and the harness runs it: a SessionStart payload for
#   the PRIMARY session must have been recorded. Without it, "no subagent SessionStart" is
#   just "no SessionStart".
#
#   CONTROL B — REACHABILITY FROM INSIDE THE CHILD: a `SubagentStop` payload whose own
#   `sessionId` is the child's must have been recorded. That is a hook invoked with the child
#   session as its subject, writing into this probe's recorder — so "no SessionStart payload
#   carrying the child's sessionId" is a fact about SessionStart, not about a child session
#   whose hooks could never have written anything down. Without control B the two are
#   indistinguishable, which is the standard way an absence probe reads green while measuring
#   nothing.
#
# The matcher is `.*` rather than an exact source string, so a subagent SessionStart carrying
# some novel source value would still be caught; the primary's firing under the same matcher
# is what shows the wildcard works.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2 brief isolation (Grok side) · survey §2 'SessionStart does not fire for a subagent's own session'"
CLAIM="SessionStart never fires for a spawned subagent's own session; only the primary session gets one."

proj="$(grok_project sessionstart-subagent)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'Answer questions directly.\n' > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" SessionStart SubagentStart SubagentStop

grok_run "$proj" \
  'Spawn exactly one general-purpose subagent with the task tool whose prompt is exactly: "Reply with the single word PONG." Then reply with exactly the word OK.' \
  >/dev/null

ss="$proj/sessionstart.jsonl"; sstop="$proj/subagentstop.jsonl"; sstart="$proj/subagentstart.jsonl"
grok_hook_payloads "$proj" SessionStart  > "$ss"     2>/dev/null
grok_hook_payloads "$proj" SubagentStop  > "$sstop"  2>/dev/null
grok_hook_payloads "$proj" SubagentStart > "$sstart" 2>/dev/null

n_ss="$(grep -c . "$ss" 2>/dev/null || true)";      n_ss="${n_ss:-0}"
n_stop="$(grep -c . "$sstop" 2>/dev/null || true)"; n_stop="${n_stop:-0}"
n_start="$(grep -c . "$sstart" 2>/dev/null || true)"; n_start="${n_start:-0}"

# The child's own session id, taken from the payload the harness wrote, not from any guess.
child_ids="$(jq -r '.sessionId // empty' < "$sstop" 2>/dev/null | sort -u)"
child_sessions="$(grok_session_dirs "$proj" subagent | wc -l | tr -d ' ')"

# Did any SessionStart payload belong to a child session?
ss_for_child=0
for id in $child_ids; do
  n="$(jq -r --arg i "$id" 'select(.sessionId==$i) | .sessionId' < "$ss" 2>/dev/null | grep -c . || true)"
  ss_for_child=$((ss_for_child + ${n:-0}))
done
# A SessionStart count above the number of primary sessions would also be a signal, even if
# the ids did not line up — recorded separately rather than folded into the same number.
primary_sessions="$(grok_session_dirs "$proj" primary | wc -l | tr -d ' ')"

ev="$proj/evidence.txt"
{ printf 'SessionStart payloads [CONTROL A]: %s\n' "$n_ss"
  printf '  sessionId / source of each: %s\n' "$(jq -rc '[.sessionId, .source]' < "$ss" 2>/dev/null | tr '\n' ' ')"
  printf 'SubagentStart payloads: %s\n' "$n_start"
  printf 'SubagentStop payloads [CONTROL B — a hook that ran with the CHILD session as subject]: %s\n' "$n_stop"
  printf '  child sessionId(s): %s\n' "$(printf '%s' "$child_ids" | tr '\n' ' ')"
  printf '  subagentType(s): %s\n' "$(jq -r '.subagentType // empty' < "$sstop" 2>/dev/null | tr '\n' ' ')"
  printf 'persisted sessions — primary: %s, subagent: %s\n' "$primary_sessions" "$child_sessions"
  printf 'SessionStart payloads carrying a child sessionId: %s\n' "$ss_for_child"
  printf "main agent's answer: %s\n" "$(grok_final_text "$proj" | head -c 200)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ "$n_ss" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "control A failed: no SessionStart payload was recorded even for the primary session, so the hook was never running and its silence for subagents means nothing" \
    --evidence-file "$ev"
elif [ "$n_stop" -eq 0 ] || [ -z "$child_ids" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "control B failed: no SubagentStop payload carrying a child session id was recorded, so either no subagent ran or hooks fired for a child cannot reach this recorder — and an absent subagent SessionStart is unreadable either way" \
    --evidence-file "$ev"
elif [ "$ss_for_child" -eq 0 ] && [ "$n_ss" -le "$primary_sessions" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a subagent demonstrably ran and its own hooks reached the recorder ($n_stop SubagentStop payload(s) carrying the child's sessionId — control B), yet the wildcard-matched SessionStart fired $n_ss time(s), all for the primary session and none for the child. Session-start isolation from subagents is free on Grok: an opinionate SessionStart hook needs no agent gate here" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: SessionStart fired $n_ss time(s) against $primary_sessions primary session(s), $ss_for_child of them carrying a child's sessionId — so a subagent's own session does get a SessionStart on this version. INFERRED: any hook an opinionate install registers there would fire inside every child, and the isolation opinionate relies on would have to be re-implemented as an explicit gate on the payload's session identity" \
    --procedure "Read the recorded SessionStart payloads for a field distinguishing a child (sessionId matching a SubagentStop, a subagentType, or a novel source value), then design the gate on whichever field is actually present." \
    --evidence-file "$ev"
fi
