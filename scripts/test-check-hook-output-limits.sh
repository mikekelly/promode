#!/usr/bin/env bash
# Test harness for check-hook-output-limits.sh — the guard's guard for the 10,000-character
# hook-output cap (task 76's reviewer; the gap it names).
#
# WHY THIS EXISTS. That guard is the only thing standing between the shipped brief and Claude
# Code silently replacing an over-cap chunk with a preview + file path — the failure M4 exists to
# prevent, and one nothing in a session announces. Its own correctness rests on two things that
# are invisible from a green line:
#
#   1. THE UNIT. The cap counts CHARACTERS (Unicode codepoints), settled live by probe 25
#      (register row `cc-hook-output-10k-truncation`). Opinionate's brief is prose full of em
#      dashes — three bytes each — so chunk 1 sits at ~9.9k characters and just over 10k BYTES:
#      a guard that counted bytes would be red on a payload the harness delivers whole, and one
#      that counted bytes only under some locales would be red on a machine and green in CI.
#      That is not hypothetical — the plain-stdout branch used `wc -m`, which counts characters
#      under a UTF-8 locale and BYTES under `LC_ALL=C`. So every counting assertion here runs
#      TWICE, once in each locale, and a fixture at 9,900 characters / 29,700 bytes is what tells
#      the two readings apart.
#   2. THE TWO BRANCHES. A hook may answer with JSON (`additionalContext` / `systemMessage`) or
#      with plain stdout, and they are counted by different code paths. A test that exercised one
#      would leave the other free to regress.
#
# It also pins the non-empty rule (a brief-delivery hook that emits nothing has silently dropped
# the brief, which the cap check alone would call a pass) and the vacuous-pass floor (a hooks file
# declaring no command hooks must FAIL rather than print "✓ all 0 hook output(s)").
#
# Self-contained: builds fixture hook scripts and a fixture registrations file, and points the
# guard at them through its documented consumer interface (METHODOLOGY_DIR / HOOKS_FILE — see
# scripts/README.md). Ends by asserting the SHIPPED fragment is green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-hook-output-limits.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
OUT="$tmproot/out"

