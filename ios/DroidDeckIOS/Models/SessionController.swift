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
            "game prefix: \(game.id)",
            "mode: on-device local (rooted only)",
        ]
        mode = .localPlay
        showCapabilitySheet = false
    }

    func launchDefaultRemote(for game: Game) {
        guard AppFlavor.current.isRemote else {
            launchMessage = "Remote streaming is only in DroidDeck Remote."
            return
        }
        switch game.store.defaultRemote {
        case .steamLink: launchSteamLink(for: game)
        case .moonlight: launchMoonlight(for: game)
        case .xboxCloud: launchXboxCloud(for: game)
        }
    }

    func launchSteamLink(for game: Game) {
        guard AppFlavor.current.isRemote else {
            launchMessage = "Remote streaming is only in DroidDeck Remote."
            return
        }
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .steamLink

        if UIApplication.shared.canOpenURL(DeckLinks.steamLinkScheme) {
            UIApplication.shared.open(DeckLinks.steamLinkScheme)
            launchMessage = game.store == .steam
                ? "Steam Link — connect to PC, play \(game.title). No controller? Use on-screen controls."
                : "Steam Link — add \(game.title) (\(game.store.rawValue)) as non-Steam on the PC, or launch it on the desktop after connect."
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
        launchMessage = "Install Steam Link, pair your PC, then Play again."
    }

    func launchMoonlight(for game: Game) {
        guard AppFlavor.current.isRemote else {
            launchMessage = "Remote streaming is only in DroidDeck Remote."
            return
        }
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .moonlight

        if UIApplication.shared.canOpenURL(DeckLinks.moonlightScheme) {
            UIApplication.shared.open(DeckLinks.moonlightScheme)
            launchMessage = "Moonlight → your PC. Launch \(game.title) (\(game.store.rawValue)) on the desktop. On-screen controls are in Moonlight."
        } else {
            UIApplication.shared.open(DeckLinks.moonlightAppStore)
            launchMessage = "Install Moonlight + Sunshine on the PC to stream \(game.store.rawValue) games."
        }
    }

    func launchXboxCloud(for game: Game) {
        guard AppFlavor.current.isRemote else {
            launchMessage = "Remote streaming is only in DroidDeck Remote."
            return
        }
        activeGame = game
        showCapabilitySheet = false
        mode = .remotePlay
        lastMethod = .xboxCloud
        UIApplication.shared.open(DeckLinks.xboxCloud)
        launchMessage = "Xbox Cloud Gaming — sign in and start \(game.title). Touch controls are in the cloud player."
    }

    func endSession() {
        mode = .idle
        activeGame = nil
        lastRuntimeReport = nil
        launchMessage = nil
        localBootLog = []
    }
}
