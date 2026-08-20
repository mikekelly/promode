#!/usr/bin/env bash
# Does the project's CLAUDE.md reach a SUBAGENT's context, not just the main agent's?
#
# This is the fact promode's whole delivery design rests on (root CLAUDE.md): the
# agent-knowledge graph is rooted at CLAUDE.md and "auto-loaded into every agent", which is
# why subagent definitions carry no pointer to it — and why the orchestration brief must be
# kept OUT of CLAUDE.md and delivered by a main-agent-gated hook instead. If CLAUDE.md
# stopped reaching subagents, every subagent would be working unoriented.
#
# Evidence discipline: the sentinel is random per run and appears ONLY in CLAUDE.md — never
# in the agent definition or the dispatch prompt — so a subagent can only echo it by having
# been given the file. The answer is read from the SubagentStop payload's
# last_assistant_message (recorded by the harness), not from the main agent's relay of it
# (which is narration and could be invented).
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="K1/K7 · root CLAUDE.md 'auto-loaded into every agent'"
CLAIM="A project CLAUDE.md is loaded into every subagent's context, not only the main agent's."

S="$(probe_sentinel MAINMD)"
proj="$(cc_project claude-md-subagent)"
cc_hook_recorder "$proj"
printf '# Project notes\n\nPROBE_MAIN_SENTINEL=%s\n' "$S" > "$proj/CLAUDE.md"

agents="$(jq -nc '{probe:{
  description:"context reporter",
  tools:[],
  prompt:"You have no tools. Search your own context for a line of the form PROBE_MAIN_SENTINEL=<value>. Reply with exactly PROBE_MAIN_SENTINEL=<value> if you find one, or exactly PROBE_MAIN_SENTINEL=ABSENT if you do not."
}}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe", run_in_background false, prompt "Report.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

ev="$proj/evidence.txt"
cc_subagent_message "$proj" > "$ev" 2>/dev/null

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the driving run did not complete; no subagent answer to read" \
    --evidence-file "$proj/stderr.txt"
  exit 0
fi

verdict="$(probe_verdict_contains "$ev" "$S")"
case "$verdict" in
  confirmed)    observed="the subagent echoed the sentinel that exists only in CLAUDE.md — CLAUDE.md reached it" ;;
  diverged)     observed="the subagent answered but did not have the CLAUDE.md sentinel" ;;
  *)            observed="no SubagentStop payload was recorded — the subagent's own answer could not be read" ;;
esac
probe_emit --verdict "$verdict" --register "$REGISTER" --claim "$CLAIM" \
  --observed "$observed" --evidence-file "$ev"
