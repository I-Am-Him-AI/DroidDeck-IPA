import Foundation

/// Placeholder host for the jailbreak-only on-device path.
/// Next milestones (not implemented yet): bootstrap userspace, FEX/JIT, MoltenVK, Steam/Proton.
enum ExperimentalRuntime {
    enum Stage: String, CaseIterable, Identifiable {
        case launcher = "Launcher shell"
        case jailbreakGate = "Jailbreak gate + JIT probe"
        case userspace = "Linux/userspace bootstrap"
        case translator = "FEX / x86 translation (JIT)"
        case graphics = "Vulkan → Metal (MoltenVK)"
        case steam = "Steam + Proton session"

        var id: String { rawValue }

        var ready: Bool {
            switch self {
            case .launcher, .jailbreakGate: return true
            default: return false
            }
        }

        var note: String {
            switch self {
            case .launcher:
                return "SwiftUI library / session chrome ships in this IPA."
            case .jailbreakGate:
                return "Detect jb + probe RWX mappings; entitlements in DroidDeckIOS.entitlements."
            case .userspace:
                return "Need a jb-safe bootstrap (rootless paths under /var/jb). Not started."
            case .translator:
                return "Port or embed an ARM64 JIT translator once RWX is reliable."
            case .graphics:
                return "Games need Metal; evaluate MoltenVK / custom compositor."
            case .steam:
                return "Only after userspace + translator + graphics are alive."
            }
        }
    }

    struct LaunchReport {
        let allowed: Bool
        let title: String
        let message: String
    }

    @MainActor
    static func evaluateLaunch(gameTitle: String, env: JailbreakEnvironment) -> LaunchReport {
        guard env.experimentalRuntimeUnlocked else {
            return LaunchReport(
                allowed: false,
                title: "Jailbreak required",
                message: "On-device DroidDeck needs a jailbroken (or equivalently privileged) iPhone. Stock sideload can only do the launcher + Steam Link."
            )
        }

        if !env.jitProbe.writableExecutable && !env.forceDeveloperOverride {
            return LaunchReport(
                allowed: false,
                title: "JIT mapping unavailable",
                message: "Install this build with jailbreak entitlements (dynamic-codesigning). Without RWX memory, FEX-style translation cannot run."
            )
        }

        return LaunchReport(
            allowed: true,
            title: "Experimental path armed",
            message: "\(gameTitle): jailbreak gate passed. Userspace / FEX / Proton are not wired yet — this build records the unlock and keeps session chrome ready for the next milestone."
        )
    }
}
