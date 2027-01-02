#!/usr/bin/env bash
# Builds, signs, notarizes and packages the `syncloom` command-line client for macOS.
# Source: ../syncloom-linux and ../syncloom-core (set SRC to use clean clones at a tag instead).
# The archive is named after the app version in project.yml, so every Mac release carries one.
# Needs: Rust, the Developer ID certificate and the notarytool keychain profile "syncloom".
# Usage: scripts/build-cli.sh   (publishes nothing)
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(sed -n 's/.*MARKETING_VERSION: "\(.*\)"/\1/p' project.yml)
SRC=$(cd "${SRC:-..}" && pwd)
OUT=$PWD/build/cli
NAME="syncloom-cli-$VERSION-macos-arm64"

rm -rf "$OUT/$NAME" "$OUT/$NAME".* && mkdir -p "$OUT/$NAME"
MACOSX_DEPLOYMENT_TARGET=14.0 CARGO_TARGET_DIR="$OUT/target" \
  cargo build --release --locked --target aarch64-apple-darwin --bin syncloom --manifest-path "$SRC/syncloom-linux/Cargo.toml"
cp "$OUT/target/aarch64-apple-darwin/release/syncloom" "$OUT/$NAME/"
cp "$SRC/syncloom-linux/LICENSE" "$SRC/syncloom-linux/NOTICE" "$OUT/$NAME/"

strip "$OUT/$NAME/syncloom"
codesign --force --sign "Developer ID Application" --identifier world.syncloom.cli --options runtime --timestamp "$OUT/$NAME/syncloom"
codesign --verify --strict --verbose=2 "$OUT/$NAME/syncloom"

# A bare binary cannot be stapled: Gatekeeper looks the ticket up online.
ditto -c -k "$OUT/$NAME/syncloom" "$OUT/$NAME.zip"
xcrun notarytool submit "$OUT/$NAME.zip" --keychain-profile syncloom --wait | tee "$OUT/$NAME.notary.log"
grep -q "status: Accepted" "$OUT/$NAME.notary.log"

(cd "$OUT" && COPYFILE_DISABLE=1 tar czf "$NAME.tar.gz" "$NAME" && shasum -a 256 "$NAME.tar.gz" > "$NAME.tar.gz.sha256")
echo "Done: $OUT/$NAME.tar.gz"
