#!/usr/bin/env bash
# O43(e): the discriminator that separates a genuine user prompt from a hook-forced
# continuation. The advisory must fire at the yield boundary of real work and not on the turn
# its own injection caused — without the discriminator it would advise itself in a loop.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O43(e)' \
  --claim 'A genuine user prompt is distinguishable from a hook-forced continuation in the transcript.' \
  --observed 'not covered headless by this suite: telling the two apart needs the persisted transcript, which the probes deliberately do not keep.' \
  --procedure 'Run probe 06'"'"'s fixture with persistence on and compare the transcript entries for the original prompt against the forced continuation; scripts/replay-context-monitor.sh encodes the current discriminator and is the reference implementation to re-validate against.'
