#!/bin/sh
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit|Bash): stop a Nyuchi key from
# being written into a project. Blocks a write of a nyuchi-credentials*.json
# file inside the project, and, anywhere, new content or a command that holds a
# Nyuchi client secret (nys_ / nyas_ followed by 48 hex; 32 or more is matched).
# It catches accidents, not someone trying to get round it.
# Reads the hook's JSON on stdin; exits 2 (block) with a reason on stderr.
input=$(cat)

field() { # field <name>: the first string value of that key
  printf '%s' "$input" | sed -nE "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p" | head -n 1
}

path=$(field file_path)
# The project root; the working directory may be a folder inside it.
root=${CLAUDE_PROJECT_DIR:-$(field cwd)}
case $path in
  nyuchi-credentials*.json | */nyuchi-credentials*.json)
    inside=yes
    # An absolute path outside the project is where the file belongs.
    case $path in
      /*) [ -n "$root" ] && case $path in "$root"/*) ;; *) inside=no ;; esac ;;
    esac
    if [ "$inside" = yes ]; then
      echo "Blocked: a nyuchi-credentials file holds a secret. Keep it outside the project (for example ~/.config/nyuchi) and never commit it." >&2
      exit 2
    fi
    ;;
esac

# old_string is what an edit removes: taking a leaked key out must work.
if printf '%s' "$input" |
  sed -E 's/"old_string"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"//g' |
  grep -Eq '(nys|nyas)_[0-9a-fA-F]{32,}'; then
  echo "Blocked: this contains what looks like a Nyuchi client secret. Keep the key out of files and commands: give it to /plugin configure nyuchi@nyuchi (code outside this plugin can read NYUCHI_CLIENT_SECRET from the environment)." >&2
  exit 2
fi
exit 0
