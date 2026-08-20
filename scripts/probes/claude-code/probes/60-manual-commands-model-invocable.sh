#!/usr/bin/env bash
# Probe P4: plugin commands stay model-visible and model-invocable — they share the merged
# listing and Skill-tool machinery with skills — so moving a capability from skills/ to
# commands/ changes the convention, not the description tax. That residual tax is bought
# deliberately for /opinionate:handoff's proactive trigger.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'probe P4' \
  --claim 'Plugin commands stay model-visible and model-invocable, not merely user-typed.' \
  --observed 'not separated headless from user invocation: probe 12 proves a command EXECUTES when typed; proving the model can choose it unprompted needs a listing observation this suite does not make.' \
  --procedure 'Ask a session to list its available skills and commands and confirm plugin commands appear with their descriptions; then give a prompt matching a command'"'"'s description without typing the slash form and see whether it is invoked.'
