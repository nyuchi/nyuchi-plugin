#!/bin/sh
# The copied skills are unedited, the manifests parse, and the credential guard works.
set -eu
cd "$(dirname "$0")/.."

find skills -type f | LC_ALL=C sort | xargs sha256sum | diff - skills.lock \
  || { echo "skills/ differs from skills.lock: change nyuchi-skills, then sync" >&2; exit 1; }

for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json .mcp.json .codex-plugin/plugin.json .codex-plugin/mcp.json plugin.json mcp.json hooks/hooks.json; do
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

# All MCP profiles are OAuth-only; no static credential configuration.
jq -e 'has("userConfig") | not' .claude-plugin/plugin.json >/dev/null
for f in .mcp.json .codex-plugin/mcp.json; do
  jq -e '.mcpServers.nyuchi | .url == "https://mcp.nyuchi.com/mcp" and ((has("headers") or has("env_http_headers")) | not)' "$f" >/dev/null
done
# Public OpenAI packages require explicit HTTPS authorization, token and DCR URLs,
# even when the live server also publishes discovery metadata. No secret in the manifest.
for f in mcp.json .codex-plugin/mcp.json; do
  jq -e '.mcpServers.nyuchi | .url == "https://mcp.nyuchi.com/mcp" and (has("headers") | not) and (.extensions["com.openai"].auth == {"type":"oauth","authorizationUrl":"https://accounts.nyuchi.com/oauth2/authorize","tokenUrl":"https://accounts.nyuchi.com/oauth2/token","registrationUrl":"https://accounts.nyuchi.com/oauth2/register","client":{"mode":"dcr"}})' "$f" >/dev/null
done
jq -e -s 'map(.version) | unique | length == 1' plugin.json .claude-plugin/plugin.json .codex-plugin/plugin.json >/dev/null
# The portable package and compatibility overlay must agree on listing ownership and links.
jq -e '.extensions["com.openai"].interface as $i | .author.name == "Nyuchi Africa" and $i.developerName == "Nyuchi Africa" and $i.category == "Developer Tools" and ($i.websiteURL | startswith("https://")) and ($i.supportURL | startswith("https://")) and ($i.privacyPolicyURL | startswith("https://")) and ($i.termsOfServiceURL | startswith("https://"))' plugin.json >/dev/null
jq -e -s '.[0].extensions["com.openai"].interface == .[1].interface and .[0].author == .[1].author and .[0].author == .[2].author' plugin.json .codex-plugin/plugin.json .claude-plugin/plugin.json >/dev/null
test -f assets/nyuchi.png
jq -e '.extensions["com.openai"].interface | .logo == "./assets/nyuchi.png" and .composerIcon == "./assets/nyuchi.png"' plugin.json >/dev/null
# Preserve the official platform icon byte-for-byte.
printf '%s  %s\n' 'cbe457e4a8b2831a7866085a60ce5fb1f81dcded' assets/nyuchi.png | while read -r expected path; do
  [ "$(git hash-object "$path")" = "$expected" ]
done
echo "plugin ok"
