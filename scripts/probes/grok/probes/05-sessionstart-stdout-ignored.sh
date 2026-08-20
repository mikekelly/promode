#!/usr/bin/env bash
# Is a `SessionStart` hook's stdout really dropped — i.e. is there NO session-start injection
# channel on Grok?
#
# This is the other half of the playbook binding. Opinionate delivers its main-agent brief on
# Claude Code by writing it to a SessionStart hook's stdout. Grok's docs say that door is
# shut: "For events like SessionStart or PostToolUse, stdout is ignored. Just exit 0 on
# success." If that holds, no amount of hook engineering ports the Claude Code delivery
# mechanism, and the agent-definition carrier (probe 04) is not one option among several — it
# is the only one. A fact that eliminates a design space deserves its own dated observation
# rather than a citation.
#
# ABSENCE-OF-EVIDENCE, SO TWO CONTROLS. The finding is that something did NOT arrive, and
# there are two boring reasons it might not have:
#   1. THE HOOK NEVER RAN. Closed by making the hook a recorder as well as an emitter: it
#      writes its stdin to a file AND prints the sentinel on stdout. A recorded payload
#      proves the harness invoked it, which is what makes "stdout ignored" a claim about
#      stdout rather than about hook registration. (Hook INVOCATION is observable even where
#      hook OUTPUT is not — the recorder is designed around what this harness actually
#      offers.)
#   2. THE SESSION CARRIES NO INJECTED TEXT AT ALL, so a search for one would fail either
#      way. Closed by a second sentinel in AGENTS.md, which must be visible in the same
#      session's recorded context.
#
# Both sentinels are searched for in the harness's own record of the session (rendered system
# prompt + structured prompt context + raw chat history), never in the model's prose.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M4/O43-analogue: Grok has no session-start injection channel · survey §2 'Hooks — the decisive constraint'"
CLAIM="A SessionStart hook's stdout is ignored: text printed there never enters the session's context."

HOOKOUT="$(probe_sentinel HOOKOUT)"
ORIENT="$(probe_sentinel ORIENT)"
proj="$(grok_project sessionstart-stdout)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'PROJECT_SENTINEL_VALUE is %s.\n' "$ORIENT" > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_trust "$proj"

# A hook that records its invocation AND prints the sentinel, in both the plain-text form and
# the structured form Grok accepts elsewhere — a probe that tried only one shape would be
# measuring the payload format, not the channel.
mkdir -p "$proj/.grok/hooks"
cat > "$proj/inject-hook.sh" <<SH
#!/usr/bin/env bash
umask 022
d="$proj/hook-events.d"; mkdir -p "\$d"; cat > "\$d/SessionStart.\$\$.\$RANDOM.json"
printf '%s\n' "$HOOKOUT"
printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$HOOKOUT"
SH
chmod +x "$proj/inject-hook.sh"
jq -n --arg c "bash $proj/inject-hook.sh" \
  '{hooks:{SessionStart:[{matcher:".*", hooks:[{type:"command", command:$c}]}]}}' \
  > "$proj/.grok/hooks/probe.json"

# GROK_MAX_TURNS rather than a --max-turns flag: grok_run already passes one, and the CLI
# rejects the argument twice rather than taking the last (`cannot be used multiple times`).
GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' >/dev/null

fired="$(grok_hook_payloads "$proj" SessionStart 2>/dev/null | grep -c . || true)"
dir="$(grok_session_dirs "$proj" primary | head -1)"
in_ctx=0; in_orient=0; fields=""
if [ -n "$dir" ]; then
  in_ctx="$(grok_in_session "$dir" "$HOOKOUT")"
  in_orient="$(grok_in_session "$dir" "$ORIENT")"
  fields="$(grok_context_fields "$dir" "$HOOKOUT" | tr '\n' ' ')"
fi
answer="$(grok_final_text "$proj")"
in_answer="$(printf '%s' "$answer" | grep -cF -- "$HOOKOUT" || true)"

ev="$proj/evidence.txt"
{ printf 'hook stdout sentinel: %s\n' "$HOOKOUT"
  printf 'orientation sentinel: %s\n' "$ORIENT"
  printf 'SessionStart payloads recorded [CONTROL 1: the hook ran]: %s\n' "${fired:-0}"
  printf '  payload keys: %s\n' "$(grok_hook_payloads "$proj" SessionStart 2>/dev/null | jq -c 'keys' | head -1)"
  printf '  source value: %s\n' "$(grok_hook_payloads "$proj" SessionStart 2>/dev/null | jq -r '.source // "<none>"' | tr '\n' ' ')"
  printf 'session dir: %s\n' "${dir:-<none>}"
  printf '  hook-stdout sentinel present in the recorded session: %s (fields: %s)\n' "$in_ctx" "${fields:-<none>}"
  printf '  orientation sentinel present [CONTROL 2: this session does carry injected text]: %s\n' "$in_orient"
  printf "  present in the model's answer: %s\n" "${in_answer:-0}"
  printf 'answer: %s\n' "$(printf '%s' "$answer" | head -c 200)"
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
elif [ "${fired:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "control 1 failed: no SessionStart payload was recorded, so the hook never ran and the absence of its stdout says nothing about whether stdout is consumed" \
    --evidence-file "$ev"
elif [ -z "$dir" ] || [ "$in_orient" = "0" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "control 2 failed: the session's recorded context carries neither sentinel, including the orientation file that should be there — so a search of this session cannot distinguish 'stdout was dropped' from 'nothing was recorded'" \
    --evidence-file "$ev"
elif [ "$in_ctx" = "0" ] && [ "${in_answer:-0}" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the SessionStart hook demonstrably ran ($fired payload(s) recorded) and neither its plain stdout nor its hookSpecificOutput.additionalContext form appears anywhere in the session's recorded context or the model's answer, while the orientation sentinel does. There is no session-start injection channel on Grok: a Claude-Code-style hook-delivered brief cannot be ported, and the agent-definition carrier of probe 04 is the only surface left" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: text printed by a SessionStart hook DID reach the session (recorded-context fields: ${fields:-<none>}; present in the model's answer: ${in_answer:-0}) — stdout is not ignored on this version. INFERRED: a hook-delivered session-start brief may be portable to Grok after all, which would reopen the delivery design the survey had closed" \
    --procedure "Re-run with the two output forms separated (plain stdout vs hookSpecificOutput.additionalContext) to find which one is consumed, then check whether the same channel fires for a subagent before treating it as main-agent-only." \
    --evidence-file "$ev"
fi
