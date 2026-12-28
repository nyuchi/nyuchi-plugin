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

Issue an API key in the console (platform.nyuchi.com), run
`/plugin configure nyuchi@nyuchi` with its client ID and secret, then restart.
The secret goes to Claude Code's credential store, not into a settings file.

The MCP server reads only that setting. The `NYUCHI_CLIENT_*` variables, a
downloaded credentials file and `nyuchi login` are for code, curl and the CLI,
so the skills' `check-key.sh` checks those, not the key the MCP server holds.

**New:** this repository is public and `mcp.nyuchi.com` is live (checked
2026-12-28). We have not yet tested a full install with a real API key. If
something fails, please [open an issue](https://github.com/nyuchi/nyuchi-plugin/issues).

## Skills are copies

`skills/` is copied from `nyuchi-skills` at the commit in `skills.commit`. Do
not edit it here. To update: `scripts/sync-skills.sh ../nyuchi-skills`, then
raise the version in `.claude-plugin/plugin.json`. Check with `./tests/check.sh`.

## Licence

Apache-2.0.
