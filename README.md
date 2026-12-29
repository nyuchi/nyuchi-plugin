# nyuchi-plugin

The Nyuchi plugin for coding assistants. One install gives you:

- the Nyuchi MCP server (`https://mcp.nyuchi.com/mcp`),
- the skills from [nyuchi-skills](https://github.com/nyuchi/nyuchi-skills),
- the `/nyuchi:nyuchi` command,
- a hook that stops accidental writes of a key into a project.

## Install (Claude Code)

```text
/plugin marketplace add nyuchi/nyuchi-plugin
/plugin install nyuchi@nyuchi
```

Restart, then open `/mcp`, choose `nyuchi` and sign in with your Nyuchi account.
Your browser asks you to approve access, and Claude Code gets and renews its own
token. There is no key to create or paste. Sign in once at platform.nyuchi.com
first if you do not have an account yet.

## Using an API key instead

For scripts and machines with no browser, issue a key in the console
(platform.nyuchi.com), run `/plugin configure nyuchi@nyuchi` with its client ID
and secret, then restart. The secret goes to Claude Code's credential store, not
into a settings file. A key that is set is used in place of signing in.

The MCP server reads only that setting. The `NYUCHI_CLIENT_*` variables, a
downloaded credentials file and `nyuchi login` are for code, curl and the CLI,
so the skills' `check-key.sh` checks those, not the key the MCP server holds.
"Connected" with a key only means a key was sent, not that it is valid.

## Claude app and Cowork

Add the marketplace under Customize, Plugins, Add marketplace, with
`nyuchi/nyuchi-plugin`, then sign in when the app asks.

## Skills are copies

`skills/` is copied from `nyuchi-skills` at the commit in `skills.commit`. Do
not edit it here. To update: `scripts/sync-skills.sh ../nyuchi-skills`, then
raise the version in `.claude-plugin/plugin.json`. Check with `./tests/check.sh`.

## Licence

Apache-2.0.
