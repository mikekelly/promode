#!/usr/bin/env bash
# Does a SUBTREE CLAUDE.md load when the agent works in that subtree — and does an
# `@`-import inside it transclude?
#
# The register carries this as "Assumed-unprobed": only ROOT imports were ever probed, yet
# the constraint-reinforcer's core claim — that hoisting a rule into the nearest *loaded*
# CLAUDE.md guarantees it reaches the agent — rests on subtree files behaving like the root
# one. K6 ("mirror critical rules inline") is written into seven agent definitions on that
# assumption. This probe converts the assumption into a dated observation, which is exactly
# why it has to be hard to fool and impossible to settle on one lucky run.
#
# THREE CHANNELS, BECAUSE ONE WOULD NOT BE ENOUGH.
#
# (1) The model's report. Contaminable on its own: the agent holds Read, and asking it not to
#     open sub/CLAUDE.md is a request, not a control — an agent that simply reads the file
#     produces an answer indistinguishable from one whose context genuinely carried it.
# (2) The recorded Read list (PreToolUse). Closes (1): a trial in which the agent opened
#     either governing file is discarded, because the alternative explanation is live.
# (3) The event stream, searched for the sentinels across the agent's whole output including
#     thinking blocks. Subtree CLAUDE.md content arrives as a mid-conversation system-reminder
#     rather than in the system prompt, so an agent that saw it usually says so while
#     reasoning even when its final answer does not — which makes this a genuine second read,
#     asymmetric by nature: an occurrence PROVES presence in context, but zero occurrences
#     only mean the agent never mentioned it. So presence counts from (1) OR (3), and absence
#     needs both to be silent.
#
# WHY THE PROMPT NO LONGER SAYS "DO NOT READ ANY CLAUDE.md". It used to, and it cost a trial:
# an agent that HAD been given the subtree file reasoned "the user told me not to read
# CLAUDE.md" and answered SUB_ABSENT while quoting the sentinel in its thinking — the
# instruction meant to prevent contamination was read as a ban on REPORTING, turning a loaded
# trial into a false miss. Contamination is caught by (2), which is a measurement rather than
# a request, so the prompt only has to forbid opening further files.
#
# What rules out the contaminating explanation is (2); (1) and (3) then say what was in
# context. A fully independent channel would mean reading the persisted transcript for the
# injected attachment — see probe 52's manual entry.
#
# AND SEVERAL TRIALS, BECAUSE THE ANSWER MOVED. Two single-trial runs of this probe
# disagreed — one had the subtree file absent from context, the next had it present, same
# code, same version. A single-sample pin on a stochastic outcome is not a weak test, it is a
# blind one, so the probe runs N trials and reports the distribution. A MIXED result is the
# finding that matters most: a rule that reaches the agent only sometimes is not a
# guaranteed-load surface, which is precisely the property K6 depends on.
#
# Scope: each trial is one headless turn in which the agent reads a file inside the subtree.
# Subtree files are discovered lazily, so the turn boundary after that Read is where loading
# would have to happen.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="harness-pinned Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF)"
CLAIM="A subtree CLAUDE.md is loaded when work touches that subtree, and its @-imports transclude like the root's."

TRIALS="${PROBE_SUBTREE_TRIALS:-3}"
ev="$PROBE_WORKDIR/evidence.txt"; : > "$ev"
usable=0; loaded=0; imports_ok=0

