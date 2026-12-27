#!/bin/sh
# The copied skills are unedited, the manifests parse, and the credential guard works.
set -eu
cd "$(dirname "$0")/.."

find skills -type f | LC_ALL=C sort | xargs sha256sum | diff - skills.lock \
  || { echo "skills/ differs from skills.lock: change nyuchi-skills, then sync" >&2; exit 1; }

for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json .mcp.json hooks/hooks.json; do
  jq empty "$f"
done

expect() { # expect <exit code> <hook input>
  got=0
  printf '%s' "$2" | sh scripts/guard-credentials.sh 2>/dev/null || got=$?
  [ "$got" = "$1" ] || { echo "guard: expected $1, got $got for $2" >&2; exit 1; }
}
expect 2 '{"tool_input":{"file_path":"/repo/nyuchi-credentials.json","content":"{}"}}'
expect 2 '{"tool_input":{"file_path":"/repo/.env","new_string":"S=nys_abcdefghijklmnop1234"}}'
expect 2 '{"tool_input":{"content":"nyas_abcdefghijklmnop1234"}}'
expect 0 '{"tool_input":{"file_path":"/repo/a.rs","content":"// nys_ prefix docs"}}'
echo "plugin ok"
