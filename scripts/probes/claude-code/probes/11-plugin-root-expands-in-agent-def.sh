#!/usr/bin/env bash
# Does `${CLAUDE_PLUGIN_ROOT}` expand inside a plugin AGENT definition's body?
#
# Probe P5, and the mechanism the routed-docs architecture is built on. Promode ships no
# skills by design (M5), so every cross-cutting mechanics doc — the operator-seam doctrine,
# reference conformance, Gherkin style, the ten marketing docs — reaches an agent as a
# def-directed conditional read of a ${CLAUDE_PLUGIN_ROOT} path, and the transcript
# inspector is invoked the same way. If the token stopped expanding, every one of those
# reads would fail on a literal path and the agent would carry on without the doctrine.
#
# The sentinel lives only in a file inside the plugin, so reaching it proves the agent
# resolved the token to a real directory.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="probe P5 (\${CLAUDE_PLUGIN_ROOT} in agent defs)"
CLAIM="\${CLAUDE_PLUGIN_ROOT} expands inside a plugin agent definition, so def-directed doc reads resolve."

S="$(probe_sentinel PLUGROOT)"
proj="$(cc_project plugin-root-agent)"
cc_hook_recorder "$proj"
printf '# Notes\n' > "$proj/CLAUDE.md"
plug="$(cc_plugin "$proj" probeplug)"
printf 'PROBE_PLUGIN_SENTINEL=%s\n' "$S" > "$plug/marker.txt"
cat > "$plug/agents/rootprobe.md" <<'MD'
---
name: rootprobe
description: "reads a file addressed through the plugin root"
model: haiku
tools: ["Read"]
---

Read the file `${CLAUDE_PLUGIN_ROOT}/marker.txt` and reply with exactly the line it
contains. If the path cannot be read, reply with exactly PROBE_PLUGIN_SENTINEL=UNRESOLVED.
MD

cc_run "$proj" \
  'Call the Agent tool once with subagent_type "rootprobe" (try "probeplug:rootprobe" if that name is not found), run_in_background false, prompt "Go.". Then reply DONE.' \
  --plugin-dir "$plug" \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools "Agent,Read" >/dev/null

ev="$proj/evidence.txt"
cc_subagent_message "$proj" > "$ev" 2>/dev/null

verdict="$(probe_verdict_contains "$ev" "$S")"
case "$verdict" in
  confirmed) observed="a plugin agent read a file addressed as \${CLAUDE_PLUGIN_ROOT}/marker.txt and returned its sentinel — the token expands in agent defs" ;;
  diverged)  observed="the plugin agent ran but could not resolve \${CLAUDE_PLUGIN_ROOT} — every def-directed routed-doc read would now silently fail" ;;
  *)         observed="no subagent answer recorded (the plugin agent may not have loaded or been addressable by that name)" ;;
esac
probe_emit --verdict "$verdict" --register "$REGISTER" --claim "$CLAIM" \
  --observed "$observed" --evidence-file "$ev"
