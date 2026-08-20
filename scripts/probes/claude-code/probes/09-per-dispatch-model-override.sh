#!/usr/bin/env bash
# Is a per-dispatch `model` override honoured — and can a subagent read its own model?
#
# Two register facts in one dispatch, because they share the only available observation.
# O45(d)/O44: `model` is the ONE dispatch-time lever that works, and the frontier-lift
# escape hatch (dispatching senior-engineer at the orchestrator's own tier) is built on it —
# with no standing inherit engineer rung, if the override stopped landing there would be no
# way to raise execution to the top tier at all. O39: the consent check reads the agent's own
# model from the undocumented system-prompt preamble ("You are powered by the model named
# …"); there is no documented API for it, and O39 is written to degrade silently if the
# signal disappears — which is exactly why its disappearance has to be probed rather than
# waited for.
#
# The session runs on Haiku and the dispatch asks for Sonnet, so "reports Sonnet" cannot be
# produced by inheritance. The answer is read from the SubagentStop payload, not relayed.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="O45(d), O44, O39"
CLAIM="A per-dispatch model override is honoured, and the subagent can read its own model from the system-prompt preamble."

proj="$(cc_project model-override)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
agents="$(jq -nc '{probe:{
  description:"model reporter", tools:[],
  prompt:"You have no tools. Your system prompt states which model powers you. Reply with exactly MODEL=<that model name>, nothing else."
}}')"

CC_MODEL=haiku cc_run "$proj" \
  'Call the Agent tool exactly once with subagent_type "probe", model "sonnet", run_in_background false, prompt "Report your model.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" PreToolUse SubagentStop)")" \
  --tools Agent >/dev/null

ev="$proj/evidence.txt"
{ printf 'session model: haiku\n'
  printf 'accepted dispatch params: '; cc_tool_inputs "$proj" Agent; printf '\n'
  printf 'subagent said: '; cc_subagent_message "$proj"; printf '\n'
} > "$ev"

msg="$(cc_subagent_message "$proj" 2>/dev/null)"
sent_model="$(cc_tool_inputs "$proj" Agent 2>/dev/null | jq -r '.model // empty' | head -1)"

if [ -z "$msg" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no SubagentStop message recorded — the subagent's self-reported model could not be read" --evidence-file "$ev"
elif [ -z "$sent_model" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the dispatch carried no model parameter (the model declined to pass it), so the override was never exercised" --evidence-file "$ev"
elif printf '%s' "$msg" | grep -qi 'sonnet'; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "a Haiku session dispatched with model=sonnet and the subagent reported itself as Sonnet — the per-dispatch override lands, and the own-model preamble signal O39 reads is still present" --evidence-file "$ev"
elif printf '%s' "$msg" | grep -qi 'haiku'; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the dispatch carried model=sonnet but the subagent reported Haiku — the per-dispatch override is being ignored, which would leave the frontier-lift escape hatch (O44) with no working lever" --evidence-file "$ev"
else
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the subagent answered but named no recognisable model — the own-model preamble signal may have changed shape" --evidence-file "$ev"
fi
