#!/usr/bin/env bash
# Is a large orientation file truncated before it reaches the session?
#
# Opinionate's own main-agent brief lives against a 10,000-character hook cap on Claude Code, and
# M4 exists because exceeding that cap truncates SILENTLY — the tail vanishes and nothing says
# so. Grok's two records disagree about whether the same hazard exists on its orientation
# surface: the survey reports "loaded in full; there is no character cap and no truncation",
# while the README bundled with THIS binary says "Each file is capped at 10,000 characters
# (truncated with a warning if exceeded)". Same failure mode, opposite claims, and an opinionate
# knowledge-graph root is exactly the kind of file that grows past 10k without anyone
# re-measuring.
#
# MEASURED, NOT ASKED. The harness records the rendered content of every orientation file in
# the session's `prompt_context.json`, so the probe compares the bytes ON DISK with the bytes
# IN CONTEXT and looks for a sentinel planted in the final line. No model testimony: asking a
# model whether it can see the end of a long file invites exactly the confabulation this
# question cannot tolerate.
#
# CONTROL: a second sentinel on the FIRST line must be present in context. If the file was not
# loaded at all, the tail sentinel would also be missing, and "truncated" and "never loaded"
# would be indistinguishable.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M4-analogue on Grok: orientation-file size cap · survey §2 'no character cap' vs bundled README '10,000 characters'"
CLAIM="An orientation file is loaded in full — no character cap, no truncation."

HEAD="$(probe_sentinel HEAD)"
TAIL="$(probe_sentinel TAIL)"
proj="$(grok_project orientation-cap)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
# Comfortably past the cap the README names, and past any plausible rounding of it, while
# still cheap to send. ASCII-ONLY filler on purpose: the evidence line puts the on-disk BYTE
# count beside the in-context CHARACTER count, and a single multi-byte character in the
# filler makes the two differ for a reason that has nothing to do with truncation — which is
# precisely the misreading this probe exists to prevent.
{ printf 'FIRST_LINE_SENTINEL is %s.\n' "$HEAD"
  i=0; while [ "$i" -lt 240 ]; do
    printf 'Filler line %03d - this text exists only to push the file past ten thousand characters.\n' "$i"
    i=$((i + 1))
  done
  printf 'LAST_LINE_SENTINEL is %s.\n' "$TAIL"
} > "$proj/AGENTS.md"
disk_bytes="$(wc -c < "$proj/AGENTS.md" | tr -d ' ')"

GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' >/dev/null

dir="$(grok_session_dirs "$proj" primary | head -1)"
ctx_bytes=""; head_in=0; tail_in=0
if [ -n "$dir" ]; then
  ctx_bytes="$(grok_orientation_contents "$dir" | awk -F'\t' '$1 ~ /[Aa]gents?\.md/ {print $2}' | head -1)"
  head_in="$(grok_context_fields "$dir" "$HEAD" | grep -c 'agents_md_files' || true)"
  tail_in="$(grok_context_fields "$dir" "$TAIL" | grep -c 'agents_md_files' || true)"
fi

ev="$proj/evidence.txt"
{ printf 'AGENTS.md on disk: %s bytes\n' "$disk_bytes"
  printf 'rendered into the session context: %s characters\n' "${ctx_bytes:-<not recorded>}"
  printf 'first-line sentinel present in agents_md_files [CONTROL]: %s\n' "${head_in:-0}"
  printf 'last-line sentinel present in agents_md_files: %s\n' "${tail_in:-0}"
  printf 'inspect view of the file: %s\n' "$(grok_inspect_json "$proj" | jq -c '[.projectInstructions[]?|{path,sizeBytes,approxTokens}]' 2>/dev/null)"
  printf 'orientation files rendered (name, chars): %s\n' "$( [ -n "$dir" ] && grok_orientation_contents "$dir" | tr '\n' ' ')"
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
    --observed "the run produced no answer, so no session context was recorded and nothing was observed" --evidence-file "$ev"
elif [ -z "$dir" ] || [ -z "$ctx_bytes" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no rendered orientation content was recorded for this session, so the on-disk and in-context sizes could not be compared" --evidence-file "$ev"
elif [ "${head_in:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the control failed: even the FIRST line's sentinel is absent from the rendered orientation content, so the file was not loaded at all and a missing tail proves nothing about truncation" \
    --evidence-file "$ev"
elif [ "${tail_in:-0}" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a $disk_bytes-byte orientation file was rendered into the session at $ctx_bytes characters with BOTH the first-line and last-line sentinels intact — no cap and no truncation at this size, so an opinionate knowledge-graph root does not face the brief's 10k hazard on this surface. The bundled README's '10,000 characters' cap is not what this binary does" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a $disk_bytes-byte orientation file reached the session as $ctx_bytes characters, with the first-line sentinel present and the LAST-line sentinel gone — the file is truncated before it is shown to the model. INFERRED: the same silent-tail-loss hazard M4 guards against on the Claude Code hook output applies to Grok orientation files, so anything opinionate writes to one needs a size check with the tail as its canary" \
    --procedure "Bisect the cap with a few file sizes to find the exact limit and whether the documented warning is emitted anywhere (stderr, the session events stream), then decide whether the knowledge-graph root needs splitting on this harness." \
    --evidence-file "$ev"
fi
