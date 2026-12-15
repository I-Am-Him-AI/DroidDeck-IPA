import Foundation

enum ExperimentalRuntime {
    enum Stage: String, CaseIterable, Identifiable {
        case launcher = "Launcher shell"
        case jailbreakGate = "Jailbreak / TrollStore gate"
        case madeiraHost = "Embedded Madeira runtime"
        case jit = "JIT (in-app / StikDebug)"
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
                return jailbreak.jitProbe.writableExecutable || native.stikDebugInstalled || native.isEmbeddedRuntimeBuild
            case .translator, .wine, .graphics, .steam:
                return native.anyNativeRuntimeInstalled
            }
        }

        var note: String {
            switch self {
            case .launcher:
                return "DroidDeck library / remote or native."
            case .jailbreakGate:
                return "Native IPA prefers TrollStore / jailbreak entitlements."
            case .madeiraHost:
                return "Madeira FEX+Wine+Metal is packaged inside DroidDeck Native."
            case .jit:
                return "Enable JIT with the built-in helper (or StikDebug)."
            case .translator:
                return "FEX-Emu translates the game’s x86/x64."
            case .wine:
                return "Wine (ARM64EC) provides Windows APIs in-process."
            case .graphics:
                return "DXMT / madeira-d3d12 draw D3D on Metal."
            case .steam:
                return "In-app Steam / Madeira Dock — no separate iDeck app."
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
                title: "Root / jailbreak recommended",
                message: "Use DroidDeck Native with TrollStore. Stock sideload should use DroidDeck Remote."
            )
        }

        let (ok, reason) = runtime.canLaunchLocal(jailbreak: env)
        guard ok else {
            return LaunchReport(allowed: false, title: "Local runtime blocked", message: reason)
        }

        return LaunchReport(
            allowed: true,
            title: "Native path",
            message: "\(game.title): \(reason). Play uses the embedded Madeira runtime in the release Native IPA."
        )
    }

    @MainActor
    static func evaluateNativeMadeira(
        game: Game,
        env: JailbreakEnvironment,
        native: NativeRuntimeBridge
    ) -> LaunchReport {
        native.refresh()
        if native.anyNativeRuntimeInstalled || native.isEmbeddedRuntimeBuild {
            let steamHint = game.store == .steam
                ? "Steam installs and runs inside this app after JIT."
                : "\(game.store.rawValue): install/play inside this app (or add a Windows .exe)."
            return LaunchReport(
                allowed: true,
                title: "Embedded runtime ready",
                message: "\(native.statusLine). \(steamHint)"
            )
        }
        return LaunchReport(
            allowed: false,
            title: "Need release Native IPA",
            message: "This Xcode shell has no Wine/FEX binaries. Install DroidDeck-Native.ipa from Releases (Madeira embedded)."
        )
    }
}
