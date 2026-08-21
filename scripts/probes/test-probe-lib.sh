#!/usr/bin/env bash
# Test harness for lib/probe.sh and the per-harness runner — the guard's guard.
#
# WHY THIS EXISTS. A probe suite's characteristic failure is not a red verdict, it is a
# GREEN one produced by machinery that compared nothing: an evidence file that never got
# written, a `grep` over an empty string, a probe that crashed before emitting anything and
# was silently counted as "confirmed". Every fact in the register would then read
# "confirmed on 2.1.237" while nothing was actually checked — worse than no suite at all,
# because it launders assumption as evidence. So the lib's verdict helpers and the runner's
# aggregation are exercised here against deliberately-broken inputs, and each must FAIL
# LOUD (`diverged` / `inconclusive`), never default to `confirmed`.
#
# Same discipline, same reason as scripts/test-check-shared-principle-checksums.sh.
# Run directly; exits non-zero if any expectation is unmet. No network, no API calls.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB="$DIR/lib/probe.sh"
RUNNER_LIB="${RUNNER_LIB:-$DIR/lib/runner.sh}"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()   { printf 'ok    %s\n' "$1"; }
bad()  { printf 'FAIL  %s\n' "$1"; fail=1; }

expect_eq() { # label expected actual
  if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (expected '$2', got '$3')"; fi
}

# ---------------------------------------------------------------- verdict helpers

# shellcheck source=lib/probe.sh
PROBE_ID=selftest PROBE_WORKDIR="$tmproot/w" . "$LIB"

hay="$tmproot/hay.txt"

printf 'hello SENT_ABC123 world\n' > "$hay"
expect_eq "contains: needle present -> confirmed" \
  "confirmed" "$(probe_verdict_contains "$hay" 'SENT_ABC123')"

# The negative control that matters most: a real file, real content, needle genuinely
# absent. A helper that cannot say `diverged` cannot say anything.
expect_eq "contains: needle absent -> diverged" \
  "diverged" "$(probe_verdict_contains "$hay" 'SENT_NOPE')"

# The "compared nothing" family. An empty or missing evidence file means the probe never
# observed the harness; reporting `diverged` there would be a false accusation and
# reporting `confirmed` a false clearance — the only honest answer is `inconclusive`.
: > "$tmproot/empty.txt"
expect_eq "contains: empty evidence -> inconclusive" \
  "inconclusive" "$(probe_verdict_contains "$tmproot/empty.txt" 'SENT_ABC123')"
expect_eq "contains: missing evidence -> inconclusive" \
  "inconclusive" "$(probe_verdict_contains "$tmproot/does-not-exist.txt" 'SENT_ABC123')"

# whitespace-only is the sneakiest empty: a hook that fired but emitted nothing.
printf '   \n\t\n' > "$tmproot/blank.txt"
expect_eq "contains: whitespace-only evidence -> inconclusive" \
  "inconclusive" "$(probe_verdict_contains "$tmproot/blank.txt" 'SENT_ABC123')"

# absent-helper: the mirror image, for facts whose confirmation IS an absence
# (e.g. "the brief must NOT reach a subagent"). Same empty-file honesty.
expect_eq "absent: needle absent -> confirmed" \
  "confirmed" "$(probe_verdict_absent "$hay" 'SENT_NOPE')"
expect_eq "absent: needle present -> diverged" \
  "diverged" "$(probe_verdict_absent "$hay" 'SENT_ABC123')"
expect_eq "absent: empty evidence -> inconclusive" \
  "inconclusive" "$(probe_verdict_absent "$tmproot/empty.txt" 'SENT_NOPE')"

# A sentinel must be unique per call, or two probes in one run can alias each other and a
# cross-contaminated match reads as a pass.
s1="$(probe_sentinel)"; s2="$(probe_sentinel)"
if [ -n "$s1" ] && [ "$s1" != "$s2" ]; then ok "sentinel: unique per call"; else
  bad "sentinel: not unique ('$s1' vs '$s2')"; fi

