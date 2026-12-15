import Foundation
import UIKit

/// Bridges DroidDeck → Madeira / iDeck for on-device Windows game play.
/// Steam → iDeck (Big Picture) first, else Madeira.
/// Other stores → Madeira first (add Windows EXE / non-Steam), else iDeck.
@MainActor
final class NativeRuntimeBridge: ObservableObject {
    @Published private(set) var madeiraInstalled = false
    @Published private(set) var iDeckInstalled = false
    @Published private(set) var stikDebugInstalled = false
    @Published var lastMessage: String?

    static let madeiraReleases = URL(string: "https://github.com/willfaust/Madeira/releases")!
    static let iDeckReleases = URL(string: "https://github.com/kuscholar/iDeck/releases")!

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
            return "Ready: iDeck + Madeira"
        }
        if iDeckInstalled { return "Ready: iDeck (Steam native)" }
        if madeiraInstalled { return "Ready: Madeira (PC games native)" }
        return "Install iDeck (Steam) and/or Madeira (all stores)"
    }

    /// Best native target for this storefront.
    func preferredNative(for store: Game.Storefront) -> NativeTarget {
        switch store {
        case .steam:
            if iDeckInstalled { return .iDeck }
            if madeiraInstalled { return .madeira }
            return .needsInstall(preferIDeck: true)
        default:
            if madeiraInstalled { return .madeira }
            if iDeckInstalled { return .iDeck }
            return .needsInstall(preferIDeck: false)
        }
    }

    enum NativeTarget {
        case iDeck
        case madeira
        case needsInstall(preferIDeck: Bool)
    }

    /// Steam works via iDeck/Madeira + JIT. Other stores via Madeira (EXE on device) or iDeck as non-Steam.
    /// TrollStore/root recommended; Madeira/iDeck themselves can run with StikJIT without a full jb.
    func launchNative(for game: Game, jailbreak: JailbreakEnvironment) -> Bool {
        guard AppFlavor.current.isNative else {
            lastMessage = "On-device play is only in DroidDeck Native (rooted / TrollStore)."
            return false
        }
        refresh()

        // Soft gate: warn if neither jb nor a native runtime is present.
        if !jailbreak.experimentalRuntimeUnlocked && !anyNativeRuntimeInstalled {
            lastMessage = "For Steam native: install iDeck IPA + enable JIT (StikDebug). TrollStore/root recommended."
            return false
        }

        switch preferredNative(for: game.store) {
        case .iDeck:
            UIApplication.shared.open(iDeckScheme)
            if game.store == .steam {
                lastMessage = "iDeck opened — enable JIT, Launch Steam Big Picture, then start \(game.title) (app \(game.id))."
            } else {
                lastMessage = "iDeck opened — add \(game.title) (\(game.store.rawValue)) as a non-Steam game in Steam, or install Madeira for direct EXE play."
            }
            return true

        case .madeira:
            UIApplication.shared.open(madeiraScheme)
            if game.store == .steam {
                lastMessage = "Madeira opened — Sign in to Steam in Madeira, enable JIT, then install/play \(game.title)."
            } else {
                lastMessage = "Madeira opened — copy the \(game.store.rawValue) Windows install into Madeira’s wine drive_c (Files app), then add the .exe. JIT required."
            }
            return true

        case .needsInstall(let preferIDeck):
            openInstallPage(preferIDeck: preferIDeck)
            if game.store == .steam {
                lastMessage = "Steam native needs iDeck (recommended) or Madeira. Download the IPA, TrollStore/sideload, enable JIT, then Play again."
            } else {
                lastMessage = "\(game.store.rawValue) native needs Madeira. Install its IPA, enable JIT, add the Windows game folder."
            }
            return false
        }
    }

    func openInstallPage(preferIDeck: Bool) {
        UIApplication.shared.open(preferIDeck ? Self.iDeckReleases : Self.madeiraReleases)
    }

    func openIDeck() -> Bool {
        refresh()
        guard iDeckInstalled else {
            openInstallPage(preferIDeck: true)
            lastMessage = "Install iDeck IPA for Steam Big Picture native play."
            return false
        }
        UIApplication.shared.open(iDeckScheme)
        lastMessage = "Opened iDeck — enable JIT, then Launch Steam Big Picture."
        return true
    }

    func openMadeira() -> Bool {
        refresh()
        guard madeiraInstalled else {
            openInstallPage(preferIDeck: false)
            lastMessage = "Install Madeira IPA for on-device Windows games."
            return false
        }
        UIApplication.shared.open(madeiraScheme)
        lastMessage = "Opened Madeira — enable JIT, then add/play Windows games."
        return true
    }

    func primaryNativeButtonTitle(for store: Game.Storefront) -> String {
        refresh()
        switch preferredNative(for: store) {
        case .iDeck:
            return store == .steam ? "Play on device (iDeck / Steam)" : "Open iDeck (add as non-Steam)"
        case .madeira:
            return store == .steam ? "Play on device (Madeira / Steam)" : "Play on device (Madeira)"
        case .needsInstall(let preferIDeck):
            return preferIDeck ? "Get iDeck for Steam native" : "Get Madeira for native \(store.rawValue)"
        }
    }
}
