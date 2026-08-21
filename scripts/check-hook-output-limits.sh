#!/usr/bin/env bash
# Guardrail: every capped output string an opinionate hook can emit
# (additionalContext, systemMessage, plain stdout) must stay under Claude Code's
# 10,000-character hook-output cap. Over the cap, Claude Code replaces the output
# with a truncated preview + file path, silently dropping the tail — e.g. the
# back third of the main-agent brief. See https://code.claude.com/docs/en/hooks
# ("Hook output strings ... are capped at 10,000 characters").
#
# THE UNIT IS CHARACTERS (Unicode codepoints), NOT BYTES — measured, not assumed, and stated
# here because the difference is invisible until it bites. Opinionate's brief is prose full of
# em dashes and arrows, three bytes each in UTF-8, so chunk 1 sits at ~9.9k characters and just
# over 10k BYTES: on the byte reading this guard would have been green while the most
# load-bearing chunk of every consumer's brief was already being replaced by a preview — the
# exact silent failure M4 exists to prevent, hiding behind the check written to prevent it.
# Probe 25 settled it live on 2.1.237 (9,600 chars / 12,600 bytes arrived whole; 10,400 chars /
# 10,400 bytes lost its tail — so a byte threshold would have to be both above 12,600 and at
# most 10,400): harness-register row
# `cc-hook-output-10k-truncation`, record
# scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md.
# The UNIT is what that probe settles; the CAP constant below is still the documentation's
# 10,000, bracketed by measurement at 9,950 (survives) / 10,400 (does not) and not pinned — a
# 9,950-character sample built to dominate a real chunk-1 emission on all four measures arrived
# whole, which is what licenses the brief's current chunking. Re-verify on a Claude Code upgrade
# like any other harness-pinned fact.
#
# Both counting branches below therefore use jq's `length`, which counts codepoints. The
# plain-stdout branch used `wc -m`, and that was a latent unit bug of exactly the class this
# header now rules on: `wc -m` counts CHARACTERS under a UTF-8 locale and BYTES under LC_ALL=C
# (`printf 'a—b' | wc -m` reads 3 and 5 respectively), so the guard's unit silently depended on
# the environment it ran in — and under C it would have failed a payload the harness delivers
# whole.
#
# Runs each registered command-hook on the main-agent SessionStart path and fails
# fast if any capped field exceeds the limit, so this can't recur inadvertently
# when the brief (or any hook output) grows. Requires jq. Exit 1 on violation.
#
# The CAP applies to EVERY command hook. The non-empty-additionalContext rule
# applies ONLY to BRIEF-DELIVERY hooks (args reference OPINIONATE_MAIN_AGENT.md):
# other hooks (e.g. the Stop context-monitor) are legitimately silent on a
# synthetic no-transcript stdin, so empty output from them is not a failure.
set -uo pipefail
CAP=10000
# The DOCUMENTED cap and the MEASURED bound are two different numbers, and the guard now says which
# one a given chunk is standing on. 10,000 is what the documentation asserts; 9,950 is the largest
# emission anyone has watched arrive whole (probe 25 — 9,950 survives, 10,400 does not; the interval
# between them was never bisected). A chunk in that interval is legal by the docs and unevidenced by
# us: FAILing it would invent a bound nobody measured and force a re-chunk on no evidence, while a
# silent `ok` is how "the docs say 10k" quietly becomes "we measured 10k" — the same laundering the
# register's per-fact currency discipline exists to stop, inside the guard that discipline protects.
# So it WARNs, names the probe, and passes.
PROVEN=9950
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# CONSUMER INTERFACE (task 74's findings P-2/P-3; contract + examples in scripts/README.md,
# held by scripts/test-guards-consumer-interface.sh). This guard is one of the six the Claude Code
# playbook names as the crystallised half of a goal's verification — and a consumer receives none
# of them (they are not in scripts/inline-map.sh), so the only way to run one against a project is
# to point it there from upstream. Two variables do that, and they are the same two on every hook
# guard: METHODOLOGY_DIR is the tree the registrations' `.claude/opinionate/...` args resolve
# against (a consumer's is `<project>/.claude/opinionate`), and HOOKS_FILE is the JSON that
# declares them (upstream: the settings fragment; a consumer: its own `.claude/settings.json`).
METHODOLOGY="${METHODOLOGY_DIR:-$REPO/methodology}"
HOOKS="${HOOKS_FILE:-$METHODOLOGY/hooks/settings.hooks.json}"
STDIN='{"source":"startup","hook_event_name":"SessionStart"}'   # main agent (no agent_id)
fail=0; checked=0; warn=0

[ -f "$HOOKS" ] || { echo "no settings.hooks.json — nothing to check ($HOOKS)"; exit 0; }

