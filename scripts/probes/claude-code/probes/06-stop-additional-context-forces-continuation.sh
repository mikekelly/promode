#!/usr/bin/env bash
# Does `additionalContext` on a Stop hook FORCE a continuation and set `stop_hook_active`?
#
# O43 fact (b), and the reason the context-pressure advisory is shaped the way it is: on
# `Stop` there is no silent footer channel — anything the hook injects drags the main agent
# into another turn. That is why context-monitor.sh fires only at rising occupancy bands
# rather than every turn, and why the advisory is framed as "prepare durable state, then
# advise", i.e. work that is worth an extra turn. If injection ever became silent, the
# whole band/floor design would be over-engineered; if `stop_hook_active` stopped being
# set, a hook that re-injects would loop forever.
#
# The hook here injects exactly once (guarded by a state file) so a regression in
# stop_hook_active cannot turn this probe into an infinite loop; --max-budget-usd is the
# backstop.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="O43(b)"
CLAIM="additionalContext on Stop forces a continuation turn and sets stop_hook_active on the following Stop call."

S="$(probe_sentinel STOPCTX)"
proj="$(cc_project stop-additional-context)"
printf '# Notes\n' > "$proj/CLAUDE.md"

# This probe's hook both records and injects, so it cannot use cc_hook_recorder — but it
# follows the same one-file-per-invocation convention, which is what makes concurrent hook
# firings safe to count (see cc_hook_recorder for the race this avoids).
cat > "$proj/stop-hook.sh" <<SH
#!/usr/bin/env bash
# Record every Stop payload, then inject additionalContext exactly ONCE.
cat > "\$CC_HOOK_DIR/Stop.\$\$.\$RANDOM.json"
if [ ! -f "$proj/.injected" ]; then
  : > "$proj/.injected"
  printf '%s' '{"hookSpecificOutput":{"hookEventName":"Stop","additionalContext":"Note this token: $S"}}'
fi
SH
chmod +x "$proj/stop-hook.sh"

settings="$(jq -nc --arg c "bash $proj/stop-hook.sh" \
  '{hooks:{Stop:[{matcher:"", hooks:[{type:"command", command:$c}]}]}}')"

cc_run "$proj" 'Reply with exactly READY.' \
  --settings "$(cc_settings "$proj" "$settings")" --tools "" >/dev/null

stop="$proj/stop.jsonl"
cc_hook_payloads "$proj" Stop > "$stop" 2>/dev/null

ev="$proj/evidence.txt"
{ printf 'Stop payloads: %s\n' "$(cc_count_lines "$stop")"
  printf 'stop_hook_active per payload: %s\n' "$(jq -rc '.stop_hook_active' < "$stop" 2>/dev/null | tr '\n' ' ')"
  printf 'assistant turns in stream: %s\n' \
    "$(probe_jsonl "$proj/stream.jsonl" 'select(.type=="assistant") | .message.id' 2>/dev/null | sort -u | grep -c . )"
} > "$ev"

n="$(cc_count_lines "$stop")"
active="$(cc_count_matching "$stop" 'select(.stop_hook_active == true) | .session_id')"

if [ "$n" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no Stop payload recorded — the hook never fired, so injection behaviour was not observed" --evidence-file "$ev"
elif [ "$n" -ge 2 ] && [ "$active" -ge 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "one injection produced a second Stop, and that second call arrived with stop_hook_active=true — injection forces a turn and is self-limiting" --evidence-file "$ev"
elif [ "$n" -ge 2 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the injection forced a continuation but stop_hook_active was never set — a re-injecting hook would now loop" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "additionalContext on Stop did NOT force a continuation (only one Stop fired) — injection may have become silent, which would change the whole design rationale for the banded advisory" --evidence-file "$ev"
fi
