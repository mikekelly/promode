#!/usr/bin/env bash
# The register records that @-imported content appends as a LABELLED BLOCK after the CLAUDE.md
# body, rather than being spliced in at the @-line. It matters for authoring: prose in
# CLAUDE.md that reads as if the imported text follows immediately ("the rules below", an
# @-line mid-sentence) will be wrong about its own layout, and opinionate's root CLAUDE.md places
# its register import deliberately.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'harness-pinned @-import semantics — labelled-block placement' \
  --claim '@-imported content is appended as a labelled block after the CLAUDE.md body, not spliced in at the @-line.' \
  --observed 'not separated headless from mere presence: probe 02 proves the imported content ARRIVES, but its position and labelling live in the assembled system context, which no hook payload or stream event exposes. Asking the model to describe its own context layout would be testimony about formatting — the weakest channel this suite has.' \
  --procedure 'In an interactive session run /context (or ask for the memory section verbatim) on a project whose CLAUDE.md has body text after the @-line, and check whether the imported content appears at the @-line or as a labelled block after the body.'