# ---------------------------------------------------------------- result emission

emit_and_read() { # runs a snippet in a subshell with a fresh result file, echoes the JSON
  local snippet="$1" rf="$tmproot/result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=selftest PROBE_WORKDIR="$tmproot/w" \
    bash -c ". '$LIB'; $snippet" >/dev/null 2>&1 )
  cat "$rf" 2>/dev/null
}

json="$(emit_and_read "probe_emit --verdict confirmed --claim 'the claim' --observed 'the observation' --register 'O45(a)'")"
expect_eq "emit: verdict round-trips" "confirmed" "$(printf '%s' "$json" | jq -r '.verdict // "MISSING"')"
expect_eq "emit: claim round-trips"   "the claim" "$(printf '%s' "$json" | jq -r '.claim // "MISSING"')"
expect_eq "emit: register round-trips" "O45(a)"   "$(printf '%s' "$json" | jq -r '.register // "MISSING"')"

# A typo'd verdict must be rejected rather than written through: an unknown verdict string
# silently lands in the findings record as a fact nobody can act on.
json="$(emit_and_read "probe_emit --verdict definitely --claim c --observed o --register R")"
expect_eq "emit: unknown verdict rejected" "" "$(printf '%s' "$json" | jq -r '.verdict // ""' 2>/dev/null)"

# Evidence is quoted verbatim into the record; a missing evidence file must not abort the
# emit (we still want the verdict) but must be visible as such.
printf 'raw evidence line\n' > "$tmproot/ev.txt"
json="$(emit_and_read "probe_emit --verdict diverged --claim c --observed o --register R --evidence-file '$tmproot/ev.txt'")"
if printf '%s' "$json" | jq -er '.evidence' 2>/dev/null | grep -q 'raw evidence line'; then
  ok "emit: evidence file inlined"; else bad "emit: evidence file not inlined"; fi

# manual-only is a first-class verdict, not a fallback: it is how a fact that cannot be
# scripted stays IN the inventory. Its procedure must survive to the record, or the entry
# degrades into "we skipped this" with no way to pick it up.
json="$(emit_and_read "probe_emit --verdict manual-only --claim c --observed o --register R --procedure 'do X then Y'")"
expect_eq "emit: manual-only accepted" "manual-only" "$(printf '%s' "$json" | jq -r '.verdict // "MISSING"')"
expect_eq "emit: procedure round-trips" "do X then Y" "$(printf '%s' "$json" | jq -r '.procedure // "MISSING"')"

# probe_abort is the honest exit when a probe's own scaffolding fails. It must emit
# `inconclusive` rather than letting the runner infer a fact from a bare exit code.
json="$(emit_and_read "PROBE_REGISTER=R PROBE_CLAIM=c; probe_abort 'the CLI was not found'")"
expect_eq "abort: emits inconclusive" "inconclusive" "$(printf '%s' "$json" | jq -r '.verdict // "MISSING"')"
if printf '%s' "$json" | jq -r '.observed' | grep -q 'the CLI was not found'; then
  ok "abort: reason reaches the record"; else bad "abort: reason lost"; fi

# ---------------------------------------------------------------- runner aggregation

# shellcheck source=lib/runner.sh
. "$RUNNER_LIB"

mk_probe() { # dir name body
  local d="$1" n="$2" body="$3"
  mkdir -p "$d"
  { printf '#!/usr/bin/env bash\nset -uo pipefail\n. "$PROBE_LIB"\n'; printf '%s\n' "$body"; } > "$d/$n"
  chmod +x "$d/$n"
}

pdir="$tmproot/probes"
mk_probe "$pdir" "10-good.sh"   "probe_emit --verdict confirmed --claim c --observed o --register R"
# The three ways a probe can lie by omission:
mk_probe "$pdir" "20-silent.sh" "exit 0"                      # ran, emitted nothing
mk_probe "$pdir" "30-crash.sh"  "exit 3"                      # died before emitting
mk_probe "$pdir" "40-junk.sh"   'printf "not json\\n" > "$PROBE_RESULT_FILE"'
# ...and the one that must NOT be confused with them: a probe that ran fine and honestly
# reports that it observed nothing.
mk_probe "$pdir" "50-honest.sh" 'probe_emit --verdict inconclusive --claim c --observed "nothing observed" --register R'

