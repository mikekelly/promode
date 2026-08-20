#!/usr/bin/env bash
# O6: worktree isolation is right for independent parallel tasks WITH baseRef: head, and
# forbidden for chained work. baseRef decides whether an isolated agent starts from the
# current head or from a stale base — the difference between a clean merge-back and silently
# reverted work.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register O6 \
  --claim 'Worktree isolation honours a baseRef: head setting, so an isolated agent starts from the current head.' \
  --observed 'not scriptable cheaply: asserting on it needs a real git repo with divergent history plus a full isolated agent run, well beyond a probe'"'"'s budget.' \
  --procedure 'In a scratch git repo holding a commit on HEAD that is absent from the default branch, dispatch an agent with isolation: worktree under a settings file setting baseRef: head, and confirm the worktree contains that commit.'
