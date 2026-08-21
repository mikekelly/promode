# `.claude/` — dated note (2026-08-20, T-9a)

`settings.json`'s `enabledPlugins: { "opinionate@opinionate": true }` entry is **stale**: T-9a
(`docs/design/2026-08-20-multiharness-architecture.md` §6.4, rev 7 owner ruling) retired every
plugin manifest opinionate shipped — `.claude-plugin/marketplace.json` (root) and
`methodology/.claude-plugin/plugin.json` are both gone, so there is no `opinionate@opinionate`
pairing left for this entry to resolve against.

**Left in place deliberately, not half-fixed here.** T-9a's own scope is the relayout and
packaging removal (`methodology/`, template fragments, guard retargeting) — it explicitly does
NOT include this repo's own cutover into a real project-resident `.claude/` install. That
cutover is **T-9b** (`tasks/64-this-repo-cutover.md`): it writes `.claude/agents/`,
`.claude/commands/`, `.claude/opinionate/{OPINIONATE_MAIN_AGENT.md, hooks/, scripts/}` from the
`methodology/` templates by real copy, merges `methodology/hooks/settings.hooks.json`'s
registrations into this file's `hooks` block, and removes the now-meaningless
`enabledPlugins` entry as part of that same landing — not before, so this repo is never left
half-installed (no working plugin, no working inlined copy either) in the gap between the two
tasks.

Until T-9b lands: this stale entry registers nothing (both manifests are deleted) and must not be read as "the plugin still works here". `/opinionate:audit` and this repo's own `SessionStart` brief delivery are **not reachable in this checkout at all right now** — `.claude/settings.json` has no `hooks` key and the template fragment's args point at `.claude/opinionate/...`, which does not exist until task 64 inlines it (see root `CLAUDE.md` §"Where the brief + hook live").
