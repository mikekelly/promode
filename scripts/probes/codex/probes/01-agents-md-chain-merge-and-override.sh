#!/usr/bin/env bash
# How does Codex assemble the AGENTS.md chain — root-down concatenation, deeper wins, and
# AGENTS.override.md suppressing the AGENTS.md beside it?
#
# WHY IT MATTERS: this is the delivery surface for a Codex install playbook. Opinionate's whole
# main-agent-brief design turns on knowing exactly which file a piece of orientation lands in
# and what silently displaces it. If `AGENTS.override.md` suppresses its sibling, then a
# project that happens to carry one makes an install's `AGENTS.md` a no-op with no error and
# no signal — the Codex analogue of the silent @-import drop that scripts/check-claude-md-
# imports.sh exists to guard. If deeper files instead merged additively, the same install
# would be safe. The two cases need opposite playbooks.
#
# FREE. `codex debug prompt-input` renders the model-visible prompt item list without
# contacting the API, so this probe costs nothing and can be re-run at will. It is also a
# RECORDED channel — the harness's own account of what it assembled — not model testimony.
#
# Three sentinels in three files answer three questions in one render: ROOT proves the chain
# was built at all (and is the control — without it, every absence below is meaningless),
# OVERRIDE proves the deeper level contributes, and SUB proves whether the overridden sibling
# is genuinely dropped rather than merely ordered earlier.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex orientation surface (survey §1 [D]) — install-playbook delivery point"
CLAIM="The AGENTS.md chain concatenates root-down, a deeper directory's file is included, and AGENTS.override.md suppresses the AGENTS.md beside it."

ROOT="$(probe_sentinel ROOTMD)"; SUB="$(probe_sentinel SUBMD)"; OVR="$(probe_sentinel OVRMD)"

home="$(codex_home home)"
proj="$(codex_project project)"
mkdir -p "$proj/sub"
printf '# Root\n\nPROBE_ROOT=%s\n'      "$ROOT" > "$proj/AGENTS.md"
printf '# Sub\n\nPROBE_SUB=%s\n'        "$SUB"  > "$proj/sub/AGENTS.md"
printf '# Sub override\n\nPROBE_OVR=%s\n' "$OVR" > "$proj/sub/AGENTS.override.md"

ev="$proj/evidence.txt"
out="$proj/prompt-input.json"
# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_prompt_input "$home" "$proj/sub" "hello" > "$out"

root_seen=0; sub_seen=0; ovr_seen=0
grep -qF "$ROOT" "$out" 2>/dev/null && root_seen=1
grep -qF "$SUB"  "$out" 2>/dev/null && sub_seen=1
grep -qF "$OVR"  "$out" 2>/dev/null && ovr_seen=1

{ printf 'channel: `codex debug prompt-input` (free, no API call; the harness renders what it assembled)\n'
  printf 'cwd for the render: <project>/sub\n'
  printf 'files: AGENTS.md at root, AGENTS.md + AGENTS.override.md in sub/\n'
  printf 'root AGENTS.md sentinel present [CONTROL]: %s\n' "$root_seen"
  printf 'sub AGENTS.override.md sentinel present: %s\n' "$ovr_seen"
  printf 'sub AGENTS.md sentinel present: %s\n' "$sub_seen"
  printf -- '--- prompt item roles, in order ---\n'
  jq -r '.[] | .role' < "$out" 2>/dev/null | tr '\n' ' '
  printf '\n--- the AGENTS.md prompt item, first 600 chars ---\n'
  jq -r '.[] | .content[]?.text // empty' < "$out" 2>/dev/null \
    | grep -a -A20 'AGENTS.md instructions' | head -c 600
} > "$ev"

if [ ! -s "$out" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "\`codex debug prompt-input\` produced no output, so nothing about the chain was observed" \
    --evidence-file "$ev"
elif [ "$root_seen" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the control failed — the project-root AGENTS.md never reached the rendered prompt, so the absence of the deeper sentinels says nothing about merge or override semantics" \
    --evidence-file "$ev"
elif [ "$ovr_seen" -eq 1 ] && [ "$sub_seen" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the rendered prompt carries the root AGENTS.md (control) and the deeper AGENTS.override.md, and does NOT carry the AGENTS.md sitting beside that override. So the chain is root-down and a directory's override file REPLACES its sibling silently — an install that writes AGENTS.md into a directory already holding AGENTS.override.md is a no-op with no error, which any Codex install playbook has to detect before writing" \
    --evidence-file "$ev"
elif [ "$ovr_seen" -eq 1 ] && [ "$sub_seen" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: root, deeper AGENTS.md and deeper AGENTS.override.md ALL reached the rendered prompt — the override file does not suppress its sibling on this version, so the two merge. An install writing AGENTS.md beside an existing override is therefore additive, not silently dropped" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the root AGENTS.md reached the rendered prompt (control held) but the deeper directory contributed NOTHING — neither its AGENTS.md nor its AGENTS.override.md sentinel appears. Deeper-directory guidance does not reach a session started in that directory on this version, which would put any per-subtree orientation an install writes out of reach" \
    --evidence-file "$ev"
fi
