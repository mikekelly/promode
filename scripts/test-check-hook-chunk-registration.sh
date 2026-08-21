#!/usr/bin/env bash
# Test harness for check-hook-chunk-registration.sh — the guard's guard for M4's chunked brief
# (task 78 item 11; task 77's carried gap).
#
# WHY THIS EXISTS. Of all the ways the brief can break, an unregistered chunk is the quietest. Add
# a `<!-- CHUNK -->` marker without adding its registration and the tail of the brief simply stops
# being delivered — no error, no warning, and *every other guard stays green*: the cap check passes
# because each surviving chunk is individually under-cap, the gating check passes because the
# chunks that do fire are correctly gated, and the inlined-copies check passes because the files
# match. This guard is the only thing that sees it. So its own arithmetic — markers + 1, per
# matcher — is the thing worth pinning, and none of it is visible from a green line.
#
# The failure modes it must catch are all off-by-one shapes, and they differ in direction:
#   - a chunk MISSING (a marker added, its registration forgotten): the tail is dropped;
#   - a chunk EXTRA (a marker removed, its registration left): the hook is asked for a chunk that
#     does not exist and answers empty, so a delivery slot silently carries nothing;
#   - a chunk DUPLICATED: the sequence has the right length and the wrong contents, which is the
#     shape a naive count-based check would wave through;
#   - one matcher complete and another not: `resume` delivering a truncated brief where `startup`
#     delivers a whole one is a difference nobody would think to look for.
# Plus the vacuous floor: a registrations file with no brief hook at all must FAIL.
#
# Self-contained: builds fixture briefs and registrations files and points the guard at them
# through its documented consumer interface (METHODOLOGY_DIR / HOOKS_FILE / BRIEF_FILE — see
# scripts/README.md). Ends by asserting the SHIPPED fragment and brief are green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$DIR/check-hook-chunk-registration.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
OUT="$tmproot/out"
mkdir -p "$tmproot/m/hooks"
printf '#!/usr/bin/env bash\nexit 0\n' > "$tmproot/m/hooks/h.sh"; chmod +x "$tmproot/m/hooks/h.sh"

# brief_with <n-markers> — a brief split into n+1 chunks. The marker line's exact shape is what
# the guard counts, so it is written the way the real brief writes it.
brief_with() {
  local n="$1" f="$tmproot/brief-$1.md" i
  : > "$f"
  printf 'chunk 1 body\n' >> "$f"
  # A counting `while`, not `seq 1 $n`: BSD seq COUNTS DOWN when the end is below the start, so
  # `seq 1 0` emits "1 0" and the zero-marker fixture quietly grew two markers — the fixture then
  # tested the wrong arithmetic and read as a guard bug. The one case this file exists to pin is
  # exactly the one that boundary breaks.
  i=1
  while [ "$i" -le "$n" ]; do printf '<!-- CHUNK -->\nchunk %s body\n' "$((i + 1))" >> "$f"; i=$((i + 1)); done
  echo "$f"
}

