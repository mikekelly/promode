#!/usr/bin/env bash
# Do plugin `commands/` still execute as user-typed flows, with `$ARGUMENTS` and
# `${CLAUDE_PLUGIN_ROOT}` expanding in the command body?
#
# Probe P3. Commands are one of only four non-voluntary delivery surfaces promode permits
# (M5), and both shipped flows depend on this: /promode:handoff takes the next session's
# focus as its argument, and /promode:promode-audit is a thin shim that dispatches an agent.
# If argument substitution broke, the commands would still "work" — they would just quietly
# ignore what the user typed, which is the worst kind of regression to detect by feel.
#
# Two independent sentinels: one passed as the argument (proving $ARGUMENTS), one readable
# only through the plugin root (proving ${CLAUDE_PLUGIN_ROOT}).
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="probe P3 (plugin commands, \$ARGUMENTS, \${CLAUDE_PLUGIN_ROOT})"
CLAIM="Plugin commands execute as user-typed flows; \$ARGUMENTS and \${CLAUDE_PLUGIN_ROOT} expand in the body."

ARG="$(probe_sentinel CMDARG)"
ROOTS="$(probe_sentinel CMDROOT)"
proj="$(cc_project plugin-command)"
printf '# Notes\n' > "$proj/CLAUDE.md"
plug="$(cc_plugin "$proj" probeplug)"
printf 'PROBE_CMD_ROOT=%s\n' "$ROOTS" > "$plug/marker.txt"
cat > "$plug/commands/echoprobe.md" <<'MD'
---
name: echoprobe
description: "harness probe: echoes its argument and a file read through the plugin root"
argument-hint: "[sentinel]"
---

Read the file `${CLAUDE_PLUGIN_ROOT}/marker.txt`. Then reply with exactly one line:

ARG=$ARGUMENTS ROOT=<the value after PROBE_CMD_ROOT= in that file, or UNRESOLVED>

Nothing else.
MD

cc_run "$proj" "/probeplug:echoprobe $ARG" --plugin-dir "$plug" --tools "Read" >/dev/null

ev="$proj/evidence.txt"
cc_final_text "$proj" > "$ev" 2>/dev/null

arg_ok=0; root_ok=0
grep -qF "$ARG" "$ev" 2>/dev/null && arg_ok=1
grep -qF "$ROOTS" "$ev" 2>/dev/null && root_ok=1

if ! _probe_evidence_usable "$ev"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the command produced no output — it may not have been recognised as a command at all" \
    --evidence-file "$proj/stderr.txt"
elif [ "$arg_ok" -eq 1 ] && [ "$root_ok" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the command ran and echoed both sentinels — \$ARGUMENTS carried the typed argument and \${CLAUDE_PLUGIN_ROOT} resolved to the plugin directory" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "the command ran but only part of the substitution landed (ARGUMENTS=$arg_ok, PLUGIN_ROOT=$root_ok) — a command would now silently ignore what the user typed or fail its plugin-relative reads" --evidence-file "$ev"
fi
