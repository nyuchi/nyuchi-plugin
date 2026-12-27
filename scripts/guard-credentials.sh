#!/bin/sh
# PreToolUse (Write|Edit|MultiEdit): stop a Nyuchi key from being written into
# a project. Blocks a write to nyuchi-credentials.json and any write whose
# content holds a Nyuchi client secret (nys_ / nyas_ followed by a long token).
# Reads the hook's JSON on stdin; exits 2 (block) with a reason on stderr.
input=$(cat)
if printf '%s' "$input" | grep -Eq 'nyuchi-credentials\.json'; then
  echo "Blocked: nyuchi-credentials.json holds a secret. Keep it outside the project (for example ~/.config/nyuchi) and never commit it." >&2
  exit 2
fi
if printf '%s' "$input" | grep -Eq '(nys_|nyas_)[A-Za-z0-9_-]{12,}'; then
  echo "Blocked: this write contains what looks like a Nyuchi client secret. Use an environment variable or \`nyuchi login --api-key\` instead of putting a key in a file." >&2
  exit 2
fi
exit 0
