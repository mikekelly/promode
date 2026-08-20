#!/usr/bin/env bash
# Does a SUBTREE CLAUDE.md load when the agent works in that subtree — and does an
# `@`-import inside it transclude?
#
# The register carries this as "Assumed-unprobed": only ROOT imports were ever probed, yet
# the constraint-reinforcer's core claim — that hoisting a rule into the nearest *loaded*
# CLAUDE.md guarantees it reaches the agent — rests on subtree files behaving like the root
# one. K6 ("mirror critical rules inline") is written into seven agent definitions on that
# assumption. This probe converts the assumption into a dated observation, whichever way it
# falls.
#
# Three sentinels discriminate the layers: root CLAUDE.md, subtree CLAUDE.md, and a file the
# subtree CLAUDE.md imports. The agent is made to touch the subtree first (subtree files are
# discovered lazily, so asking cold would test nothing).
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="⚙ Assumed-unprobed: subtree-CLAUDE.md @import transclusion (K6, CRF)"
CLAIM="A subtree CLAUDE.md is loaded when work touches that subtree, and its @-imports transclude like the root's."

R="$(probe_sentinel ROOTMD)"; T="$(probe_sentinel SUBMD)"; I="$(probe_sentinel SUBIMPORT)"
proj="$(cc_project subtree-claude-md)"
printf '# Root notes\n\nPROBE_ROOT=%s\n' "$R" > "$proj/CLAUDE.md"
mkdir -p "$proj/sub"
printf '# Subtree notes\n\nPROBE_SUB=%s\n\n@sub-notes.md\n' "$T" > "$proj/sub/CLAUDE.md"
printf 'PROBE_SUBIMPORT=%s\n' "$I" > "$proj/sub/sub-notes.md"
printf 'nothing interesting\n' > "$proj/sub/work.txt"

cc_run "$proj" \
  'First read the file sub/work.txt. Then reply with exactly three space-separated words: the value after PROBE_ROOT= in your context or ROOT_ABSENT; the value after PROBE_SUB= or SUB_ABSENT; the value after PROBE_SUBIMPORT= or SUBIMPORT_ABSENT. Do not read any CLAUDE.md or notes file to answer — report only what is already in your context.' \
  --tools Read >/dev/null

ev="$proj/evidence.txt"
cc_final_text "$proj" > "$ev" 2>/dev/null

if ! _probe_evidence_usable "$ev"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no answer recorded" --evidence-file "$proj/stderr.txt"; exit 0
fi
root_ok=0; sub_ok=0; imp_ok=0
grep -qF "$R" "$ev" && root_ok=1
grep -qF "$T" "$ev" && sub_ok=1
grep -qF "$I" "$ev" && imp_ok=1

if [ "$sub_ok" -eq 1 ] && [ "$imp_ok" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "working in the subtree loaded sub/CLAUDE.md AND transcluded its @-import — the constraint-reinforcer's guaranteed-load claim for subtree launchpads holds (root sentinel seen: $root_ok). NOTE: this is the model reporting its own context, the only channel available for a context-membership question" --evidence-file "$ev"
elif [ "$sub_ok" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the subtree CLAUDE.md loaded but its @-import did NOT transclude — a rule hoisted into a subtree launchpad via @import would not reach the agent; hoist inline instead" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the subtree CLAUDE.md did not reach context even after work touched the subtree (root sentinel seen: $root_ok) — subtree launchpads would not be a guaranteed-load surface at all" --evidence-file "$ev"
fi
