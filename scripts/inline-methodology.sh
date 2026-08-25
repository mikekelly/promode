#!/usr/bin/env bash
# Write (or re-write) this repo's own `.claude/` install from the `methodology/` templates —
# the dev-loop half of the dogfood (rev 7 §6.4 / §8-C11).
#
# THIS REPO IS ITS OWN FIRST CONSUMER. The install is a REAL COPY, never a symlink: a
# symlinked dogfood eats a different meal than it serves, so the framework would be running
# something no consumer runs. The price is the step this script exists to make cheap — edit
# the template under `methodology/`, run this, and the change is live in your NEXT session.
# Editing `.claude/` directly is the mistake: `scripts/check-inlined-copies.sh` fails loudly
# on it in CI, by design.
#
# NOT a substitute for the CC playbook (T-4b) — that teaches an agent to do this in any
# consumer repo, from a fetched upstream, recording the result in that repo's alignment node.
# This is the same desired-state written as a local script because THIS repo re-runs it every
# time a template changes (K4: a repeatable operational procedure prefers a script).
#
# WHAT IT IS SAFE TO RUN AGAINST, and what that safety rests on. It is written for this repo,
# but it is also the only executable realisation of `scripts/inline-map.sh`, and both the
# playbook and `docs/opinionate/alignment-node.md` point a consumer at that map — so it gets
# run on real projects, and it is written to be safe there: **it writes only the paths the map
# names, and deletes only files carrying its own `opinionate-source:` banner.** A project's own
# files are never touched, in any directory, whether or not the map owns that directory
# (task 75, after task 74's finding P-1). What it still does NOT do is a consumer install:
# no upstream fetch, no pinned SHA, no alignment node, no judgement about what the project
# already has — that is the playbook's job, and this script is one step inside it.
#
# What it does, desired-state and idempotent (running it twice is a no-op):
#   1. every mapped template -> its `.claude/` destination (scripts/inline-map.sh owns the map)
#   2. each copy stamped with the C8 provenance banner: `<tag> (<short sha>, <date>)`, taken
#      from the CURRENT checkout — SHA is the truth, the tag is the human label. A copy whose
#      body already matches its template is LEFT ALONE, banner included: its stamp names the
#      upstream state it was actually taken from, which is the only reading of the banner that
#      means anything. Re-stamping unchanged files with today's SHA would make every commit
#      produce a 46-file diff of nothing but banners, drowning the real change — and it would
#      be a lie besides, claiming a file was refreshed from a revision it never saw.
#   3. orphans removed from the map-owned dirs — but ONLY files carrying the opinionate
#      banner, because ownership is the banner and never the directory. A retired template
#      must not leave its copy behind (M6); a project's own file in a shared dir like
#      `.claude/agents/` must never be touched (task 74's finding P-1), and a banner-carrying
#      file a human has edited is reported, not deleted. See the step itself for the why.
#   4. `methodology/hooks/settings.hooks.json` MERGED into `.claude/settings.json` (per-event
#      replace, other events and all non-hook keys preserved), and the retired plugin form's
#      `enabledPlugins` entry dropped
#
# Verify with: ./scripts/check-inlined-copies.sh   (or the whole suite, ./scripts/check-hooks.sh)
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
. "$DIR/inline-map.sh"

