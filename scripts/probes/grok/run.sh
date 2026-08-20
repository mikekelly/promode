#!/usr/bin/env bash
# Run the Grok Build harness probe suite and write a dated findings record.
#
#   scripts/probes/grok/run.sh                          # whole suite
#   PROBES_FILTER='0*'     scripts/probes/grok/run.sh    # a subset, by filename glob
#   PROBES_RECORD=/tmp/x.md scripts/probes/grok/run.sh   # record elsewhere
#
# COSTS REAL MONEY, ON THE USER'S xAI ACCOUNT. Grok Build exposes no budget flag — the only
# spend lever is `--max-turns`, so every live probe keeps its prompt tiny and its turn count
# low (~$0.02–0.09 a run at time of writing; several probes cost nothing at all because they
# answer from `grok inspect --json`). Run the suite on a Grok upgrade, not on a whim.
#
# ACCOUNT LIMITS ARE A LIKELY OUTCOME, NOT AN EDGE CASE: a full pass drove the account into
# "You've reached your free Grok Build usage limit for now" on 2026-08-20. Probes report that
# as `inconclusive` naming the account (never as a fact about the harness), and the first
# refusal trips a circuit breaker in lib/grok.sh so the remaining probes and the runner's
# retries cost nothing. Re-run the affected ids with PROBES_FILTER once the allowance resets —
# and read a record full of account-blocked inconclusives as "not measured", never as "fine".
#
# THE BREAKER'S SCOPE IS ONE SUITE RUN, AND IT IS CLEARED HERE. Its marker lives in the runs
# directory, which is date-stamped and therefore SHARED by every run on the same day: left
# behind, a re-run after the allowance reset would emit "refused by the ACCOUNT" for every
# probe without invoking anything — a fabricated observation, which is the exact lie-class this
# suite exists to prevent. So the marker is deleted at suite start, below, and a stale one can
# never speak for a run it did not witness. (The committed 2026-08-20 record was NOT a
# breaker-protected pass: the breaker landed after it, and each probe in it made its own
# refused call — see the run notes beside the record.)
#
# Probes never touch this repo, `~/.grok` or `~/.claude`: each builds a throwaway project
# under $TMPDIR with its OWN scratch `GROK_HOME` (auth copied in read-only) and its own
# scratch `HOME` (because Grok scans `~/.claude` and `~/.cursor` by default). The reasoning
# lives beside the helpers in lib/grok.sh.
#
# Green means "every probe produced a verdict", NOT "every fact confirmed". A `diverged`
# verdict is the suite doing its job. See ../README.md for the convention.
#
# KNOWN RESIDUE, so nobody mistakes it for a leak: none in `~/.grok` or `~/.claude`. Every
# probe's sessions, config, trust records and hook logs are written inside its own scratch
# GROK_HOME under the runs directory, which also means the persisted session transcripts a
# divergence needs are still there afterwards — read them before deleting the runs directory.
#
# The one thing copied OUT of the real home is `~/.grok/auth.json` (read-only, into a 0600 file
# in each probe's scratch home); it is the only credential a scratch home cannot invent. It is
# a REAL credential, so this runner deletes every staged copy at the end of the run rather than
# leaving them under $TMPDIR indefinitely — nothing about a finished run needs them, and the
# evidence a divergence is read from is untouched. Delete the runs directory when done with it.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
. "$ROOT/lib/runner.sh"

command -v jq >/dev/null || { echo "jq is required"; exit 2; }
BIN="${GROK_BIN:-$(command -v grok)}"
[ -n "$BIN" ] || { echo "grok CLI not found (set GROK_BIN)"; exit 2; }
# `grok --version` prints e.g. `grok 1.0.5 (5115b46bc909) [stable]`.
VERSION="$("$BIN" --version 2>/dev/null | awk '{print $2}')"
[ -n "$VERSION" ] || { echo "could not read grok --version"; exit 2; }
DATE="$(date +%Y-%m-%d)"
REAL_BIN="$(readlink "$BIN" 2>/dev/null || printf '%s' "$BIN")"
case "$REAL_BIN" in /*) ;; *) REAL_BIN="$(cd "$(dirname "$BIN")" && cd "$(dirname "$REAL_BIN")" && pwd)/$(basename "$REAL_BIN")" ;; esac

export PROBE_HARNESS_LIB="$HERE/lib/grok.sh"

srcdir="$HERE/probes"
pdir="$srcdir"
if [ -n "${PROBES_FILTER:-}" ]; then
  pdir="$(mktemp -d)"; trap 'rm -rf "$pdir"' EXIT
  # shellcheck disable=SC2086
  ( cd "$srcdir" && cp $PROBES_FILTER "$pdir"/ 2>/dev/null ) || true
  [ -n "$(ls -A "$pdir")" ] || { echo "PROBES_FILTER='$PROBES_FILTER' matched no probes"; exit 2; }
fi

runs="${PROBES_RUNS_DIR:-${TMPDIR:-/tmp}/grok-probe-runs-$DATE}"
results="$runs/results.jsonl"
mkdir -p "$runs"

# Clear the circuit-breaker marker: its scope is ONE suite run, and the runs directory is
# date-stamped, so a marker left by an earlier run today would short-circuit every probe in
# this one and report an account refusal nothing in this run witnessed. See the header.
rm -f "$runs/account-blocked.txt"

echo "grok $VERSION ($REAL_BIN)"
echo "probe runs: $runs"
echo

# One retry by default: a driven model occasionally ignores its brief and the probe observes
# nothing. Only `inconclusive` is retried (see lib/runner.sh) — a probe re-rolled toward
# agreement would be worthless.
GROK_BIN="$BIN" PROBE_RETRIES="${PROBE_RETRIES:-1}" \
  runner_run_probes "$pdir" "$runs" "$LIB" > "$results"

record="${PROBES_RECORD:-$HERE/findings/$DATE-grok-$VERSION.md}"
runner_write_record "$results" "$record" "grok" "$VERSION" "$REAL_BIN" "$DATE"

# Delete the staged credential copies now the run is over (see the residue note in the header).
# Sourced only for this: probes get the lib through $PROBE_HARNESS_LIB.
# shellcheck source=grok/lib/grok.sh
. "$HERE/lib/grok.sh"
grok_scrub_auth "$runs"

echo
jq -r '"  " + (.verdict | .[0:12]) + "\t" + .id' < "$results" | sort
echo
echo "findings record: $record"

broken="$(runner_broken_ids "$results")"
if [ -n "$broken" ]; then
  echo
  echo "✗ suite incomplete — these probes produced no verdict:"
  printf '   %s\n' $broken
fi
runner_exit_code "$results" || exit 1
echo "✓ suite complete — every probe produced a verdict"
