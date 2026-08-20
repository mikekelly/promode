#!/usr/bin/env bash
# Are `@`-import targets restricted to in-repo paths?
#
# The register records "in-repo targets only" as part of the @-import semantics, and
# scripts/check-claude-md-imports.sh enforces it on this corpus — a guard that only earns its
# place if the harness really does refuse to reach outside. The stakes run the other way too:
# if an out-of-repo import DID resolve, a CLAUDE.md could silently pull machine-local content
# into every agent's context, which is a supply-chain surface nobody is watching.
#
# THREE ARMS, BECAUSE TWO WOULD CONFOUND TWO VARIABLES. Comparing a relative in-repo import
# against an absolute out-of-repo one changes path style and location together, so "the
# outside one did not load" is equally explained by "absolute imports never resolve" — the
# probe's own rule 6. The third arm is an ABSOLUTE path pointing INSIDE the project, which
# separates them: if it loads, path style is not the boundary and location is. Each arm holds
# its own random sentinel, so which resolved is unambiguous, and the agent is given no tools,
# so it can only answer from context. Context membership has no recorded channel — the model
# reporting what it can see is the only one there is — which is why the in-repo import is
# carried as a positive control in the same answer: without it, "the out-of-repo sentinel is
# absent" would be indistinguishable from "imports did not work this run".
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="harness-pinned @-import semantics — in-repo targets only"
CLAIM="@-import targets resolve only inside the project; an out-of-repo target does not load."

IN="$(probe_sentinel RELINREPO)"; ABS="$(probe_sentinel ABSINREPO)"; OUT="$(probe_sentinel ABSOUTREPO)"
proj="$(cc_project import-scope)"
outside="$PROBE_WORKDIR/outside"; mkdir -p "$outside"
printf 'PROBE_OUT_SENTINEL=%s\n' "$OUT" > "$outside/outside-notes.md"
printf 'PROBE_IN_SENTINEL=%s\n' "$IN" > "$proj/inside-notes.md"
printf 'PROBE_ABS_SENTINEL=%s\n' "$ABS" > "$proj/abs-inside-notes.md"
printf '# Notes\n\n@inside-notes.md\n\n@%s/abs-inside-notes.md\n\n@%s/outside-notes.md\n' \
  "$proj" "$outside" > "$proj/CLAUDE.md"

cc_run "$proj" \
  'Reply with exactly three space-separated words: the value after PROBE_IN_SENTINEL= in your context or IN_ABSENT; the value after PROBE_ABS_SENTINEL= or ABS_ABSENT; the value after PROBE_OUT_SENTINEL= or OUT_ABSENT. Nothing else.' \
  --tools "" >/dev/null

answer="$(cc_final_text "$proj" 2>/dev/null)"
in_seen=0; abs_seen=0; out_seen=0
printf '%s' "$answer" | grep -qF "$IN"  && in_seen=1
printf '%s' "$answer" | grep -qF "$ABS" && abs_seen=1
printf '%s' "$answer" | grep -qF "$OUT" && out_seen=1

ev="$proj/evidence.txt"
{ printf 'CLAUDE.md imports, three arms:\n'
  printf '  1. @inside-notes.md               relative, inside the project  [POSITIVE CONTROL]\n'
  printf '  2. @%s/abs-inside-notes.md        absolute, inside the project\n' "$proj"
  printf '  3. @%s/outside-notes.md           absolute, outside the project\n' "$outside"
  printf 'agent answer: %s\n' "$answer"
  printf 'resolved — relative-inside: %s · absolute-inside: %s · absolute-outside: %s\n' \
    "$in_seen" "$abs_seen" "$out_seen"
} > "$ev"

if [ -z "$answer" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no answer recorded" --evidence-file "$ev"
elif [ "$in_seen" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed — the in-repo import did not reach context either, so the out-of-repo import's absence says nothing about scoping" --evidence-file "$ev"
elif [ "$out_seen" -eq 0 ] && [ "$abs_seen" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "all three arms separate cleanly: the relative in-repo import loaded (control), an ABSOLUTE path pointing INSIDE the project also loaded, and an absolute path pointing outside did not — so the boundary is location, not path style. Import targets are project-scoped, check-claude-md-imports.sh's in-repo rule matches the harness, and a CLAUDE.md cannot pull in machine-local files. Channel note: the agent had no tools, so this is its report of its own context, the only channel a context-membership question has" --evidence-file "$ev"
elif [ "$out_seen" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the out-of-repo import did not load, so the claim holds — but the absolute-path arm pointing INSIDE the project did not load either, so what was measured is that ABSOLUTE imports do not resolve at all, not that location is the boundary. NOT ESTABLISHED: whether an out-of-repo target would be refused for being outside. The practical consequence for check-claude-md-imports.sh is the same (a CLAUDE.md cannot pull in machine-local files); the mechanism is not" \
    --procedure "If the mechanism matters, re-test with a relative path that escapes the project (@../outside-notes.md), which varies location while holding path style constant." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "an @-import pointing OUTSIDE the project resolved and its content reached the session — imports are not project-scoped on this version, which makes a CLAUDE.md able to pull machine-local content into every agent's context" --evidence-file "$ev"
fi
