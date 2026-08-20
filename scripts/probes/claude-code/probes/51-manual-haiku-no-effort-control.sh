#!/usr/bin/env bash
# O45(f): Haiku has no effort control (extended thinking only), and the harness silently
# ignores an effort level set for it. This is why cheap-worker carries no effort field at all
# — a def that set one would look configured and be inert.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O45(f)' \
  --claim 'Haiku exposes no reasoning-effort control; an effort level set on a Haiku-pinned def is silently ignored.' \
  --observed 'not scriptable headless: '"'"'silently ignored'"'"' offers no signal to assert on — the absence of any effect is exactly what makes it unprobeable.' \
  --procedure 'Check the model documentation for the pinned Haiku version'"'"'s effort support, then set effort on a Haiku def and confirm both that no error is raised and that the recorded thinking-token profile does not move across levels.'
