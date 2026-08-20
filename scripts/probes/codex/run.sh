#!/usr/bin/env bash
# Run the Codex CLI harness probe suite and write a dated findings record.
#
#   scripts/probes/codex/run.sh                            # whole suite
#   PROBES_FILTER='0*'      scripts/probes/codex/run.sh     # a subset, by filename glob
#   PROBES_FILTER='01*'     scripts/probes/codex/run.sh     # the free probes cost nothing
#   PROBES_RECORD=/tmp/x.md scripts/probes/codex/run.sh     # record elsewhere (dry runs)
#
# COSTS REAL MONEY, AND UNLIKE `claude -p` THERE IS NO PER-INVOCATION BUDGET CAP. `codex
# exec` has no --max-budget-usd, so the guards are: the cheapest model (CODEX_MODEL, default
# gpt-5.4-mini), one-sentence prompts, a read-only sandbox, and a per-run watchdog
# (CODEX_TIMEOUT_SECS) that kills a stuck turn instead of billing it. Probes 01 and 10 are
# FREE — they read `codex debug prompt-input`, which contacts no API.
#
# Probes never touch this repo, and never touch the real ~/.codex except to read auth.json:
# each builds a throwaway $CODEX_HOME under $TMPDIR, which redirects config, hooks, agents,
# skills and sessions wholesale. The one thing that cannot be redirected is credentials, so
# each scratch home holds a 0600 copy of auth.json; the EXIT trap below deletes every copy
# even if the suite crashes. Do not remove it.
#
# Green means "every probe produced a verdict", NOT "every fact confirmed". A `diverged`
# verdict is the suite doing its job; run.sh fails only when a probe emitted nothing, i.e.
# when the record would be silently incomplete. See ../README.md for the convention.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
. "$ROOT/lib/runner.sh"
. "$HERE/lib/codex.sh"

command -v jq >/dev/null || { echo "jq is required"; exit 2; }
BIN="${CODEX_BIN:-$(command -v codex)}"
[ -n "$BIN" ] || { echo "codex CLI not found (set CODEX_BIN)"; exit 2; }
VERSION="$("$BIN" --version 2>/dev/null | awk '{print $NF}')"
[ -n "$VERSION" ] || { echo "could not read codex --version"; exit 2; }
[ -f "${CODEX_REAL_HOME:-$HOME/.codex}/auth.json" ] || {
  echo "no Codex credentials at ${CODEX_REAL_HOME:-$HOME/.codex}/auth.json — run 'codex login' first."
  echo "Do NOT work around an auth block; an unauthenticated suite reports absences as harness facts."
  exit 2; }
DATE="$(date +%Y-%m-%d)"
REAL_BIN="$(readlink "$BIN" 2>/dev/null || printf '%s' "$BIN")"

export PROBE_HARNESS_LIB="$HERE/lib/codex.sh"

# Probes run against a filtered COPY of the probe dir, so PROBES_FILTER needs no support
# inside the harness-agnostic runner.
srcdir="$HERE/probes"
pdir="$srcdir"
if [ -n "${PROBES_FILTER:-}" ]; then
  pdir="$(mktemp -d)"
  # shellcheck disable=SC2086
  ( cd "$srcdir" && cp $PROBES_FILTER "$pdir"/ 2>/dev/null ) || true
  [ -n "$(ls -A "$pdir")" ] || { echo "PROBES_FILTER='$PROBES_FILTER' matched no probes"; exit 2; }
fi

runs="${PROBES_RUNS_DIR:-${TMPDIR:-/tmp}/codex-probe-runs-$DATE}"
results="$runs/results.jsonl"
mkdir -p "$runs"

# Staged credential copies die with the process, filter dir included.
cleanup() { codex_scrub_auth "$runs"; [ "$pdir" != "$srcdir" ] && rm -rf "$pdir"; return 0; }
trap cleanup EXIT INT TERM

echo "codex $VERSION ($REAL_BIN)"
echo "model: ${CODEX_MODEL:-gpt-5.4-mini}   watchdog: ${CODEX_TIMEOUT_SECS:-360}s"
echo "probe runs: $runs"
echo

# One retry by default: the driven model occasionally ignores its brief (it refused to spawn,
# or answered from the wrong place) and the probe observes nothing. Only `inconclusive` is
# retried — see lib/runner.sh. A retried `diverged` would be a suite that can only agree.
CODEX_BIN="$BIN" PROBE_RETRIES="${PROBE_RETRIES:-1}" \
  runner_run_probes "$pdir" "$runs" "$LIB" > "$results"

record="${PROBES_RECORD:-$HERE/findings/$DATE-codex-cli-$VERSION.md}"
runner_write_record "$results" "$record" "codex" "$VERSION" "$REAL_BIN" "$DATE"

echo
jq -r '"  " + (.verdict | .[0:12]) + "\t" + .id' < "$results" | sort
echo
echo "findings record: $record"

# Only a probe that produced no verdict at all is a suite failure. Both the question and the
# exit policy live in runner.sh so every harness runner answers them identically, and so the
# check is covered by test-probe-lib.sh rather than by a string literal matching the runner's
# current wording.
broken="$(runner_broken_ids "$results")"
if [ -n "$broken" ]; then
  echo
  echo "✗ suite incomplete — these probes produced no verdict:"
  printf '   %s\n' $broken
fi
runner_exit_code "$results" || exit 1
echo "✓ suite complete — every probe produced a verdict"
