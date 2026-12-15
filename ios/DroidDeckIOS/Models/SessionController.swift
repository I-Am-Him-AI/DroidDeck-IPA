import Foundation
import SwiftUI

enum SessionMode: String {
    case idle
    case launching
    case remotePlayHint
}

@MainActor
final class SessionController: ObservableObject {
    @Published var mode: SessionMode = .idle
    @Published var activeGame: Game?
    @Published var showCapabilitySheet = false
    @Published var fpsTarget = 60
    @Published var performancePreset = "Balanced"
    @Published var touchControlsEnabled = true

    func requestPlay(for game: Game) {
        activeGame = game
        showCapabilitySheet = true
    }

    func beginRemotePlayHint() {
        mode = .remotePlayHint
        showCapabilitySheet = false
    }

    func endSession() {
        mode = .idle
        activeGame = nil
    }
}
