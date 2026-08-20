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

# The config-dir assertions below distinguish "set to the empty string" from "not set at
# all", so an ambient value inherited from whatever shell runs the check suite would make
# them measure the environment rather than the lib.
unset CLAUDE_CONFIG_DIR CLAUDE_SECURESTORAGE_CONFIG_DIR

ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
expect_eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (expected '$2', got '$3')"; fi; }

# Plain assignments, not a prefix on the `.` command: outside POSIX mode bash discards
# assignments that prefix a special builtin once it returns, so the prefixed form left
# PROBE_WORKDIR unset in this scope and the config-dir assertions below need it.
PROBE_ID=cctest
PROBE_WORKDIR="$tmproot/w"
# shellcheck source=lib/probe.sh
. "$LIB"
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

# ---------------------------------------------------------------- config-dir isolation
#
# Probes that make the CLI register a marketplace or install a plugin cause it to WRITE its
# own global state. Left alone that state is the user's real ~/.claude/plugins — a probe
# would silently install things into the machine it is measuring, which rule 8 forbids and
# which no verdict helper would ever notice. `cc_isolated` is the one place that redirects
# it, so it is the one place worth pinning:
#
#   * CLAUDE_CONFIG_DIR must reach the child, or the writes land in the real config;
#   * CLAUDE_SECURESTORAGE_CONFIG_DIR must be present AND EMPTY, never merely unset. The
#     CLI salts its macOS Keychain service name with a hash of the config dir UNLESS that
#     variable is set, so a redirected config dir alone renames the credential entry and
#     every probe fails to authenticate. Set-to-empty restores the default name. "Set to
#     empty" and "unset" are one character apart in the source and produce completely
#     different runs, so both are asserted by value;
#   * a config dir outside $PROBE_WORKDIR must abort rather than run.

envdump="$tmproot/envdump.sh"
cat > "$envdump" <<'SH'
#!/usr/bin/env bash
printf 'CFG=[%s] SEC=[%s] CWD=%s\n' \
  "${CLAUDE_CONFIG_DIR-<unset>}" "${CLAUDE_SECURESTORAGE_CONFIG_DIR-<unset>}" "$(pwd -P)"
SH
chmod +x "$envdump"

isoproj="$PROBE_WORKDIR/isoproj"; mkdir -p "$isoproj"
isocfg="$(cc_config_dir isotest)"
isoproj_real="$(cd "$isoproj" && pwd -P)"