results="$tmproot/results.jsonl"
runner_run_probes "$pdir" "$tmproot/runs" "$LIB" > "$results" 2>"$tmproot/runner.log"

verdict_of() { jq -r --arg id "$1" 'select(.id==$id) | .verdict' < "$results"; }

expect_eq "runner: healthy probe keeps its verdict" "confirmed" "$(verdict_of 10-good)"
expect_eq "runner: silent probe -> inconclusive"    "inconclusive" "$(verdict_of 20-silent)"
expect_eq "runner: crashed probe -> inconclusive"   "inconclusive" "$(verdict_of 30-crash)"
expect_eq "runner: unparsable result -> inconclusive" "inconclusive" "$(verdict_of 40-junk)"
expect_eq "runner: honest inconclusive keeps its verdict" "inconclusive" "$(verdict_of 50-honest)"
expect_eq "runner: every probe accounted for" "5" "$(wc -l < "$results" | tr -d ' ')"

# A BROKEN probe (one that produced no verdict of its own) is the only suite-level failure,
# because that is the case where the record is silently incomplete. The runner marks those
# structurally — `synthetic: true` — so run.sh can ask "which probes broke?" without
# regex-matching the runner's own prose. That coupling was real and untested: a reworded
# message in runner.sh would have made every future harness's run.sh exit green on a broken
# suite with nothing to notice. The sharp case is the last assertion: a probe that HONESTLY
# reports `inconclusive` must never be counted as broken, or the suite would fail every time
# a driven model misbehaved.
expect_eq "runner: broken probes are flagged structurally" \
  "20-silent 30-crash 40-junk" "$(runner_broken_ids "$results" | tr '\n' ' ' | sed 's/ $//')"
expect_eq "runner: a healthy probe is not flagged broken" \
  "" "$(runner_broken_ids "$results" | grep -x '10-good' || true)"
expect_eq "runner: an honest inconclusive is NOT flagged broken" \
  "" "$(runner_broken_ids "$results" | grep -x '50-honest' || true)"

# The exit policy itself, not just the id list — it is what a per-harness run.sh actually
# calls, and an exit code that never went non-zero would take every suite green on a broken
# run while the id list quietly listed the casualties.
runner_exit_code "$results" && bad "exit: a broken suite must exit non-zero" \
                             || ok "exit: a broken suite exits non-zero"

healthy="$tmproot/healthy.jsonl"
grep -v -e '20-silent' -e '30-crash' -e '40-junk' "$results" > "$healthy"
runner_exit_code "$healthy" && ok "exit: confirmed + honest-inconclusive suite exits zero" \
                            || bad "exit: a suite with no broken probes must exit zero"

# ---------------------------------------------------------------- retry policy
#
# Probes that drive a model are stochastic: the driven agent sometimes ignores its brief and
# the probe observes nothing (seen live — a subagent answered "please clarify" instead of
# following its definition). Retrying is therefore useful, but retrying the WRONG verdict is
# how a suite starts lying: a probe re-run until it agrees is a probe that always agrees.
# So the policy is asymmetric by construction — only `inconclusive` (the probe observed
# nothing) is retried; `diverged` (the probe observed the harness disagreeing) never is.

rdir="$tmproot/retry-probes"
# Emits inconclusive on the first attempt and confirmed on the second, and tallies attempts.
mk_probe "$rdir" "10-flaky.sh" '
  n="$(cat "$RETRY_STATE/flaky" 2>/dev/null || echo 0)"; n=$((n+1)); echo "$n" > "$RETRY_STATE/flaky"
  if [ "$n" -lt 2 ]; then probe_emit --verdict inconclusive --claim c --observed "nothing observed" --register R
  else probe_emit --verdict confirmed --claim c --observed "observed on retry" --register R; fi'
