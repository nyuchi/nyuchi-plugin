#!/bin/sh
# Fail if what the plugin ships changed since <base> and its version did not.
#   scripts/check-version.sh origin/main
set -eu
base=${1:?usage: check-version.sh <base ref>}
cd "$(dirname "$0")/.."
git diff --quiet "$base...HEAD" -- .mcp.json commands hooks skills scripts/check-credentials.sh scripts/guard-credentials.sh && exit 0
old=$(git show "$base:.claude-plugin/plugin.json" | jq -r .version)
new=$(jq -r .version .claude-plugin/plugin.json)
[ "$old" != "$new" ] || { echo "plugin content changed: raise version in .claude-plugin/plugin.json (still $old)" >&2; exit 1; }
