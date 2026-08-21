#!/usr/bin/env bash
# opinionate — deliver the main-agent orchestration brief to the MAIN agent only.
#
# T-9a (2026-08-20, rev 7 §6.4): this is now an INLINING TEMPLATE living at
# methodology/hooks/ — no plugin, no packaging. The CC playbook (T-4b) copies it, byte-for-
# byte, into a consumer's `.claude/opinionate/hooks/` alongside a `settings.hooks.json`-
# derived registration in that consumer's `.claude/settings.json`; this repo's own `.claude/`
# is the first consumer (T-9b, not yet run — this script still runs today straight out of
# `methodology/`, ahead of that cutover). Per-repo copies are made safe by reconciling
# against the pinned upstream SHA on re-run, not by a plugin auto-update.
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
# Also emits a `systemMessage` notice (chunk 1 only) so the user sees "opinionate active in
# this session", and prepends a model-visible source banner line to chunk 1's
# additionalContext (systemMessage never reaches the model) so the main agent can answer
# which opinionate revision is running. VERSIONING (T-9a, §6.4): there is no plugin.json any
# more — the opinion corpus is versioned by an annotated git tag, and the banner is a
# PLACEHOLDER here (this template has never been inlined into a consumer's .claude/ yet).
# The CC playbook (T-4b) stamps the real `source: <tag> (<short sha>, <date>)` line into the
# copy it writes at inline time; until then this script emits an honest "unstamped" banner
# rather than a fabricated version. Registered for the startup|resume|clear|compact sources.
# Requires jq.
#
# CHUNKING: a hook output string is capped at 10,000 chars by Claude Code (it silently
# truncates anything larger to a preview, dropping the tail). The brief is split at
# `<!-- CHUNK -->` marker lines into self-contained parts; hooks.json registers this hook
# once per part, and Claude merges the parts (parallel, unspecified order — so each part
# must be whole sections). The leading maintainer comment is stripped before delivery so
# it costs no budget.
#
# Args: $1 = brief path (passed as a repo-relative `.claude/opinionate/...` path once
# inlined; this template resolves it natively — see hooks/settings.hooks.json); $2 =
# 1-based chunk number (emit the whole brief if unset). Falls back to a path relative to
# this script.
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
  # No plugin.json to read a version from any more (T-9a, §6.4): the corpus is versioned by
  # an annotated git tag, and the real "source: <tag> (<sha>, <date>)" banner is stamped into
  # the copy by the CC playbook at inline time (T-4b/T-9b). This template — not yet inlined
  # anywhere — emits an honest placeholder instead of a fabricated version.
  banner="source: unstamped (template — not yet inlined; see T-4b/T-9b)"
  msg="opinionate active in this session ($banner)"
  {
    printf 'Opinionate — %s — orchestration brief:\n\n' "$banner"
    printf '%s' "$content"
  } | jq -Rs --arg msg "$msg" '{systemMessage:$msg, hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
else
  printf '%s' "$content" | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
fi
exit 0
