#!/bin/sh
# Prove that a Nyuchi API key works and, if a path is given, GET it with the
# key. The secret and the token are never printed, and are passed to curl on
# stdin, not as arguments.
set -eu

usage='usage: check-key.sh [/v1/path?query]
Key, first found: NYUCHI_CLIENT_ID and NYUCHI_CLIENT_SECRET; the file named by
NYUCHI_APPLICATION_CREDENTIALS; the key the nyuchi CLI saved. Files need jq.
Exit: 0 ok, 1 refused or unreachable, 2 nothing usable to check.'

fail() { echo "$2" >&2; exit "$1"; }

case ${1:-} in
  -h | --help) echo "$usage"; exit 0 ;;
  '') path= ;;
  *..* | *[!A-Za-z0-9/_.~?=\&%:,+-]*) fail 2 "that path has characters this script does not accept" ;;
  /v1/*) path=$1 ;;
  *) fail 2 "$usage" ;;
esac
command -v curl >/dev/null || fail 2 "install curl"

id=${NYUCHI_CLIENT_ID:-}
secret=${NYUCHI_CLIENT_SECRET:-}
if [ -z "$id" ] || [ -z "$secret" ]; then
  file=${NYUCHI_APPLICATION_CREDENTIALS:-}
  if [ -z "$file" ]; then
    dir=${NYUCHI_CONFIG_DIR:-}
    [ -n "$dir" ] || dir=${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/nyuchi}
    [ -n "$dir" ] || dir=${APPDATA:+$APPDATA/nyuchi}
    [ -n "$dir" ] || dir=${HOME:-}/.config/nyuchi
    [ -f "$dir/credentials.json" ] && file=$dir/credentials.json
  fi
  [ -n "$file" ] || fail 2 "no key: set NYUCHI_CLIENT_ID and NYUCHI_CLIENT_SECRET, or NYUCHI_APPLICATION_CREDENTIALS"
  { [ -f "$file" ] && [ -r "$file" ]; } || fail 2 "the credentials file is not a readable file"
  command -v jq >/dev/null || fail 2 "install jq to read the credentials file"
  # One JSON object holding an API key (not an agent's file), read from stdin.
  pair=$(jq -ers 'if length == 1 then .[0] else error("x") end
    | select((.type // "nyuchi_api_key") == "nyuchi_api_key")
    | select((.client_id | type) == "string" and (.client_secret | type) == "string")
    | "\(.client_id) \(.client_secret)"' 2>/dev/null <"$file") ||
    fail 2 "not an API key credentials file (needs client_id and client_secret)"
  id=${pair%% *}
  secret=${pair#* }
fi
case $id$secret in
  *[!A-Za-z0-9_.~-]*) fail 2 "the client id or secret has characters a Nyuchi key does not use" ;;
esac
{ [ -n "$id" ] && [ -n "$secret" ]; } || fail 2 "the client id or secret is empty"

nl='
'
reply=$(curl -sS -m 30 -w '\n%{http_code}' https://api.nyuchi.com/v1/auth/token -d @- <<EOF
grant_type=client_credentials&client_id=$id&client_secret=$secret
EOF
) || fail 1 "could not reach api.nyuchi.com"
status=${reply##*"$nl"}
body=${reply%"$nl"*}
case $status in
  200) ;;
  401) fail 1 "401: the key is wrong, expired, revoked or over its limit" ;;
  429) fail 1 "429: rate limited, wait a minute and run this once more" ;;
  *) fail 1 "unexpected answer from the token endpoint: HTTP $status" ;;
esac
case $body in
  *'"access_token"'*) ;;
  *) fail 1 "the answer held no token, so the key is not proven" ;;
esac
scope=none\ reported
case $body in
  *'"scope"'*) scope=${body#*'"scope"'}; scope=${scope#*\"}; scope=${scope%%\"*} ;;
esac

if [ -z "$path" ]; then
  echo "key ok. scopes: $scope"
  exit 0
fi
echo "key ok. scopes: $scope" >&2
token=${body#*'"access_token"'}
token=${token#*\"}
token=${token%%\"*}
reply=$(curl -sS -g -m 30 -w '\n%{http_code}' -H @- "https://api.nyuchi.com$path" <<EOF
Authorization: Bearer $token
EOF
) || fail 1 "could not reach api.nyuchi.com"
status=${reply##*"$nl"}
cat <<EOF
${reply%"$nl"*}
EOF
case $status in
  2??) ;;
  403) fail 1 "403: the key's scopes do not cover this path" ;;
  *) fail 1 "HTTP $status" ;;
esac