inside_workdir() { case "$1" in "$PROBE_WORKDIR"/*) printf 'yes' ;; *) printf 'no' ;; esac; }
expect_eq "config_dir: lives inside the probe workdir" "yes" "$(inside_workdir "$isocfg")"

expect_eq "isolated: redirects the config dir and blanks the securestorage salt" \
  "CFG=[$isocfg] SEC=[] CWD=$isoproj_real" \
  "$(CC_CONFIG_DIR="$isocfg" cc_isolated "$isoproj" "$envdump")"

expect_eq "isolated: touches neither variable when no config dir was requested" \
  "CFG=[<unset>] SEC=[<unset>] CWD=$isoproj_real" \
  "$(cc_isolated "$isoproj" "$envdump")"

# The escape guard. A probe pointed at the real config dir must produce an honest
# `inconclusive` and run nothing at all — not a run that quietly mutates the user's machine.
escape_result() { # <config-dir> -> "<verdict> ran=<yes|no>"
  local rf="$tmproot/escape-result.$RANDOM.json" out="$tmproot/escape-out.$RANDOM.txt"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=cctest PROBE_WORKDIR="$PROBE_WORKDIR" \
    CC_CONFIG_DIR="$1" bash -c ". '$LIB'; . '$CC'; cc_isolated '$isoproj' '$envdump'" ) > "$out" 2>/dev/null
  printf '%s ran=%s' "$(jq -r '.verdict // ""' "$rf" 2>/dev/null)" \
    "$(if [ -s "$out" ]; then echo yes; else echo no; fi)"
}

expect_eq "isolated: a config dir outside the workdir aborts without running the CLI" \
  "inconclusive ran=no" "$(escape_result "$tmproot/elsewhere")"
expect_eq "isolated: HOME/.claude is refused like any other outside path" \
  "inconclusive ran=no" "$(escape_result "$HOME/.claude")"
# Set-but-empty is the dangerous middle case: a probe that meant to isolate and mis-assigned
# the variable would otherwise run with the REAL config and no complaint, which is the exact
# outcome the guard exists to prevent. Refuse it rather than reading it as "no redirect".
expect_eq "isolated: an empty-but-set config dir is refused, never read as 'no redirect'" \
  "inconclusive ran=no" "$(escape_result "")"

# cc_config_dir builds the path itself, so the only way out of the workdir is through the
# name it is handed.
namecheck() { # <name> -> the emitted verdict, or "" if none
  local rf="$tmproot/name-result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=cctest PROBE_WORKDIR="$PROBE_WORKDIR" \
    bash -c ". '$LIB'; . '$CC'; cc_config_dir \"\$1\"" _ "$1" ) >/dev/null 2>&1
  jq -r '.verdict // ""' "$rf" 2>/dev/null
}
expect_eq "config_dir: refuses a name that climbs out of the workdir" \
  "inconclusive" "$(namecheck "../escaped")"
expect_eq "config_dir: refuses a nested path" "inconclusive" "$(namecheck "a/b")"
expect_eq "config_dir: accepts a plain name" "" "$(namecheck "fine")"
[ -d "$PROBE_WORKDIR/../escaped" ] && bad "config_dir: created the escaping directory before refusing it" \
  || ok "config_dir: refuses before creating anything"

# ---------------------------------------------------------------- trust record
#
# `hasTrustDialogAccepted` is what gates a project's own settings from registering
# marketplaces, so a probe that measures settings-driven enablement has to be able to set
# it. Writing it into the REAL .claude.json would mark a directory trusted behind the
# user's back, so the same scratch guard applies — and the write must merge rather than
# replace, or it would clobber the account/session state the CLI keeps in that file.

trustcfg="$isocfg"
printf '{"userID":"keep-me","projects":{"/other":{"hasTrustDialogAccepted":true}}}' \
  > "$trustcfg/.claude.json"
cc_trust_project "$trustcfg" "$isoproj" >/dev/null

expect_eq "trust: marks the project trusted under its resolved path" \
  "true" "$(jq -r --arg p "$isoproj_real" '.projects[$p].hasTrustDialogAccepted' "$trustcfg/.claude.json")"
expect_eq "trust: preserves unrelated keys" \
  "keep-me" "$(jq -r '.userID' "$trustcfg/.claude.json")"
expect_eq "trust: preserves other projects" \
  "true" "$(jq -r '.projects["/other"].hasTrustDialogAccepted' "$trustcfg/.claude.json")"

trust_escape() { # <config-dir> -> the emitted verdict
  local rf="$tmproot/trust-result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=cctest PROBE_WORKDIR="$PROBE_WORKDIR" \
    bash -c ". '$LIB'; . '$CC'; cc_trust_project '$1' '$isoproj'" ) >/dev/null 2>&1
  jq -r '.verdict // ""' "$rf" 2>/dev/null
}
expect_eq "trust: refuses a config dir outside the workdir" \
  "inconclusive" "$(trust_escape "$tmproot/elsewhere")"
# A path that does not exist is refused by accident (it cannot be resolved). The case that
# matters is a real directory that simply is not ours — the shape a genuine mistake takes.
mkdir -p "$tmproot/real-but-foreign"
expect_eq "trust: refuses an existing directory outside the workdir" \
  "inconclusive" "$(trust_escape "$tmproot/real-but-foreign")"
expect_eq "trust: leaves a foreign config dir untouched" \
  "no" "$(if [ -e "$tmproot/real-but-foreign/.claude.json" ]; then echo yes; else echo no; fi)"

# ---------------------------------------------------------------- abort placement
#
# `probe_abort` ends the probe with `exit`. Inside `$(...)` that exit ends only the command
# substitution's subshell, so the probe carries on past a refusal it never saw — and for the
# isolation helpers the refusal being ignored is precisely the case where the CLI would go on
# to write the user's real config. So the three helpers that can refuse an isolation breach
# must be invoked as plain commands, with their output captured by redirection rather than by
# substitution.
#
# KNOWN EXCLUSION, not an oversight: `cc_settings` also aborts and IS called in substitution
# form throughout probes 01-18 (`--settings "$(cc_settings …)"`). That predates this guard and
# degrades safely — a hookless run records no evidence, and the usable-evidence gate reports
# `inconclusive` either way — so it costs a misleading `observed` line, never a false pass.
# Widening the guard to cover it means reworking eighteen call sites; it is flagged, not
# quietly folded in here.
# IT MUST SEE THROUGH WRAPPERS. The first version of this guard matched only a direct
# `$(cc_run …)` and passed probe 19 clean while probe 19 was doing exactly the forbidden
# thing one level down — `a="$(stage untrusted)"`, where `stage` called cc_run. A guard that
# only catches the obvious spelling of a bug is worse than none, because it is quoted as
# evidence the bug is absent. So the helper set is closed transitively over the functions a
# probe defines, and the fixture below is the real pre-fix shape.
substitution_violation() { # <probe-file> -> "" when clean, else the offending line numbers
  local f="$1" carriers="cc_isolated cc_run cc_cli cc_trust_project" added=1 fn body
  # Close over locally-defined wrappers: any function whose body reaches a carrier is one.
  while [ "$added" -eq 1 ]; do
    added=0
    for fn in $(grep -oE '^[a-zA-Z_][a-zA-Z0-9_]*\(\)' "$f" | tr -d '()'); do
      case " $carriers " in *" $fn "*) continue ;; esac
      # From the definition line to the first line that is just `}` — the style this suite
      # writes. A one-liner closes on its own line and MUST stop there: letting it run to EOF
      # swept the whole rest of the probe into its "body" and made every trailing helper call
      # look like the one-liner's, which classified `line() { cat …; }` as a carrier.
      body="$(awk -v want="$fn" '
        $0 ~ "^" want "\\(\\)" { print; if ($0 ~ /\}[[:space:]]*$/) exit; inside = 1; next }
        inside { print; if ($0 ~ /^\}[[:space:]]*$/) exit }
      ' "$f")"
      for c in $carriers; do
        if printf '%s' "$body" | grep -qE "(^|[^[:alnum:]_])$c([[:space:]]|\$)"; then
          carriers="$carriers $fn"; added=1; break
        fi
      done
    done
  done
  local alt; alt="$(printf '%s' "$carriers" | tr ' ' '|')"
  grep -nE "[\$\`][({]?[[:space:]]*($alt)([[:space:]]|\)|\`)" "$f" \
    | grep -vE '^[0-9]+:[[:space:]]*#' | cut -d: -f1 | paste -sd, -
}

# Red-capability control: the exact shape probe 19 shipped with, which the first guard
# missed. Without this the guard's green says nothing about the case it exists for.
wrapped="$tmproot/wrapper-probe.sh"
cat > "$wrapped" <<'SH'
stage() { # <label>
  local label="$1"
  cc_run "$proj" 'Reply with exactly OK' >/dev/null
  printf '%s ok\n' "$label"
}
a="$(stage untrusted)"
SH
expect_eq "abort placement: the guard resolves a wrapper (probe 19's pre-fix shape)" \
  "6" "$(substitution_violation "$wrapped")"

clean="$tmproot/clean-probe.sh"
cat > "$clean" <<'SH'
stage() { # <label>
  cc_run "$proj" 'Reply with exactly OK' >/dev/null
  printf 'ok\n'
}
stage untrusted > "$proj/stage-a.txt"
a="$(cat "$proj/stage-a.txt")"
SH
expect_eq "abort placement: redirection-captured stages are not flagged" \
  "" "$(substitution_violation "$clean")"

sub_bad=0
for pf in "$DIR"/probes/*.sh; do
  v="$(substitution_violation "$pf")"
  [ -z "$v" ] || { bad "abort placement: $(basename "$pf") reaches an isolation helper inside a command substitution (line $v)"; sub_bad=1; }
done
[ "$sub_bad" -eq 0 ] && ok "abort placement: no probe reaches an isolation helper — directly or through a wrapper — from inside a command substitution"

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ claude-code lib self-test failed — probe evidence cannot be trusted."
  exit 1
fi
echo "✓ claude-code lib records evidence whole, refuses to build a hookless run, and cannot write the real config"
