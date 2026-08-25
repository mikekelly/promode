#!/usr/bin/env bash
# Every citation in an INLINED COPY must resolve in the tree a CONSUMER actually ends up with.
#
# THE DEFECT THIS EXISTS FOR (field audit 2026-08-24, finding I-11 — the first real consumer
# audit): the copies opinionate delivers were written for the upstream repo, where
# `docs/decisions/…`, `goals/GOALS.md` and `scripts/check-*.sh` all exist. A consumer's tree has
# none of them, so a delivered doc's `../../../docs/decisions/x.md` link is a rendered link that
# 404s, and a delivered def's `` `docs/decisions/x.md` `` sends an agent to read a file that is
# not there. **Hash-matching structurally cannot see this class** — every copy is byte-perfect
# against its template; it is the *destination tree* that changed. That is why this is a check of
# its own rather than something `check-inlined-copies.sh` could have caught.
#
# THE RULE, and the two ways a citation is allowed to survive the trip:
#   1. it RESOLVES in the consumer's tree — a sibling doc, another delivered file, or one of the
#      few paths an install itself creates; or
#   2. it is an ABSOLUTE URL — which resolves anywhere, for anyone; or
#   3. it names an upstream node AND the file's `opinionate-source:` banner names the upstream
#      ORIGIN — so the bare path is resolvable as `<origin>/blob/<sha>/<path>`, and the reader is
#      told, on line 1 of the very file they are reading, that these paths are not this project's.
#      The banner is the annotation, and it is chosen over rewriting ~110 citations into inline
#      URLs because it is ONE machine-written line per file against ~7KB of URL boilerplate
#      pasted through the corpus's densest prose (F9, M8) — and because it is *loaded* with the
#      file rather than linked from it (K6: a link is not a load, but line 1 is).
#
# WHY A DETERMINISTIC CHECK IS ADMISSIBLE AT ALL (F11). The rule admits one only for a mechanical
# fact with a silent failure mode an agent cannot observe, and this is both: every affected copy
# was byte-perfect and passed the hash guards, and no agent working upstream can observe the class
# because THE TREE IT FAILS IN DOES NOT EXIST HERE — `docs/decisions/` and `goals/GOALS.md` are
# present, so every citation resolves for every reader in this repo. It took a field audit,
# downstream and after shipping, to see it. What the check itself does is set membership over two
# lists, which is a fact. TWO RULES BELOW ARE JUDGEMENTS, NOT MECHANISM, and are labelled where
# they appear: a markdown link earns no rule-3 rescue, and the brief gets none either. A fork that
# disagrees changes them in the decision node and this follows. Full argument, and what is
# deliberately NOT gated: docs/decisions/2026-08-25-consumer-resolvable-citations.md.
#
# A MARKDOWN LINK GETS NO RULE-3 RESCUE — a JUDGEMENT, not a fact this check measured. A link renders as clickable and promises to go
# somewhere; a backticked path is a name. The banner can tell you a name lives upstream, but it
# cannot stop a link from 404ing — so link targets must satisfy rule 1 or rule 2, full stop.
#
# WHAT IS DELIBERATELY NOT FLAGGED: a path that names no file in the upstream repo at all
# (`src/checkout.ts`, `.../abm-playbook.md`, `docs/product/PERSONAS.md`). Those are either
# illustrations or paths opinionate tells the CONSUMER to create — in both cases the copy is
# right and the tree is simply not there yet. Membership in the upstream repo is the
# discriminator, read from `git ls-files`, so the guard cannot go stale as the repo grows and
# there is no hand-kept "upstream-only" list for a new node to be missing from.
#
# Overrides (for scripts/test-check-consumer-resolvable-citations.sh): CLAUDE_DIR, UPSTREAM_FILES.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
. "$DIR/inline-map.sh"
C="${CLAUDE_DIR:-$REPO/.claude}"

upstream_list="$(mktemp)"; trap 'rm -f "$upstream_list"' EXIT
if [ -n "${UPSTREAM_FILES:-}" ]; then cp "$UPSTREAM_FILES" "$upstream_list"
else git -C "$REPO" ls-files > "$upstream_list"; fi

# The delivered set, plus the handful of paths an install itself puts in the consumer's tree.
# Each of the four is named because the install writes or requires it, never to silence a
# finding: `settings.json` is where the hook registrations are merged; `CLAUDE.md` (with its
# `AGENTS.md` alias) is the graph root the install bootstraps; `ALIGNMENT.md` is the node the
# install writes. Nothing else is exempt.
delivered="$(mktemp)"; consumer="$(mktemp)"
trap 'rm -f "$upstream_list" "$delivered" "$consumer"' EXIT
( cd "$C" && find "${INLINE_OWNED_DIRS[@]}" -type f 2>/dev/null ) | sort > "$delivered"
{ sed 's|^|.claude/|' "$delivered"
  printf '%s\n' .claude/settings.json CLAUDE.md AGENTS.md docs/opinionate/ALIGNMENT.md
} | sort -u > "$consumer"

