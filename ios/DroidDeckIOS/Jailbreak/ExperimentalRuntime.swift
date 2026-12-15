import Foundation

enum ExperimentalRuntime {
    enum Stage: String, CaseIterable, Identifiable {
        case launcher = "Launcher shell"
        case jailbreakGate = "Jailbreak gate + JIT probe"
        case localHost = "Local on-device host (stub)"
        case userspace = "Linux/userspace bootstrap"
        case translator = "FEX / x86 translation (JIT)"
        case graphics = "Vulkan → Metal (MoltenVK)"
        case steam = "Steam + Proton session"

        var id: String { rawValue }

        func ready(runtime: LocalRuntimeStore) -> Bool {
            switch self {
            case .launcher, .jailbreakGate:
                return true
            case .localHost:
                return runtime.bootstrapped
            default:
                return false
            }
        }

        var note: String {
            switch self {
            case .launcher:
                return "SwiftUI library / session chrome."
            case .jailbreakGate:
                return "Rooted/jb only for local play."
            case .localHost:
                return "On-device folders + stub runtime; local session UI runs on phone."
            case .userspace:
                return "Full Linux userland pack — next."
            case .translator:
                return "FEX-class JIT once RWX is stable."
            case .graphics:
                return "Metal / MoltenVK compositor."
            case .steam:
                return "Steam + Proton after translator + graphics."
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
                message: "Local on-device DroidDeck only runs on a rooted/jailbroken iPhone. Stock sideload cannot do local Proton."
            )
        }

        let (ok, reason) = runtime.canLaunchLocal(jailbreak: env)
        guard ok else {
            return LaunchReport(allowed: false, title: "Local runtime blocked", message: reason)
        }

        guard downloads.isInstalled(game.id) || runtime.hasLocalInstall(game.id) else {
            return LaunchReport(
                allowed: false,
                title: "Not installed locally",
                message: "Download the game first so a local on-device prefix is created."
            )
        }

        return LaunchReport(
            allowed: true,
            title: "Local session",
            message: "\(game.title) launching on-device (jailbreak local host). Stub runtime is active; FEX/Proton packs are not in this IPA yet — session still runs locally on the phone."
        )
    }
}
