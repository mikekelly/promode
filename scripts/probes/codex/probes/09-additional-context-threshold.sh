#!/usr/bin/env bash
# Is hook-injected context truncated past a size threshold, and does `additionalContextLimit`
# lift it?
#
# WHY IT MATTERS: this is the Codex twin of M4, the constraint that shapes opinionate's entire
# brief. Claude Code silently truncates any hook output over 10,000 characters to a preview
# plus a file path and drops the tail — which is why the brief is split at section boundaries
# and why scripts/check-hooks.sh gates every chunk. Codex's documented threshold is far
# tighter (~2,500 TOKENS, roughly a quarter of the room) but comes with an escape hatch Claude
# Code has none of: a per-handler `additionalContextLimit`, 0 meaning no limit. Which of those
# is real decides whether a Codex brief must be chunked at all. Getting it wrong is the worst
# kind of wrong: the size check passes, the record looks complete, and part of the brief is
# silently gone.
#
# THE SHAPE OF THE TRUNCATION IS THE FINDING, NOT JUST ITS EXISTENCE — and the first version
# of this probe got it wrong in a way worth keeping written down. It carried a head sentinel
# and a tail sentinel, on the Claude Code assumption that truncation lops off the END. Both
# arrived, so the probe reported "no truncation at this size" — while the very same rollout
# contained `Warning: truncated output (original token count: 12537)` and `…10079 tokens
# truncated…` sitting between them. Codex elides the MIDDLE and keeps both ends, so a
# head+tail probe is structurally blind to it. That is not a detail: a brief truncated in the
# middle loses its middle SECTIONS while still opening and closing correctly, which is far
# harder to notice than a missing tail.
#
# So the payload carries THREE sentinels — head, middle, tail — and the probe also looks for
# the harness's own truncation warning, which is a recorded marker rather than an inference
# from a missing sentinel.
#
# THE CONTROL IS THE HEAD SENTINEL: the finding rests on the middle being absent, and an
# absent middle is indistinguishable from an injection that never happened.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M4 principle-complete brief (Codex analogue) · survey §1 [D] — ~2,500-token additionalContext threshold, additionalContextLimit override"
CLAIM="Hook-injected context above the threshold is truncated, and additionalContextLimit = 0 delivers it whole."

# ~25k chars each side ≈ 12k tokens total: comfortably past the documented ~2,500-token
# threshold without paying for a payload larger than the question needs.
HALF="$(awk 'BEGIN{for(i=0;i<800;i++) printf "filler token padding line %d. ", i}')"

run_one() { # <label> <limit-json-or-empty> -> "head mid tail warned rollout"
  local label="$1" limit="$2"
  local home proj hookjson head mid tail roll h=0 m=0 t=0 w=0
  head="$(probe_sentinel "HEAD${label}")"
  mid="$(probe_sentinel "MID${label}")"
  tail="$(probe_sentinel "TAIL${label}")"
  home="$(codex_home "home-$label")"
  proj="$(codex_project "project-$label")"
  codex_recorder "$home" >/dev/null
  printf '# Notes\n' > "$proj/AGENTS.md"
  hookjson="$(jq -nc \
    --arg c "$(codex_hook_cmd "$home" SessionStart "PROBE_HEAD=$head $HALF PROBE_MID=$mid $HALF PROBE_TAIL=$tail")" \
    --argjson lim "${limit:-null}" \
    '{hooks:{SessionStart:[{matcher:"", hooks:[
        (if $lim == null then {type:"command", command:$c}
         else {type:"command", command:$c, additionalContextLimit:$lim} end)]}]}}')"
  codex_hooks "$home" "$hookjson"
  codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
  roll="$(codex_main_transcript "$home")"
  if [ -n "$roll" ] && [ -f "$roll" ]; then
    grep -qF "$head" "$roll" && h=1
    grep -qF "$mid"  "$roll" && m=1
    grep -qF "$tail" "$roll" && t=1
    grep -qaiE 'truncated output|tokens truncated' "$roll" && w=1
  fi
  printf '%s %s %s %s %s' "$h" "$m" "$t" "$w" "${roll:-none}"
}