report="$(mktemp)"; trap 'rm -f "$upstream_list" "$delivered" "$consumer" "$report"' EXIT
while IFS= read -r rel; do
  f="$C/$rel"
  case "$rel" in *.md|*.sh) ;; *) continue ;; esac
  # Does this file's provenance banner name an upstream origin? That is what makes rule 3 apply.
  # THE BRIEF IS THE ONE FILE WHOSE BANNER NEVER REACHES ITS READER, so rule 3 cannot apply to
  # it. A JUDGEMENT (see the F11 note in the header), resting on an observed fact about the hook. Every other copy is read as a file — line 1 included. The brief is read as hook output:
  # opinionate-main-context.sh strips HTML comments from the chunk it emits and re-emits the
  # stamp as a short `source:` line, so the clause naming the upstream origin is gone by the time
  # the main agent sees the text. Its citations must therefore stand on their own (rule 1 or 2).
  case "$rel" in */OPINIONATE_MAIN_AGENT.md|OPINIONATE_MAIN_AGENT.md) origin=0 ;;
    *) if grep -E -- "$INLINE_BANNER_RE" "$f" | grep -qE 'https?://'; then origin=1; else origin=0; fi ;;
  esac
  awk -v rel="$rel" -v origin="$origin" -v CONSUMER="$consumer" -v UPSTREAM="$upstream_list" '
    function norm(p,   parts,n,i,s,out,k) {
      n = split(p, parts, "/"); k = 0
      for (i = 1; i <= n; i++) {
        s = parts[i]
        if (s == "" || s == ".") continue
        if (s == "..") { if (k > 0 && out[k] != "..") k--; else out[++k] = ".." }
        else out[++k] = s
      }
      p = ""; for (i = 1; i <= k; i++) p = p (i > 1 ? "/" : "") out[i]
      return p
    }
    function report(kind, tok) { print rel "\t" FNR "\t" kind "\t" tok }
    function judge(kind, tok,   dir, a, b) {
      if (tok !~ /\//) return
      if (tok ~ /^[a-z][a-z0-9+.-]*:\/\//) return            # rule 2: an absolute URL
      dir = ".claude/" rel; sub(/\/[^\/]*$/, "", dir)
      a = norm(dir "/" tok); b = norm(tok)
      if (a in consumer || b in consumer) return              # rule 1: resolves in the consumer
      if (!(a in upstream) && !(b in upstream)) return        # names no upstream file: not ours
      if (kind == "link") { report("link", tok); return }     # links get no rule-3 rescue
      if (!origin) report("citation", tok)                    # rule 3 unavailable: banner is bare
    }
    BEGIN {
      while ((getline l < CONSUMER) > 0) consumer[l] = 1
      while ((getline l < UPSTREAM) > 0) upstream[l] = 1
    }
    /^[[:space:]]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    {
      s = $0
      while (match(s, /\]\([^)[:space:]]+\)/)) {
        t = substr(s, RSTART + 2, RLENGTH - 3); s = substr(s, RSTART + RLENGTH)
        sub(/#.*$/, "", t); if (t != "") judge("link", t)
      }
      # Backticks are scanned over a line with its markdown LINK CONSTRUCTS removed. The
      # prescribed repair for an unresolvable citation keeps the node name as link text and puts
      # an absolute URL in the target — and that target has already been judged above. Scanning
      # the raw line would re-report the name as a bare path and flag the very citation that was
      # just fixed, leaving the reader no repair that passes. (No apostrophes in this block: the
      # whole awk program is a single-quoted shell string.)
      s = $0
      gsub(/\[[^]]*\]\([^)[:space:]]+\)/, " ", s)
      while (match(s, /`[^`]+`/)) {
        t = substr(s, RSTART + 1, RLENGTH - 2); s = substr(s, RSTART + RLENGTH)
        sub(/[:#][0-9,-]*$/, "", t)
        if (t ~ /^[A-Za-z0-9_.-][A-Za-z0-9_.\/-]*$/ && t ~ /\./) judge("backtick", t)
      }
    }
  ' "$f" >> "$report"
done < "$delivered"

if [ ! -s "$report" ]; then
  n=$(wc -l < "$delivered" | tr -d ' ')
  echo "✓ every citation in all $n delivered file(s) resolves in a consumer tree (or is a URL, or"
  echo "  is an upstream node named by an origin-bearing provenance banner)"
  exit 0
fi
echo "✗ delivered copies cite paths a consumer's tree does not have:"
echo
awk -F'\t' '
  $3 == "link"     { printf "  %s:%s  BROKEN LINK  %s\n", $1, $2, $4 }
  $3 == "citation" && $1 ~ /OPINIONATE_MAIN_AGENT\.md$/ {
      printf "  %s:%s  UNRESOLVABLE %s  (the brief is delivered banner-stripped — no rule-3 rescue)\n", $1, $2, $4; next }
  $3 == "citation" { printf "  %s:%s  UNRESOLVABLE %s  (banner names no upstream origin)\n", $1, $2, $4 }
' "$report"
echo
echo "  Fix a LINK by pointing it at an absolute upstream URL, or at a file that is delivered."
echo "  Fix a CITATION by giving the file an origin-bearing opinionate-source banner (the"
echo "  inliner writes one — re-run ./scripts/inline-methodology.sh)."
exit 1
