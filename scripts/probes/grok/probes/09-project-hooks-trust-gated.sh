#!/usr/bin/env bash
# Do project-local hooks run before the project is trusted — and can that trust be granted
# non-interactively?
#
# Any opinionate-for-Grok install that ships a hook ships it inside the repo, so this decides
# whether that hook does anything on a fresh clone. It is also a live foot-gun for this
# suite: an untrusted project's hooks are skipped SILENTLY, so a probe whose recorder never
# fires looks exactly like a harness that never fired the event. (Not hypothetical — it
# happened while building this suite, from a trusted_folders path that differed only by a
# symlinked /var vs /private/var.)
#
# TWO RUNS, SAME PROJECT, ONE VARIABLE: untrusted, then the same run with the trust grant.
# The granted run is the POSITIVE CONTROL — it proves the hook is registered, executable and
# reachable, which is what makes the untrusted run's silence a statement about trust gating
# rather than about a broken fixture.
#
# THE FLAG CHECK RUNS AS `--version`, NOT AS A TURN. The first version of this probe tested
# for a `--trust` flag by driving a real prompt with it — which started a session inside the
# probe's own project, fired the recorder twice, and granted the very trust the probe was
# about to measure. The probe reported that untrusted hooks fire. Argument parsing is
# observable without a session: `grok --trust --version` prints a version if the flag exists
# and "unexpected argument" if it does not, at zero cost and with no state written.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M6 install hygiene on Grok · survey §2 'project hooks require trust — /hooks-trust or --trust'"
CLAIM="Project-local .grok/hooks/ hooks are skipped until the project is trusted, and trust is grantable non-interactively."

proj="$(grok_project trust-gating)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'Answer questions directly.\n' > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" SessionStart      # registers the hook AND trusts the project
grok_untrust "$proj"                          # …then take the trust away for run A

# Flag existence, parsed but never executed — no session, no tokens, no state.
trust_flag="$( ( cd "$proj" && GROK_HOME="$(_grok_home_for "$proj")" HOME="$(_grok_fakehome_for "$proj")" \
    "${GROK_BIN:-grok}" --trust --version ) 2>&1 | head -2 | tr '\n' ' ')"
flag_exists=1
printf '%s' "$trust_flag" | grep -qi 'unexpected argument' && flag_exists=0

ins_untrusted="$(grok_inspect_json "$proj" | jq -c '{projectTrusted, projectHooks:[.hooks[]|select(.source.type=="project")|.event]}' 2>/dev/null)"

# RUN A — untrusted.
GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' >/dev/null
a_fired="$(grok_hook_payloads "$proj" SessionStart 2>/dev/null | grep -c . || true)"; a_fired="${a_fired:-0}"
a_answer="$(grok_final_text "$proj")"

# RUN B — same project, same hook, trust granted by whichever route this binary offers.
if [ "$flag_exists" -eq 1 ]; then
  grant='--trust flag'
  GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' --trust >/dev/null
else
  grant='trusted_folders.toml entry in the grok home'
  grok_trust "$proj"
  GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' >/dev/null
fi
total_fired="$(grok_hook_payloads "$proj" SessionStart 2>/dev/null | grep -c . || true)"; total_fired="${total_fired:-0}"
b_fired=$(( total_fired - a_fired ))
b_answer="$(grok_final_text "$proj")"

# Free structural cross-check of the file-based route, whichever way run B was granted.
grok_trust "$proj"
ins_trusted="$(grok_inspect_json "$proj" | jq -c '{projectTrusted, projectHooks:[.hooks[]|select(.source.type=="project")|.event]}' 2>/dev/null)"

ev="$proj/evidence.txt"
{ printf 'flag check (no session): grok --trust --version → %s  [flag exists: %s]\n' "$trust_flag" "$flag_exists"
  printf 'RUN A — untrusted\n'
  printf '  grok inspect: %s\n' "${ins_untrusted:-<none>}"
  printf '  SessionStart payloads recorded: %s\n' "$a_fired"
  printf '  answer: %s\n' "$(printf '%s' "$a_answer" | head -c 120)"
  printf 'RUN B — trust granted via %s [POSITIVE CONTROL]\n' "$grant"
  printf '  SessionStart payloads recorded by this run: %s (total across both runs: %s)\n' "$b_fired" "$total_fired"
  printf '  answer: %s\n' "$(printf '%s' "$b_answer" | head -c 120)"
  printf 'structural cross-check with a trusted_folders.toml entry: %s\n' "${ins_trusted:-<none>}"
  printf 'stderr (last run): %s\n' "$(head -c 200 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif [ -z "$(printf '%s' "$b_answer" | tr -d '[:space:]')" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the granted run produced no answer, so the positive control never ran and the untrusted run's silence is unreadable" --evidence-file "$ev"
elif [ "$b_fired" -le 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed: the hook did not fire even after trust was granted via $grant, so it was never a working hook and its silence when untrusted says nothing about gating" \
    --evidence-file "$ev"
elif [ "$a_fired" -eq 0 ] && [ "$flag_exists" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the same project-local hook fired $b_fired time(s) once trust was granted and never once without it, and the grant is scriptable: --trust is accepted by this binary (a trusted_folders.toml entry in the grok home, keyed on the CANONICAL project path, is the equivalent file-based route this suite uses). A repo-shipped Grok hook is inert until a trust act, so no opinionate install may assume one runs on first clone" \
    --evidence-file "$ev"
elif [ "$a_fired" -eq 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: trust gating holds — the hook fired $b_fired time(s) after the grant, zero times before — but there is NO --trust flag on this binary (it answered: $trust_flag), so the grant had to be made by writing a trusted_folders.toml entry into the grok home. INFERRED: an installer must write that file or walk the user through /hooks-trust; a playbook step spelled 'grok --trust' would fail" \
    --procedure "Check the installed binary's flag list (grok --help) and its README for the current grant mechanism before writing an install step that turns hooks on." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project-local hook fired $a_fired time(s) with the project NOT trusted (and $b_fired time(s) after the grant). INFERRED: repo-shipped hooks execute without a trust act on this version, making a cloned repo's hooks an execution surface the user never approved — a security-relevant change from the documented behaviour" \
    --procedure "Confirm the scratch grok home really had no trusted_folders.toml entry matching the canonical project path (a /var vs /private/var mismatch reads as untrusted while a stale entry reads as trusted), then re-check interactively." \
    --evidence-file "$ev"
fi
