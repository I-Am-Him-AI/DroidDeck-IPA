import Foundation
import UIKit

/// Bridges DroidDeck → Madeira / iDeck for on-device (native) Windows game play.
/// Madeira = FEX + Wine + DXMT/Metal. iDeck = DroidDeck-inspired Steam Big Picture on Madeira.
/// We do not vendor that multi‑hundred‑MB stack into this IPA; we detect and open it.
@MainActor
final class NativeRuntimeBridge: ObservableObject {
    @Published private(set) var madeiraInstalled = false
    @Published private(set) var iDeckInstalled = false
    @Published private(set) var stikDebugInstalled = false
    @Published var lastMessage: String?

    static let madeiraReleases = URL(string: "https://github.com/willfaust/Madeira/releases")!
    static let iDeckReleases = URL(string: "https://github.com/kuscholar/iDeck/releases")!
    static let madeiraRepo = URL(string: "https://github.com/willfaust/Madeira")!
    static let iDeckRepo = URL(string: "https://github.com/kuscholar/iDeck")!

    private let madeiraScheme = URL(string: "madeira://")!
    private let iDeckScheme = URL(string: "madeira-steamui://")!
    private let stikDebugScheme = URL(string: "stikdebug://")!

    func refresh() {
        madeiraInstalled = UIApplication.shared.canOpenURL(madeiraScheme)
        iDeckInstalled = UIApplication.shared.canOpenURL(iDeckScheme)
        stikDebugInstalled = UIApplication.shared.canOpenURL(stikDebugScheme)
    }

    var anyNativeRuntimeInstalled: Bool {
        madeiraInstalled || iDeckInstalled
    }

    var statusLine: String {
        refresh()
        if iDeckInstalled && madeiraInstalled {
            return "iDeck + Madeira detected"
        }
        if iDeckInstalled { return "iDeck detected (Madeira-powered Steam UI)" }
        if madeiraInstalled { return "Madeira detected (FEX + Wine + Metal)" }
        return "No Madeira/iDeck IPA installed yet"
    }

    /// Rooted / TrollStore preferred. Native local EXE play goes through Madeira/iDeck.
    func launchNative(
        for game: Game,
        jailbreak: JailbreakEnvironment,
        preferIDeck: Bool = true
    ) -> Bool {
        refresh()
        guard jailbreak.experimentalRuntimeUnlocked else {
            lastMessage = "Native play is jailbreak / TrollStore only in DroidDeck. Use Remote Play, or root and install Madeira/iDeck with TrollStore."
            return false
        }

        if preferIDeck, iDeckInstalled {
            UIApplication.shared.open(iDeckScheme)
            lastMessage = "Opened iDeck for \(game.title). Enable JIT there, then launch from Steam Big Picture / library."
            return true
        }
        if madeiraInstalled {
            UIApplication.shared.open(madeiraScheme)
            lastMessage = "Opened Madeira for \(game.title). Enable JIT (StikDebug/StikJIT), then start the Windows game on-device."
            return true
        }
        if iDeckInstalled {
            UIApplication.shared.open(iDeckScheme)
            lastMessage = "Opened iDeck for \(game.title)."
            return true
        }

        lastMessage = "Install iDeck or Madeira (TrollStore on rooted phones), enable JIT, then return here."
        return false
    }

    func openInstallPage(preferIDeck: Bool) {
        UIApplication.shared.open(preferIDeck ? Self.iDeckReleases : Self.madeiraReleases)
        lastMessage = preferIDeck
            ? "Download iDeck IPA — DroidDeck-style Steam on Madeira’s native runtime."
            : "Download Madeira IPA — FEX + Wine + DXMT on-device."
    }
}