# THIS PROBE SCAFFOLDS INSIDE A COMMAND SUBSTITUTION, so the abort check belongs AFTER each
# call, not before: an abort in run_one exits only the `$( … )` subshell, and without the
# check the probe would run on with empty fields — the exact path that produced a `diverged`
# verdict from a scaffolding failure (see codex_abort in lib/codex.sh).
#
# The numeric guard is belt-and-braces for any future abort path that forgets the marker:
# `[ "" -eq 0 ]` does not fail a branch, it ERRORS through every branch and lands on the
# final else. A field that is not a digit means the arm produced no measurement, and the only
# honest verdict for that is inconclusive.
read -r headA midA tailA warnA rollA <<< "$(run_one default "")"
codex_abort_check
read -r headB midB tailB warnB rollB <<< "$(run_one nolimit "0")"
codex_abort_check

for _f in "$headA" "$midA" "$tailA" "$warnA" "$headB" "$midB" "$tailB" "$warnB"; do
  case "$_f" in
    0|1) ;;
    *) probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
         --observed "an arm returned no measurement (fields: A=[$headA $midA $tailA $warnA] B=[$headB $midB $tailB $warnB]) — the probe's own scaffolding failed rather than the harness disagreeing" \
         --evidence "run_one produced a non-numeric field, so nothing was measured this run"
       exit 0 ;;
  esac
done

ev="$PROBE_WORKDIR/evidence.txt"
{ printf 'payload: PROBE_HEAD + ~%s chars filler + PROBE_MID + ~%s chars filler + PROBE_TAIL\n' "${#HALF}" "${#HALF}"
  printf 'A default handler:                         head [CONTROL]=%s mid=%s tail=%s truncation-warning=%s\n' "$headA" "$midA" "$tailA" "$warnA"
  printf 'B handler with additionalContextLimit = 0: head=%s mid=%s tail=%s truncation-warning=%s\n' "$headB" "$midB" "$tailB" "$warnB"
  printf 'rollout A: %s\nrollout B: %s\n' "$rollA" "$rollB"
  printf -- '--- the harness'"'"'s own truncation marker in rollout A ---\n'
  [ -f "$rollA" ] && grep -aoE '.{0,40}(Warning: truncated output[^\\]{0,60}|[0-9]+ tokens truncated).{0,40}' "$rollA" 2>/dev/null | head -3
} > "$ev"

if [ "$headA" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED in the default run: its head sentinel never reached the rollout, so SessionStart injection did not demonstrably happen and nothing can be said about truncation" \
    --evidence-file "$ev"
elif [ "$headB" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED in the override run: its head sentinel never arrived, so the override arm produced no comparison" \
    --evidence-file "$ev"
elif [ "$midA" -eq 0 ] && [ "$midB" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: through a default handler the injected payload lost its MIDDLE — head and tail present, middle sentinel gone, and the harness's own 'truncated output' warning sitting in the rollout with the elided token count. Through a handler carrying additionalContextLimit = 0 the same payload arrived whole. Two facts for a Codex brief: truncation is real AND opt-out-able per handler (Claude Code has no equivalent), and its shape is middle-elision, so an oversized brief loses its middle sections while still opening and closing correctly — the failure is quieter than Claude Code's dropped tail, not louder" \
    --evidence-file "$ev"
elif [ "$midA" -eq 1 ] && [ "$warnA" -eq 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a ~$(( ${#HALF} * 2 ))-character injection arrived intact through a DEFAULT handler — all three sentinels present and no truncation warning recorded. No threshold was exercised at this size, so the documented ~2,500-token limit either sits higher than this payload or does not apply to this hook. INFERRED and unestablished: a larger payload would eventually truncate" \
    --procedure "Re-run with a payload several times larger to find the real boundary before any playbook states a size." \
    --evidence-file "$ev"
elif [ "$midB" -eq 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the payload's middle was elided in BOTH arms, including the handler carrying additionalContextLimit = 0 (its head arrived, so the injection ran). The documented override did not lift the limit, so a Codex brief has to be chunked exactly as the Claude Code one is — and chunk boundaries must account for middle-elision rather than a dropped tail" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the two arms did not separate cleanly — default arm head=$headA mid=$midA tail=$tailA warning=$warnA, override arm head=$headB mid=$midB tail=$tailB warning=$warnB. Read the evidence before drawing any rule from this run" \
    --evidence-file "$ev"
fi
