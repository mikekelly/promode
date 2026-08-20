#!/usr/bin/env bash
# O45(e): the Workflow tool's agent() DOES take a per-call effort — the lone exception to
# effort being pinned per definition. It matters because Workflow is the one orchestration
# surface where the pre-baked-rungs design would not be forced; if the Agent tool ever gained
# the same lever, most of the roster's rung-defs become redundant.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O45(e)' \
  --claim 'The Workflow tool'"'"'s agent() accepts a per-call effort, unlike Agent/Task dispatch.' \
  --observed 'not scriptable headless: the Workflow tool is not reachable from a `claude -p` turn in a way a probe can assert on.' \
  --procedure 'In an interactive session with Workflow available, call agent() twice with different effort values and compare the recorded reasoning effort of each child run; or read the Workflow tool schema from the session tool listing and check for an effort field.'
