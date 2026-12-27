#!/bin/sh
# Copy the skills from a checkout of nyuchi-skills and record the commit.
#   scripts/sync-skills.sh ../nyuchi-skills
set -eu
src=$(cd "${1:?usage: sync-skills.sh <nyuchi-skills checkout>}" && pwd)
cd "$(dirname "$0")/.."
[ -z "$(git -C "$src" status --porcelain -- skills)" ] || { echo "uncommitted changes in $src/skills" >&2; exit 1; }
# The recorded commit has to outlive a squash merge, so it must be on main.
git -C "$src" merge-base --is-ancestor HEAD origin/main || { echo "$src is not at a commit on origin/main" >&2; exit 1; }
rm -rf skills.new
cp -R "$src/skills" skills.new
rm -rf skills
mv skills.new skills
git -C "$src" rev-parse HEAD > skills.commit
find skills -type f | LC_ALL=C sort | xargs sha256sum > skills.lock
echo "skills synced at $(cat skills.commit)"
