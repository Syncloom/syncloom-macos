#!/usr/bin/env bash
# Builds, signs, notarizes and packages Syncloom for macOS and its command-line client, then adds the Sparkle appcast entry.
# Needs: xcodegen, the Developer ID certificate, the notarytool keychain profile "syncloom" and the Sparkle
# EdDSA key (keychain account "syncloom", created with `generate_keys --account syncloom`).
# Usage: scripts/release.sh   (version comes from project.yml)
# It publishes nothing. Upload the .dmg and the CLI archive to the GitHub release and commit the appcast in ../syncloom-homepage yourself.
set -euo pipefail
cd "$(dirname "$0")/.."

TEAM=6KUJKPXRC9
SPARKLE_VERSION=2.11.1
VERSION=$(sed -n 's/.*MARKETING_VERSION: "\(.*\)"/\1/p' project.yml)
BUILD=$(sed -n 's/.*CURRENT_PROJECT_VERSION: "\(.*\)"/\1/p' project.yml)
OUT=build/release
APPCAST=../syncloom-homepage/static/appcast.xml
DMG="Syncloom-$VERSION-macos-arm64.dmg"
DOWNLOAD_PREFIX="https://github.com/Syncloom/syncloom-macos/releases/download/v$VERSION/"

rm -rf "$OUT" && mkdir -p "$OUT"
xcodegen >/dev/null

xcodebuild -project Syncloom.xcodeproj -scheme Syncloom -configuration Release -archivePath "$OUT/Syncloom.xcarchive" \
  -destination "generic/platform=macOS" ARCHS=arm64 ONLY_ACTIVE_ARCH=NO DEVELOPMENT_TEAM=$TEAM CODE_SIGN_STYLE=Automatic -allowProvisioningUpdates archive | tail -3

cat > "$OUT/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>developer-id</string>
  <key>teamID</key><string>$TEAM</string>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$OUT/Syncloom.xcarchive" -exportOptionsPlist "$OUT/export.plist" \
  -exportPath "$OUT/export" -allowProvisioningUpdates | tail -3

APP="$OUT/export/Syncloom.app"
codesign --verify --deep --strict --verbose=2 "$APP"

# disk image: the app plus an Applications shortcut
STAGE="$OUT/dmg"; mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"; ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "Syncloom $VERSION" -srcfolder "$STAGE" -ov -format UDZO "$OUT/$DMG" >/dev/null
codesign --sign "Developer ID Application" --timestamp "$OUT/$DMG"

xcrun notarytool submit "$OUT/$DMG" --keychain-profile syncloom --wait
xcrun stapler staple "$OUT/$DMG"
spctl --assess --type open --context context:primary-signature --verbose "$OUT/$DMG"
(cd "$OUT" && shasum -a 256 "$DMG" > "$DMG.sha256")

# Sparkle tools (downloaded once, cached in build/)
TOOLS=build/sparkle-$SPARKLE_VERSION
if [ ! -x "$TOOLS/bin/generate_appcast" ]; then
  mkdir -p "$TOOLS"
  curl -sL "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE_VERSION/Sparkle-$SPARKLE_VERSION.tar.xz" | tar -xJ -C "$TOOLS"
fi

# appcast: keep earlier entries (copy the live one in), add this release
mkdir -p "$OUT/appcast"; cp "$OUT/$DMG" "$OUT/appcast/"
[ -f "$APPCAST" ] && cp "$APPCAST" "$OUT/appcast/appcast.xml"
"$TOOLS/bin/generate_appcast" --account syncloom --download-url-prefix "$DOWNLOAD_PREFIX" \
  --link https://syncloom.de/ -o "$OUT/appcast/appcast.xml" "$OUT/appcast"
cp "$OUT/appcast/appcast.xml" "$APPCAST"

# command-line client (separate download, see build-cli.sh)
scripts/build-cli.sh

echo
echo "Done: $OUT/$DMG and $APPCAST"
echo "Next: create the GitHub release v$VERSION with the .dmg, build/cli/*.tar.gz and their .sha256 files, then deploy the homepage so https://syncloom.de/appcast.xml is live."