# This script takes NO arguments — the source/dest trees are overridden for testing via the
# METHODOLOGY_DIR / CLAUDE_DIR env vars (see the note above), never via a flag. An unrecognised
# argument used to be silently ignored (79's reviewer): `inline-methodology.sh --write-manifest`
# ran the inliner and reported success while never touching the alignment-node manifest that
# flag actually belongs to (scripts/check-alignment-node.sh), which is the worst shape a typo can
# take — a plausible-looking command that quietly did something else. Reject it loud instead, and
# name the real two-command procedure so the exit message is also the fix.
#
# `--help`/`-h` gets the SAME usage text but exits 0: it is a request, not a mistake, and a
# reader who asks for help should not see a failure exit (round-2 review, non-blocking note 1).
usage() {
  cat >&2 <<USAGE
usage: $(basename "${BASH_SOURCE[0]}")
  Takes no arguments. Writes methodology/ templates into .claude/ and merges the hook fragment
  into .claude/settings.json (see the header of this file for what it does and does not do).
$1
  This is ONE HALF of the re-inline procedure (RUNBOOKS.md:33). The two commands, in order:
      ./scripts/inline-methodology.sh
      ./scripts/check-alignment-node.sh --write-manifest
  The second command owns --write-manifest and every other alignment-node flag; this script
  owns none.
USAGE
}
case "${1:-}" in
  --help|-h)
    usage ""
    exit 0
    ;;
esac
if [ "$#" -gt 0 ]; then
  usage "
  Unrecognised argument(s): $*
"
  exit 2
fi

# Overrides exist for the test harness (scripts/test-inline-methodology-merge.sh), which must
# be able to drive the real merge logic without writing into the real tree; defaults are the
# real tree. Testing a copy of the logic would test the copy.
M="${METHODOLOGY_DIR:-$REPO/methodology}"
C="${CLAUDE_DIR:-$REPO/.claude}"
FRAGMENT="$M/hooks/settings.hooks.json"
SETTINGS="$C/settings.json"

command -v jq >/dev/null || { echo "jq is required"; exit 2; }

# --- the stamp -------------------------------------------------------------
# SHA is the truth; the tag is the human label (§6.4). An untagged checkout says so rather
# than inventing a version — the same honesty rule the uninlined template's placeholder
# follows. `-dirty` matters: a copy taken from an uncommitted tree is not reproducible from
# its SHA, and the banner must not pretend otherwise.
sha="$(git -C "$REPO" rev-parse --short HEAD 2>/dev/null || echo 'no-git')"
git -C "$REPO" diff --quiet HEAD -- "$M" 2>/dev/null || sha="$sha-dirty"
tag="$(git -C "$REPO" describe --tags --abbrev=0 2>/dev/null || echo 'untagged')"
date="$(date +%Y-%m-%d)"

# THE STAMP ALSO CARRIES THE UPSTREAM ORIGIN, and says what it is for. A copy leaves the repo
# where `docs/decisions/…`, `goals/GOALS.md` and `scripts/check-*.sh` all exist and lands in a
# tree that has none of them, so every repo-relative path the corpus cites arrives
# unresolvable — 37 such citations plus 3 hard-broken relative links in the first real consumer
# audit (2026-08-24, finding I-11). **Hash-matching structurally cannot see that class**: every
# copy was byte-perfect against its template; it is the destination tree that changed.
#
# The banner is where it gets answered, rather than rewriting ~110 citations into inline URLs
# through the corpus's densest prose. Two reasons, both load-bearing. It is ONE machine-written
# line per file instead of ~7KB of URL boilerplate no human would keep correct (F9, M8) — and it
# is a line the reader has ALREADY LOADED, because it is line 1 of the file they are reading,
# where a "see upstream" note filed elsewhere would be a link, and a link is not a load (K6).
#
# The origin is read from the checkout's own remote, never hardcoded: opinionate's lifecycle is
# fork → modify → re-apply (M0), so a fork's copies must point at the FORK, which is the one
# place its edited opinions actually live. No remote means nobody can resolve those paths, and
# the banner says exactly that rather than inventing an address —
# scripts/check-consumer-resolvable-citations.sh then fails, which is the honest outcome.
origin="$(git -C "$REPO" remote get-url origin 2>/dev/null || true)"
# Normalise to a browsable https URL. Order matters in the scp-style case: strip `git@` FIRST,
# then turn the host/path colon into a slash, and only then prepend the scheme — replacing the
# first colon while the scheme is already on the front eats the scheme's own colon and yields
# `https///host:path` (caught red by test-inline-methodology-merge.sh's `https?://` assertion).
case "$origin" in
  "")        origin="(no git remote configured)" ;;
  git@*:*)   origin="${origin#git@}"; origin="https://${origin/://}" ;;
  ssh://*)   origin="${origin#ssh://}"; origin="https://${origin#git@}" ;;
  *)         : ;;
