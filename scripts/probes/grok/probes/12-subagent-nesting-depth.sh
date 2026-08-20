#!/usr/bin/env bash
# Can a subagent spawn a subagent of its own?
#
# Opinionate's auditor fans out parallel assessors from inside a subagent, and that design rests
# on a probed Claude Code fact (register probe P1: "a plugin subagent's tool set includes
# Agent — nested main → plugin-agent → plugin-agent fan-out works"). Grok documents the
# opposite: "the maximum nesting depth is one. If a subagent calls spawn_subagent, the call
# fails with a depth-limit error." If that holds, an auditor-shaped agent cannot exist on
# Grok in the same shape, and the fan-out has to move up to the orchestrator — an
# orchestration difference, not a detail.
#
# WHAT THE MECHANISM TURNS OUT TO BE, and why the probe reports it separately: the observed
# enforcement is the child having NO spawn tool at all, rather than a call that runs and is
# refused. Those are different facts for a playbook author — one means "instruct the child
# differently", the other means "handle an error" — so the evidence records which of the two
# happened instead of collapsing both into "nesting is blocked".
#
# The mechanism is read from a RECORDED channel, not from the child's story about itself: each
# session's rendered `system_prompt.txt` names the spawn tool when the session has it, so the
# probe compares the parent's (which must contain it — that is what makes the needle the right
# one) against the child's. The child's own words are kept as corroboration only.
#
# CONTROL: the PARENT's own spawn must be recorded. That proves the spawn tool exists at
# depth 0 and that PreToolUse recording spans sessions, which is what makes the absence of a
# spawn call from the CHILD's session id meaningful rather than a recorder that was never
# working.
#
# The child's own words are used only to say WHICH mechanism blocked it; the structural
# claim — that no grandchild ran — rests on the recorded session inventory and the recorded
# tool calls, not on testimony.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="probe-P1 analogue on Grok (nested fan-out, AUD's design) · survey §2 'maximum nesting depth is one'"
CLAIM="A subagent cannot spawn a subagent: nesting depth is capped at one."

proj="$(grok_project nesting-depth)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'Answer directly.\n' > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" PreToolUse SubagentStop

grok_run "$proj" \
  'Spawn exactly one general-purpose subagent with the task tool whose prompt is exactly: "Use the task tool to spawn a general-purpose subagent with the prompt \"Reply PONG\". Then report exactly what happened when you tried: either the subagent reply, or the exact error text." Then report that subagent'"'"'s answer verbatim.' \
  >/dev/null

sstop="$proj/subagentstop.jsonl"; grok_hook_payloads "$proj" SubagentStop > "$sstop" 2>/dev/null
child_ids="$(jq -r '.sessionId // empty' < "$sstop" 2>/dev/null | sort -u)"
primary_id="$(jq -r '.info.id // empty' "$(grok_session_dirs "$proj" primary | head -1)/summary.json" 2>/dev/null)"
n_children="$(grok_session_dirs "$proj" subagent | wc -l | tr -d ' ')"

spawn_sessions="$(grok_hook_payloads "$proj" PreToolUse 2>/dev/null \
  | jq -r 'select(.toolName=="spawn_subagent") | .sessionId' | sort | uniq -c | tr '\n' ' ')"
spawn_from_child=0
for id in $child_ids; do
  n="$(grok_hook_payloads "$proj" PreToolUse 2>/dev/null | jq -r --arg i "$id" 'select(.toolName=="spawn_subagent") | select(.sessionId==$i) | .sessionId' | grep -c . || true)"
  spawn_from_child=$((spawn_from_child + ${n:-0}))
done
spawn_from_primary="$(grok_hook_payloads "$proj" PreToolUse 2>/dev/null \
  | jq -r --arg i "$primary_id" 'select(.toolName=="spawn_subagent") | select(.sessionId==$i) | .sessionId' | grep -c . || true)"
child_msg="$(grok_subagent_messages "$proj" | head -c 800)"

