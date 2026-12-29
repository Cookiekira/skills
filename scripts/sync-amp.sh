#!/bin/sh
# Copy the skills committed at <ref> (default main) into your Amp personal
# skills repo and push it, so Amp orbs and Spaces load them too.
# Skills in Amp that this repo does not have are left alone.
set -eu

# Skills that only work on a Mac stay out of Amp.
LOCAL_ONLY="flow-shot" # its compose.py loads a macOS system font

ref=${1:-main}
root=$(git rev-parse --show-toplevel)
sha=$(git -C "$root" rev-parse --short "$ref")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

amp clone user-skills "$tmp/amp" >/dev/null
git -C "$root" archive "$ref" skills | tar -x -C "$tmp"

for dir in "$tmp"/skills/*/; do
	name=$(basename "$dir")
	case " $LOCAL_ONLY " in *" $name "*) continue ;; esac
	rm -rf "${tmp:?}/amp/$name"
	cp -R "$dir" "$tmp/amp/$name"
done

cd "$tmp/amp"
git add -A
if git diff --cached --quiet; then
	echo "Amp skills already match $sha."
	exit 0
fi
git diff --cached --stat
git commit -qm "Sync from Cookiekira/skills $sha"
git push -q origin HEAD
echo "Published Cookiekira/skills $sha to Amp."
