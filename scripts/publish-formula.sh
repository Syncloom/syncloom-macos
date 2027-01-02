#!/usr/bin/env bash
# Points the Homebrew formula in ../homebrew-tap at the command-line client of the version in project.yml,
# then commits and pushes it. Run it after the GitHub release with the CLI archive is published.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(sed -n 's/.*MARKETING_VERSION: "\(.*\)"/\1/p' project.yml)
URL="https://github.com/Syncloom/syncloom-macos/releases/download/v$VERSION/syncloom-cli-$VERSION-macos-arm64.tar.gz"
TAP=../homebrew-tap
FORMULA=Formula/syncloom.rb

# hash what users will really download, so a missing or half-uploaded asset stops here
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
curl -sfL -o "$TMP/cli.tar.gz" "$URL" || { echo "not published yet: $URL" >&2; exit 1; }
SHA=$(shasum -a 256 "$TMP/cli.tar.gz" | cut -d' ' -f1)

git -C "$TAP" pull -q --ff-only
sed -i '' -e "s|^  url \".*\"|  url \"$URL\"|" -e "s|^  sha256 \".*\"|  sha256 \"$SHA\"|" "$TAP/$FORMULA"
if git -C "$TAP" diff --quiet -- "$FORMULA"; then echo "formula already at $VERSION"; exit 0; fi
git -C "$TAP" commit -qm "syncloom $VERSION" -- "$FORMULA"
git -C "$TAP" push -q
echo "published syncloom $VERSION"
