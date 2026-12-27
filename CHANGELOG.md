# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [semantic versioning](https://semver.org/). Syncloom is a public preview until 1.0.

## [0.3.0] - 2026-12-27

### Added
- Automatic updates with Sparkle. The app checks https://syncloom.de/appcast.xml once a day (it asks for permission on the second launch), and "Check for Updates…" is in the app menu and the menu-bar menu. Updates are verified with an EdDSA signature on top of Apple's notarization.
- `scripts/release.sh` builds, signs, notarizes and packages a release and writes the appcast entry.

### Notes
- 0.2.0 has no updater: install 0.3.0 once by hand, later releases arrive by themselves.

## [0.2.0] - 2026-12-15

### Added
- Sharing uses the core's hybrid post-quantum (X25519 + ML-KEM-768) sealed box. Accounts publish their key automatically on the next sign-in.
- Signed with a Developer ID certificate and notarized by Apple; distributed as a `.dmg` (Apple silicon, macOS 14 or later).

### Fixed
- The app and the Finder extension now report the real version instead of 1.0 (also when the project is regenerated with XcodeGen).

## [0.1.2] - 2026-11-02

### Added
- Dropping or uploading whole folders (recursively, merged into same-named folders).
- Names with characters Windows does not allow (such as `:`) are renamed with `_` on upload and listed in a dialog.

### Fixed
- The storage meter in the sidebar follows server changes instead of showing "Zero KB used" until the next sign-in.

## [0.1.0] - 2026-11-02

First public preview.

### Added
- Menu-bar app with Finder integration through a File Provider extension: files appear in the Finder sidebar and download on demand.
- Sign-in with a second factor, including hardware security keys through the browser. Live updates from the server.
- The app keeps running in the menu bar after its window is closed and can open at login ("Open Syncloom at login", on after the first sign-in).

### Fixed
- The File Provider extension no longer reports a file as deleted when a lookup fails for a network or server reason. Only "not found", 403, 404 and 410 count.
- Signing out or a refused token keeps edits that are not yet uploaded.

### Known limits
- Without the app running, Finder learns of server changes only when you open a folder.
- No signed or notarised build is published yet; build it from source with Xcode and XcodeGen.
