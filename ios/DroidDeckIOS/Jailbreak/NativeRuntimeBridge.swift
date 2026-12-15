import Foundation
import UIKit

/// Native IPA embeds Madeira’s FEX+Wine+Metal runtime in-process.
/// Release builds ship that stack inside DroidDeck Native — no separate Madeira/iDeck app.
@MainActor
final class NativeRuntimeBridge: ObservableObject {
    @Published private(set) var embeddedRuntimeReady = false
    @Published private(set) var stikDebugInstalled = false
    @Published var lastMessage: String?

    private let stikDebugScheme = URL(string: "stikdebug://")!

    /// True when this binary was packaged with the Madeira runtime (release Native IPA).
    var isEmbeddedRuntimeBuild: Bool {
        (Bundle.main.object(forInfoDictionaryKey: "DDEmbeddedRuntime") as? String) == "madeira"
    }

    func refresh() {
        embeddedRuntimeReady = isEmbeddedRuntimeBuild || Bundle.main.url(forResource: "DroidDeck-EMBEDDED-RUNTIME", withExtension: "txt") != nil
        stikDebugInstalled = UIApplication.shared.canOpenURL(stikDebugScheme)
    }

    var anyNativeRuntimeInstalled: Bool { embeddedRuntimeReady || isEmbeddedRuntimeBuild }

    var statusLine: String {
        refresh()
        if isEmbeddedRuntimeBuild {
            return "Embedded Madeira runtime (FEX + Wine + Metal) — no other apps needed"
        }
        return "Dev shell — release Native IPA embeds Madeira. Rebuild via packaging/embed-madeira-native.sh"
    }

    /// Starts on-device play using the embedded runtime instructions / in-app flow.
    func launchNative(for game: Game, jailbreak: JailbreakEnvironment) -> Bool {
        guard AppFlavor.current.isNative else {
            lastMessage = "On-device play is only in DroidDeck Native."
            return false
        }
        refresh()

        if isEmbeddedRuntimeBuild {
            lastMessage = embeddedLaunchMessage(for: game)
            // Embedded Madeira UI owns Play; keep session messaging for our thin shell overlays.
            return true
        }

        if !jailbreak.experimentalRuntimeUnlocked {
            lastMessage = "Enable JIT (built-in helper or StikDebug), then Play from the library."
            return false
        }

        lastMessage = "This Xcode shell does not include Wine/FEX binaries. Install the release DroidDeck-Native.ipa (Madeira embedded)."
        return false
    }

    func openInstallPage(preferIDeck: Bool) {
        // No external IPA required — point at our own releases.
        if let url = URL(string: "https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases") {
            UIApplication.shared.open(url)
        }
        lastMessage = "Use DroidDeck-Native.ipa from Releases — Madeira is already inside it."
    }

    func openIDeck() -> Bool {
        lastMessage = "Steam Big Picture runs inside DroidDeck Native (embedded Madeira Dock). No iDeck app."
        return isEmbeddedRuntimeBuild
    }

    func openMadeira() -> Bool {
        lastMessage = "The Madeira runtime is embedded in this IPA — open Library and Play."
        return isEmbeddedRuntimeBuild
    }

    func primaryNativeButtonTitle(for store: Game.Storefront) -> String {
        refresh()
        if store == .steam {
            return "Play on device (embedded Steam / Madeira)"
        }
        return "Play on device (embedded Madeira)"
    }

    private func embeddedLaunchMessage(for game: Game) -> String {
        if game.store == .steam {
            return "Enable JIT if needed, then start \(game.title) from the in-app Steam library (Madeira Dock)."
        }
        return "Enable JIT if needed, then add/play \(game.title) (\(game.store.rawValue)) from the in-app library or wine/drive_c."
    }
}
