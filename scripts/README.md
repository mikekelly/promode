# `scripts/` — the guards, and how to point one at a consumer project

These are **upstream's** crystallised checks: the invariants this repo turned from prose into
something that fails a build. `./scripts/check-hooks.sh` runs the whole suite (it is what CI runs,
[`.github/workflows/hook-output-limits.yml`](../.github/workflows/hook-output-limits.yml)).

Two facts about them that a consumer needs stated plainly, because the first real reconcile
(task 74) found both of them only by reading source:

1. **A consumer receives none of these.** They are not in
   [`scripts/inline-map.sh`](inline-map.sh), so an install does not copy them. That is deliberate —
   a guard is one *realisation* of a check, and a project that derived its install writes its own
   (architecture §0.5). What is required is that the check is **replayable**, not that it is this
   file.
2. **So the only way to run one against a project is to point it there from upstream**, with the
   project checked out somewhere and this repo checked out somewhere else. Every guard the Claude
   Code playbook tells a **consumer to run** takes the same shape of environment override for
   exactly that, and this section is the one place the shape is written down. That quantifier is
   narrower than "every guard the playbook names", deliberately and not as a hedge: the playbook
   also names `check-claude-md-imports.sh` and `check-inlined-copies.sh`, and both are
   **framework-dev-only** — the first guards this repo's own `@`-import lane (a consumer never
   makes the register ambient, so there is nothing there to check), the second guards this repo's
   own inlined copy against its `methodology/` source (a consumer's realisation is checked by its
   alignment node instead). [`check-consumer-resolvable-citations.sh`](check-consumer-resolvable-citations.sh)
   is framework-dev-only for a different reason, and one worth saying out loud because its name
   invites the opposite guess: it asks whether **upstream** is shipping copies that cite paths a
   consumer will not have, so it earns its keep before the install, not after. A consumer whose
   install came from a fixed upstream is right by construction, and pointing it at a project would
   also judge that project's *derived* files — which are the project's, not opinionate's (owner
   ruling 4). Decision: [`docs/decisions/2026-08-25-consumer-resolvable-citations.md`](../docs/decisions/2026-08-25-consumer-resolvable-citations.md).
   None of the three has a consumer invocation because none has a consumer question, which is why
   none has a row in the table below.
   `scripts/test-guards-consumer-interface.sh` holds the rest to it: for each of those guards it
   runs the documented invocation against a synthetic consumer, then **breaks the consumer and
   asserts the guard fails** — without that half, a green
   line is equally consistent with a guard that ignored the overrides and re-checked this repo,
   which is the state task 74 found them in (its findings P-2 and P-3).

## Running these guards against a consumer project

Set `UP=` to this repo's checkout and `PROJ=` to the project being audited.

| guard | what it answers about the project | invocation |
|---|---|---|
| [`check-hook-output-limits.sh`](check-hook-output-limits.sh) | does every registered hook emit a non-empty payload under the 10,000-**character** cap? | `METHODOLOGY_DIR=$PROJ/.claude/opinionate HOOKS_FILE=$PROJ/.claude/settings.json $UP/scripts/check-hook-output-limits.sh` |
| [`check-hook-chunk-registration.sh`](check-hook-chunk-registration.sh) | is the brief registered chunk-for-chunk, in every matcher, so no tail is silently dropped? | same two variables |
| [`check-hook-chunk-boundaries.sh`](check-hook-chunk-boundaries.sh) | does every `<!-- CHUNK -->` marker sit on a section boundary — first non-blank line of each chunk the REAL delivery hook actually emits a `## ` heading, no marker inside a fenced block? | `METHODOLOGY_DIR=$PROJ/.claude/opinionate $UP/scripts/check-hook-chunk-boundaries.sh` (no `HOOKS_FILE` — this guard invokes the hook directly off `METHODOLOGY_DIR`, not through settings.json registrations) |
| [`check-hook-agent-gating.sh`](check-hook-agent-gating.sh) | is the brief withheld from a subagent-shaped payload and delivered to a main-agent-shaped one? | same two variables |
| [`check-hook-on-harness-guard.sh`](check-hook-on-harness-guard.sh) | does every hook script exit 0 silently on a payload from another harness (§8-C3)? | same two variables |
| [`check-component-frontmatter.sh`](check-component-frontmatter.sh) | do the installed defs and commands carry frontmatter the harness can route on? | `AGENTS_DIR=$PROJ/.claude/agents COMMANDS_DIR=$PROJ/.claude/commands/opinionate $UP/scripts/check-component-frontmatter.sh` |
| [`check-no-plugin-prefixed-agent-names.sh`](check-no-plugin-prefixed-agent-names.sh) | does anything dispatch an agent by a colon-prefixed name the harness cannot resolve? | `CORPUS_ROOT=$PROJ CORPUS_SURFACE=".claude CLAUDE.md" COMMANDS_DIR=$PROJ/.claude/commands/opinionate $UP/scripts/check-no-plugin-prefixed-agent-names.sh` |
| [`check-alignment-node.sh`](check-alignment-node.sh) | is every claim in the project's alignment node true right now? | `REPO_ROOT=$PROJ NODE_FILE=$PROJ/docs/opinionate/ALIGNMENT.md CLAUDE_DIR=$PROJ/.claude GOALS_FILE=$UP/goals/GOALS.md INSTALL_FILE=$UP/INSTALL.md METHODOLOGY_DIR=$UP/methodology $UP/scripts/check-alignment-node.sh` |

**The variables, and why they are the ones they are.**

- `METHODOLOGY_DIR` — the tree that the hook registrations' `.claude/opinionate/...` argument
  paths resolve against. Upstream that is `methodology/`; in a project that copied, its inlined
  tree **is** `.claude/opinionate/`, so pointing this at it makes every path in the project's own
  settings resolve to the project's own files. `BRIEF_FILE` defaults off it, which is why a
  consumer run needs no third variable.
- `HOOKS_FILE` — the JSON that declares the registrations. Upstream that is the fragment
  (`methodology/hooks/settings.hooks.json`); in a project it is its own `.claude/settings.json`,
  which the install merged the fragment into. Both have the same `.hooks` shape, which is why one
  variable covers both readings.
- `CORPUS_SURFACE` — the ROOT-relative paths to scan, space-separated. A project has no
  `methodology/`, `runbooks/` or `goals/` tree of its own, so upstream's default list would abort.
  Every named entry must exist and contribute readable files: that assertion is what stops an
  override from quietly narrowing the scan to nothing.
- `NODE_FILE` — the alignment node's path. It is an override, not a constant, because **the node
  follows the project's own graph root**: a project whose knowledge graph is rooted at
  `knowledge/` does not get a competing top-level `docs/` tree created for opinionate's benefit
  (K1 "integrate, don't fence"; [`INSTALL.md`](../INSTALL.md) §9,
  [the node spec](../docs/opinionate/alignment-node.md)).

**What a green line here does and does not mean.** These are static checks. They read files and
run hook scripts on synthetic payloads; none of them opens a session, so none of them is the
*external evidence* a goal needs to reach `install: verified` (INSTALL.md §8). A guard passing
says the artifact is well-formed, not that the mechanism fired.

## The guards' own guards

Several `test-*.sh` files here test a *checker*, not the corpus — because a checker whose
extractor silently matches nothing reports every claim sound while checking none, and that green
is indistinguishable from a real one. `check-hooks.sh` runs them; its header says which and why.
