#!/usr/bin/env bash
# Guardrail: every <!-- CHUNK --> marker in the brief must sit ON A SECTION BOUNDARY (M4
# `principle-complete-brief` — the corollary a reviewer has to police by hand today: never
# split MID-section, because the SessionStart merge across chunks runs in parallel,
# unspecified order, so each chunk must be a self-contained whole section). Size
# (check-hook-output-limits.sh) and registration (check-hook-chunk-registration.sh) are
# already guarded; boundary PLACEMENT was, until this check, review-enforced only (task 88's
# reviewer caught a mid-section split by hand — the next move may not be caught the same way).
#
# Two things are checked:
#
#   1. Every DELIVERED chunk's first non-blank line must be a `## ` heading. This runs the
#      REAL delivery hook (methodology/hooks/opinionate-main-context.sh) for each chunk
#      1..N, the same way check-hook-output-limits.sh runs hooks under test: SessionStart-
#      shaped stdin, brief path + chunk number as args, and read the emitted
#      `additionalContext` back out through jq. Chunk 1's output carries a two-line banner
#      ("Opinionate — ... — orchestration brief:\n\n") the hook prepends only there; that is
#      skipped before checking the first content line. Round-1 REWORK (code-reviewer,
#      task 89, `5e78c19`): an earlier version of this check reimplemented the hook's
#      awk/sed pipeline inline as `extract_chunk()` — a byte-for-byte copy that measured its
#      OWN model of the split, not what the hook actually delivers, so a change to the hook's
#      splitting logic would pass here while silently changing (or breaking) real delivery.
#      Invoking the hook closes that gap: this check now breaks exactly when the hook's
#      splitting behaviour changes, because it IS the hook's splitting behaviour.
#   2. No marker line may fall inside a fenced code block in the source markdown — fences
#      opened by ``` or ~~~, optionally indented, closed per CommonMark by the same character
#      only (see the tracker's own comment below). A marker there is not a section boundary at
#      all, and the hook's own comment-strip and chunk split do not understand fences —
#      splitting inside one would emit a half-fenced, malformed chunk regardless of what
#      precedes or follows it. This half stays a scan of the RAW FILE (not the delivered
#      output): a marker inside a fence is dropped/altered by the hook's own extraction
#      before delivery, so it can only be caught by looking at the source the hook reads,
#      never at what it produces.
#
# Requires jq (to invoke and parse the hook, matching check-hook-output-limits.sh). Exit 1 on
# violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# CONSUMER INTERFACE (matches check-hook-chunk-registration.sh's BRIEF_FILE / METHODOLOGY_DIR
# pair — see scripts/README.md): METHODOLOGY_DIR is the tree a consumer's inlined brief AND
# delivery hook live under; BRIEF_FILE defaults off it so a consumer run needs only the one
# variable. The hook path is derived the same way — methodology/hooks/... upstream,
# .claude/opinionate/hooks/... in a consumer — with no separate override, since the hook that
# delivers a brief always lives alongside it.
PLUGIN_ROOT="${METHODOLOGY_DIR:-$REPO/methodology}"
BRIEF="${BRIEF_FILE:-$PLUGIN_ROOT/OPINIONATE_MAIN_AGENT.md}"
HOOK="$PLUGIN_ROOT/hooks/opinionate-main-context.sh"
fail=0

# The brief is this guard's ONLY input (there is no "nothing to check" state the way an absent
# settings.hooks.json can legitimately mean "no hooks declared yet" for the registration guard):
# a consumer whose brief file is gone has a broken install, not an empty one, so this is a FAIL,
# never a vacuous pass.
if [ ! -f "$BRIEF" ]; then
  echo "FAIL  no brief found ($BRIEF) — this guard's only input is missing, nothing was checked"
  exit 1
fi
if [ ! -f "$HOOK" ]; then
  echo "FAIL  no delivery hook found ($HOOK) — cannot measure what the brief actually delivers"
  exit 1
fi

markers=$(grep -c '^[[:space:]]*<!-- CHUNK -->[[:space:]]*$' "$BRIEF")
expected=$((markers + 1))
echo "brief has $markers chunk marker(s) -> $expected chunk(s) to check"

# --- check 1: no marker inside a fenced code block (raw source; see header) -------------------
# Fence openers: ``` or ~~~, optionally indented (a marker can sit inside an indented example
# block same as a flush-left one), and CommonMark's open/close rule decides the rest: a fence is
# closed only by a line of the SAME character, at least as long as the opener, with nothing but
# whitespace after it — every other fence-looking line while one is open is CONTENT. The first
# version tracked a flag per fence character instead, so a lone ~~~ documented inside a backtick
# fence latched the tilde flag on with nothing to clear it, and every marker after that point in
# the file was reported as fence-internal (fixture E in the test harness pins it).
fenced_markers=$(awk '
  match($0, /^[[:space:]]*(```+|~~~+)/) {
    run = substr($0, RSTART, RLENGTH); sub(/^[[:space:]]*/, "", run)
    ch = substr(run, 1, 1); len = length(run); rest = substr($0, RSTART + RLENGTH)
    if (open == "") { open = ch; openlen = len }                       # opener (info string allowed)
    else if (ch == open && len >= openlen && rest ~ /^[[:space:]]*$/)  # closer: same char, >= long, bare
      { open = ""; openlen = 0 }
    next                                                               # otherwise: content, fence stays open
  }
  /^[[:space:]]*<!-- CHUNK -->[[:space:]]*$/ { if (open != "") print NR }
' "$BRIEF")
if [ -n "$fenced_markers" ]; then
  while IFS= read -r ln; do
    printf 'FAIL  marker sits inside a fenced code block (line %s)\n' "$ln"
  done <<< "$fenced_markers"
  fail=1
else
  echo "ok    no marker sits inside a fenced code block"
fi

# --- check 2: every DELIVERED chunk's first non-blank line is a `## ` heading -----------------
STDIN='{"source":"startup","hook_event_name":"SessionStart"}'   # main agent (no agent_id)

deliver_chunk() {  # <chunk-number> -> prints the delivered additionalContext, banner stripped
  local want="$1" out ac
  out="$(printf '%s' "$STDIN" | "$HOOK" "$BRIEF" "$want" 2>/dev/null)"
  ac="$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext // empty' 2>/dev/null)"
  if [ "$want" = "1" ]; then
    # Chunk 1 only: the hook prepends "Opinionate — <banner> — orchestration brief:\n\n"
    # ahead of the real content — two lines, stripped here so both chunks are compared on the
    # same footing (their own first CONTENT line, not the hook's added preface).
    ac="$(printf '%s' "$ac" | tail -n +3)"
  fi
  printf '%s' "$ac"
}

i=1
while [ "$i" -le "$expected" ]; do
  first_line="$(deliver_chunk "$i" | head -1)"
  case "$first_line" in
    "## "*)
      printf 'ok    chunk %s starts with a heading: %s\n' "$i" "$first_line" ;;
    *)
      printf 'FAIL  chunk %s does not start with a "## " heading — first delivered line: %s\n' "$i" "${first_line:-<empty>}"
      fail=1 ;;
  esac
  i=$((i + 1))
done

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ a chunk boundary is not a section boundary — the unordered SessionStart merge can garble it."
  echo "  Fix: move the <!-- CHUNK --> marker so it sits immediately before a \"## \" heading, and"
  echo "  outside any fenced code block."
  exit 1
fi
echo "✓ every chunk boundary in $BRIEF is a section boundary, and no marker sits in a fenced block"
