#!/usr/bin/env bash
# Test harness for the ONE thing inline-methodology.sh does that is not a file copy: merging
# `methodology/hooks/settings.hooks.json` into a consumer's `.claude/settings.json`.
#
# WHY IT NEEDS ITS OWN TEST. Every other inlined artifact is a byte-for-byte copy, so
# check-inlined-copies.sh can verify it by comparison. The settings file is *merged*: the
# fragment's hook registrations have to land in a file that already exists and belongs to the
# project, without trampling what the project put there. Three ways that goes wrong, all
# silent:
#   - the merge clobbers the consumer's own keys (permissions, model pins, memory settings) —
#     the install quietly breaks a repo it was supposed to join;
#   - the merge clobbers the consumer's own HOOK EVENTS — same, but worse, because a hook
#     that stops firing announces nothing;
#   - the retired plugin form's `enabledPlugins` entry survives — M6's stale-artifact rule,
#     and on a repo that still had a plugin it would double-inject the brief.
# None of these is visible to a byte comparison, and none produces an error.
#
# It drives the REAL script through METHODOLOGY_DIR / CLAUDE_DIR rather than re-implementing
# the jq expression: a test that re-implemented the merge would agree with itself forever.
#
# NEGATIVE CONTROL at the end: the assertions are re-run against a deliberately WRONG merged
# file, and must fail. Without that, a test whose jq lookups all silently returned null would
# report every property satisfied while checking nothing — the same blind-pass failure this
# repo's other guard's-guards exist to catch.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INLINER="$DIR/inline-methodology.sh"

fail=0; pass=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()  { pass=$((pass + 1)); printf 'ok    %s\n' "$1"; }
bad() { fail=1; printf 'FAIL  %s\n' "$1"; }
chk() { # <label> <expected> <actual>
  if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 — expected [$2], got [$3]"; fi
}

# --- a minimal but structurally real template tree -------------------------
M="$tmproot/methodology"; C="$tmproot/.claude"
mkdir -p "$M/hooks" "$M/docs" "$M/agents" "$M/commands" "$M/scripts" "$C"
printf '<!--\n  opinionate-source: unstamped (template)\n-->\nBODY\n' > "$M/OPINIONATE_MAIN_AGENT.md"
printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho hi\n' > "$M/hooks/h.sh"
printf '<!-- opinionate-source: unstamped (template) -->\n# Doc\n' > "$M/docs/d.md"
printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho walk\n' > "$M/scripts/inspect-agent.sh"
printf -- '---\nname: a\n---\n<!-- opinionate-source: unstamped (template) -->\nDEF\n' > "$M/agents/a.md"
printf -- '---\ndescription: c\n---\n<!-- opinionate-source: unstamped (template) -->\nCMD\n' > "$M/commands/c.md"
cat > "$M/hooks/settings.hooks.json" <<'JSON'
{
  "hooks": {
    "SessionStart": [
      { "matcher": "startup", "hooks": [
        { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/h.sh", "1"] },
        { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/h.sh", "2"] }
      ] }
    ],
    "Stop": [
      { "matcher": "", "hooks": [ { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/ctx.sh"] } ] }
    ]
  }
}
JSON

# --- a consumer settings.json that already has a life of its own -----------
# Including a hook event opinionate does NOT declare, and a retired plugin entry to remove.
cat > "$C/settings.json" <<'JSON'
{
  "enabledPlugins": { "opinionate@opinionate": true },
  "worktree": { "baseRef": "head" },
  "permissions": { "allow": ["Bash(ls:*)"] },
  "hooks": {
    "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash", "args": ["./mine.sh"] } ] } ],
    "SessionStart": [ { "matcher": "startup", "hooks": [ { "type": "command", "command": "bash", "args": ["./stale.sh"] } ] } ]
  }
}
JSON

METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" >/dev/null 2>&1
rc=$?
chk "the inliner completes on a tree of mixed executable and non-executable templates" 0 "$rc"

S="$C/settings.json"; F="$M/hooks/settings.hooks.json"
jq -e . "$S" >/dev/null 2>&1 && ok "merged settings.json is valid JSON" || bad "merged settings.json is not valid JSON"

# 1. the fragment's events land verbatim (the stale SessionStart entry is REPLACED, not appended)
for evt in SessionStart Stop; do
  if jq -e --arg e "$evt" --slurpfile f "$F" '.hooks[$e] == $f[0].hooks[$e]' "$S" >/dev/null 2>&1; then
    ok "hooks.$evt equals the fragment verbatim"
  else
    bad "hooks.$evt does not equal the fragment"
  fi
done
chk "the consumer's stale SessionStart entry was replaced, not appended" \
  "1" "$(jq '.hooks.SessionStart | length' "$S")"
chk "both registered chunks survive the merge" \
  "2" "$(jq '.hooks.SessionStart[0].hooks | length' "$S")"

# 2. the consumer's own hook event is untouched
chk "the consumer's own PreToolUse hook survives" \
  "./mine.sh" "$(jq -r '.hooks.PreToolUse[0].hooks[0].args[0]' "$S")"

# 3. the consumer's own non-hook keys are untouched
chk "the consumer's own permissions key survives" "Bash(ls:*)" "$(jq -r '.permissions.allow[0]' "$S")"
chk "the consumer's own worktree key survives"    "head"       "$(jq -r '.worktree.baseRef' "$S")"

# 4. the retired plugin form's entry is dropped (M6)
chk "enabledPlugins is removed" "false" "$(jq 'has("enabledPlugins")' "$S")"

# 5. idempotence: running twice changes nothing (the install is desired-state, and re-running
#    it IS the audit — a merge that accumulated entries would grow the file every reconcile)
before="$(jq -S . "$S")"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" >/dev/null 2>&1
chk "re-running the inliner leaves settings.json byte-identical" "$before" "$(jq -S . "$S")"

# --- NEGATIVE CONTROL: the same assertions against a deliberately wrong file must FAIL ---
W="$tmproot/wrong.json"
jq 'del(.hooks.SessionStart[0].hooks[1]) | . + {enabledPlugins:{x:true}} | del(.permissions)' "$S" > "$W"
neg=0
jq -e --slurpfile f "$F" '.hooks.SessionStart == $f[0].hooks.SessionStart' "$W" >/dev/null 2>&1 || neg=$((neg + 1))
[ "$(jq 'has("enabledPlugins")' "$W")" = "true" ] && neg=$((neg + 1))
[ "$(jq -r '.permissions.allow[0]' "$W")" = "null" ] && neg=$((neg + 1))
if [ "$neg" -eq 3 ]; then
  ok "negative control: all three assertions detect a deliberately broken merge"
else
  bad "negative control: only $neg of 3 assertions reacted to a broken merge — they are not measuring what they claim"
fi

echo
if [ "$fail" -ne 0 ]; then echo "✗ inline-methodology.sh merge tests FAILED"; exit 1; fi
echo "✓ all $pass settings-merge tests pass"
