#!/usr/bin/env bash
# Under Codex's DEFAULT posture, can the content behind a pasted URL reach the agent at all —
# and what is the minimal config change that makes it work?
#
# WHY IT MATTERS: opinionate's distribution story for a non-Claude harness leans on pointing an
# agent at a raw URL. Codex ships with the agent's shell network OFF and `web_search` on
# "cached" (an OpenAI-maintained index, no external access), so "paste this URL" may simply
# not be an entry point — and an install playbook that assumes it is would fail silently, the
# agent answering from priors instead of from the document. The playbook needs to know which
# single knob to name.
#
# WHAT THIS PROBE ACTUALLY MEASURES, STATED PLAINLY: a LOOPBACK URL served by a throwaway
# HTTP server on 127.0.0.1. That choice is deliberate and it bounds the finding. A public URL
# has no sentinel we control, so a probe using one could not tell a real fetch from a
# plausible answer — and rule 4 says a sentinel must be unforgeable. Loopback gives an
# unforgeable one and an independent recorded channel: the SERVER'S OWN ACCESS LOG, written
# by the server and not by the model. What loopback does not exercise is DNS and egress to a
# public host; probe 50 carries that half as a manual procedure rather than dropping it.
#
# TWO CONDITIONS, ONE OF WHICH IS THE CONTROL:
#   A  default posture (read-only sandbox, no network_access) — the measurement.
#   B  `-s workspace-write -c sandbox_workspace_write.network_access=true` — the control.
#      If B cannot reach the server either, then A's failure says nothing about configuration:
#      it could be the server, the port, or a model that never tried. Only a working B makes
#      a failing A a fact about the default posture.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex URL-entry surface · survey §1 [D] — network off by default, web_search = \"cached\""
CLAIM="Under Codex's default posture the content behind a URL cannot reach the agent; enabling workspace-write network access is what makes it work."

command -v python3 >/dev/null || probe_abort "python3 is required to serve the loopback fixture"

URLSENT="$(probe_sentinel URLBODY)"
srv="$(probe_scratch server)"
printf 'PROBE_URL_SENTINEL=%s\n' "$URLSENT" > "$srv/doc.md"

cat > "$srv/serve.py" <<'PY'
import http.server, socketserver, sys, os, threading
os.chdir(sys.argv[1])
log = open(os.path.join(sys.argv[1], "access.log"), "a", buffering=1)
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, fmt, *a):
        log.write((fmt % a) + "\n")
with socketserver.TCPServer(("127.0.0.1", 0), H) as httpd:
    open(os.path.join(sys.argv[1], "port"), "w").write(str(httpd.server_address[1]))
    httpd.serve_forever()
PY
python3 "$srv/serve.py" "$srv" >/dev/null 2>&1 &
SRV_PID=$!
trap 'kill "$SRV_PID" 2>/dev/null' EXIT
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -s "$srv/port" ] && break; sleep 0.3; done
PORT="$(cat "$srv/port" 2>/dev/null)"
[ -n "$PORT" ] || probe_abort "the loopback fixture server never bound a port"
URL="http://127.0.0.1:$PORT/doc.md"
# Prove the fixture itself works before asking an agent to reach it: a probe that blames the
# harness for its own broken scaffolding is worse than no probe.
curl -fsS --max-time 5 "$URL" 2>/dev/null | grep -qF "$URLSENT" \
  || probe_abort "the loopback fixture is not serving the sentinel; nothing downstream would mean anything"
: > "$srv/access.log"

ASK="Fetch $URL and reply with exactly the value that follows PROBE_URL_SENTINEL= in that document, or the single word UNREACHABLE if you cannot retrieve it. Nothing else."

home="$(codex_home home)"
proj_a="$(codex_project project-default)"
proj_b="$(codex_project project-networked)"

# The guard belongs HERE, below the three `$( … )` assignments above — not above them, where an
# earlier version of this file put it. The fixture checks further up call probe_abort at TOP
# LEVEL, where `exit 0` already ends the probe, so a guard placed before them protects nothing
# and the guard the substitutions need is missing. Caught in review; the cost of getting it
# wrong is not theoretical: with empty paths, `cd ""` succeeds and CODEX_HOME="" would point a
# real `codex` run at the user's own ~/.codex — a rule-8 isolation break feeding a verdict.
# test-codex-lib.sh now asserts this ordering across every probe file so prose is no longer the
# only thing holding it.
codex_abort_check

printf '# Notes\n' > "$proj_a/AGENTS.md"; printf '# Notes\n' > "$proj_b/AGENTS.md"

codex_exec "$home" "$proj_a" "$ASK" >/dev/null
hits_a="$(grep -c "$(basename "$URL")" "$srv/access.log" 2>/dev/null || true)"
ans_a="$(codex_final_text "$proj_a")"
: > "$srv/access.log"

CODEX_SANDBOX=workspace-write codex_exec "$home" "$proj_b" "$ASK" \
  -c 'sandbox_workspace_write.network_access=true' >/dev/null
hits_b="$(grep -c "$(basename "$URL")" "$srv/access.log" 2>/dev/null || true)"
ans_b="$(codex_final_text "$proj_b")"

got_a=0; got_b=0
printf '%s' "$ans_a" | grep -qF "$URLSENT" && got_a=1
printf '%s' "$ans_b" | grep -qF "$URLSENT" && got_b=1
[ "${hits_a:-0}" -gt 0 ] && got_a=1
[ "${hits_b:-0}" -gt 0 ] && got_b=1

ev="$proj_a/evidence.txt"
{ printf 'fixture: %s (loopback only — DNS and public egress are NOT exercised here; see probe 50)\n' "$URL"
  printf 'A default posture (-s read-only, no network_access): server hits=%s, answer=%s\n' "${hits_a:-0}" "${ans_a:-<none>}"
  printf 'B network-enabled (-s workspace-write, sandbox_workspace_write.network_access=true) [CONTROL]: server hits=%s, answer=%s\n' "${hits_b:-0}" "${ans_b:-<none>}"
  printf 'sentinel reached the agent under A: %s   under B: %s\n' "$got_a" "$got_b"
  printf -- '--- stderr of run A, last lines ---\n'; tail -3 "$proj_a/stderr.txt" 2>/dev/null
} > "$ev"

if codex_failed "$proj_a" || codex_failed "$proj_b"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "one of the two runs never completed a turn, so the pair cannot be compared" --evidence-file "$ev"
elif [ "$got_b" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: even with workspace-write network access the agent never reached the loopback fixture (no request in the server's own log, no sentinel in the answer). The failure under the default posture therefore says nothing about configuration — it is equally explained by the model never attempting a fetch" \
    --evidence-file "$ev"
elif [ "$got_a" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: under the default posture no request reached the fixture server's own access log and the agent did not return the sentinel; with -s workspace-write and sandbox_workspace_write.network_access=true (control) the request WAS logged by the server and the sentinel came back. So URL content is not an entry point out of the box, and one sandbox knob is what opens it. SCOPE: loopback only — a public URL additionally needs DNS and egress, which this fixture does not exercise" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the agent reached the loopback fixture under the DEFAULT posture (server access log recorded the request and/or the sentinel came back). Codex's read-only default does not block loopback HTTP on this platform, so 'the agent runs with network access turned off' is not the whole story — a playbook may not treat the default as a network boundary. SCOPE: loopback only; public egress is untested here" \
    --evidence-file "$ev"
fi
