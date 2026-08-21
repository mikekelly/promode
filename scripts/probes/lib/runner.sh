#!/usr/bin/env bash
# runner.sh — the harness-agnostic half of every per-harness run.sh: execute a directory of
# probes, aggregate their results, and render the dated findings record.
#
# The aggregation rule that earns this file its own home and its own tests: a probe that
# does not emit a well-formed result is `inconclusive`, always — whether it exited 0 in
# silence, crashed, timed out, or wrote junk. Nothing in this file can turn silence into a
# pass, which is the only way a findings record stays worth reading a year from now.
#
# Exit-code policy (deliberate): `diverged` and `inconclusive` are FINDINGS, not suite
# failures — the suite's job is to report what the harness does, and a harness that changed
# is exactly what we want a green run to tell us about. run.sh fails only when the suite
# itself is broken (a probe emitted nothing at all), because that is the case where the
# record would be silently incomplete.

set -uo pipefail

# runner_run_probes <probe-dir> <runs-dir> <lib-path> — executes every *.sh in probe-dir in
# sorted order, one result object per probe on stdout (JSONL). Per-probe logs and workdirs
# land under runs-dir so a divergence can be re-read after the fact.
runner_run_probes() {
  local pdir="$1" runsdir="$2" lib="$3"
  mkdir -p "$runsdir"
  local retries="${PROBE_RETRIES:-0}"
  local f id work result log attempt rc verdict
  for f in "$pdir"/*.sh; do
    [ -f "$f" ] || continue
    id="$(basename "${f%.sh}")"
    result="$runsdir/$id.result.json"; log="$runsdir/$id.log"
    printf '==> %s\n' "$id" >&2

    attempt=0
    while : ; do
      work="$runsdir/$id"; rm -rf "$work"; mkdir -p "$work"
      rm -f "$result"
      (
        export PROBE_ID="$id" PROBE_WORKDIR="$work" PROBE_RESULT_FILE="$result" PROBE_LIB="$lib"
        bash "$f"
      ) > "$log" 2>&1
      rc=$?
      verdict="$(jq -r '.verdict // ""' "$result" 2>/dev/null)"
      # ASYMMETRIC BY DESIGN: only `inconclusive` — the probe observed nothing, usually
      # because the driven model ignored its brief — earns another attempt. `diverged` is an
      # observation and is never re-rolled; a probe retried toward agreement is a probe that
      # can only ever agree. A probe that emitted nothing at all is a broken probe, not a
      # flaky observation, so it is not retried either.
      [ "$attempt" -lt "$retries" ] && [ "$verdict" = "inconclusive" ] || break
      attempt=$((attempt + 1))
      printf '    retry %s/%s (nothing observed)\n' "$attempt" "$retries" >&2
    done

    if [ -s "$result" ] && jq -e '.verdict | . == "confirmed" or . == "diverged" or . == "inconclusive" or . == "manual-only"' "$result" >/dev/null 2>&1; then
      jq -c --arg log "$log" --argjson attempts "$((attempt + 1))" '. + {log:$log, attempts:$attempts}' "$result"
    else
      # No usable result. Say so as a verdict; never infer the fact from the exit code.
      local why="probe emitted no parsable result (exit $rc)"
      [ -s "$result" ] && why="probe wrote an unparsable result (exit $rc)"
      jq -nc --arg id "$id" --arg why "$why" --arg log "$log" --argjson attempts "$((attempt + 1))" \
        '{id:$id, verdict:"inconclusive", register:"", claim:"",
          observed:$why, evidence:"", procedure:"", log:$log, attempts:$attempts,
          synthetic:true}'
    fi
  done
}

# runner_broken_ids <results.jsonl> — ids of probes that produced NO verdict of their own,
# one per line. These are the only suite-level failures: the record is silently incomplete
# where they sit. Read the structural `synthetic` flag the runner sets, never the prose of
# the observed line — a per-harness run.sh regex-matching this file's wording would go green
# on a broken suite the day someone reworded a message, and each new harness would copy the
# same coupling. An honest `inconclusive` from a probe that ran is NOT broken.
runner_broken_ids() {
  jq -r 'select(.synthetic == true) | .id' < "$1"
}

# runner_exit_code <results.jsonl> — the suite's exit policy, in ONE place so every harness
# runner inherits it: 1 if any probe produced no verdict, 0 otherwise. `diverged` is the
# suite doing its job and never fails the run.
runner_exit_code() {
  [ -z "$(runner_broken_ids "$1")" ] && return 0
  return 1
}

# runner_write_record <results.jsonl> <out.md> <harness> <version> <binary> <date>
#
# Renders facts, never causes. The retry count in particular gets a neutral gloss: this file
# is harness-agnostic and cannot know WHY a probe was re-run — retries usually follow a
# driven model ignoring its brief, but a static probe that greps a binary drives no model at
# all, and a record that told the reader otherwise would be asserting a cause it does not
# have. Rule 2 (an inference is not an observation) applies to the renderer too.
# Renders the findings record. The header stamps WHICH binary at WHICH version on WHICH
# date — a findings file without those three is evidence about an unknown system.
#
# PRESERVED NOTES SURVIVE A RE-RUN. This writer used to be `> "$out"` -- a bare overwrite -- and a
# dated correction hand-added to a record (task 78's items 7/8 added two to
# 2026-08-21-claude-code-2.1.237-project-resident-binding.md, each explaining where an earlier
# probe's own `claim:` line over-reached its `observed:` line) would vanish the moment the suite
# was re-run, with nothing left to say it had ever been there. The convention: a human (or an
# agent, never a probe) may wrap hand-added notes anywhere in the existing record in a
# `<!-- PRESERVED-NOTES:START -->` / `<!-- PRESERVED-NOTES:END -->` block; before writing, this
# function reads that block out of whatever `$out` already contains and re-emits it VERBATIM, in
# the same position -- right after the header table, before the generated body -- so a re-run
# folds the machine-generated record back around the human correction instead of erasing it. No
# markers in the existing file (the common case: a fresh record, or one with no notes yet) means
# nothing is added -- this is opt-in, not a permanent empty scaffold on every record.
runner_write_record() {
  local results="$1" out="$2" harness="$3" version="$4" binary="$5" date="$6"
  mkdir -p "$(dirname "$out")"

  # Captured with a trailing sentinel (`printf 'X'`, stripped after) rather than a bare
  # `$(awk ...)`: command substitution strips ALL trailing newlines from its output, and the
  # interior of a real block legitimately ENDS in a blank line (a blockquote note followed by a
  # blank line before `PRESERVED-NOTES:END`). A bare capture ate that blank line on every
  # re-run, moving it from inside the block to after it — cosmetic (markdown renders it the
  # same either way) but not byte-identical, which is what idempotence actually promises
  # (round-2 review, non-blocking note 4). The sentinel makes the capture exact, so the
  # re-emitted block is byte-for-byte what was captured, not "stable after the first re-run".
  local preserved=""
  if [ -f "$out" ]; then
    preserved="$(awk '
      /<!-- PRESERVED-NOTES:START -->/ { inblock = 1; next }
      /<!-- PRESERVED-NOTES:END -->/   { inblock = 0; next }
      inblock { print }
    ' "$out"; printf 'X')"
    preserved="${preserved%X}"
  fi

  {
    printf '# Harness probe findings — %s %s\n\n' "$harness" "$version"
    printf '| | |\n|---|---|\n'
    printf '| **Harness** | %s |\n' "$harness"
    printf '| **Version** | `%s` |\n' "$version"
    printf '| **Binary** | `%s` |\n' "$binary"
    printf '| **Run date** | %s |\n' "$date"
    printf '| **Suite** | `scripts/probes/%s/` |\n\n' "$harness"

    if [ -n "$preserved" ]; then
      # `preserved` already carries its own exact trailing newline(s) (the sentinel preserved
      # them), so this is `%s`, not `%s\n` — adding a second newline here is what caused the
      # drift this comment explains above.
      printf '<!-- PRESERVED-NOTES:START -->\n'
      printf '%s' "$preserved"
      printf '<!-- PRESERVED-NOTES:END -->\n\n'
    fi

    printf 'Produced by `scripts/probes/%s/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).\n\n' "$harness"

    printf '## Summary\n\n| probe | register | verdict | observed |\n|---|---|---|---|\n'
    jq -r '"| `" + .id + "` | " + (if .register == "" then "—" else .register end)
           + " | **" + .verdict + "** | " + (.observed | gsub("\n"; " ") | gsub("\\|"; "\\\\|")) + " |"' < "$results"
    printf '\n'

    local counts
    counts="$(jq -r '.verdict' < "$results" | sort | uniq -c | awk '{printf "%s %s · ", $1, $2}')"
    printf 'Totals: %s\n\n' "${counts% · }"

    printf '## Findings\n\n'
    jq -r '
      "### " + .id + "\n",
      "- **register:** " + (if .register == "" then "—" else .register end),
      "- **verdict:** " + .verdict,
      "- **claim:** " + (if .claim == "" then "—" else .claim end),
      "- **observed:** " + .observed,
      (if .procedure != "" then "- **manual procedure:** " + .procedure else empty end),
      (if (.attempts // 1) > 1 then "- **attempts:** " + ((.attempts|tostring)) + " (re-run after an inconclusive first attempt)" else empty end),
      "",
      (if .evidence != "" then "```\n" + .evidence + "\n```\n" else empty end)
    ' < "$results"
  } > "$out"
}
