#!/usr/bin/env bash
# T23/T30: the reference-screen venue (claude.ai/design today) and whether it exposes a per-
# file version signal for approval pinning. Ecosystem-pinned rather than harness-pinned — it
# moves on Anthropic product changes, not on a CLI release — and T30's honest-proxy-pin rule
# exists precisely because the venue exposed no per-file etag when last probed.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'T23, T30' \
  --claim 'The reference venue is addressable, deterministically obtainable at an exact version, and its movement is observable.' \
  --observed 'not scriptable from the CLI: the last probe (2026-07-10) found the DesignSync tool exposed to the main session but NOT to subagents, and no per-file version or etag visible.' \
  --procedure 'From an interactive main session with DesignSync available, list a project'"'"'s reference screens, fetch one twice and compare checksums, and check whether any per-file version or etag field is exposed; record the answer in docs/decisions/2026-07-refcon-thinning.md.'
