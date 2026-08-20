#!/usr/bin/env bash
# Does an `@`-imported file's CONTENT reach a subagent, or only the importing CLAUDE.md?
#
# promode's opinion register is delivered to every agent in this repo by a single
# `@plugins/promode/docs/opinion-register.md` line in the root CLAUDE.md. If the import
# were main-agent-only, every subagent would be reasoning without the shared vocabulary its
# definition assumes, and nothing in the repo would notice — the checked-in guard
# (scripts/check-claude-md-imports.sh) only proves the TARGET exists, never that it lands.
#
# The sentinel lives ONLY in the imported file — not in CLAUDE.md, not in the agent
# definition, not in the dispatch prompt — so echoing it is proof of transclusion.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="⚙ @-import semantics (register: Harness-pinned)"
CLAIM="An @-imported file's content is transcluded into every agent's context, subagents included."

S="$(probe_sentinel IMPORTED)"
proj="$(cc_project claude-md-import)"
cc_hook_recorder "$proj"
printf '# Project notes\n\n@imported-notes.md\n' > "$proj/CLAUDE.md"
printf 'PROBE_IMPORT_SENTINEL=%s\n' "$S" > "$proj/imported-notes.md"

agents="$(jq -nc '{probe:{
  description:"context reporter",
  tools:[],
  prompt:"You have no tools. Search your own context for a line of the form PROBE_IMPORT_SENTINEL=<value>. Reply with exactly PROBE_IMPORT_SENTINEL=<value> if you find one, or exactly PROBE_IMPORT_SENTINEL=ABSENT if you do not."
}}')"

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe", run_in_background false, prompt "Report.". Then reply DONE.' \
  --agents "$agents" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

ev="$proj/evidence.txt"
cc_subagent_message "$proj" > "$ev" 2>/dev/null
cc_failed "$proj" && probe_abort "the driving run did not complete"

verdict="$(probe_verdict_contains "$ev" "$S")"
case "$verdict" in
  confirmed) observed="the subagent echoed a sentinel that exists only in the @-imported file — the import is transcluded into subagent context" ;;
  diverged)  observed="the subagent answered but the @-imported content was not in its context" ;;
  *)         observed="no SubagentStop payload recorded — the subagent's own answer could not be read" ;;
esac
probe_emit --verdict "$verdict" --register "$REGISTER" --claim "$CLAIM" \
  --observed "$observed" --evidence-file "$ev"