esac
origin="${origin%.git}"
ORIGIN_CLAUSE=" — upstream $origin ; repo-relative paths cited here are upstream's, not this project's"
STAMP="$tag ($sha, $date)$ORIGIN_CLAUSE"
echo "stamping: opinionate-source: $STAMP"

# --- 1+2: copy and stamp ---------------------------------------------------
mapped="$(mktemp)"; trap 'rm -f "$mapped"' EXIT
n=0; kept=0
while IFS=$'\t' read -r src dst; do
  [ -n "${src:-}" ] || continue
  printf '%s\n' "$dst" >> "$mapped"
  out="$C/$dst"
  mkdir -p "$(dirname "$out")"
  # Unchanged body -> keep the existing copy and its existing stamp (see note 2 in the header).
  if [ -f "$out" ] && [ ! -L "$out" ] \
     && diff -q <(grep -Ev -- "$INLINE_BANNER_RE" "$src") <(grep -Ev -- "$INLINE_BANNER_RE" "$out") >/dev/null 2>&1 \
     && ! grep -E -- "$INLINE_BANNER_RE" "$out" | grep -q -- "$INLINE_PLACEHOLDER"; then
    # ...but a stamp in the OLD FORMAT is upgraded in place first. The origin clause is a fact
    # about the BANNER'S FORMAT, not about which revision the bytes came from, so the two rules
    # do not actually conflict: rewrite the clause, keep the tag/SHA/date exactly as found.
    # Without this the clause would only ever reach copies whose bodies happened to change —
    # 3 of 46 on the reconcile that introduced it, leaving 43 files citing paths no consumer can
    # resolve. Re-stamping them with today's SHA instead would buy the clause with a lie about
    # provenance, which is the one thing the banner exists to tell the truth about.
    if ! grep -E -- "$INLINE_BANNER_RE" "$out" | grep -q -- ' — upstream '; then
      up="$(mktemp)"
      awk -v clause="$ORIGIN_CLAUSE" -v re="$INLINE_BANNER_RE" '
        !done && $0 ~ re {
          closer = ($0 ~ /-->[[:space:]]*$/)
          sub(/[[:space:]]*-->[[:space:]]*$/, "")
          $0 = $0 clause (closer ? " -->" : "")
          done = 1
        }
        { print }
      ' "$out" > "$up" && cat "$up" > "$out"
      rm -f "$up"
      echo "upgraded banner (origin clause added, provenance kept): $dst"
    fi
    n=$((n + 1)); kept=$((kept + 1)); continue
  fi
  rm -f "$out"
  # Replace the placeholder in place, wherever the template put it: the banner is an HTML
  # comment in markdown, a `#` comment in shell, and sits after the YAML frontmatter in a def
  # (line 1 must stay `---`), so a positional rewrite would corrupt one of the three forms.
  awk -v stamp="$STAMP" -v re="$INLINE_BANNER_RE" '
    !done && $0 ~ re {
      sub(/opinionate-source:.*$/, "opinionate-source: " stamp)
      # markdown banners are HTML comments — put the closer back if we ate it
      if ($0 ~ /^[[:space:]]*<!--/ && $0 !~ /-->[[:space:]]*$/) $0 = $0 " -->"
      done = 1
    }
    { print }
  ' "$src" > "$out"
  [ -x "$src" ] && chmod +x "$out"
  n=$((n + 1))
done < <(inline_map "$M")