# hooks_file <name> <matcher:chunks> ...  — chunks is a space-free comma list, e.g. `startup:1,2,3`.
# A matcher with an empty chunk list registers no brief hook at all.
hooks_file() {
  local name="$1"; shift
  local f="$tmproot/hooks-$name.json" groups="" spec matcher chunks entries c
  for spec in "$@"; do
    matcher="${spec%%:*}"; chunks="${spec#*:}"
    entries=""
    if [ -n "$chunks" ]; then
      for c in ${chunks//,/ }; do
        [ -n "$entries" ] && entries="$entries,"
        entries="$entries{\"type\":\"command\",\"command\":\"bash\",\"args\":[\".claude/opinionate/hooks/h.sh\", \".claude/opinionate/OPINIONATE_MAIN_AGENT.md\", \"$c\"]}"
      done
    fi
    [ -n "$groups" ] && groups="$groups,"
    groups="$groups{\"matcher\":\"$matcher\",\"hooks\":[$entries]}"
  done
  cat > "$f" <<JSON
{"hooks":{"SessionStart":[$groups]}}
JSON
  echo "$f"
}

run_guard() { METHODOLOGY_DIR="$tmproot/m" HOOKS_FILE="$1" BRIEF_FILE="$2" "$CHECK" >"$OUT" 2>&1; }

expect_pass() {  # <label> <hooks-file> <brief-file>
  local label="$1"
  if run_guard "$2" "$3"; then printf 'ok    passed: %s\n' "$label"
  else printf 'FAIL  expected to pass: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1; fi
}
expect_fail() {  # <label> <hooks-file> <brief-file> <expected-diagnostic-substring>
  local label="$1" want="$4"
  if run_guard "$2" "$3"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1
  elif ! grep -qF -- "$want" "$OUT"; then
    printf 'FAIL  flagged, but not for the stated reason (no "%s"): %s\n' "$want" "$label"
    sed 's/^/        | /' "$OUT"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

B3="$(brief_with 2)"   # 2 markers -> chunks 1..3
B1="$(brief_with 0)"   # no markers -> chunk 1 only

# --- the baselines. A checker that fails everything dies here, and the 0-marker case is what
# pins the `markers + 1` arithmetic rather than just `markers`. ---------------------------------
expect_pass "two markers, chunks 1..3 registered in the one matcher" \
  "$(hooks_file ok startup:1,2,3)" "$B3"
expect_pass "no markers at all — one chunk, registered once (markers + 1, not markers)" \
  "$(hooks_file single startup:1)" "$B1"
expect_pass "two matchers, each registering the full sequence" \
  "$(hooks_file twomatch startup:1,2,3 resume:1,2,3)" "$B3"

# --- the off-by-one shapes, in both directions --------------------------------------------------
expect_fail "the last chunk's registration missing (the brief's tail is silently dropped)" \
  "$(hooks_file short startup:1,2)" "$B3" "expected: [1 2 3]"
expect_fail "a registration for a chunk the brief no longer has (a marker removed, its slot left)" \
  "$(hooks_file long startup:1,2,3,4)" "$B3" "expected: [1 2 3]"
expect_fail "a duplicated chunk — right length, wrong sequence" \
  "$(hooks_file dupe startup:1,2,2)" "$B3" "expected: [1 2 3]"

# --- per matcher, not per file: a truncated `resume` beside a whole `startup` ---------------------
# The count is right in aggregate and one entry point delivers a truncated brief. Nothing outside
# this guard would ever surface it.
expect_fail "one matcher complete, another missing a chunk" \
  "$(hooks_file skew startup:1,2,3 resume:1,2)" "$B3" "expected: [1 2 3]"
# ...and the same skew the other way round. The pair is the point: a loop that checked only the
# FIRST matcher and a loop that checked only the LAST both pass one of these two fixtures, so
# either one alone leaves the "every matcher, separately" claim resting on which order the
# matchers happened to come out of jq.
expect_fail "the skew reversed — the FIRST matcher short, the second complete" \
  "$(hooks_file skew-rev startup:1,2 resume:1,2,3)" "$B3" "expected: [1 2 3]"

# --- the vacuous floor ----------------------------------------------------------------------------
expect_fail "a registrations file declaring no brief-delivery hook at all" \
  "$(hooks_file none startup:)" "$B3" "no brief-delivery hooks"

# --- the shipped fragment and brief ---------------------------------------------------------------
if "$CHECK" >"$OUT" 2>&1; then
  printf 'ok    the shipped brief is registered chunk-for-chunk in every matcher\n'
else
  printf 'FAIL  the shipped settings fragment does not pass its own guard\n'; sed 's/^/        | /' "$OUT"; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-hook-chunk-registration.sh does not assert what it claims to assert"
  exit 1
fi
echo "✓ check-hook-chunk-registration.sh counts markers + 1, checks every matcher separately,"
echo "  catches a missing, extra or duplicated chunk, and refuses to pass vacuously"
