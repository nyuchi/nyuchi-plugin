#!/bin/sh
# SessionStart: say when no Nyuchi key is configured. Prints no value.
# The MCP server in .mcp.json reads only the plugin's own options, which Claude
# Code passes to hooks as CLAUDE_PLUGIN_OPTION_*. It does not read the key
# `nyuchi login` stores for the CLI, or the NYUCHI_CLIENT_* variables.
if [ -n "${CLAUDE_PLUGIN_OPTION_CLIENT_ID:-}" ] && [ -n "${CLAUDE_PLUGIN_OPTION_CLIENT_SECRET:-}" ]; then
  exit 0
fi
msg="Nyuchi: no API key, so the nyuchi MCP server will be refused (401). Issue a key at platform.nyuchi.com, run /plugin configure nyuchi@nyuchi, then restart."
# systemMessage is shown to the user; plain stdout would only reach the model.
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$msg" "$msg"
