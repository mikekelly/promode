#!/usr/bin/env bash
# Does `CLAUDE_CODE_SUBAGENT_MODEL` still sit at the TOP of the subagent model-resolution
# order, above a def's own `model:` frontmatter?
#
# O39 records the order as env → per-invocation param → def frontmatter → main conversation
# model, and probe 10 already pins the frontmatter rung. The env rung is the one that can
# surprise: it overrides every def at once, silently and machine-wide, so a set-and-forgotten
# variable would quietly collapse the whole pre-baked roster (O13) onto a single tier —
# C-suite drafting seats included — with every def still *looking* correctly pinned. Nothing
# in the corpus would report it.
#
# Discriminating design: the session runs on Haiku, the agent def pins `model: haiku`, and
# the env var asks for Sonnet. Only a working env rung can produce "Sonnet"; both other
# rungs point at Haiku. The subagent reports its own model, read from its SubagentStop
# payload rather than relayed by the main agent.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="O39 (model-resolution order), O13"
CLAIM="CLAUDE_CODE_SUBAGENT_MODEL overrides a subagent def's own model: frontmatter."

proj="$(cc_project subagent-model-env)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude/agents"
printf -- '---\nname: pinnedhaiku\ndescription: "reports its model; pinned to haiku in frontmatter"\nmodel: haiku\ntools: []\n---\n\nYou have no tools. Your system prompt states which model powers you. Reply with exactly MODEL=<that model name>, nothing else.\n' \
  > "$proj/.claude/agents/pinnedhaiku.md"

CLAUDE_CODE_SUBAGENT_MODEL=sonnet CC_MODEL=haiku cc_run "$proj" \
  'Call the Agent tool once with subagent_type "pinnedhaiku", run_in_background false, prompt "Report your model.". Then reply DONE.' \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

msg="$(cc_subagent_message "$proj" 2>/dev/null)"
ev="$proj/evidence.txt"
{ printf 'session model: haiku · def frontmatter: model: haiku · CLAUDE_CODE_SUBAGENT_MODEL=sonnet\n'
  printf 'subagent reported: %s\n' "$msg"
} > "$ev"

if [ -z "$msg" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no SubagentStop message recorded — the subagent's self-reported model could not be read" --evidence-file "$ev"
elif printf '%s' "$msg" | grep -qi 'sonnet'; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "with the env var asking for Sonnet against a def pinned to Haiku in a Haiku session, the subagent reported Sonnet — the env rung still outranks def frontmatter, so a stray CLAUDE_CODE_SUBAGENT_MODEL can silently collapse the roster onto one tier" --evidence-file "$ev"
elif printf '%s' "$msg" | grep -qi 'haiku'; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the def's model: haiku won over CLAUDE_CODE_SUBAGENT_MODEL=sonnet — the env rung no longer sits above def frontmatter, so O39's recorded resolution order is wrong at its top rung" --evidence-file "$ev"
else
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the subagent answered but named no recognisable model, so the resolution order could not be read" --evidence-file "$ev"
fi
