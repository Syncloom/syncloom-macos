# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [semantic versioning](https://semver.org/). Syncloom is a public preview until 1.0.

## [0.8.0] - 2027-01-02

### Added
- A Show in Finder button in the app window.

### Fixed
- Show in Finder (menu bar) opens the Syncloom folder instead of the top of the disk.
- Finder keeps updating after sleep or a network change: a silent connection to the server is reopened (core 0.8.0).

- The command-line client now lives in `syncloom-cli`, with its own releases.
- The command-line client `syncloom` is available as a signed and notarized download for Apple silicon (added to the 0.6.2 release), and through Homebrew: `brew install syncloom/tap/syncloom`.

## [0.6.2] - 2027-01-01

### Changed
- Downloads in Finder and the app are many times faster where the server is not close: 16 parts of a file are fetched at once (core 0.6.2).

## [0.6.0] - 2026-12-31

### Added
- "Shared with me" in Finder, with a purple tag and one folder per person.

## [0.5.0] - 2026-12-31

### Added
- Uploaded apps start after a download: permissions and links are kept.
- RTFD, iWork and developer files travel as one item.
- "Remove Download" frees the space of a local copy.

### Changed
- The installed version number is shown in the app.

## [0.4.2] - 2026-12-31

### Fixed
- Emptying the Trash in Finder now deletes the items on the server, so they stop counting toward your quota.

## [0.4.1] - 2026-12-31

### Changed
- Uploads are much faster: several pieces are sent at once.

## [0.4.0] - 2026-12-31

### Added
- Finder shows the progress of uploads and downloads.
- Sign in with a passkey, besides hardware security keys and authenticator apps.

### Changed
- Names are unique within a folder, the same in every client. A retried upload continues the unfinished file instead of adding a second one.

### Fixed
- Files and folders that never appeared in Finder show up now.
- "Move to Trash" and "Put Back" in Finder reach the server.

### Known issues
- Packages inside a copied app or bundle (for example `.nib` folders) do not upload. Zip an app before copying it into Syncloom.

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
