import SwiftUI
import Sparkle

/// Wraps Sparkle's standard updater. The feed (`SUFeedURL`) and the EdDSA public key (`SUPublicEDKey`) come from Info.plist.
/// Sparkle asks once whether to check automatically, then checks daily in the background and shows its own update window.
@MainActor
final class Updater: ObservableObject {
    private let controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
    @Published var canCheck = false

    init() {
        controller.updater.publisher(for: \.canCheckForUpdates).assign(to: &$canCheck)
    }

    func checkForUpdates() { controller.checkForUpdates(nil) }
}
