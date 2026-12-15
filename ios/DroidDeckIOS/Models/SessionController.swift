import Foundation
import SwiftUI
import UIKit

enum SessionMode: String {
    case idle
    case remotePlayHint
    case experimentalArmed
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

    func requestPlay(for game: Game) {
        activeGame = game
        lastRuntimeReport = nil
        showCapabilitySheet = true
    }

    func beginRemotePlayHint() {
        mode = .remotePlayHint
        showCapabilitySheet = false
    }

    func armExperimental(report: ExperimentalRuntime.LaunchReport) {
        lastRuntimeReport = report
        mode = .experimentalArmed
        showCapabilitySheet = false
    }

    func launchSteamLink(for game: Game) {
        activeGame = game
        showCapabilitySheet = false
        if let runURL = SteamAPI.steamRunURL(appID: game.id),
           UIApplication.shared.canOpenURL(runURL) {
            UIApplication.shared.open(runURL)
            launchMessage = "Opened steam://rungameid/\(game.id)"
            mode = .remotePlayHint
            return
        }
        UIApplication.shared.open(DeckLinks.steamLink)
        launchMessage = "Steam app not available — opened Steam Link in App Store / client."
        mode = .remotePlayHint
    }

    func endSession() {
        mode = .idle
        activeGame = nil
        lastRuntimeReport = nil
        launchMessage = nil
    }
}
