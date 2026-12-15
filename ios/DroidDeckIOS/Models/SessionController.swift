import Foundation
import SwiftUI
import UIKit

enum SessionMode: String {
    case idle
    case remotePlay
    case localPlay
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

    /// Working sideload path: PC runs the game, Steam Link streams to the phone.
    func launchSteamLink(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay

        let steamLinkScheme = URL(string: "steamlink://")!
        if UIApplication.shared.canOpenURL(steamLinkScheme) {
            UIApplication.shared.open(steamLinkScheme)
            launchMessage = "Steam Link opened — connect to your PC, then play \(game.title)."
            if let runURL = SteamAPI.steamRunURL(appID: game.id),
               UIApplication.shared.canOpenURL(runURL) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    UIApplication.shared.open(runURL)
                }
            }
            return
        }

        if let runURL = SteamAPI.steamRunURL(appID: game.id),
           UIApplication.shared.canOpenURL(runURL) {
            UIApplication.shared.open(runURL)
            launchMessage = "Opened steam://rungameid/\(game.id)"
            return
        }

        UIApplication.shared.open(DeckLinks.steamLink)
        launchMessage = "Install free Steam Link, pair your PC, then return here to Play."
    }

    func endSession() {
        mode = .idle
        activeGame = nil
        lastRuntimeReport = nil
        launchMessage = nil
        localBootLog = []
    }
}
