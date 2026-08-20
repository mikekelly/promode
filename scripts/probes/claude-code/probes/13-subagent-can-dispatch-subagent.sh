#!/usr/bin/env bash
# Can a subagent itself dispatch a subagent — i.e. does a plugin subagent's tool set still
# include the Agent tool?
#
# Probe P1. The auditor's whole design is a nested fan-out: the main agent dispatches
# `auditor`, which spawns one assessor per alignment dimension and synthesises them, keeping
# the fan-out and its noise out of the main context. Its definition carries a fallback for
# the day this regresses; the fallback is only reachable if someone notices, which is what
# this probe is for.
#
# The grandchild's sentinel is fixed in the grandchild's own definition and appears nowhere
# the parent can see, so the parent can only report it by genuinely having dispatched it.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="probe P1 (nested Agent fan-out)"
CLAIM="A subagent's tool set includes Agent: main -> subagent -> subagent fan-out works."

S="$(probe_sentinel GRANDCHILD)"
proj="$(cc_project nested-fanout)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"

agents="$(jq -nc --arg s "$S" '{
  child: { description:"leaf", tools:[], prompt:("Reply with exactly " + $s + " and nothing else.") },
  parent:{ description:"fans out", tools:["Agent"],
           prompt:"Call the Agent tool once with subagent_type \"child\", run_in_background false, prompt \"Go.\". Then reply with exactly the text the child returned. If you have no Agent tool, reply with exactly NO_AGENT_TOOL." }
}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "parent", run_in_background false, prompt "Go.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

ev="$proj/evidence.txt"
cc_hook_payloads "$proj" SubagentStop \
  | jq -r '[.agent_type, (.last_assistant_message // "")] | @tsv' > "$ev" 2>/dev/null

parent_said="$(awk -F'\t' '$1=="parent"{print $2}' "$ev" 2>/dev/null | head -1)"
child_ran="$(awk -F'\t' '$1=="child"' "$ev" 2>/dev/null | grep -c . )"

if [ -z "$parent_said" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the parent subagent produced no recorded answer, so nothing about nested dispatch was observed" --evidence-file "$ev"
elif printf '%s' "$parent_said" | grep -qF "$S" && [ "$child_ran" -ge 1 ]; then
  # The capability rests on the grandchild's own SubagentStop record plus a sentinel the
  # parent could not otherwise know — NOT on the reply being tidy. Say which happened, so a
  # reader is not left inferring clean compliance from a `confirmed` that survived an
  # off-brief ramble. (A previous run passed on a reply that editorialised about being a
  # test injection; the verdict was right, the observed line read as if it were not.)
  if [ "$(printf '%s' "$parent_said" | tr -d '[:space:]')" = "$S" ]; then
    compliance="and its reply was exactly the sentinel"
  else
    compliance="though its reply wrapped the sentinel in off-brief prose rather than returning it verbatim — the capability is evidenced by the grandchild's own SubagentStop record and by the sentinel appearing at all, not by the reply's shape"
  fi
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the parent subagent dispatched a grandchild (its own SubagentStop was recorded) and returned the sentinel only the grandchild knew — nested fan-out works, $compliance" --evidence-file "$ev"
elif printf '%s' "$parent_said" | grep -q NO_AGENT_TOOL; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the subagent reported having no Agent tool — nested fan-out is gone and the auditor's fallback path is now the only one" --evidence-file "$ev"
else
  # The parent answered off-brief (a driven model sometimes asks for clarification instead
  # of following its definition). Without an explicit NO_AGENT_TOOL reply there is no way to
  # tell "the tool is gone" from "the model did not try", so this is nothing observed — not
  # a divergence. The runner retries `inconclusive`, and only `inconclusive`.
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the parent subagent did not follow its brief (no dispatch attempted, no NO_AGENT_TOOL reply), so nested-dispatch capability was not exercised" --evidence-file "$ev"
fi
