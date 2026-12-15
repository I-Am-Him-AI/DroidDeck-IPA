import SwiftUI

enum DeckTheme {
    static let background = Color(red: 0.027, green: 0.055, blue: 0.082)
    static let panel = Color(red: 0.05, green: 0.09, blue: 0.13)
    static let panelElevated = Color(red: 0.07, green: 0.12, blue: 0.17)
    static let steam = Color(red: 0.40, green: 0.75, blue: 0.96)
    static let steamDeep = Color(red: 0.10, green: 0.62, blue: 1.0)
    static let muted = Color(red: 0.54, green: 0.64, blue: 0.71)
    static let border = Color(red: 0.40, green: 0.75, blue: 0.96).opacity(0.22)
    static let danger = Color(red: 0.89, green: 0.36, blue: 0.42)
    static let success = Color(red: 0.35, green: 0.78, blue: 0.52)
}

enum DeckLinks {
    static let steamLink = URL(string: "https://apps.apple.com/app/steam-link/id1246969117")!
    static let steamAPIKey = URL(string: "https://steamcommunity.com/dev/apikey")!
    static let androidRelease = URL(string: "https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085")!
    static let upstream = URL(string: "https://github.com/Droid-Deck/DroidDeck")!
    static let site = URL(string: "https://droid-deck.dev/")!
}