while IFS=$'\t' read -r event command argsjson; do
  # Template args carry the consumer-facing ".claude/opinionate/..." path (T-9a, §6.4 — no
  # more ${CLAUDE_PLUGIN_ROOT} rewrite). Swap that consumer prefix for this tree's real
  # methodology/ location so the check exercises the TEMPLATE — deliberately, even though an
  # inlined copy now exists (T-9b): the template is the source of truth, and pointing this at
  # the copy would let a template regression hide behind a stale inline.
  #
  # WHAT THIS DOES *NOT* PROVE, stated because it is easy to assume otherwise: a green here is
  # not a measurement of the inlined copy's output. check-inlined-copies.sh holds the copy
  # byte-identical to the template EXCEPT for the one `opinionate-source:` banner line, and
  # chunk 1's delivered header carries that banner's text — so the copy's chunk 1 differs in
  # length from the template's by the difference between the placeholder and the real stamp.
  # That difference is one short line and the measured headroom is far larger, but it is a
  # residual this check does not close. The live-render probe (21) is what measures the
  # copy's actual delivered chunk sizes against the cap.
  cmd="${command}"
  args=()
  while IFS= read -r a; do args+=("${a/#.claude\/opinionate/$METHODOLOGY}"); done \
    < <(printf '%s' "$argsjson" | jq -r '.[]?')
  out="$(printf '%s' "$STDIN" | "$cmd" "${args[@]}" 2>/dev/null)"
  checked=$((checked + 1))
  is_brief=0
  printf '%s' "$argsjson" | grep -q 'OPINIONATE_MAIN_AGENT.md' && is_brief=1
  if printf '%s' "$out" | jq -e . >/dev/null 2>&1; then
    ac=$(printf '%s' "$out" | jq -r '(.hookSpecificOutput.additionalContext // "") | length')
    sm=$(printf '%s' "$out" | jq -r '(.systemMessage // "") | length')
  else
    # jq, not `wc -m`: same codepoint unit as the JSON branch, in every locale (see header).
    ac=$(printf '%s' "$out" | jq -Rs 'length'); sm=0
  fi
  for pair in "additionalContext=$ac" "systemMessage=$sm"; do
    name="${pair%%=*}"; n="${pair##*=}"
    # A 0-char additionalContext is a FAILURE, not a skip: the brief-delivery output must
    # be non-empty. A missing brief file or an out-of-range chunk arg degrades silently to
    # empty output, which would otherwise pass unnoticed. The systemMessage is legitimately
    # absent on every chunk but the first, so empty there is fine — only enforce non-empty
    # on additionalContext (the brief payload).
    if [ "${n:-0}" -le 0 ]; then
      if [ "$name" = "additionalContext" ] && [ "$is_brief" = 1 ]; then
        printf 'FAIL  %-12s %-17s %6s chars  (empty brief output — missing file or out-of-range chunk?)\n' "$event" "$name" "${n:-0}"; fail=1
      fi
      continue
    fi
    if [ "$n" -gt "$CAP" ]; then
      printf 'FAIL  %-12s %-17s %6s chars  (> %s)\n' "$event" "$name" "$n" "$CAP"; fail=1
    elif [ "$n" -gt "$PROVEN" ]; then
      printf 'WARN  %-12s %-17s %6s chars  (> %s proven, <= %s documented — probe 25 watched %s arrive\n' \
        "$event" "$name" "$n" "$PROVEN" "$CAP" "$PROVEN"
      printf '                                          whole and %s truncate; nothing between them was measured)\n' 10400
      warn=$((warn + 1))
    else
      printf 'ok    %-12s %-17s %6s chars\n' "$event" "$name" "$n"
    fi
  done
done < <(jq -r '
  .hooks | to_entries[] as $e | $e.value[]? as $entry | $entry.hooks[]?
  | select(.type == "command") | [$e.key, .command, ((.args // []) | @json)] | @tsv
' "$HOOKS" | sort -u)

# A registrations file that declares no command hooks must FAIL, never pass. "✓ all 0 hook
# output(s) non-empty and within the cap" is a green line for a project where nothing delivers the
# brief at all — and it is indistinguishable from a real one, which is the whole failure class
# this guard exists inside (task 77, red-first in scripts/test-check-hook-output-limits.sh).
if [ "$checked" -eq 0 ]; then
  echo "FAIL  $HOOKS declares no command hooks — this guard would be checking nothing, and would"
  echo "      report that as a pass"
  fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ hook output invalid — either it exceeds the ${CAP}-CHARACTER cap (Claude Code truncates"
  echo "  it to a preview; trim the source) or a brief-delivery output came back empty"
  echo "  (missing file / out-of-range chunk; the brief would be silently dropped)."
  exit 1
fi
# The SUMMARY LINE has to carry the warning, not just the per-output line above it. CI shows the
# last line, and an unqualified "✓ all N hook output(s) … within the cap" is the same sentence a
# clean run prints — a WARN buried above it is a WARN nobody reads, which would make the whole
# measured band silent in the one place people actually look. Held by the guard's own test.
if [ "$warn" -ne 0 ]; then
  echo "⚠ ${warn} of ${checked} hook output(s) are within the ${CAP}-character DOCUMENTED cap but PAST the"
  echo "  ${PROVEN}-character MEASURED bound — legal by the docs, unevidenced by us. Nothing is over the"
  echo "  cap, so this is not a failure; treat a re-chunk as cheap insurance (probe 25,"
  echo "  harness-register row cc-hook-output-10k-truncation)."
  exit 0
fi
echo "✓ all ${checked} hook output(s) non-empty and within the ${CAP}-character cap"
echo "  (characters = Unicode codepoints, which is the unit Claude Code counts in — probe 25,"
echo "   register row cc-hook-output-10k-truncation. A chunk may exceed ${CAP} BYTES and still"
echo "   be delivered whole; do not re-count this in bytes.)"
