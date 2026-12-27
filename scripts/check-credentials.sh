#!/bin/sh
# SessionStart: say whether a Nyuchi key is configured. Prints no value.
if [ -n "${NYUCHI_CLIENT_ID:-}" ] && [ -n "${NYUCHI_CLIENT_SECRET:-}" ]; then
  exit 0
fi
echo "Nyuchi: no API key in NYUCHI_CLIENT_ID / NYUCHI_CLIENT_SECRET, so the nyuchi MCP server will be refused (401). Issue a key in the console (platform.nyuchi.com) and export both variables, or run \`nyuchi login --api-key\`."