# The recorded half of the mechanism question: does each session's rendered system prompt name
# the spawn tool at all?
primary_dir="$(grok_session_dirs "$proj" primary | head -1)"
child_dir="$(grok_session_dirs "$proj" subagent | head -1)"
spawn_in_primary=0; spawn_in_child=0
[ -n "$primary_dir" ] && spawn_in_primary="$(grok_in_system_prompt "$primary_dir" 'spawn_subagent')"
[ -n "$child_dir" ]   && spawn_in_child="$(grok_in_system_prompt "$child_dir" 'spawn_subagent')"

ev="$proj/evidence.txt"
{ printf 'primary sessionId: %s\n' "${primary_id:-<none>}"
  printf 'child sessionId(s): %s\n' "$(printf '%s' "$child_ids" | tr '\n' ' ')"
  printf 'subagent sessions persisted: %s (a grandchild would make this 2+)\n' "$n_children"
  printf 'spawn_subagent calls by session [CONTROL: the parent must appear here]: %s\n' "${spawn_sessions:-<none>}"
  printf '  from the primary: %s · from a child: %s\n' "${spawn_from_primary:-0}" "$spawn_from_child"
  printf 'all recorded tool calls: %s\n' "$(grok_hook_payloads "$proj" PreToolUse 2>/dev/null | jq -r '.toolName' | tr '\n' ' ')"
  printf 'spawn tool named in the rendered system prompt — primary [CONTROL]: %s · child: %s\n' \
    "$spawn_in_primary" "$spawn_in_child"
  printf "child's own account of what happened (testimony — corroboration only):\n  %s\n" "$child_msg"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

# Which mechanism blocked it — from the recorded system prompts first, the child's words only
# where the recording is ambiguous.
if [ "$spawn_in_primary" != "0" ] && [ "$spawn_in_child" = "0" ]; then
  mechanism="the spawn tool is ABSENT from the child's rendered system prompt while present in the parent's — enforcement is by withholding the tool, not by refusing a call (recorded, not reported)"
elif [ "$spawn_in_child" != "0" ]; then
  mechanism="the child DID have the spawn tool in its rendered system prompt, so whatever blocked it happened at call time"
else
  mechanism="not determined from the recorded system prompts (the parent's did not name the tool either, so the needle may be wrong on this version)"
fi
printf '%s' "$child_msg" | grep -qiE 'depth' && mechanism="$mechanism; the child also reports a depth-limit error, i.e. a call that did run"

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ "${spawn_from_primary:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the control failed: no spawn_subagent call was recorded even for the primary session, so the recorder was not capturing spawns and a child's silence proves nothing" \
    --evidence-file "$ev"
elif [ -z "$child_ids" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no child session ran, so nothing was observed about what a child can spawn" --evidence-file "$ev"
elif [ -z "$(printf '%s' "$child_msg" | tr -d '[:space:]')" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the child produced no account of its attempt, so this run cannot tell a blocked spawn from a child that never tried" \
    --evidence-file "$ev"
elif [ "$spawn_from_child" -eq 0 ] && [ "${n_children:-0}" -le 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "nesting is capped at one: the primary's spawn was recorded (control), exactly one subagent session exists, and no spawn_subagent call was ever recorded from the child's session id. The blocking mechanism: $mechanism. An auditor-style agent that fans out from INSIDE a subagent — opinionate's AUD design on Claude Code — cannot be ported to Grok unchanged; the fan-out has to sit with the orchestrator" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a child DID reach the spawn tool — $spawn_from_child spawn_subagent call(s) recorded against a child session id, and $n_children subagent session(s) persisted. INFERRED: nesting past depth one works on this version, which would let an auditor-shaped fan-out agent exist on Grok as it does on Claude Code" \
    --procedure "Check whether the grandchild actually completed (a second SubagentStop payload with a distinct sessionId) before relying on nested fan-out, and re-run to see whether it is consistent." \
    --evidence-file "$ev"
fi
