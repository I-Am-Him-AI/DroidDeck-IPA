import Foundation

enum ExperimentalRuntime {
    enum Stage: String, CaseIterable, Identifiable {
        case launcher = "Launcher shell"
        case jailbreakGate = "Jailbreak / TrollStore gate"
        case madeiraHost = "Madeira / iDeck runtime"
        case jit = "JIT (StikDebug / RWX)"
        case translator = "FEX x86→ARM64"
        case wine = "Wine (Windows on device)"
        case graphics = "DXMT / D3D → Metal"
        case steam = "Steam / game session"

        var id: String { rawValue }

        @MainActor
        func ready(bootstrapped: Bool, native: NativeRuntimeBridge, jailbreak: JailbreakEnvironment) -> Bool {
            switch self {
            case .launcher:
                return true
            case .jailbreakGate:
                return jailbreak.experimentalRuntimeUnlocked
            case .madeiraHost:
                return native.anyNativeRuntimeInstalled
            case .jit:
                return jailbreak.jitProbe.writableExecutable || native.stikDebugInstalled
            case .translator, .wine, .graphics, .steam:
                // Provided inside Madeira/iDeck once installed + JIT ready.
                return native.anyNativeRuntimeInstalled && jailbreak.experimentalRuntimeUnlocked
            }
        }

        var note: String {
            switch self {
            case .launcher:
                return "DroidDeck library / remote + native handoff."
            case .jailbreakGate:
                return "Native mode is rooted/TrollStore-only in this app."
            case .madeiraHost:
                return "Install Madeira or iDeck IPA (GPL). That is the real on-device stack."
            case .jit:
                return "FEX needs JIT — StikDebug/StikJIT, or jb entitlements."
            case .translator:
                return "FEX-Emu inside Madeira translates the game’s x86/x64."
            case .wine:
                return "Wine (ARM64EC) provides Windows APIs in-process."
            case .graphics:
                return "DXMT / madeira-d3d12 draw D3D on Metal."
            case .steam:
                return "iDeck: real Steam Big Picture. Madeira: library + Dock."
            }
        }
    }

    struct LaunchReport {
        let allowed: Bool
        let title: String
        let message: String
    }

    @MainActor
    static func evaluateLocalLaunch(
        game: Game,
        env: JailbreakEnvironment,
        runtime: LocalRuntimeStore,
        downloads: DownloadManager
    ) -> LaunchReport {
        guard env.experimentalRuntimeUnlocked else {
            return LaunchReport(
                allowed: false,
                title: "Root / jailbreak required",
                message: "Native on-device play is jailbreak/TrollStore only. Use Remote Play on stock sideload, or install Madeira/iDeck after rooting."
            )
        }

        let (ok, reason) = runtime.canLaunchLocal(jailbreak: env)
        guard ok else {
            return LaunchReport(allowed: false, title: "Local runtime blocked", message: reason)
        }

        return LaunchReport(
            allowed: true,
            title: "Native path",
            message: "\(game.title): jb gate OK (\(reason)). Open Madeira/iDeck for real FEX+Wine+Metal play — or use the interactive local stub."
        )
    }

    @MainActor
    static func evaluateNativeMadeira(
        game: Game,
        env: JailbreakEnvironment,
        native: NativeRuntimeBridge
    ) -> LaunchReport {
        native.refresh()
        if native.anyNativeRuntimeInstalled {
            let steamHint = game.store == .steam
                ? "Steam: use iDeck Big Picture or Madeira’s Steam sign-in after JIT."
                : "\(game.store.rawValue): use Madeira and add the Windows .exe (or non-Steam in iDeck)."
            return LaunchReport(
                allowed: true,
                title: "Open native runtime",
                message: "\(native.statusLine). \(steamHint)"
            )
        }
        let jbNote = env.experimentalRuntimeUnlocked
            ? "TrollStore install recommended."
            : "Sideload + StikJIT works for Madeira/iDeck; TrollStore/root is more reliable."
        return LaunchReport(
            allowed: false,
            title: game.store == .steam ? "Install iDeck for Steam" : "Install Madeira",
            message: "\(jbNote) Get iDeck (Steam) or Madeira (all stores) IPA, enable JIT, then Play again."
        )
    }
}