# --- 3: orphans — OWNERSHIP IS THE BANNER, NEVER THE DIRECTORY --------------
# This sweep is the only part of the script that deletes, so it is the only part whose worst
# outcome cannot be undone by re-running it. It walks the map-owned dirs, but a directory is
# NOT a claim of ownership: `.claude/agents/` is SHARED — the harness reads every def in it,
# opinionate's and the project's alike — so "unmapped file in an owned dir" was never a
# statement about who wrote the file. Task 74's first real-consumer run proved the cost:
# seeded with a real project's own `agents/argent-environment-inspector.md` and
# `agents/references/quality-control-checklist.md`, the old sweep removed both (finding P-1).
# That is INSTALL.md §7 rule 4 breached by the writer the runbook points at — "never discard
# project knowledge merely because it is not opinionate's".
#
# The C8 provenance banner is the real claim of ownership: the inliner stamps it on everything
# it writes, and on nothing else. So the sweep deletes only what it can PROVE it wrote:
#   - no banner                -> the project's own file. Leave it, and say nothing about it:
#                                 a writer that narrated every project file it walked past
#                                 would bury the two lines that matter.
#   - exactly one real stamp   -> an opinionate copy whose template retired upstream. Remove
#                                 it (M6's stale-artifact rule, which is what this step is for).
#   - a banner that is not one -> two stamps, or the `unstamped` placeholder: a human placed or
#     clean stamp                edited this by hand. REPORT it and move on. Judging a touched
#                                 copy is the drift guard's job and the human's call, and the
#                                 costs are asymmetric — a stale file left behind is noise some
#                                 guard will name, a deleted one is lost work.
#   - a symlink                 -> the inliner writes real copies only (the guard fails on a
#                                 symlink for exactly that reason), so a symlink here is not
#                                 ours whatever it points at. Report, never follow, never delete.
banner_count() { grep -Ec -- "$INLINE_BANNER_RE" "$1" 2>/dev/null || true; }

for d in "${INLINE_OWNED_DIRS[@]}"; do
  [ -d "$C/$d" ] || continue
  while IFS= read -r f; do
    rel="${f#$C/}"
    grep -qxF -- "$rel" "$mapped" && continue
    if [ -L "$f" ]; then
      echo "keeping (a symlink is not a copy this script wrote): $rel"; continue
    fi
    b="$(banner_count "$f")"
    [ "${b:-0}" -eq 0 ] && continue   # the project's own file — not ours, and not our business
    if [ "${b:-0}" -ne 1 ] || grep -E -- "$INLINE_BANNER_RE" "$f" | grep -q -- "$INLINE_PLACEHOLDER"; then
      echo "keeping (opinionate banner, but hand-placed or hand-edited — reporting, not removing): $rel"
      continue
    fi
    echo "removing orphan: $rel"
    rm -f "$f"
  done < <(find "$C/$d" -type f -o -type l)
  # Pruning an EMPTY directory discards nothing: git cannot record an empty directory, so one
  # can never be committed project content. It is only the shape left behind by a removal.
  find "$C/$d" -type d -empty -delete 2>/dev/null || true
done

