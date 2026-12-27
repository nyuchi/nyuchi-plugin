#!/bin/sh
# SessionStart: say when no Nyuchi key is configured. Prints no value.
# The MCP server in .mcp.json reads only these two environment variables, not
# the key `nyuchi login` stores for the CLI.
if [ -n "${NYUCHI_CLIENT_ID:-}" ] && [ -n "${NYUCHI_CLIENT_SECRET:-}" ]; then
  exit 0
fi
msg="Nyuchi: no API key, so the nyuchi MCP server will be refused (401). Issue a key at platform.nyuchi.com, export NYUCHI_CLIENT_ID and NYUCHI_CLIENT_SECRET, then restart."
# systemMessage is shown to the user; plain stdout would only reach the model.
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$msg" "$msg"
