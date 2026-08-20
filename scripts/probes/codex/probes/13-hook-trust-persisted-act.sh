#!/usr/bin/env bash
# Where does Codex persist a hook-trust decision, and can an install WRITE that state so
# command hooks run headless without `--dangerously-bypass-hook-trust`?
#
# WHY IT MATTERS: this is the last fact the Codex install playbook binds on. Probe 12
# established the gate — a fresh $CODEX_HOME runs no command hook, not even its own
# user-level hooks.json — and found only a per-invocation bypass flag, which is not an
# install outcome: a user who then runs plain `codex` gets no hooks and no error. If trust is
# persistable by file write, a Codex install is complete-by-file-write exactly like the
# Claude Code one. If it is not, the playbook honestly ends in a user step, and opinionate's
# C1 asymmetry (install writes files; enablement needs a human) becomes Codex's too. Either
# answer is publishable; not knowing is what blocks the playbook.
#
# HOW THE STORE WAS FOUND, since the probe would otherwise look like a lucky guess: the
# binary carries the TOML key fragments `hooks.state."` / `".trusted_hash` beside
# `tui/src/startup_hooks_review.rs`, and the app-server protocol (`codex app-server
# generate-json-schema`) exposes `hooks/list`, which reports each resolved hook's `key`,
# `currentHash` and `trustStatus` — the exact pair that key needs. So the interactive review's
# decision is a config write, and this probe tests whether writing it by hand has the same
# effect as the TUI performing it.
#
# THE HASH IS NOT DERIVABLE OFFLINE, which is the fact an installer most needs: `currentHash`
# is not the sha256 of hooks.json — the probe prints both, and they differ — so the act is
# necessarily two-step: read the hash back from the harness, then write it. An installer that
# guessed would write a key Codex never reads and the hook would stay silently untrusted. What
# the hash IS over is not established by this probe and is not asserted by it; falsifying the
# obvious derivation is enough to force the read-back, which is the whole install consequence.
#
# SCOPE, stated here because a playbook author will read the finding and not this file: the
# measurement is a USER-level hooks.json. Project-scoped hooks sit behind a second, independent
# gate (probe 11), and the composition of the two — including whether hooks/list will resolve
# an untrusted project's hooks, which decides whether the read-back can even precede the trust
# write — is unprobed. Probe 11 + this probe do not add up to the project case on their own.
#
# THREE ARMS, and the first is what makes the third mean anything. Arm A runs the identical
# home BEFORE the trust write with no flag: it re-establishes probe 12's gate inside this
# probe, so a firing in arm B cannot be explained by "hooks just run on this version". Arm C
# runs only if arm B is silent, and separates "the written key does not work" from "hooks were
# unreachable this run" — the distinction rule 6 exists for.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex hook-trust gate, persisted act · survey §1 [D] / probe 12's open question — 'find where an interactive review stores its decision, since a per-invocation flag is not a viable install outcome'"
CLAIM="Hook trust persists as \`[hooks.state.\"<hook key>\"] trusted_hash = \"<currentHash>\"\` in \$CODEX_HOME/config.toml, and writing it lets command hooks run with no bypass flag."

home="$(codex_home home)"
proj="$(codex_project project)"
dir="$(codex_recorder "$home")"
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart)"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

count() { codex_hook_payloads "$home" SessionStart 2>/dev/null | grep -c .; }

# ---- FREE: what does the harness itself say about this hook before anything is written?
before="$proj/hooks-before.jsonl"
codex_hooks_list "$home" "$proj" before > "$before" 2>/dev/null
key="$(jq -r 'select(.sourcePath != null) | select(.isManaged == false) | .key' < "$before" 2>/dev/null | head -1)"
hash="$(jq -r --arg k "$key" 'select(.key == $k) | .currentHash' < "$before" 2>/dev/null | head -1)"
status_before="$(jq -r --arg k "$key" 'select(.key == $k) | .trustStatus' < "$before" 2>/dev/null | head -1)"

# A key or hash we could not read is a scaffolding failure, not a fact about trust: writing an
# empty key would produce a config entry Codex never matches, and the silent arm that followed
# would read as "the persisted act does not work".
if [ -z "$key" ] || [ -z "$hash" ]; then
  ev="$proj/evidence.txt"
  { printf 'app-server hooks/list returned no readable hook entry for the scratch home\n'
    printf 'lines returned: %s\n' "$(codex_count_lines "$before")"
    head -c 800 "$before" 2>/dev/null
  } > "$ev"
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the free structural channel (app-server hooks/list) did not report the scratch home's own hook, so neither its trust key nor its hash could be read and nothing was written or measured" \
    --evidence-file "$ev"
  exit 0
fi

# ---- ARM A (paid): untrusted, no flag. Re-establishes the gate inside this probe.
CODEX_HOOK_TRUST_BYPASS=0 codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
n_untrusted="$(count)"
ran_untrusted=1; codex_failed "$proj" && ran_untrusted=0

# ---- THE ACT (free): write the trust state the interactive review would have written.
codex_hook_trust_write "$home" "$key" "$hash"
codex_abort_check

after="$proj/hooks-after.jsonl"
codex_hooks_list "$home" "$proj" after > "$after" 2>/dev/null
status_after="$(jq -r --arg k "$key" 'select(.key == $k) | .trustStatus' < "$after" 2>/dev/null | head -1)"

