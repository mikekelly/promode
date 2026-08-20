#!/usr/bin/env bash
# Run the Claude Code harness probe suite and write a dated findings record.
#
#   scripts/probes/claude-code/run.sh                 # whole suite
#   PROBES_FILTER='0*'    scripts/probes/claude-code/run.sh   # a subset, by filename glob
#   PROBES_RECORD=/tmp/x.md scripts/probes/claude-code/run.sh # record elsewhere
#
# COSTS REAL MONEY. Each live probe drives a headless `claude -p` turn (Haiku, tiny
# prompts, ~$0.02 a probe at time of writing) and each is capped by --max-budget-usd. One
# probe is dearer than that and says so in its own header: probe 19 stages three sessions,
# because whether a plugin enables from file writes alone is only answerable by watching an
# untrusted, a first trusted and a second trusted session in sequence.
#
# Probes never touch this repo or ~/.claude config — every one builds a throwaway project
# under $TMPDIR and passes `--setting-sources project`, which excludes the user's ~/.claude
# settings while KEEPING project CLAUDE.md discovery. Do not "tighten" that to
# `--setting-sources ""`: it also suppresses CLAUDE.md, so the suite would measure a
# context-free harness and report every CLAUDE.md fact as diverged. The full reasoning lives
# beside the flag in lib/cc.sh. Probes that make the CLI WRITE its own global state
# (marketplaces, installed plugins, trust) redirect it with cc_config_dir — `--setting-sources`
# governs reads only, so it is no protection there.
#
# Green means "every probe produced a verdict", NOT "every fact confirmed". A `diverged`
# verdict is the suite doing its job; run.sh fails only when a probe emitted nothing, i.e.
# when the record would be silently incomplete. See ../README.md for the convention.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
. "$ROOT/lib/runner.sh"

command -v jq >/dev/null || { echo "jq is required"; exit 2; }
BIN="${CC_BIN:-$(command -v claude)}"
[ -n "$BIN" ] || { echo "claude CLI not found (set CC_BIN)"; exit 2; }
VERSION="$("$BIN" --version 2>/dev/null | awk '{print $1}')"
[ -n "$VERSION" ] || { echo "could not read claude --version"; exit 2; }
DATE="$(date +%Y-%m-%d)"
REAL_BIN="$(readlink "$BIN" 2>/dev/null || printf '%s' "$BIN")"

# The suite's own lib is handed to probes by path rather than each probe deriving it from
# $PROBE_LIB — that derivation hardcoded "claude-code" inside sixteen files anchored off the
# harness-AGNOSTIC lib dir, which the next harness would have had to copy and edit.
export PROBE_HARNESS_LIB="$HERE/lib/cc.sh"

# Probes run against a filtered copy of the probe dir so PROBES_FILTER needs no support
# inside the runner (which stays harness-agnostic).
srcdir="$HERE/probes"
pdir="$srcdir"
if [ -n "${PROBES_FILTER:-}" ]; then
  pdir="$(mktemp -d)"; trap 'rm -rf "$pdir"' EXIT
  # shellcheck disable=SC2086
  ( cd "$srcdir" && cp $PROBES_FILTER "$pdir"/ 2>/dev/null ) || true
  [ -n "$(ls -A "$pdir")" ] || { echo "PROBES_FILTER='$PROBES_FILTER' matched no probes"; exit 2; }
fi

runs="${PROBES_RUNS_DIR:-${TMPDIR:-/tmp}/claude-probe-runs-$DATE}"
results="$runs/results.jsonl"
mkdir -p "$runs"

echo "claude $VERSION ($REAL_BIN)"
echo "probe runs: $runs"
echo

# One retry by default: the driven model occasionally ignores its brief and the probe
# observes nothing. Only `inconclusive` is retried (see lib/runner.sh) — a probe re-rolled
# toward agreement would be worthless.
CC_BIN="$BIN" PROBE_RETRIES="${PROBE_RETRIES:-1}" \
  runner_run_probes "$pdir" "$runs" "$LIB" > "$results"

record="${PROBES_RECORD:-$HERE/findings/$DATE-claude-code-$VERSION.md}"
runner_write_record "$results" "$record" "claude-code" "$VERSION" "$REAL_BIN" "$DATE"

echo
jq -r '"  " + (.verdict | .[0:12]) + "\t" + .id' < "$results" | sort
echo
echo "findings record: $record"

# Only a probe that produced no verdict at all is a suite failure — see the header. Both the
# question and the exit policy live in runner.sh so every harness runner answers them the
# same way, and so the check is covered by test-probe-lib.sh rather than by a string literal
# that happens to match the runner's current wording.
broken="$(runner_broken_ids "$results")"
if [ -n "$broken" ]; then
  echo
  echo "✗ suite incomplete — these probes produced no verdict:"
  printf '   %s\n' $broken
fi
runner_exit_code "$results" || exit 1
echo "✓ suite complete — every probe produced a verdict"
