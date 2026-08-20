#!/usr/bin/env bash
# Probe P2: background fan-out INSIDE a subagent works, but the children's task notifications
# also bubble to the root session, duplicated. That single observation is why the auditor fans
# out as a foreground parallel batch, and why fire-and-forget stays a main-agent-only
# protocol.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'probe P2' \
  --claim 'Background fan-out inside a subagent bubbles duplicate task notifications to the root session.' \
  --observed 'not asserted headless here: the duplication is a root-session notification effect. Probe 13 covers the capability (nested dispatch) but not the notification behaviour.' \
  --procedure 'In an interactive session, dispatch an agent that itself spawns two BACKGROUND children, and watch whether the root session receives their completion notifications alongside the parent'"'"'s.'
