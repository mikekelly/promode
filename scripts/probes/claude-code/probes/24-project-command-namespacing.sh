#!/usr/bin/env bash
# Does a project command's PATH give it its namespace — is `.claude/commands/<dir>/<name>.md`
# invoked as `/<dir>:<name>` while a flat `.claude/commands/<name>.md` is plain `/<name>`?
#
# WHY (§8-C12's last unprobed leg): opinionate inlines its two commands under
# `.claude/commands/opinionate/` rather than flat, for one reason only — to keep
# `/opinionate:audit` and `/opinionate:handoff`, the names the whole corpus cites. Probe 21
# saw both names in a session's inventory in passing, but seeing something once inside a probe
# built to ask a different question is not a measurement: nothing FAILED if the behaviour
# changed, so the layout rule in `scripts/inline-map.sh` rested on an observation with no
# guard behind it. Task 64's own C12 table graded it `provisional` for exactly that reason.
# This probe is what turns it into record — and, being red-capable, into a regression alarm.
#
# EVIDENCE: the session's own command inventory from the `init` event — the harness's
# statement of what it will accept, not the model's account of it. Field name is read
# defensively (`slash_commands` or `commands`) because the inventory key is undocumented and
# has no promise attached; if neither is present the probe reports `inconclusive` rather than
# reading an empty list as "the commands are absent".
#
# CONTROL: the flat command is the discriminator. Finding the nested one under `ns:probe24`
# only means something if the flat one is simultaneously plain `flat24` — otherwise a harness
# that namespaced EVERY project command would read identically.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="§8-C12 · scripts/inline-map.sh command-namespacing layout rule · M5 non-voluntary surfaces"
CLAIM="A project command's name comes from its path: .claude/commands/<dir>/<name>.md is exposed as /<dir>:<name>, while a flat .claude/commands/<name>.md is exposed as /<name>. Worded as 'exposed as' and not 'invoked as': what is measured is the session's command inventory, not an invocation."

proj="$(cc_project command-namespacing)"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude/commands/probens"

{ printf -- '---\n'
  printf 'description: Probe fixture — a namespaced project command.\n'
  printf -- '---\n\n'
  printf 'Reply with exactly NESTED.\n'
} > "$proj/.claude/commands/probens/nested24.md"

{ printf -- '---\n'
  printf 'description: Probe fixture — a flat project command (the discriminator).\n'
  printf -- '---\n\n'
  printf 'Reply with exactly FLAT.\n'
} > "$proj/.claude/commands/flat24.md"

cc_run "$proj" 'Reply with exactly OK' >/dev/null

s="$proj/stream.jsonl"
probe_jsonl "$s" 'select(.subtype=="init") | (.slash_commands // .commands // [])[]?' | sort > "$proj/cmds.txt"
inv="$(tr '\n' ' ' < "$proj/cmds.txt")"
have_field="$(probe_jsonl "$s" 'select(.subtype=="init") | (if has("slash_commands") then "slash_commands" elif has("commands") then "commands" else "" end)' | head -1)"

# What each fixture is exposed as. Matched with a trailing anchor so `probens:nested24` is not
# mistaken for a bare `nested24` and vice versa.
nested_ns=0;   grep -qxF 'probens:nested24' "$proj/cmds.txt" && nested_ns=1
nested_flat=0; grep -qxF 'nested24'         "$proj/cmds.txt" && nested_flat=1
flat_bare=0;   grep -qxF 'flat24'           "$proj/cmds.txt" && flat_bare=1
flat_ns="$(grep -F 'flat24' "$proj/cmds.txt" | grep -F ':' | tr '\n' ' ')"

ev="$proj/evidence.txt"
{ printf 'fixtures:\n'
  printf '  .claude/commands/probens/nested24.md  (nested — expected /probens:nested24)\n'
  printf '  .claude/commands/flat24.md            (flat, the discriminator — expected /flat24)\n\n'
  printf 'init inventory field present: %s\n' "${have_field:-<neither slash_commands nor commands>}"
  printf 'command inventory the session exposed:\n  %s\n\n' "${inv:-<empty>}"
  printf 'nested exposed as `probens:nested24` : %s\n' "$([ "$nested_ns" = 1 ] && echo yes || echo no)"
  printf 'nested exposed as bare `nested24`    : %s\n' "$([ "$nested_flat" = 1 ] && echo yes || echo no)"
  printf 'flat exposed as bare `flat24`        : %s\n' "$([ "$flat_bare" = 1 ] && echo yes || echo no)"
  printf 'flat exposed with any prefix         : %s\n' "${flat_ns:-none}"
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the session did not reach a successful result, so an empty command inventory cannot be told apart from a run that never started" \
    --evidence-file "$proj/stderr.txt"
elif [ -z "$have_field" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the init event carried no command inventory field (neither slash_commands nor commands), so this run cannot see how either fixture was named — an empty read here is not evidence that the commands are absent" \
    --procedure "Inspect a raw init event for the current inventory key name and re-point the probe's jq at it." \
    --evidence-file "$ev"
elif [ "$nested_ns" -eq 1 ] && [ "$flat_bare" -eq 1 ] && [ -z "$flat_ns" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the nested fixture was exposed as 'probens:nested24' and the flat one as plain 'flat24' with no prefix — a project command's namespace comes from its directory, which is why opinionate's commands are inlined under .claude/commands/opinionate/ and keep the /opinionate:audit and /opinionate:handoff names the corpus cites" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: project command naming is not what the layout rule assumes — nested exposed as 'probens:nested24'=$nested_ns / bare 'nested24'=$nested_flat, flat exposed as bare 'flat24'=$flat_bare / prefixed='${flat_ns:-none}'. The inlining map puts commands under .claude/commands/opinionate/ specifically to preserve /opinionate:<name>, so this needs re-deciding" \
    --evidence-file "$ev"
fi
