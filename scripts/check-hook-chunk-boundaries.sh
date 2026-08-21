#!/usr/bin/env bash
# Guardrail: every <!-- CHUNK --> marker in the brief must sit ON A SECTION BOUNDARY (M4
# `principle-complete-brief` — "never demote a principle to a pointer" implies the corollary
# a reviewer has to police by hand today: never split MID-section either, because the
# SessionStart merge across chunks runs in parallel, unspecified order, so each chunk must be
# a self-contained whole section). Size (check-hook-output-limits.sh) and registration
# (check-hook-chunk-registration.sh) are already guarded; boundary PLACEMENT was, until this
# check, review-enforced only (task 88's reviewer caught a mid-section split by hand — the
# next move may not be caught the same way).
#
# Two things are checked, both derived from the delivering hook's own extraction logic
# (methodology/hooks/opinionate-main-context.sh), replayed here rather than re-derived, so this
# guard breaks exactly when the hook's splitting behaviour and the check's model of it diverge:
#
#   1. Every extracted chunk's first non-blank line — AFTER replaying the hook's own strip of a
#      leading `<!-- ... -->` comment block and leading blank lines — must be a `## ` heading.
#      A marker placed mid-section produces a chunk whose first line is body prose, not a
#      heading; a marker placed correctly (immediately before a heading) produces a chunk
#      whose stripped content starts with that heading.
#   2. No marker line may fall inside a fenced code block (``` ... ```) in the source markdown.
#      A marker there is not a section boundary at all, and the hook's own comment-strip and
#      chunk split do not understand fences — splitting inside one would emit a half-fenced,
#      malformed chunk regardless of what precedes or follows it.
#
# Requires no external tools beyond awk/sed/grep. Exit 1 on violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# CONSUMER INTERFACE (matches check-hook-chunk-registration.sh's BRIEF_FILE / METHODOLOGY_DIR
# pair — see scripts/README.md): METHODOLOGY_DIR is the tree a consumer's inlined brief lives
# under; BRIEF_FILE defaults off it so a consumer run needs only the one variable.
PLUGIN_ROOT="${METHODOLOGY_DIR:-$REPO/methodology}"
BRIEF="${BRIEF_FILE:-$PLUGIN_ROOT/OPINIONATE_MAIN_AGENT.md}"
fail=0

[ -f "$BRIEF" ] || { echo "no brief — nothing to check ($BRIEF)"; exit 0; }

markers=$(grep -c '^[[:space:]]*<!-- CHUNK -->[[:space:]]*$' "$BRIEF")
expected=$((markers + 1))
echo "brief has $markers chunk marker(s) -> $expected chunk(s) to check"

# --- check 1: no marker inside a fenced code block ------------------------------------------
# A minimal fence tracker: any line starting with ``` (optionally with a language tag) toggles
# fence state. A marker line encountered while inside a fence is flagged with its line number.
fenced_markers=$(awk '
  /^```/ { infence = !infence; next }
  /^[[:space:]]*<!-- CHUNK -->[[:space:]]*$/ { if (infence) print NR }
' "$BRIEF")
if [ -n "$fenced_markers" ]; then
  while IFS= read -r ln; do
    printf 'FAIL  marker sits inside a fenced code block (line %s)\n' "$ln"
  done <<< "$fenced_markers"
  fail=1
else
  echo "ok    no marker sits inside a fenced code block"
fi

# --- check 2: every chunk's first non-blank line (post hook-strip) is a `## ` heading --------
# Replays the hook's own pipeline exactly (methodology/hooks/opinionate-main-context.sh):
# select the segment, strip a leading `<!-- ... -->` comment block, then strip leading blanks.
# The `awk 'NF { p = 1 } p'` step already drops every leading blank line, so the first line of
# its output IS the first non-blank line — no separate blank-skip needed here.
extract_chunk() {
  local want="$1"
  awk -v want="$want" '
      BEGIN { seg = 1 }
      /^[[:space:]]*<!-- CHUNK -->[[:space:]]*$/ { seg++; next }
      want == "" { print; next }
      seg == want + 0 { print }
    ' "$BRIEF" | sed '/^<!--/,/-->/d' | awk 'NF { p = 1 } p'
}

i=1
while [ "$i" -le "$expected" ]; do
  first_line="$(extract_chunk "$i" | head -1)"
  case "$first_line" in
    "## "*)
      printf 'ok    chunk %s starts with a heading: %s\n' "$i" "$first_line" ;;
    *)
      printf 'FAIL  chunk %s does not start with a "## " heading — first line: %s\n' "$i" "${first_line:-<empty>}"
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