# Always diverges, and tallies attempts so a silent extra run is visible.
mk_probe "$rdir" "20-firm.sh" '
  n="$(cat "$RETRY_STATE/firm" 2>/dev/null || echo 0)"; echo $((n+1)) > "$RETRY_STATE/firm"
  probe_emit --verdict diverged --claim c --observed "the harness disagrees" --register R'

export RETRY_STATE="$tmproot/retry-state"; mkdir -p "$RETRY_STATE"
rres="$tmproot/retry-results.jsonl"
PROBE_RETRIES=1 runner_run_probes "$rdir" "$tmproot/retry-runs" "$LIB" > "$rres" 2>/dev/null

expect_eq "retry: inconclusive probe is retried and its later verdict wins" \
  "confirmed" "$(jq -r --arg id 10-flaky 'select(.id==$id) | .verdict' < "$rres")"
expect_eq "retry: inconclusive probe ran twice" "2" "$(cat "$RETRY_STATE/flaky")"
expect_eq "retry: diverged probe keeps its verdict" \
  "diverged" "$(jq -r --arg id 20-firm 'select(.id==$id) | .verdict' < "$rres")"
expect_eq "retry: diverged probe ran ONCE (never retried toward agreement)" \
  "1" "$(cat "$RETRY_STATE/firm")"

# The record is the deliverable: it must carry the harness identity, or a findings file is
# undatable evidence about an unknown binary.
rec="$tmproot/record.md"
runner_write_record "$results" "$rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-20"
for needle in "2.1.237" "/path/to/claude" "2026-08-20" "20-silent" "inconclusive"; do
  if grep -qF "$needle" "$rec"; then ok "record: carries '$needle'"; else
    bad "record: missing '$needle'"; fi
done

# --- preserved notes survive a re-run --------------------------------------------------------
# `runner_write_record` used to be `> "$out"`, a bare overwrite: a dated correction hand-added to
# a real findings record (task 78 items 7/8, on
# 2026-08-21-claude-code-2.1.237-project-resident-binding.md) would vanish the moment the suite
# re-ran, with nothing left to say it had ever existed. The fixed convention: a
# `<!-- PRESERVED-NOTES:START -->` / `<!-- PRESERVED-NOTES:END -->` block anywhere in the
# existing record is read back out and re-emitted verbatim on the next write, landing right
# after the header table.
notes_rec="$tmproot/notes-record.md"
runner_write_record "$results" "$notes_rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-20"
# Hand-add a dated note the way a human/agent would, wrapped in the preserved-notes markers.
cat >> "$tmproot/hand-note.txt" <<'NOTE'
<!-- PRESERVED-NOTES:START -->

> **Dated note (2026-08-20, by hand).** This correction must survive a re-run of the suite.

<!-- PRESERVED-NOTES:END -->
NOTE
# Splice the note in right after the header table (before "## Summary"), mimicking how a human
# edits a real record — not re-implementing the writer's own layout logic.
awk '
  { print }
  /\*\*Suite\*\*/ { while ((getline line < "'"$tmproot"'/hand-note.txt") > 0) print line }
' "$notes_rec" > "$notes_rec.edited"
mv "$notes_rec.edited" "$notes_rec"
grep -qF "This correction must survive a re-run" "$notes_rec" || \
  bad "preserved-notes fixture: the hand-added note did not land in the record before re-running"

# Ground truth for the two checks below: the EXACT interior text between the markers as hand-
# added, extracted the same way the writer itself extracts it.
extract_preserved() { # <file>
  awk '
    /<!-- PRESERVED-NOTES:START -->/ { inblock = 1; next }
    /<!-- PRESERVED-NOTES:END -->/   { inblock = 0; next }
    inblock { print }
  ' "$1"
}
expected_interior="$tmproot/expected-interior.txt"
extract_preserved "$tmproot/hand-note.txt" > "$expected_interior"

