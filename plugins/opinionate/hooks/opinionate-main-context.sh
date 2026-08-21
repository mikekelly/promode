#!/usr/bin/env bash
# opinionate — deliver the main-agent orchestration brief to the MAIN agent only.
#
# Shipped by the opinionate plugin (registered in plugins/opinionate/hooks/hooks.json as a
# SessionStart hook), so it fires in every session where opinionate is enabled — no
# per-project install of delivery machinery, and a plugin update delivers the new brief
# automatically (read from the plugin's own install dir).
# SUPERSESSION NOTE (2026-08-20, owner rulings, M3): the ratified design
# (docs/design/2026-08-20-multiharness-architecture.md §6.3-6.4) replaces this plugin-shipped
# form with a project-resident template the CC playbook copies into a consumer's
# .claude/opinionate/ — "never copied into the project" no longer holds; per-repo copies are
# made safe by reconciling against the pinned upstream SHA on re-run instead. This script
# still runs today, ahead of that cutover (T-9a/T-9b, not yet run in this repo).
# This is the CLAUDE CODE binding's delivery mechanism; the main-agent-only split it
# implements is cross-harness doctrine, realised elsewhere by that harness's playbook.
#
# Injects OPINIONATE_MAIN_AGENT.md as additionalContext for the MAIN agent only. That
# isolation is STRUCTURAL as of Claude Code 2.1.237 (probe 04, 2026-08-20): SessionStart
# never fires for a subagent's own session — the subagent-scoped event is SubagentStart,
# and opinionate registers nothing on it — so there is no channel for the brief to leak. The
# agent_id gate below (subagent hook calls carry an "agent_id" field on stdin) stays as
# BELT-AND-BRACES: one grep, guarding a regression of undocumented behaviour, and agent_id
# is still the documented main-vs-subagent discriminator elsewhere in the hook API.
# Also emits a `systemMessage` notice (chunk 1 only) so the user sees "opinionate vX.Y.Z
# active in this session", and prepends a model-visible "Opinionate vX.Y.Z" line to chunk 1's
# additionalContext (systemMessage never reaches the model) so the main agent can answer
# which opinionate version is running. Version is read from plugin.json at delivery time, so
# it can't go stale. Registered for the startup|resume|clear|compact sources.
# Requires jq.
#
# CHUNKING: a hook output string is capped at 10,000 chars by Claude Code (it silently
# truncates anything larger to a preview, dropping the tail). The brief is split at
# `<!-- CHUNK -->` marker lines into self-contained parts; hooks.json registers this hook
# once per part, and Claude merges the parts (parallel, unspecified order — so each part
# must be whole sections). The leading maintainer comment is stripped before delivery so
# it costs no budget.
#
# Args: $1 = brief path (passed via ${CLAUDE_PLUGIN_ROOT}); $2 = 1-based chunk number
# (emit the whole brief if unset). Falls back to a path relative to this script.
input=$(cat)
if printf '%s' "$input" | grep -q '"agent_id"'; then
  exit 0
fi
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
brief="${1:-}"
[ -f "$brief" ] || brief="$root/OPINIONATE_MAIN_AGENT.md"
[ -f "$brief" ] || exit 0
chunk="${2:-}"

# Select the requested chunk (drop the marker lines), then strip the leading maintainer
# comment and any leading blank lines.
content="$(awk -v want="$chunk" '
    BEGIN { seg = 1 }
    /^[[:space:]]*<!-- CHUNK -->[[:space:]]*$/ { seg++; next }
    want == "" { print; next }
    seg == want + 0 { print }
  ' "$brief" | sed '/^<!--/,/-->/d' | awk 'NF { p = 1 } p')"
[ -n "$content" ] || exit 0

if [ "$chunk" = "1" ] || [ -z "$chunk" ]; then
  ver=$(jq -r '.version // empty' "$root/.claude-plugin/plugin.json" 2>/dev/null)
  msg="opinionate${ver:+ v$ver} active in this session"
  {
    [ -n "$ver" ] && printf 'Opinionate v%s — orchestration brief:\n\n' "$ver"
    printf '%s' "$content"
  } | jq -Rs --arg msg "$msg" '{systemMessage:$msg, hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
else
  printf '%s' "$content" | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
fi
exit 0
