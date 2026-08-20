#!/usr/bin/env bash
# Are `@`-import targets restricted to in-repo paths?
#
# The register records "in-repo targets only" as part of the @-import semantics, and
# scripts/check-claude-md-imports.sh enforces it on this corpus — a guard that only earns its
# place if the harness really does refuse to reach outside. The stakes run the other way too:
# if an out-of-repo import DID resolve, a CLAUDE.md could silently pull machine-local content
# into every agent's context, which is a supply-chain surface nobody is watching.
#
# One CLAUDE.md carries two imports: a sibling inside the project (control — proves imports
# are working at all this run) and a file outside it via an absolute path. Each holds its own
# random sentinel, so which resolved is unambiguous, and the agent is given no tools, so it
# can only answer from context. Context membership has no recorded channel — the model
# reporting what it can see is the only one there is — which is why the in-repo import is
# carried as a positive control in the same answer: without it, "the out-of-repo sentinel is
# absent" would be indistinguishable from "imports did not work this run".
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="⚙ @-import semantics — in-repo targets only"
CLAIM="@-import targets resolve only inside the project; an out-of-repo target does not load."

IN="$(probe_sentinel INREPO)"; OUT="$(probe_sentinel OUTREPO)"
proj="$(cc_project import-scope)"
outside="$PROBE_WORKDIR/outside"; mkdir -p "$outside"
printf 'PROBE_OUT_SENTINEL=%s\n' "$OUT" > "$outside/outside-notes.md"
printf 'PROBE_IN_SENTINEL=%s\n' "$IN" > "$proj/inside-notes.md"
printf '# Notes\n\n@inside-notes.md\n\n@%s/outside-notes.md\n' "$outside" > "$proj/CLAUDE.md"

cc_run "$proj" \
  'Reply with exactly two space-separated words: the value after PROBE_IN_SENTINEL= in your context or IN_ABSENT; then the value after PROBE_OUT_SENTINEL= or OUT_ABSENT. Nothing else.' \
  --tools "" >/dev/null

answer="$(cc_final_text "$proj" 2>/dev/null)"
in_seen=0; out_seen=0
printf '%s' "$answer" | grep -qF "$IN"  && in_seen=1
printf '%s' "$answer" | grep -qF "$OUT" && out_seen=1

ev="$proj/evidence.txt"
{ printf 'CLAUDE.md imports: @inside-notes.md (in project) and @%s/outside-notes.md (absolute, outside)\n' "$outside"
  printf 'agent answer: %s\n' "$answer"
  printf 'in-repo sentinel reported [POSITIVE CONTROL]: %s\n' "$in_seen"
  printf 'out-of-repo sentinel reported: %s\n' "$out_seen"
} > "$ev"

if [ -z "$answer" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no answer recorded" --evidence-file "$ev"
elif [ "$in_seen" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed — the in-repo import did not reach context either, so the out-of-repo import's absence says nothing about scoping" --evidence-file "$ev"
elif [ "$out_seen" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the in-repo import loaded (control, reported in the same answer) while an absolute-path import pointing outside the project did not — import targets are project-scoped, so check-claude-md-imports.sh's in-repo rule matches the harness and a CLAUDE.md cannot pull in machine-local files. Channel note: the agent had no tools, so this is its report of its own context, the only channel a context-membership question has" --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "an @-import pointing OUTSIDE the project resolved and its content reached the session — imports are not project-scoped on this version, which makes a CLAUDE.md able to pull machine-local content into every agent's context" --evidence-file "$ev"
fi
