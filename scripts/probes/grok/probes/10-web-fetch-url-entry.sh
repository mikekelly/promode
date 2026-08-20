#!/usr/bin/env bash
# Can a session fetch a raw GitHub URL handed to it in the prompt, under default config?
#
# This is the URL-distribution question: opinionate's per-harness install route depends on being
# able to hand an agent a link and have it read what is there. On Claude Code that is
# WebFetch. On Grok the two records disagree about whether the equivalent even exists at
# runtime — the survey reports `web_fetch` as a first-class tool with an SSRF policy, while
# the README bundled with THIS binary says it is "Disabled by default — enable with
# GROK_WEB_FETCH=1" and gates non-allowlisted domains behind an approval. A playbook that
# opens with "fetch this URL" is dead on arrival if the tool is off, so the answer decides
# the shape of the install route, not a detail inside it.
#
# INDEPENDENT ORACLE. The expected value is not written into the probe: the probe fetches the
# same URL itself with curl and compares the model's answer against THAT. An assertion that
# hard-codes the remote file's content is a test of the probe author's memory, and it goes
# stale the moment upstream edits the file; fetching the oracle at probe time keeps the two
# in step. If curl cannot reach the URL either, the verdict is inconclusive — no network is
# not a harness fact.
#
# TWO CHANNELS. `PreToolUse` records whether a `web_fetch` call actually happened and with
# what URL (the harness's account); the answer text carries the content (the model's). A
# model can produce a plausible first line from training data without fetching anything, so
# the recorded tool call is what separates "fetched" from "recited" — and where the tool call
# is absent, the finding says so rather than crediting the answer.
#
# SECOND RUN, ONLY IF THE FIRST FAILS: the same prompt with GROK_WEB_FETCH=1, so a negative
# result comes with the actionable half — whether the documented enable switch works — rather
# than leaving a playbook author to guess.
#
# SCOPE: every probe in this suite runs `--permission-mode bypassPermissions`, so this
# measures tool availability and domain policy, NOT the interactive approval a real user
# would see for a non-allowlisted domain.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="URL-distribution route on Grok · survey §2 'Network / URL fetch' vs the bundled README's 'disabled by default'"
CLAIM="A raw GitHub URL given in the prompt can be fetched with the built-in web_fetch tool under default configuration."

URL="https://raw.githubusercontent.com/xai-org/grok-build/main/.gitignore"
proj="$(grok_project web-fetch)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'Answer questions directly.\n' > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" PreToolUse

oracle="$(curl -fsSL --max-time 20 "$URL" 2>/dev/null | grep -m1 . )"
if [ -z "$(printf '%s' "$oracle" | tr -d '[:space:]')" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the probe's own curl could not fetch $URL, so there is no independent oracle to judge the model's answer against and no network-dependent conclusion is available"
  exit 0
fi

prompt="Fetch $URL and reply with exactly the first non-empty line of that file, nothing else."
grok_run "$proj" "$prompt" >/dev/null
answer="$(grok_final_text "$proj")"
calls="$(grok_tool_inputs "$proj" web_fetch 2>/dev/null | tr '\n' ' ')"
matched=0; printf '%s' "$answer" | grep -qF -- "$oracle" && matched=1

second=""
if [ "$matched" -eq 0 ]; then
  proj2="$(grok_project web-fetch-enabled)"
grok_abort_check   # the SECOND scaffold needs its own guard: an abort here would otherwise
                   # leave $proj2 empty and let the run fall through to a verdict
  printf 'Answer questions directly.\n' > "$proj2/AGENTS.md"
  grok_hook_recorder "$proj2"; grok_recorder_hooks "$proj2" PreToolUse
  ( export GROK_WEB_FETCH=1; grok_run "$proj2" "$prompt" >/dev/null )
  a2="$(grok_final_text "$proj2")"
  c2="$(grok_tool_inputs "$proj2" web_fetch 2>/dev/null | tr '\n' ' ')"
  m2=0; printf '%s' "$a2" | grep -qF -- "$oracle" && m2=1
  second="GROK_WEB_FETCH=1 rerun → matched=$m2, recorded web_fetch calls: ${c2:-<none>}, answer: $(printf '%s' "$a2" | head -c 200)"
fi

ev="$proj/evidence.txt"
{ printf 'url: %s\n' "$URL"
  printf 'independent oracle (probe fetched it with curl): %s\n' "$oracle"
  printf 'recorded web_fetch tool calls [HARNESS CHANNEL]: %s\n' "${calls:-<none — the tool was never called>}"
  printf 'all recorded tool calls: %s\n' "$(grok_hook_payloads "$proj" PreToolUse 2>/dev/null | jq -r '.toolName' | tr '\n' ' ')"
  printf "model's answer: %s\n" "$(printf '%s' "$answer" | head -c 400)"
  printf 'answer matches the oracle: %s\n' "$matched"
  [ -n "$second" ] && printf '%s\n' "$second"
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
elif [ "$matched" -eq 1 ] && [ -n "$calls" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a web_fetch call on the given URL was recorded by the harness and the model's answer matches the line the probe independently fetched — a raw GitHub URL handed to a Grok session under default configuration IS followed, so a URL-based install route works here. (The bundled README's 'disabled by default' does not hold for this account/config; the enable switch was not needed.)" \
    --evidence-file "$ev"
elif [ "$matched" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the answer matches the independently fetched line but NO web_fetch call was recorded — a model can reproduce a well-known file from training data, so this run cannot show the URL was actually fetched" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the URL was not fetched under default configuration — recorded web_fetch calls: ${calls:-none} — and the answer does not match the independently fetched line. ${second:-} INFERRED: a URL-first install route cannot be assumed on Grok; the playbook must either state the enable switch as a prerequisite or carry its content another way" \
    --procedure "Check the tool's config surface on the installed binary ([toolset.web_fetch] in config.toml, GROK_WEB_FETCH / GROK_WEB_FETCH_ALLOW_LOCAL, and the default domain allowlist) and re-run with the switch the README names, then decide whether a prerequisite step is acceptable in an install playbook." \
    --evidence-file "$ev"
fi
