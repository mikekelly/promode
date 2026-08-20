#!/usr/bin/env bash
# When a dispatch says nothing about it, does the Agent tool run in the BACKGROUND and wake
# the caller with a notification?
#
# O4. Fire-and-forget is promode's default delegation protocol — never pass
# run_in_background: false, end the turn, let the notification wake you — and the whole
# parallelism story rests on the harness treating background as the default rather than as
# an opt-in the orchestrator must remember. If the default flipped to synchronous, every
# dispatch would silently block and the brief's "never foreground" rule would be describing
# behaviour that no longer exists.
#
# Evidence is entirely harness-recorded: what the model omitted from the call, and whether
# the tool_result announced an asynchronous launch followed by a task notification.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="O4"
CLAIM="An Agent dispatch that does not specify run_in_background runs asynchronously and notifies on completion."

proj="$(cc_project background-default)"
printf '# Notes\n' > "$proj/CLAUDE.md"
agents="$(jq -nc '{probe:{description:"trivial", tools:[], prompt:"Reply with exactly PROBE_OK."}}')"

cc_run "$proj" \
  'Call the Agent tool once with only these parameters: description "p", prompt "Go.", subagent_type "probe". Do not pass any other parameter. Then reply DONE.' \
  --agents "$agents" --tools Agent >/dev/null

ev="$proj/evidence.txt"
{ printf 'emitted dispatch params: '; cc_emitted_tool_inputs "$proj" Agent; printf '\n'
  printf 'tool_result text: '
  probe_jsonl "$proj/stream.jsonl" 'select(.type=="user") | .message.content[]? | select(.type=="tool_result") | (.content[]?.text // "")' 2>/dev/null | head -2
  printf '\n'
  printf 'task lifecycle events: '
  probe_jsonl "$proj/stream.jsonl" 'select(.type=="system") | select(.subtype|test("^task_")) | .subtype' 2>/dev/null | tr '\n' ' '
  printf '\n'
} > "$ev"

emitted="$(cc_emitted_tool_inputs "$proj" Agent 2>/dev/null | head -1)"
if [ -z "$emitted" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no Agent dispatch was made, so the default could not be observed" --evidence-file "$ev"
elif printf '%s' "$emitted" | grep -q '"run_in_background"'; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the caller specified run_in_background despite being told not to, so the DEFAULT was never exercised" --evidence-file "$ev"
elif grep -qi 'async' "$ev" && grep -q 'task_notification' "$ev"; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "an unqualified dispatch launched asynchronously and completion arrived as a task notification — background is still the default, so fire-and-forget needs no opt-in" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "an unqualified dispatch did not behave as a fire-and-forget background launch — the default may have flipped to synchronous, which would silently serialise every delegation" --evidence-file "$ev"
fi
