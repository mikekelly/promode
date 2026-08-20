#!/usr/bin/env bash
# Test harness for claude-code/lib/cc.sh — the per-harness half of the guard's guard.
#
# WHY THIS FILE EXISTS. `scripts/probes/test-probe-lib.sh` covers the harness-AGNOSTIC libs,
# so everything that knows what a `claude` flag means was uncovered — and that is where this
# suite's two worst bugs lived. Both were found by hand, in a rework, after they had already
# produced wrong numbers in a committed findings record:
#
#   * the hook recorder appended `<tag> <payload>` lines to one shared log, and hooks fire
#     concurrently: two SessionStart matchers firing together produced the interleaved line
#     `SessionStartWild SessionStart {…}` plus four orphan fragments, in the probe whose
#     entire job is counting which events fired;
#   * `claude -p` silently ignores a settings file that fails validation, so a probe built
#     with a broken jq expression ran with NO hooks and reported that SessionStart never
#     fired at all.
#
# Neither produced a false pass — the verdict machinery caught both as `inconclusive` — but
# both cost a wrong record and a re-run, and neither would be noticed if reintroduced. Every
# assertion here runs offline: no CLI, no API calls, no money.
#
# CONVENTION FOR SIBLING SUITES: each `<harness>/lib/*.sh` gets a `<harness>/test-*-lib.sh`
# beside it, wired into scripts/check-hooks.sh. Copy this file's shape.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
CC="$DIR/lib/cc.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
expect_eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (expected '$2', got '$3')"; fi; }

# shellcheck source=lib/probe.sh
PROBE_ID=cctest PROBE_WORKDIR="$tmproot/w" . "$LIB"
# shellcheck source=claude-code/lib/cc.sh
. "$CC"

# ---------------------------------------------------------------- counting helpers
#
# `grep -c . f || echo 0` prints "0\n0" — grep both prints its count AND exits 1 on no match.
# A two-line "count" then poisons every arithmetic comparison downstream, which is how a
# probe ends up branching on `[ "0
# 0" -gt 0 ]`. The helpers exist to make that unrepresentable.

empty="$tmproot/empty.jsonl"; : > "$empty"
three="$tmproot/three.jsonl"
printf '{"a":1}\n{"a":2,"agent_id":"x"}\n{"a":3}\n' > "$three"

expect_eq "count_lines: counts non-empty lines" "3" "$(cc_count_lines "$three")"
expect_eq "count_lines: empty file is a single 0" "0" "$(cc_count_lines "$empty")"
expect_eq "count_lines: missing file is a single 0" "0" "$(cc_count_lines "$tmproot/nope.jsonl")"
expect_eq "count_matching: selects records" "1" "$(cc_count_matching "$three" 'select(.agent_id != null) | .agent_id')"
expect_eq "count_matching: no match is a single 0" "0" "$(cc_count_matching "$three" 'select(.nothing != null) | .nothing')"
expect_eq "count_matching: missing file is a single 0" "0" "$(cc_count_matching "$tmproot/nope.jsonl" '.a')"

# ---------------------------------------------------------------- hook payload recording
#
# The race fix is "one file per hook invocation". These assertions pin the property that fix
# bought — several payloads under the SAME tag must be readable as several whole records —
# because a regression to a shared append log would still "work" in a single-hook probe and
# only corrupt the multi-hook ones.

proj="$tmproot/proj"; mkdir -p "$proj"
cc_hook_recorder "$proj"

# Simulate three concurrent firings of one event plus one of another.
export CC_HOOK_DIR="$proj/hook-events.d"
printf '{"hook_event_name":"SessionStart","source":"startup"}' | "$proj/record-hook.sh" SessionStart
printf '{"hook_event_name":"SessionStart","source":"resume"}'  | "$proj/record-hook.sh" SessionStart
printf '{"hook_event_name":"SessionStart","source":"clear"}'   | "$proj/record-hook.sh" SessionStart
printf '{"hook_event_name":"SubagentStop","agent_id":"a1"}'    | "$proj/record-hook.sh" SubagentStop

expect_eq "payloads: every same-tag firing is recorded whole" \
  "3" "$(cc_hook_payloads "$proj" SessionStart | grep -c .)"
expect_eq "payloads: each is valid JSON on its own line" \
  "clear resume startup" "$(cc_hook_payloads "$proj" SessionStart | jq -r '.source' | sort | paste -sd' ' -)"
expect_eq "payloads: tags do not bleed into each other" \
  "1" "$(cc_hook_payloads "$proj" SubagentStop | grep -c .)"
expect_eq "payloads: unknown tag yields nothing" \
  "0" "$(cc_hook_payloads "$proj" NeverFired | grep -c .)"

# A truncated payload must DROP OUT rather than corrupt the count of good ones — the whole
# point of re-serialising through jq.
printf '{"hook_event_name":"Session' > "$proj/hook-events.d/SessionStart.truncated.json"
expect_eq "payloads: a truncated payload is dropped, not merged" \
  "3" "$(cc_hook_payloads "$proj" SessionStart | grep -c .)"

# No recorder directory at all is an error, not an empty success: a probe must be able to
# tell "the hook never fired" from "this project was never set up to record".
if cc_hook_payloads "$tmproot/unset-project" SessionStart >/dev/null 2>&1; then
  bad "payloads: missing recorder dir should fail, not return empty"
else
  ok "payloads: missing recorder dir fails loudly"
fi

# ---------------------------------------------------------------- settings validation
#
# `claude -p` silently ignores a settings file that fails validation, so an invalid settings
# JSON does not produce an error — it produces a run with no hooks and a probe that reports
# the harness never fired an event. cc_settings must refuse to build that run.

settings_result() { # <json> -> the emitted verdict, or "" if nothing was emitted
  local rf="$tmproot/settings-result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=cctest PROBE_WORKDIR="$tmproot/w" \
    bash -c ". '$LIB'; . '$CC'; cc_settings '$proj' \"\$1\" >/dev/null" _ "$1" ) >/dev/null 2>&1
  jq -r '.verdict // ""' "$rf" 2>/dev/null
}

expect_eq "settings: invalid JSON aborts as inconclusive" \
  "inconclusive" "$(settings_result 'not json at all')"
expect_eq "settings: empty JSON aborts as inconclusive" \
  "inconclusive" "$(settings_result '')"
expect_eq "settings: valid JSON does not abort" \
  "" "$(settings_result '{"hooks":{}}')"

path="$(cc_settings "$proj" '{"hooks":{}}')"
if [ -f "$path" ] && jq -e . "$path" >/dev/null 2>&1; then
  ok "settings: valid JSON is written and readable"
else
  bad "settings: valid JSON was not written"
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ claude-code lib self-test failed — probe evidence cannot be trusted."
  exit 1
fi
echo "✓ claude-code lib records evidence whole and refuses to build a hookless run"
