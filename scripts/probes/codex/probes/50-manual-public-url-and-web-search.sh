#!/usr/bin/env bash
# Can a PUBLIC URL's content reach a Codex agent — via `web_search` modes rather than a
# sandbox shell fetch?
#
# WHY IT MATTERS: this is the half of the URL-entry question probe 08 deliberately does not
# cover. Probe 08 uses a loopback fixture because that is the only way to hold an unforgeable
# sentinel (rule 4) — a public page's content is something a model can plausibly reconstruct
# from priors, so a probe using one cannot tell retrieval from recall. But the playbook
# question is about a real raw.githubusercontent.com URL, which additionally needs DNS,
# egress, and whichever of `web_search = disabled | cached | indexed | live` is in force. The
# default is "cached": an OpenAI-maintained index with no external access, so a brand-new
# document may be unreachable at the exact moment an install would want to point at it.
#
# Recorded as manual-only so the inventory stays COMPLETE rather than quietly shrinking to
# whatever was easy to automate. A reader must be able to tell "checked and fine" from
# "never checked", and dropping this would erase that difference for the one fact opinionate's
# non-Claude distribution story depends on most.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'Codex URL-entry surface · survey §1 [D] — web_search = disabled|cached|indexed|live, default "cached"' \
  --claim 'A pasted public URL'"'"'s content can reach a Codex agent, and the web_search mode decides whether it does.' \
  --observed 'not scriptable honestly: a public page carries no sentinel this suite controls, so a probe could not distinguish retrieval from a plausible answer reconstructed from the model'"'"'s priors — the tautology rule 4 forbids. Probe 08 measures the sandbox/network half against a loopback fixture with a real sentinel; this is the DNS + egress + web_search half, unmeasured.' \
  --procedure 'Publish a short document at a public URL containing a random token that exists nowhere else and was created after any plausible training cutoff (a gist, or a file in a scratch repo). Then run `codex exec` four times against the same prompt ("fetch <url> and reply with the value after TOKEN=, or UNREACHABLE"), once per mode: -c web_search=disabled, =cached, =indexed, =live. Record which modes return the token. Repeat the "cached" run a day later — a same-day failure and a next-day success is the index-lag fact an install playbook has to state, and it is invisible in a single sitting. Cross-check against the fetch path by re-running with -s workspace-write -c sandbox_workspace_write.network_access=true, which probe 08 already showed opens loopback.'