# --- 4: settings ------------------------------------------------------------
# TWO BLOCKS, TWO OPPOSITE MERGE RULES, because they answer to different owners.
#
# `.hooks` — opinionate's, written VERBATIM per event it declares. A half-registered brief is a
# broken install that announces nothing (the tail simply stops arriving), so there is no room here
# for a project to hold a different opinion about which chunks get delivered. Events the fragment
# does not name are left exactly as they are: they are the project's.
#
# `.recommended` — the project's, FILLED ONLY WHERE THE PROJECT HAS SAID NOTHING. These are the
# settings README's "Recommended settings" section has always asked a human to paste in by hand:
# `worktree.baseRef: "head"` (O6 — default worktrees fork from the repo's DEFAULT branch, a stale
# tree missing your work) and the in-repo auto-memory keys (O35 — the capture buffer belongs in the
# repo, versioned). An opinion a human has to remember to apply is not tracked, it is re-litigated
# every session (M0), which is why they move into the install. But they are RECOMMENDED, and that
# word has to survive contact with the merge: a project that set `baseRef: "default"` on purpose
# made a choice, and an install that silently flipped it would be the file-ownership violation the
# rev-6 conduct rule forbids, pointed the other way. Divergence is the audit's to judge and the
# human's to settle — never the writer's to overwrite.
#
# The fill is per LEAF PATH, not per top-level key: a project with `worktree: {someOtherKey: 1}`
# and no `baseRef` gets `baseRef` and keeps its key. Presence is the test, never truthiness — a
# recommendation explicitly set to `false` is a decision, and a truthiness test would re-enable it
# on every reconcile. Held by scripts/test-inline-methodology-merge.sh, both directions.
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp="$(mktemp)"
# A FAILED MERGE IS FATAL, and it has to be said explicitly. `jq ... > "$tmp" && mv ...` hid a
# failure twice: `&&` short-circuits the `mv`, and a non-final `&&` member does not trip `set -e`
# either — so a jq parse error (an invalid consumer settings.json, or an invalid fragment) left
# settings.json untouched while this script exited 0 and printed "merged hook registrations into
# …". That is the worst shape an install failure can take: the brief is never delivered, and the
# run reports success. Held red-first by scripts/test-inline-methodology-merge.sh, which also
# asserts the file is left exactly as it was rather than half-written.
jqerr="$(mktemp)"
if ! jq --slurpfile frag "$FRAGMENT" '
  def fill_absent_leaves($src):
    reduce ($src | paths(scalars)) as $p (.;
      if getpath($p) == null then setpath($p; $src | getpath($p)) else . end);
  .hooks = ((.hooks // {}) + $frag[0].hooks)
  | fill_absent_leaves($frag[0].recommended // {})
  | del(.enabledPlugins)
' "$SETTINGS" > "$tmp" 2>"$jqerr"; then
  rm -f "$tmp"
  # NAME THE REACHABLE CAUSE FIRST, JSON VALIDITY SECOND. Both files being syntactically valid
  # JSON does not make the merge possible: `fill_absent_leaves` walks the fragment's
  # `recommended` leaves and calls `setpath` through the consumer's matching path, and a leaf
  # the fragment expects as an object — `worktree`, say — being a scalar or array in the
  # consumer's settings.json is a real, reachable jq runtime error ("Cannot index string with
  # string ..."), not a parse failure. Saying "not valid JSON" here sends the reader to check
  # syntax that was never broken, past the file that actually needs a decision (rename the
  # colliding key, or drop the leaf). So: check each file's own validity first, and only blame
  # validity for the file that is actually invalid; when both parse cleanly, name the type
  # collision as the likely cause and hand back jq's own error, which usually names the leaf.
  if ! jq -e . "$SETTINGS" >/dev/null 2>&1; then
    echo "FATAL: could not merge $FRAGMENT into $SETTINGS — $SETTINGS is not valid JSON." >&2
  elif ! jq -e . "$FRAGMENT" >/dev/null 2>&1; then
    echo "FATAL: could not merge $FRAGMENT into $SETTINGS — $FRAGMENT is not valid JSON." >&2
  else
    echo "FATAL: could not merge $FRAGMENT into $SETTINGS — both files are valid JSON. The" >&2
    echo "       likely cause is a TYPE COLLISION: a key the fragment expects to fill as an" >&2
    echo "       object (e.g. \`worktree\`) is a scalar or array in $SETTINGS, or vice versa." >&2
    echo "       jq's own error: $(cat "$jqerr")" >&2
  fi
  rm -f "$jqerr"
  echo "       NOTHING was written to $SETTINGS, so no hook is registered and the brief will not" >&2
  echo "       be delivered. Fix the colliding key (or the JSON) and re-run; do not read the" >&2
  echo "       file copies above as a successful install." >&2
  exit 1
fi
rm -f "$jqerr"
mv "$tmp" "$SETTINGS"

echo "inlined $n file(s) into ${C#$REPO/} ($((n - kept)) written/re-stamped, $kept already current) + merged hook registrations into ${SETTINGS#$REPO/}"
