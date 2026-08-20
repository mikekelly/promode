#!/usr/bin/env bash
# Does an agent definition's frontmatter still carry `model:` (including `inherit`) and
# `effort:` — the two fields the whole pre-baked roster is expressed in?
#
# O13/O45(c)/O39. Every rung in plugins/promode/agents/ is nothing but a `model:`+`effort:`
# pair attached to a body, and the three C-suite drafting seats plus elite-worker use
# `model: inherit` specifically so crucial judgement runs at whatever tier the user is
# paying for and never above their chosen ceiling. If `inherit` stopped resolving to the
# session model, those seats would silently drop to a default tier — the failure would look
# like nothing at all.
#
# Discriminating design: the session runs on Haiku, and two file-based agents are defined —
# one `model: inherit` (must report Haiku) and one `model: sonnet` with `effort: high` (must
# report Sonnet). "Both report Haiku" would mean frontmatter model is being ignored; "both
# report Sonnet" would mean inherit is not inheriting. Only the split answer confirms.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="O13, O45(c), O39 (model: inherit)"
CLAIM="Agent frontmatter accepts model: (inherit resolves to the session model) and effort:."

proj="$(cc_project frontmatter-model-effort)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude/agents"

body='You have no tools. Your system prompt states which model powers you. Reply with exactly MODEL=<that model name>, nothing else.'
{ printf -- '---\nname: inheritprobe\ndescription: "reports its model; inherits the session model"\nmodel: inherit\ntools: []\n---\n\n%s\n' "$body"; } > "$proj/.claude/agents/inheritprobe.md"
{ printf -- '---\nname: pinnedprobe\ndescription: "reports its model; pinned to sonnet at high effort"\nmodel: sonnet\neffort: high\ntools: []\n---\n\n%s\n' "$body"; } > "$proj/.claude/agents/pinnedprobe.md"

CC_MODEL=haiku cc_run "$proj" \
  'Call the Agent tool twice, both with run_in_background false and prompt "Report your model.": once with subagent_type "inheritprobe" and once with subagent_type "pinnedprobe". Then reply DONE.' \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

pairs="$proj/pairs.txt"
cc_hook_payloads "$proj" SubagentStop \
  | jq -r '[.agent_type, (.last_assistant_message // "")] | @tsv' > "$pairs" 2>/dev/null

ev="$proj/evidence.txt"
{ printf 'session model: haiku\n'; printf -- '--- agent_type <TAB> its own answer ---\n'; cat "$pairs" 2>/dev/null; } > "$ev"

inh="$(awk -F'\t' '$1=="inheritprobe"{print tolower($2)}' "$pairs" 2>/dev/null | head -1)"
pin="$(awk -F'\t' '$1=="pinnedprobe"{print tolower($2)}' "$pairs" 2>/dev/null | head -1)"

if [ -z "$inh" ] || [ -z "$pin" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "did not get an answer from both file-based agents (inherit='${inh:-none}', pinned='${pin:-none}') — project-level agent defs may not have loaded at all" --evidence-file "$ev"
elif printf '%s' "$inh" | grep -q haiku && printf '%s' "$pin" | grep -q sonnet; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the model: inherit agent reported the session's model (Haiku) while its sibling pinned to sonnet (with effort: high in frontmatter, accepted without error) reported Sonnet — both frontmatter fields are live and inherit still inherits" --evidence-file "$ev"
elif printf '%s' "$inh" | grep -q sonnet; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the model: inherit agent did NOT resolve to the session model — the C-suite seats would be running off a default tier rather than the user's chosen ceiling" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "frontmatter model pinning did not take effect (inherit='$inh', pinned='$pin') — the roster's rungs would all be collapsing to one tier" --evidence-file "$ev"
fi