# --- fixture emitters ---------------------------------------------------------------------
# Each takes a payload file and answers in one of the two shapes the guard must count.
mkdir -p "$tmproot/m/hooks"
cat > "$tmproot/m/hooks/emit-json.sh" <<'SH'
#!/usr/bin/env bash
# Answers the JSON shape: the payload lands in hookSpecificOutput.additionalContext.
payload="$(cat "$1")"
jq -nc --arg c "$payload" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
SH
cat > "$tmproot/m/hooks/emit-stdout.sh" <<'SH'
#!/usr/bin/env bash
# Answers the plain-stdout shape: not JSON at all, counted by the other branch.
cat "$1"
SH
cat > "$tmproot/m/hooks/emit-nothing.sh" <<'SH'
#!/usr/bin/env bash
exit 0
SH
chmod +x "$tmproot/m/hooks"/*.sh

# --- fixture payloads ---------------------------------------------------------------------
# ASCII: characters == bytes, so these say nothing about the unit — they pin the threshold.
python3 - "$tmproot" <<'PY'
import sys, os
root = sys.argv[1]
d = os.path.join(root, "payloads"); os.makedirs(d, exist_ok=True)
def w(name, text):
    with open(os.path.join(d, name), "w", encoding="utf-8") as f: f.write(text)
w("under.txt", "a" * 9000)
w("over.txt", "a" * 10001)
# THE UNIT FIXTURE: 9,900 em dashes = 9,900 characters, 29,700 bytes. Under the cap on the
# measured reading; three times over it on the byte reading. Nothing else in this file can tell
# a character-counting guard from a byte-counting one.
w("multibyte-near-cap.txt", "—" * 9900)
# ...and its over-cap twin, so "fails on multibyte" cannot be mistaken for "never passes".
w("multibyte-over.txt", "—" * 10001)
w("empty.txt", "")
PY

# hooks_file <name> <script> <payload> [brief]  — a registrations JSON declaring ONE command hook.
# The args use the consumer-facing `.claude/opinionate/...` prefix the guard rewrites onto
# METHODOLOGY_DIR, so the fixture exercises that path rather than side-stepping it. A fourth
# argument names the brief file, which is how the guard recognises a BRIEF-DELIVERY hook.
hooks_file() {
  local name="$1" script="$2" payload="$3" brief="${4:-}"
  local f="$tmproot/hooks-$name.json" args
  if [ -n "$brief" ]; then
    args="[\".claude/opinionate/hooks/$script\", \"$tmproot/payloads/$payload\", \".claude/opinionate/OPINIONATE_MAIN_AGENT.md\"]"
  else
    args="[\".claude/opinionate/hooks/$script\", \"$tmproot/payloads/$payload\"]"
  fi
  cat > "$f" <<JSON
{"hooks":{"SessionStart":[{"matcher":"startup","hooks":[
  {"type":"command","command":"bash","args":$args}
]}]}}
JSON
  echo "$f"
}

run_guard() {  # <hooks-file> <locale>
  LC_ALL="$2" LANG="$2" METHODOLOGY_DIR="$tmproot/m" HOOKS_FILE="$1" "$CHECK" >"$OUT" 2>&1
}

# Every counting assertion runs in BOTH locales: the difference between them is exactly where the
# unit bug lived, and a single-locale test cannot see it.
expect_pass_both() {  # <label> <hooks-file>
  local label="$1" hf="$2" loc
  for loc in en_US.UTF-8 C; do
    if run_guard "$hf" "$loc"; then printf 'ok    LC_ALL=%-12s passed: %s\n' "$loc" "$label"
    else printf 'FAIL  LC_ALL=%-12s expected to pass: %s\n' "$loc" "$label"; sed 's/^/        | /' "$OUT"; fail=1; fi
  done
}
expect_fail_both() {  # <label> <hooks-file> <expected-diagnostic-substring>
  local label="$1" hf="$2" want="$3" loc
  for loc in en_US.UTF-8 C; do
    if run_guard "$hf" "$loc"; then
      printf 'FAIL  LC_ALL=%-12s expected breakage to be flagged: %s\n' "$loc" "$label"; fail=1
    elif ! grep -qF -- "$want" "$OUT"; then
      printf 'FAIL  LC_ALL=%-12s flagged, but not for the stated reason (no "%s"): %s\n' "$loc" "$want" "$label"
      sed 's/^/        | /' "$OUT"; fail=1
    else
      printf 'ok    LC_ALL=%-12s flagged: %s\n' "$loc" "$label"
    fi
  done
}

# --- the JSON branch (additionalContext) ---------------------------------------------------
expect_pass_both "json: 9,000 ASCII characters, under the cap" "$(hooks_file json-under emit-json.sh under.txt)"
expect_fail_both "json: 10,001 characters, over the cap" "$(hooks_file json-over emit-json.sh over.txt)" "(> 10000)"

# THE UNIT ASSERTION. 9,900 characters / 29,700 bytes: passes on the measured reading, fails on
# the byte reading. Probe 25 settled which one the harness uses; this is where the guard says so.
expect_pass_both "json: 9,900 em dashes (9,900 chars / 29,700 bytes) is UNDER the cap" \
  "$(hooks_file json-multibyte emit-json.sh multibyte-near-cap.txt)"
expect_fail_both "json: 10,001 em dashes is over the cap on the measured reading too" \
  "$(hooks_file json-multibyte-over emit-json.sh multibyte-over.txt)" "(> 10000)"

# --- the plain-stdout branch ---------------------------------------------------------------
# This is the branch that used `wc -m` — characters under UTF-8, BYTES under LC_ALL=C — so the
# same payload was under-cap on one machine and over-cap on another. Both locales, both fixtures.
expect_pass_both "stdout: 9,000 ASCII characters, under the cap" "$(hooks_file out-under emit-stdout.sh under.txt)"
expect_fail_both "stdout: 10,001 characters, over the cap" "$(hooks_file out-over emit-stdout.sh over.txt)" "(> 10000)"
expect_pass_both "stdout: 9,900 em dashes (9,900 chars / 29,700 bytes) is UNDER the cap" \
  "$(hooks_file out-multibyte emit-stdout.sh multibyte-near-cap.txt)"

# --- the non-empty rule, and its scope ------------------------------------------------------
# A brief-delivery hook emitting nothing has silently dropped the brief (missing file, chunk arg
# out of range): under the cap, and a failure. A hook that does not deliver the brief is
# legitimately silent on a synthetic payload, and must not be failed for it.
expect_fail_both "a brief-delivery hook that emits nothing" \
  "$(hooks_file brief-empty emit-nothing.sh empty.txt brief)" "empty brief output"
expect_pass_both "a non-brief hook that emits nothing is legitimately silent" \
  "$(hooks_file quiet emit-nothing.sh empty.txt)"

# --- the vacuous-pass floor ------------------------------------------------------------------
# A registrations file that declares no command hooks must FAIL: "✓ all 0 hook output(s) within
# the cap" is a green line for a project where nothing delivers the brief at all, and it is
# indistinguishable from a real one.
printf '{"hooks":{"SessionStart":[]}}\n' > "$tmproot/hooks-none.json"
expect_fail_both "a registrations file declaring no command hooks" "$tmproot/hooks-none.json" \
  "declares no command hooks"

# --- the shipped fragment --------------------------------------------------------------------
# Defaults, no overrides: the real brief, the real registrations, the real cap.
if "$CHECK" >"$OUT" 2>&1; then
  printf 'ok    the shipped settings fragment and brief are within the cap\n'
else
  printf 'FAIL  the shipped settings fragment does not pass its own guard\n'; sed 's/^/        | /' "$OUT"; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-hook-output-limits.sh does not measure what it claims to measure"
  exit 1
fi
echo "✓ check-hook-output-limits.sh counts characters on both branches in both locales,"
echo "  enforces the non-empty brief rule, and refuses to pass vacuously"
