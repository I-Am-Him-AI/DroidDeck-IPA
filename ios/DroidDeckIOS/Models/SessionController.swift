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

    func launchSteamLink(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        if let runURL = SteamAPI.steamRunURL(appID: game.id),
           UIApplication.shared.canOpenURL(runURL) {
            UIApplication.shared.open(runURL)
            launchMessage = "Remote: opened steam://rungameid/\(game.id)"
        } else {
            UIApplication.shared.open(DeckLinks.steamLink)
            launchMessage = "Remote fallback: Steam Link"
        }
        mode = .remotePlay
    }

    func endSession() {
        mode = .idle
        activeGame = nil
        lastRuntimeReport = nil
        launchMessage = nil
        localBootLog = []
    }
}
