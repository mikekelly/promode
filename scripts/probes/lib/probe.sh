#!/usr/bin/env bash
# probe.sh — shared library sourced by every probe in every per-harness suite.
#
# A probe answers exactly one question about a harness and emits exactly one result object.
# The library exists so that the two things easiest to get quietly wrong — the VERDICT
# (never default to "confirmed") and the EVIDENCE (never claim more than was observed) —
# are decided in one place, guarded by scripts/probes/test-probe-lib.sh.
#
# Contract (see ../README.md for the full convention):
#   in   $PROBE_ID           stable probe id, set by the runner (defaults to the filename)
#        $PROBE_WORKDIR      a scratch dir the probe owns outright; nothing outside it is written
#        $PROBE_RESULT_FILE  where probe_emit writes its JSON (runner-supplied; stdout if unset)
#   out  one JSON object, via exactly one probe_emit call
#
# Verdict vocabulary — deliberately four words, no free text:
#   confirmed    the recorded claim held, on evidence quoted in the result
#   diverged     the harness did something else; the quoted evidence says what
#   inconclusive the probe could not observe the fact (no evidence, tooling error,
#                model declined to cooperate) — an honest "we do not know", NEVER a pass
#   manual-only  the fact is not scriptable headless; the result names the manual procedure
#                so the inventory stays complete instead of quietly shedding the hard facts

set -uo pipefail

PROBE_ID="${PROBE_ID:-$(basename "${0%.sh}")}"
PROBE_WORKDIR="${PROBE_WORKDIR:-${TMPDIR:-/tmp}/probe-$PROBE_ID-$$}"
mkdir -p "$PROBE_WORKDIR"

# ------------------------------------------------------------------ sentinels + scratch

# probe_sentinel [prefix] — a token that cannot occur in the harness's own output, unique
# per call. Uniqueness is load-bearing: two probes sharing a sentinel can match each
# other's leftovers and both read green.
probe_sentinel() {
  local prefix="${1:-SENT}" n
  n="$(LC_ALL=C tr -dc 'A-Z0-9' < /dev/urandom | head -c 10)"
  printf '%s_%s' "$prefix" "$n"
}

# probe_scratch <name> — a fresh directory inside the probe's workdir, echoed.
probe_scratch() {
  local d="$PROBE_WORKDIR/$1"
  rm -rf "$d"; mkdir -p "$d"; printf '%s' "$d"
}

# ------------------------------------------------------------------ verdict helpers

# _probe_evidence_usable <file> — non-empty after whitespace stripping. An evidence file
# that is missing, empty, or blank means the probe observed NOTHING; every verdict helper
# short-circuits to `inconclusive` there rather than comparing against emptiness.
_probe_evidence_usable() {
  local f="$1"
  [ -f "$f" ] || return 1
  [ -n "$(tr -d '[:space:]' < "$f")" ] || return 1
  return 0
}

# probe_verdict_contains <evidence-file> <needle> — confirmed | diverged | inconclusive
probe_verdict_contains() {
  local f="$1" needle="$2"
  _probe_evidence_usable "$f" || { printf 'inconclusive'; return 0; }
  if grep -qF -- "$needle" "$f"; then printf 'confirmed'; else printf 'diverged'; fi
}

# probe_verdict_absent <evidence-file> <needle> — the mirror, for facts whose confirmation
# IS an absence (e.g. "the brief never reaches a subagent"). Absence-of-evidence and
# evidence-of-absence are different answers; the usable-evidence gate is what separates them.
probe_verdict_absent() {
  local f="$1" needle="$2"
  _probe_evidence_usable "$f" || { printf 'inconclusive'; return 0; }
  if grep -qF -- "$needle" "$f"; then printf 'diverged'; else printf 'confirmed'; fi
}

# ------------------------------------------------------------------ result emission

# probe_emit --verdict V --claim C --observed O --register R [--evidence-file F] [--procedure P]
# Writes the single result object. An unknown verdict is refused outright: a typo'd verdict
# would otherwise land in the findings record as an unactionable non-fact.
probe_emit() {
  local verdict="" claim="" observed="" register="" evfile="" procedure="" evidence=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --verdict)       verdict="$2"; shift 2 ;;
      --claim)         claim="$2"; shift 2 ;;
      --observed)      observed="$2"; shift 2 ;;
      --register)      register="$2"; shift 2 ;;
      --evidence-file) evfile="$2"; shift 2 ;;
      --evidence)      evidence="$2"; shift 2 ;;
      --procedure)     procedure="$2"; shift 2 ;;
      *) echo "probe_emit: unknown flag '$1'" >&2; return 2 ;;
    esac
  done
  case "$verdict" in
    confirmed|diverged|inconclusive|manual-only) ;;
    *) echo "probe_emit: refusing unknown verdict '$verdict'" >&2; return 2 ;;
  esac
  if [ -n "$evfile" ] && [ -f "$evfile" ]; then
    # Cap the quoted evidence: a findings record is read by humans and agents, and a
    # 50k-line stream dump buries the one line that matters.
    evidence="$(head -c 4000 "$evfile")"
  elif [ -n "$evfile" ]; then
    evidence="(evidence file '$evfile' was never written)"
  fi
  local out
  out="$(jq -n \
    --arg id "$PROBE_ID" --arg verdict "$verdict" --arg claim "$claim" \
    --arg observed "$observed" --arg register "$register" \
    --arg evidence "$evidence" --arg procedure "$procedure" \
    '{id:$id, verdict:$verdict, register:$register, claim:$claim,
      observed:$observed, evidence:$evidence, procedure:$procedure}' -c)" || return 1
  if [ -n "${PROBE_RESULT_FILE:-}" ]; then printf '%s\n' "$out" > "$PROBE_RESULT_FILE"
  else printf '%s\n' "$out"; fi
}

# probe_abort <reason> — the honest exit when the probe's own scaffolding failed. Emits
# `inconclusive` rather than letting the runner infer anything from a bare exit code.
probe_abort() {
  probe_emit --verdict inconclusive --register "${PROBE_REGISTER:-}" \
    --claim "${PROBE_CLAIM:-}" --observed "probe scaffolding failed: $1"
  exit 0
}

# ------------------------------------------------------------------ reading evidence

# probe_jsonl <file> <jq-filter> — pull structured facts out of a JSONL event stream or a
# hook-captured stdin log. Prefer this over reading the model's prose: an event stream is
# recorded BY the harness, prose is the model's testimony about the harness (and a probe
# that trusts testimony is measuring the model, not the harness).
probe_jsonl() {
  local f="$1" filter="$2"
  [ -f "$f" ] || return 1
  jq -r "$filter" < "$f" 2>/dev/null
}
