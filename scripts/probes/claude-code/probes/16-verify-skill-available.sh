#!/usr/bin/env bash
# Does the harness still ship a BUILT-IN `verify` skill?
#
# V6. The verifier definition drives the real running app through `/verify` and escalates if
# it is unavailable or unfit. That escalation clause is designed as the exception; if the
# skill were renamed or demoted, it would fire on every dispatch instead of never, and
# "tests pass" would quietly creep back in as the standard of proof.
#
# METHOD, AND WHY IT IS NOT A LIVE RUN. The obvious probe — ask a session what skills it can
# see — was tried and discarded: driven models conflate "skills" with MCP tools (one run
# answered COUNT=47 and listed Gmail tools), so the answer measured the model's vocabulary,
# not the harness. Skill availability also has no recorded channel in a headless turn. So
# this probe reads the installed binary instead: deterministic, free, and honest about what
# it can and cannot see.
#
# THE POSITIVE CONTROL IS THE POINT. "grep found nothing" and "the extractor is broken" look
# identical, and a static probe that cannot tell them apart would report every skill as
# missing the day the bundle format changes. So a skill known to be bundled is searched for
# first; if the control does not hit, the probe reports `inconclusive` and asserts nothing.
set -uo pipefail
. "$PROBE_LIB"

REGISTER="V6"
CLAIM="The harness ships a built-in 'verify' skill for driving the running app from the outside."

BIN="${CC_BIN:-$(command -v claude)}"
REAL="$(readlink "$BIN" 2>/dev/null || printf '%s' "$BIN")"
[ -f "$REAL" ] || probe_abort "could not locate the claude binary to inspect"

strings_out="$PROBE_WORKDIR/strings.txt"
strings -a "$REAL" > "$strings_out" 2>/dev/null || probe_abort "could not read strings from the binary"

control=0; target=0
grep -qx 'security-review' "$strings_out" && control=1
grep -qx 'verify' "$strings_out" && target=1
convention="$(grep -F '.claude/skills/verify/SKILL.md' "$strings_out" | head -1)"

ev="$PROBE_WORKDIR/evidence.txt"
{ printf 'binary: %s\n' "$REAL"
  printf 'positive control (bundled skill "security-review" present): %s\n' "$control"
  printf 'bare "verify" token present: %s\n' "$target"
  printf 'project-skill convention string: %s\n' "${convention:-<none>}"
} > "$ev"

if [ "$control" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed — a skill known to be bundled was not found either, so the extraction is broken and nothing can be concluded about 'verify'" \
    --procedure "Open an interactive session and read the skills listing directly; then repair this probe's extraction against the new bundle format." \
    --evidence-file "$ev"
elif [ -n "$convention" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "'verify' is not a bundled skill on this version — the binary treats it as a PROJECT skill at .claude/skills/verify/SKILL.md, written by the built-in run skill on its first successful build-and-drive. V6 names it as the harness's built-in, so the verifier's escalation clause would fire on every dispatch into a repo that has not yet grown one. The register wording and the verifier def both need revisiting" \
    --procedure "Confirm in an interactive session (read the skills listing, and check whether .claude/skills/verify/SKILL.md is what /run produces) before amending V6 in plugins/promode/agents/verifier.md and the register." \
    --evidence-file "$ev"
elif [ "$target" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the token 'verify' appears in the binary but nothing identifies it as a bundled skill — too weak to call either way" \
    --procedure "Open an interactive session and read the skills listing directly." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "no trace of a 'verify' skill in a binary whose bundled-skill control did hit — V6 is routing the verifier at a skill that is not there" \
    --procedure "Open an interactive session and read the skills listing directly before amending V6." \
    --evidence-file "$ev"
fi
