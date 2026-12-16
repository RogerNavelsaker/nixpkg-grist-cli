#!/usr/bin/env bash
# Move the grist-cli pin to upstream main head; refresh rev, hash, version in flake.nix.
# Idempotent. Use --dry-run to only print what would change.
set -euo pipefail
cd "$(dirname "$0")"

owner=RogerNavelsaker repo=grist-cli branch=main
dry=0; [ "${1:-}" = "--dry-run" ] && dry=1

old_rev=$(sed -n '/gristCliSrc = /,/};/s/.*rev = "\([0-9a-f]\{40\}\)".*/\1/p' flake.nix)
old_ver=$(sed -n '/buildRustPackage/,/src =/s/.*version = "\([^"]*\)".*/\1/p' flake.nix)
new_rev=$(git ls-remote "https://github.com/$owner/$repo.git" "refs/heads/$branch" | cut -f1)
[ -n "$new_rev" ] || { echo "cannot resolve $owner/$repo@$branch" >&2; exit 1; }

meta=$(nix flake prefetch --json "github:$owner/$repo/$new_rev")
new_hash=$(jq -r .hash <<<"$meta")
new_ver=$(sed -n 's/^version = "\(.*\)"/\1/p' "$(jq -r .storePath <<<"$meta")/Cargo.toml" | head -1)

if [ "$new_rev" = "$old_rev" ]; then echo "up to date: $old_rev ($old_ver)"; exit 0; fi
echo "rev:     $old_rev -> $new_rev"
echo "version: $old_ver -> $new_ver"
echo "hash:    $new_hash"
[ "$dry" = 1 ] && { echo "(dry run, no changes)"; exit 0; }

sed -i \
  -e "/gristCliSrc = /,/};/{s|rev = \"[0-9a-f]\{40\}\"|rev = \"$new_rev\"|;s|hash = \"[^\"]*\"|hash = \"$new_hash\"|}" \
  -e "/buildRustPackage/,/src =/s|version = \"[^\"]*\"|version = \"$new_ver\"|" flake.nix
git --no-pager diff --stat -- flake.nix
echo "compare: https://github.com/$owner/$repo/compare/${old_rev:0:7}...${new_rev:0:7}"