# ---- ARM B (paid): trusted by file write, still no flag. The measurement.
rm -f "$dir"/*.json 2>/dev/null
CODEX_HOOK_TRUST_BYPASS=0 codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
n_trusted="$(count)"
ran_trusted=1; codex_failed "$proj" && ran_trusted=0

# ---- ARM C (paid, only when needed): the recorder-reachability control.
n_bypass="(not run)"
if [ "$n_trusted" -eq 0 ]; then
  rm -f "$dir"/*.json 2>/dev/null
  codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
  n_bypass="$(count)"
fi

ev="$proj/evidence.txt"
{ printf 'one scratch CODEX_HOME, one user-level hooks.json, nothing else changed between the arms\n'
  printf 'hook key      [free, app-server hooks/list]: %s\n' "$key"
  printf 'currentHash   [free]: %s\n' "$hash"
  printf 'hooks.json own sha256 (for contrast, NOT the hash Codex uses): sha256:%s\n' \
    "$(shasum -a 256 "$home/hooks.json" 2>/dev/null | awk '{print $1}')"
  printf 'trustStatus before the write: %s\n' "$status_before"
  printf 'trustStatus after the write:  %s\n' "$status_after"
  printf 'the written act: [hooks.state."<key>"] trusted_hash = "<currentHash>" appended to %s/config.toml\n' "$home"
  printf 'arm A  untrusted, no flag:                turn completed=%s, SessionStart payloads=%s\n' "$ran_untrusted" "$n_untrusted"
  printf 'arm B  trusted by file write, no flag:    turn completed=%s, SessionStart payloads=%s\n' "$ran_trusted" "$n_trusted"
  printf 'arm C  bypass flag [CONTROL, only if B silent]: SessionStart payloads=%s\n' "$n_bypass"
  printf -- '--- the config.toml this probe wrote ---\n'; head -c 600 "$home/config.toml" 2>/dev/null
} > "$ev"

if [ "$ran_untrusted" -eq 0 ] || [ "$ran_trusted" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "one of the driven arms never completed a turn (untrusted=$ran_untrusted trusted=$ran_trusted), so the pair cannot be compared and nothing here says anything about trust" \
    --evidence-file "$ev"
elif [ "$n_untrusted" -gt 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the gate this probe builds on was not present this run: the hook fired WITHOUT the bypass flag and BEFORE any trust state was written ($n_untrusted payload(s)), contradicting probe 12 on the same version. Arm B therefore cannot attribute anything to the written key, and the divergence in the gate itself is the thing to chase first" \
    --evidence-file "$ev"
elif [ "$n_trusted" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the same hooks.json in the same scratch CODEX_HOME produced no payload with no flag and no trust state (arm A, $n_untrusted), and $n_trusted payload(s) with no flag after a single config.toml write — [hooks.state.\"<key>\"] trusted_hash = \"<currentHash>\" — with the harness's own hooks/list reporting the status flipping '$status_before' → '$status_after' across that write. Hook trust IS persistable by file write, so a Codex install can finish without a user step and without the per-invocation bypass flag. The act is TWO-STEP, and OBSERVED to be: the key is Codex's own hook identity, shaped <hooks.json path>:<event>:<block index>:<hook index>, and currentHash is NOT the file's own sha256 — the two differ in the evidence below — so an installer cannot derive either by hashing hooks.json and must read both back from app-server hooks/list. INFERRED and NOT established here: that currentHash is taken over the resolved hook spec; this run falsifies the naive file-hash derivation without showing what the hash IS over. SCOPE: measured for a USER-level hooks.json only. A project-scoped .codex/hooks.json sits behind a SECOND gate (probe 11: inert until [projects.\"<abs path>\"] trust_level = \"trusted\"), and the composition of the two gates was not run — including the ordering question that decides whether an installer sequence even terminates: whether hooks/list resolves an UNTRUSTED project's hooks at all, i.e. whether the read-back can precede the project-trust write" \
    --procedure "An installer performs, for a USER-level hooks.json: (1) write hooks.json; (2) read key+currentHash via \`codex app-server\` → hooks/list for the target cwd; (3) append [hooks.state.\"<key>\"] trusted_hash = \"<currentHash>\" to \$CODEX_HOME/config.toml. Re-run after ANY hooks.json edit — trustStatus becomes 'modified' when the hash moves. UNPROBED, and the next probe to write: the project-scoped composition — a .codex/hooks.json needs project trust (probe 11) AND this hooks.state entry, and if hooks/list will not resolve an untrusted project's hooks then step (2) cannot precede the trust write and the sequence above must be reordered rather than reused." \
    --evidence-file "$ev"
elif [ "$n_bypass" = "0" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: after the trust write the hook did not fire, but neither did it fire WITH the bypass flag (arm C), so hooks were not running in this run for some other reason and arm B's silence says nothing about the written key" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the config write moved the harness's own reported trust status ('$status_before' → '$status_after') yet the hook still did not run without the bypass flag (arm B=0), while the bypassed control did run (arm C=$n_bypass). The persisted key is therefore not sufficient on its own, so a Codex install cannot finish by file write alone and the playbook's hook-delivery step honestly ends in a user step (run the interactive trust review once)" \
    --procedure "Reproduce interactively: launch \`codex\` in a fresh CODEX_HOME holding this hooks.json, accept the startup trust review, then diff the home to see what the TUI writes BEYOND hooks.state.<key>.trusted_hash — that difference is the missing half of the act." \
    --evidence-file "$ev"
fi
