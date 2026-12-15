import Foundation
import SwiftUI
import UIKit

enum SessionMode: String {
    case idle
    case remotePlay
    case localPlay
}

enum RemotePlayMethod: String {
    case steamLink
    case moonlight
    case xboxCloud
}

@MainActor
final class SessionController: ObservableObject {
    @Published var mode: SessionMode = .idle
    @Published var activeGame: Game?
    @Published var showCapabilitySheet = false
    @Published var lastRuntimeReport: ExperimentalRuntime.LaunchReport?
    @Published var fpsTarget = 60
    @Published var performancePreset = "Balanced"
    @Published var touchControlsEnabled = true
    @Published var launchMessage: String?
    @Published var localBootLog: [String] = []
    @Published var lastMethod: RemotePlayMethod = .steamLink

    func requestPlay(for game: Game) {
        activeGame = game
        lastRuntimeReport = nil
        showCapabilitySheet = true
    }

    func startLocalPlay(game: Game, report: ExperimentalRuntime.LaunchReport) {
        activeGame = game
        lastRuntimeReport = report
        launchMessage = report.message
        localBootLog = [
            "jailbreak gate: ok",
            "jit smoke: \(JITSmoke.run().detail)",
            "local runtime stub: ok",
            "game prefix: \(game.id)",
            "mode: on-device local (rooted only)",
            "note: FEX/Proton packs not in this IPA yet",
        ]
        mode = .localPlay
        showCapabilitySheet = false
    }

    /// Default Play for a storefront.
    func launchDefaultRemote(for game: Game) {
        switch game.store {
        case .steam:
            launchSteamLink(for: game)
        case .xbox:
            launchXboxCloud(for: game)
        case .epic, .gog, .other:
            launchMoonlight(for: game)
        }
    }

    func launchSteamLink(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .steamLink

        if UIApplication.shared.canOpenURL(DeckLinks.steamLinkScheme) {
            UIApplication.shared.open(DeckLinks.steamLinkScheme)
            launchMessage = steamMessage(for: game)
            if game.store == .steam,
               let runURL = SteamAPI.steamRunURL(appID: game.id),
               UIApplication.shared.canOpenURL(runURL) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    UIApplication.shared.open(runURL)
                }
            }
            return
        }

        if game.store == .steam,
           let runURL = SteamAPI.steamRunURL(appID: game.id),
           UIApplication.shared.canOpenURL(runURL) {
            UIApplication.shared.open(runURL)
            launchMessage = "Opened steam:// for \(game.title)"
            return
        }

        UIApplication.shared.open(DeckLinks.steamLinkAppStore)
        launchMessage = "Install Steam Link, pair your PC, enable on-screen controls if you have no controller."
    }

    func launchMoonlight(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .moonlight

        if UIApplication.shared.canOpenURL(DeckLinks.moonlightScheme) {
            UIApplication.shared.open(DeckLinks.moonlightScheme)
            launchMessage = "Moonlight opened. Connect to your Sunshine PC, then launch \(game.title) (\(game.store.rawValue)) on the desktop."
        } else {
            UIApplication.shared.open(DeckLinks.moonlightAppStore)
            launchMessage = "Install Moonlight + Sunshine on the PC to stream Epic / GOG / Xbox PC games. On-screen controls are in Moonlight."
        }
    }

    func launchXboxCloud(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .xboxCloud
        UIApplication.shared.open(DeckLinks.xboxCloud)
        launchMessage = "Xbox Cloud Gaming opened — sign in as your Xbox account and start \(game.title). Touch controls are in the cloud player."
    }

    func endSession() {
        mode = .idle
        activeGame = nil
        lastRuntimeReport = nil
        launchMessage = nil
        localBootLog = []
    }

    private func steamMessage(for game: Game) -> String {
        if game.store == .steam {
            return "Steam Link opened — connect to your PC, play \(game.title). No controller? Use Steam Link on-screen controls."
        }
        return "Steam Link opened — add \(game.title) as a non-Steam game on the PC first, or launch it on the desktop after you connect."
    }
}
