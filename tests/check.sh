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
k=nys_0123456789abcdef0123456789abcdef0123456789abcdef  # fake, real shape
expect 2 '{"cwd":"/repo","tool_input":{"file_path":"/repo/nyuchi-credentials.json","content":"{}"}}'
expect 2 '{"tool_input":{"file_path":"nyuchi-credentials.json","content":"{}"}}'
expect 2 '{"cwd":"/repo","tool_input":{"file_path":"/repo/nyuchi-credentials-acme-key1.json","content":"{}"}}'
CLAUDE_PROJECT_DIR=/repo expect 2 '{"cwd":"/repo/src","tool_input":{"file_path":"/repo/nyuchi-credentials.json","content":"{}"}}'
expect 2 "{\"tool_input\":{\"file_path\":\"/repo/.env\",\"new_string\":\"S=$k\"}}"
expect 2 "{\"tool_input\":{\"content\":\"nyas_0123456789abcdef0123456789abcdef0123456789abcdef\"}}"
expect 2 "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"echo $k > .env\"}}"
expect 2 "{\"tool_input\":{\"notebook_path\":\"/repo/a.ipynb\",\"new_source\":\"$k\"}}"
expect 0 "{\"tool_input\":{\"file_path\":\"/repo/.env\",\"old_string\":\"S=$k\",\"new_string\":\"S=removed\"}}"
expect 0 '{"cwd":"/repo","tool_input":{"file_path":"/repo/.gitignore","content":"nyuchi-credentials.json"}}'
expect 0 '{"cwd":"/repo","tool_input":{"file_path":"/home/u/.config/nyuchi/nyuchi-credentials.json","content":"{}"}}'
expect 0 '{"tool_input":{"content":"let companys_registered_total = 1; // nys_ prefix docs"}}'

CLAUDE_PLUGIN_OPTION_CLIENT_ID= CLAUDE_PLUGIN_OPTION_CLIENT_SECRET= sh scripts/check-credentials.sh | jq -e .systemMessage >/dev/null
[ -z "$(CLAUDE_PLUGIN_OPTION_CLIENT_ID=a CLAUDE_PLUGIN_OPTION_CLIENT_SECRET=b sh scripts/check-credentials.sh)" ]
echo "plugin ok"
