#!/usr/bin/env bash
# opinionate-source: untagged (01be978-dirty, 2026-08-25) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's
# opinionate — deliver the main-agent orchestration brief to the MAIN agent only.
#
# T-9a (2026-08-20, rev 7 §6.4) + owner ruling 4 (2026-08-21, rev 8 §6.3): this is the Claude
# Code REFERENCE IMPLEMENTATION of the main-agent-orientation delivery goal, living at
# methodology/hooks/ — no plugin, no packaging. The CC playbook (T-4b) copies it byte-for-byte
# into a consumer's `.claude/opinionate/hooks/` — alongside a `settings.hooks.json`-derived
# registration in that consumer's `.claude/settings.json` — WHERE THAT CONSUMER'S HARNESS AND
# MODEL POINT MATCHES the rows this script's evidence cites; where it does not, the audit
# DERIVES a realisation of the same goal from the goal, its hazards and the opinion register's
# homes column instead. Copying is the cheapest rung of the constraint ladder, never mandated,
# and a derived realisation is not a finding. Either way the mechanic is verified by external,
# harness-recorded evidence before anything may call it working.
#   (Supersedes this comment's 2026-08-20 "INLINING TEMPLATE … the CC playbook copies it"
#    framing, M3 — see docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md)
# T-9b (2026-08-21) cut this repo over to exactly that form: this repo's own
# `.claude/opinionate/hooks/` copy is what actually delivers the brief here, and
# `scripts/check-inlined-copies.sh` guards it against drift — this repo COPIES because it *is*
# the probed point (rev 8 §0.5), which makes that guard its own crystallised check, not a rule
# a consumer inherits. Per-repo copies are made safe by reconciling against the pinned upstream
# SHA on re-run, not by a plugin auto-update.
#
# ON-HARNESS GUARD (rev 7 §6.3 rule 3; standing constraint §8-C3): once registered in a
# project's `.claude/settings.json`, this script is a SHARED SURFACE — Grok reads and executes
# `.claude/settings.json` hooks too (gk 02), with no per-project way to disable that, so a
# non-Claude-Code session opened in ANY repo carrying an inlined binding will invoke it. The
# brief is main-agent-only by design, so the script FAILS CLOSED: no recognisable Claude Code
# SessionStart payload, no output. Enforced by scripts/check-hook-on-harness-guard.sh.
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
# more — the opinion corpus is versioned by an annotated git tag, and the banner is READ OUT
# OF THE BRIEF FILE'S OWN `opinionate-source:` stamp (C8) rather than computed here. That way
# the age the session can see is the age of the very file it is being handed: an inliner that
# copied a stale brief cannot be masked by a freshly-computed banner, and an uninlined
# template reports itself "unstamped" instead of fabricating a version. Registered for the
# startup|resume|clear|compact sources.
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
# On-harness guard (header): fail closed unless this is a Claude Code SessionStart payload.
if ! printf '%s' "$input" | grep -q '"hook_event_name"[[:space:]]*:[[:space:]]*"SessionStart"'; then
  exit 0
fi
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
  # The banner is the brief file's OWN stamp, read back out of it (see VERSIONING above):
  # `opinionate-source: <tag> (<short sha>, <date>)`, written into the copy at inline time and
  # left as "unstamped ..." in the uninlined template. Read, never computed — a fabricated
  # version is worse than an honest "unknown".
  banner="$(sed -n "s/^[[:space:]]*\\(<!--[[:space:]]*\\)\\{0,1\\}#\\{0,1\\}[[:space:]]*opinionate-source:[[:space:]]*//p" "$brief" | head -1)"
  banner="${banner%%-->*}"
  # The stamp also carries the upstream ORIGIN and a note about repo-relative citations, for
  # readers of the copied FILES (see the stamp block in scripts/inline-methodology.sh). That
  # half is not for this line: the brief is delivered banner-stripped, so nothing here can be
  # resolved against an origin anyway, and pasting the clause into a per-session message the
  # user reads would be noise in the one place opinionate speaks to them unprompted. Trim at
  # the ` — upstream ` delimiter and keep what this line is for: which revision is running.
  banner="${banner%% — upstream *}"
  banner="source: ${banner:-unknown (no opinionate-source stamp in ${brief##*/})}"
  msg="opinionate active in this session ($banner)"
  {
    printf 'Opinionate — %s — orchestration brief:\n\n' "$banner"
    printf '%s' "$content"
  } | jq -Rs --arg msg "$msg" '{systemMessage:$msg, hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
else
  printf '%s' "$content" | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
fi
exit 0
