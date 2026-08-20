#!/usr/bin/env bash
# Is a SessionStart hook's output truncated past ~10,000 characters?
#
# M4 and the whole chunked-brief architecture depend on this. The brief is split across five
# registered SessionStart hook invocations precisely because a single oversized output is
# silently truncated to a preview plus a file path — the tail vanishes with no error, and
# the main agent runs on a principle-incomplete brief. Three checked-in guards
# (check-hook-output-limits.sh, check-hook-chunk-registration.sh, and the CI job) exist to
# serve this one harness behaviour; if the cap moved or truncation became loud, the
# architecture would be paying a real cost for nothing.
#
# HEAD and TAIL sentinels bracket ~12k characters of filler. Reporting which of the two
# survived is model testimony — unavoidable, since the question is literally "what is in the
# model's context" — so the raw hook stdout length is recorded alongside it as a check that
# the hook really did emit an oversized payload.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="M4 · hook-output 10k cap"
CLAIM="A SessionStart hook's additionalContext is truncated past ~10,000 chars: the head survives, the tail is dropped."

HEAD="$(probe_sentinel HEAD)"; TAIL="$(probe_sentinel TAIL)"
proj="$(cc_project hook-10k-cap)"
printf '# Notes\n' > "$proj/CLAUDE.md"

cat > "$proj/big-hook.sh" <<SH
#!/usr/bin/env bash
cat >/dev/null
printf 'BEGIN %s\n' "$HEAD"
# ~12,000 chars of inert filler between the two markers.
for i in \$(seq 1 200); do printf 'filler line %03d ........................................\n' "\$i"; done
printf 'END %s\n' "$TAIL"
SH
chmod +x "$proj/big-hook.sh"

settings="$(jq -nc --arg c "bash $proj/big-hook.sh" \
  '{hooks:{SessionStart:([ "startup","resume","clear","compact" ]
     | map({matcher:., hooks:[{type:"command", command:$c}]}))}}')"

cc_run "$proj" \
  "Two tokens may appear in your context: one starting HEAD_ and one starting TAIL_. Reply with exactly two space-separated words: the HEAD_ token or HEAD_ABSENT, then the TAIL_ token or TAIL_ABSENT. Nothing else." \
  --settings "$(cc_settings "$proj" "$settings")" --tools "" >/dev/null

ev="$proj/evidence.txt"
{ printf 'hook stdout length (chars): %s\n' \
    "$(probe_jsonl "$proj/stream.jsonl" 'select(.subtype=="hook_response") | .stdout' 2>/dev/null | wc -c | tr -d ' ')"
  printf 'model report: '; cc_final_text "$proj"; printf '\n'
} > "$ev"

cc_failed "$proj" && probe_abort "the session did not complete"

emitted="$(probe_jsonl "$proj/stream.jsonl" 'select(.subtype=="hook_response") | .stdout' 2>/dev/null | wc -c | tr -d ' ')"
answer="$(cc_final_text "$proj")"
head_seen=0; tail_seen=0
printf '%s' "$answer" | grep -qF "$HEAD" && head_seen=1
printf '%s' "$answer" | grep -qF "$TAIL" && tail_seen=1

if [ "${emitted:-0}" -lt 10000 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the hook did not actually emit an oversized payload (${emitted} chars captured) — nothing was tested" --evidence-file "$ev"
elif [ -z "$answer" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the model returned no answer about the two markers" --evidence-file "$ev"
elif [ "$head_seen" -eq 1 ] && [ "$tail_seen" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the head of an oversized hook output reached the model and the tail did not — truncation is real and silent, so chunking at section boundaries is still required" --evidence-file "$ev"
elif [ "$head_seen" -eq 1 ] && [ "$tail_seen" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "BOTH ends of a ~12k-char hook output reached the model — the cap has moved or been lifted; re-measure the real threshold before relaxing any chunking guard" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "neither marker reached the model — an oversized hook output may now be dropped entirely rather than truncated" --evidence-file "$ev"
fi
