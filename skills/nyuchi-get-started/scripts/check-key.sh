#!/bin/sh
# Prove that a Nyuchi API key works, without printing the secret or the token.
# Reads NYUCHI_CLIENT_ID and NYUCHI_CLIENT_SECRET, or else the file named by
# NYUCHI_APPLICATION_CREDENTIALS (needs jq). Exchanges the pair for a token:
# unlike a call to a public endpoint, this fails when the key is wrong.
set -eu

id=${NYUCHI_CLIENT_ID:-}
secret=${NYUCHI_CLIENT_SECRET:-}
if [ -z "$id" ] || [ -z "$secret" ]; then
  file=${NYUCHI_APPLICATION_CREDENTIALS:-}
  [ -n "$file" ] || { echo "no key: set NYUCHI_CLIENT_ID and NYUCHI_CLIENT_SECRET, or NYUCHI_APPLICATION_CREDENTIALS" >&2; exit 2; }
  [ -r "$file" ] || { echo "cannot read the file in NYUCHI_APPLICATION_CREDENTIALS" >&2; exit 2; }
  command -v jq >/dev/null || { echo "install jq to read the credentials file" >&2; exit 2; }
  id=$(jq -r '.client_id // empty' "$file")
  secret=$(jq -r '.client_secret // empty' "$file")
  [ -n "$id" ] && [ -n "$secret" ] || { echo "the credentials file has no client_id and client_secret" >&2; exit 2; }
fi

# The secret goes on stdin, so it never appears in the process list.
reply=$(printf 'grant_type=client_credentials&client_id=%s&client_secret=%s' "$id" "$secret" |
  curl -sS -m 30 -w '\n%{http_code}' https://api.nyuchi.com/v1/auth/token -d @-) || { echo "could not reach api.nyuchi.com" >&2; exit 1; }
status=$(printf '%s\n' "$reply" | tail -n 1)
case $status in
  200)
    scope=$(printf '%s\n' "$reply" | sed -n 's/.*"scope" *: *"\([^"]*\)".*/\1/p')
    echo "key ok. scopes: ${scope:-none reported}"
    ;;
  401) echo "401: the key is wrong, expired, revoked or over its limit" >&2; exit 1 ;;
  429) echo "429: rate limited, wait a minute and run this once more" >&2; exit 1 ;;
  *) echo "unexpected answer from the token endpoint: HTTP $status" >&2; exit 1 ;;
esac
