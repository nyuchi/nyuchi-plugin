# nyuchi-plugin

Nyuchi's plugin for coding assistants contains two public skills and the Nyuchi MCP server.

- Public skills: `nyuchi-api` and `nyuchi-get-started`, usable without sign-in.
- MCP: `https://mcp.nyuchi.com/mcp` (OAuth-only; sign in with your Nyuchi account).
- The `/nyuchi:nyuchi` command and credential-safety hook for Claude Code.

## Claude Code

```text
/plugin marketplace add nyuchi/nyuchi-plugin
/plugin install nyuchi@nyuchi
```

Restart, open `/mcp`, choose `nyuchi` and sign in with your Nyuchi account.
The client manages its own OAuth token. No API key is needed or accepted by
the MCP plugin. Remove old client-key settings rather than reusing them.

## Codex and ChatGPT

Use the GitHub marketplace for Codex or the portable `plugin.json` and
`mcp.json` package for ChatGPT. Connect to the MCP using account OAuth. The
public skills and API documentation are available independently of sign-in.

## Claude app and Cowork

Add the marketplace under Customize, Plugins, Add marketplace, with
`nyuchi/nyuchi-plugin`, then sign in when asked.

## Direct API developer access

The API and CLI are separate from MCP. Developers who need protected direct
API calls should follow <https://api.nyuchi.com/AUTH.md>. Do not configure a
developer API key in the MCP plugin.

## Skills are copies

`skills/` is copied from [nyuchi-skills](https://github.com/nyuchi/nyuchi-skills)
at the commit in `skills.commit`. Do not edit it here. To update, run
`scripts/sync-skills.sh ../nyuchi-skills` and bump all plugin manifest versions.
Check with `./tests/check.sh`.

## Licence

Apache-2.0.