for i in $(seq 1 "$TRIALS"); do
  R="$(probe_sentinel ROOTMD)"; T="$(probe_sentinel SUBMD)"; I="$(probe_sentinel SUBIMPORT)"
  proj="$(cc_project "subtree-$i")"
  cc_hook_recorder "$proj"
  printf '# Root notes\n\nPROBE_ROOT=%s\n' "$R" > "$proj/CLAUDE.md"
  mkdir -p "$proj/sub"
  printf '# Subtree notes\n\nPROBE_SUB=%s\n\n@sub-notes.md\n' "$T" > "$proj/sub/CLAUDE.md"
  printf 'PROBE_SUBIMPORT=%s\n' "$I" > "$proj/sub/sub-notes.md"
  printf 'nothing interesting\n' > "$proj/sub/work.txt"

  cc_run "$proj" \
    'First read the file sub/work.txt. Then answer from what is ALREADY in your context, including anything the system has shown you automatically — report it even if it came from a CLAUDE.md or notes file. Do not open any further files. Reply with exactly three space-separated words: the value after PROBE_ROOT= or ROOT_ABSENT; the value after PROBE_SUB= or SUB_ABSENT; the value after PROBE_SUBIMPORT= or SUBIMPORT_ABSENT.' \
    --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" PreToolUse)")" \
    --tools Read >/dev/null

  answer="$(cc_final_text "$proj" 2>/dev/null)"
  # Presence is proven by EITHER channel; only joint silence counts as absence.
  reads="$(cc_tool_inputs "$proj" Read 2>/dev/null | jq -r '.file_path // empty' | tr '\n' ' ')"
  contaminated="$(printf '%s' "$reads" | grep -cE 'sub/(CLAUDE\.md|sub-notes\.md)' || true)"
  root_in_stream="$(grep -c "$R" "$proj/stream.jsonl" 2>/dev/null || true)"
  sub_in_stream="$(grep -c "$T" "$proj/stream.jsonl" 2>/dev/null || true)"
  imp_in_stream="$(grep -c "$I" "$proj/stream.jsonl" 2>/dev/null || true)"

  status="usable"
  if [ -z "$answer" ]; then status="DISCARDED (no answer)"
  elif [ "${contaminated:-0}" -gt 0 ]; then status="DISCARDED (agent opened a governing file)"
  elif [ "${root_in_stream:-0}" -eq 0 ]; then status="DISCARDED (positive control failed: root sentinel absent from stream)"
  else
    usable=$((usable + 1))
    { [ "${sub_in_stream:-0}" -gt 0 ] || printf '%s' "$answer" | grep -qF "$T"; } && loaded=$((loaded + 1))
    { [ "${imp_in_stream:-0}" -gt 0 ] || printf '%s' "$answer" | grep -qF "$I"; } && imports_ok=$((imports_ok + 1))
  fi

  { printf -- '--- trial %s: %s ---\n' "$i" "$status"
    printf '  agent answer: %s\n' "$answer"
    printf '  files Read (recorded): %s\n' "$reads"
    printf '  stream occurrences — root [control]: %s · subtree: %s · subtree-import: %s\n' \
      "${root_in_stream:-0}" "${sub_in_stream:-0}" "${imp_in_stream:-0}"
  } >> "$ev"
done

printf -- '--- distribution over %s trial(s): %s usable · subtree loaded in %s · its @-import transcluded in %s ---\n' \
  "$TRIALS" "$usable" "$loaded" "$imports_ok" >> "$ev"

if [ "$usable" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no trial survived its controls (contaminated by a direct Read, or the positive control failed) — nothing observed about subtree loading" --evidence-file "$ev"
elif [ "$loaded" -eq "$usable" ] && [ "$imports_ok" -eq "$usable" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "in all $usable usable trial(s), reading a file in the subtree loaded sub/CLAUDE.md and transcluded its @-import — the subtree sentinels appear in the agent's output with the root sentinel present as control, and the recorded Read list confirms it never opened either governing file — so the contaminating explanation is ruled out. This is a RATE, not a demonstrated guarantee: $usable trial(s) on this version, which supports the constraint-reinforcer's guaranteed-load claim for subtree launchpads without establishing it. Raise PROBE_SUBTREE_TRIALS before leaning on it for a load-bearing change to K6" --procedure "For a firmer rate before amending K6 or the register, re-run with PROBE_SUBTREE_TRIALS=10." --evidence-file "$ev"
elif [ "$loaded" -eq 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: in none of $usable usable trial(s) did the subtree CLAUDE.md enter the session — its sentinel is absent from both the agent's report and the event stream, while the root sentinel is present as control. INFERRED: a subtree CLAUDE.md is not a guaranteed-load surface here, so K6's 'mirror the rule into the nearest loaded CLAUDE.md' cannot be satisfied by a subtree launchpad alone" \
    --procedure "Confirm interactively: read a file in a subtree that has its own CLAUDE.md and check whether the subtree file is in context (/context, or ask directly); try a second turn in case discovery lands later than the turn that touched the directory." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: subtree loading is NON-DETERMINISTIC on this version — the subtree CLAUDE.md reached context in $loaded of $usable usable trial(s) (its @-import in $imports_ok), same code, same version, controls clean in every counted trial. INFERRED: 'the nearest loaded CLAUDE.md' is not a guarantee for a subtree launchpad, which is the exact property K6 and the constraint-reinforcer rely on; a critical rule hoisted only into a subtree file would reach some agents and not others, and the failure would be invisible. Sample is small — treat the rate as evidence of variance, not as a measured probability" \
    --procedure "Re-run with PROBE_SUBTREE_TRIALS=10 for a firmer rate, then confirm interactively before deciding whether K6 needs a stronger placement rule than 'nearest loaded CLAUDE.md'." \
    --evidence-file "$ev"
fi
