# nyuchi-plugin

The Nyuchi plugin for coding assistants. One install gives you:

- the Nyuchi MCP server (`https://mcp.nyuchi.com/mcp`),
- the skills from [nyuchi-skills](https://github.com/nyuchi/nyuchi-skills),
- the `/nyuchi:nyuchi` command,
- hooks that warn when no key is set and stop accidental writes of a key into a
  project.

## Install (Claude Code)

```text
/plugin marketplace add nyuchi/nyuchi-plugin
/plugin install nyuchi@nyuchi
```

Issue an API key in the console (platform.nyuchi.com). Claude Code asks for the
client ID and secret when you enable the plugin, or run
`/plugin configure nyuchi@nyuchi`, then restart. The secret goes to Claude
Code's credential store, not into a settings file. The MCP server does not read
the `NYUCHI_CLIENT_*` variables or a key saved by `nyuchi login`.

**Not ready for outside users yet:** this repository is private, and
`mcp.nyuchi.com` did not resolve when last checked (2026-12-27).

## Skills are copies

`skills/` is copied from `nyuchi-skills` at the commit in `skills.commit`. Do
not edit it here. To update: `scripts/sync-skills.sh ../nyuchi-skills`, then
raise the version in `.claude-plugin/plugin.json`. Check with `./tests/check.sh`.

## Licence

Apache-2.0.
