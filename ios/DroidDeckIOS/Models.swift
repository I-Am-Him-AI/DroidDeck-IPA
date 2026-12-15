import Foundation

struct CapabilityRow: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let available: Bool
}

enum PortConstants {
    static let androidVersion = "0.8.0085"
    static let androidReleaseURL = URL(string: "https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085")!
    static let upstreamURL = URL(string: "https://github.com/Droid-Deck/DroidDeck")!
    static let steamLinkURL = URL(string: "https://apps.apple.com/app/steam-link/id1246969117")!
    static let siteURL = URL(string: "https://droid-deck.dev/")!

    static let capabilities: [CapabilityRow] = [
        .init(
            title: "Launcher shell",
            detail: "This IPA: status, roadmap, links to Android and Steam Link.",
            available: true
        ),
        .init(
            title: "Steam Remote Play / Steam Link",
            detail: "Playable on iPhone today by streaming from a host PC or Deck.",
            available: true
        ),
        .init(
            title: "On-device ARM64 Steam + Proton",
            detail: "Blocked on stock iOS (sandbox, JIT, process model, Metal≠Vulkan).",
            available: false
        ),
        .init(
            title: "APK converted to IPA",
            detail: "Not possible. Different OS, binaries, and graphics stack.",
            available: false
        ),
    ]
}