# Re-run the writer against the SAME out path, as a fresh suite run would.
runner_write_record "$results" "$notes_rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-21"
if grep -qF "This correction must survive a re-run" "$notes_rec"; then
  ok "preserved notes: a hand-added dated note survives a re-run of runner_write_record"
else
  bad "preserved notes: a hand-added dated note was ERASED by a re-run — the exact defect task 78's notes hit"
fi

# BYTE-IDENTICAL, not just present (round-2 review, non-blocking note 3+4): a writer could
# satisfy the checks above by re-emitting the note text anywhere in the file, or by re-emitting
# it with a blank line silently dropped or added. Neither is what "preserved verbatim" promises.
extract_preserved "$notes_rec" > "$tmproot/actual-interior-1.txt"
if diff -q "$expected_interior" "$tmproot/actual-interior-1.txt" >/dev/null 2>&1; then
  ok "preserved notes: the block's interior is BYTE-IDENTICAL to the hand-added text on the FIRST re-run (not just eventually stable)"
else
  bad "preserved notes: the block's interior drifted from the hand-added text on the first re-run — $(diff "$expected_interior" "$tmproot/actual-interior-1.txt" | tr '\n' ' ')"
fi

# POSITION, not just presence: the convention is specifically "right after the header table,
# before the generated body" — a block correctly preserved but relocated (e.g. appended at the
# end of the file) would pass a bare grep -q while violating the convention it exists to hold.
suite_line="$(grep -n '\*\*Suite\*\*' "$notes_rec" | head -1 | cut -d: -f1)"
start_line="$(grep -n 'PRESERVED-NOTES:START' "$notes_rec" | head -1 | cut -d: -f1)"
end_line="$(grep -n 'PRESERVED-NOTES:END' "$notes_rec" | head -1 | cut -d: -f1)"
produced_line="$(grep -n '^Produced by' "$notes_rec" | head -1 | cut -d: -f1)"
if [ -n "$suite_line" ] && [ -n "$start_line" ] && [ -n "$end_line" ] && [ -n "$produced_line" ] \
   && [ "$suite_line" -lt "$start_line" ] && [ "$start_line" -lt "$end_line" ] \
   && [ "$end_line" -lt "$produced_line" ]; then
  ok "preserved notes: the block sits between the header table and the generated body, as the convention states"
else
  bad "preserved notes: the block is not positioned between the header table and the generated body (suite=$suite_line start=$start_line end=$end_line produced=$produced_line)"
fi

# A second re-run must reproduce the SAME bytes again — idempotence beyond "the first re-run
# didn't erase it".
runner_write_record "$results" "$notes_rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-21"
extract_preserved "$notes_rec" > "$tmproot/actual-interior-2.txt"
if diff -q "$tmproot/actual-interior-1.txt" "$tmproot/actual-interior-2.txt" >/dev/null 2>&1; then
  ok "preserved notes: the block's interior is unchanged across a SECOND re-run too"
else
  bad "preserved notes: the block's interior changed between re-run 1 and re-run 2 — not idempotent"
fi
# The re-run still updated the generated parts (new run date), so this is folding, not freezing.
if grep -qF "2026-08-21" "$notes_rec"; then
  ok "preserved notes: the generated body still updates on re-run (this is not a frozen record)"
else
  bad "preserved notes: the re-run did not update the generated run date"
fi
# A record with NO markers (the common case) gets none added — opt-in, not a permanent scaffold.
plain_rec="$tmproot/plain-record.md"
runner_write_record "$results" "$plain_rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-20"
runner_write_record "$results" "$plain_rec" "claude-code" "2.1.237" "/path/to/claude" "2026-08-21"
if grep -qF "PRESERVED-NOTES" "$plain_rec"; then
  bad "preserved notes: an empty marker scaffold was added to a record that never had one"
else
  ok "preserved notes: a record with no notes gets no marker scaffold added"
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ probe lib/runner self-test failed — the suite cannot be trusted to report honestly."
  exit 1
fi
echo "✓ probe lib + runner report honestly on broken inputs"
