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
    static let xbox = Color(red: 0.10, green: 0.72, blue: 0.25)
    static let epic = Color(red: 0.85, green: 0.85, blue: 0.88)
    static let gog = Color(red: 0.55, green: 0.25, blue: 0.75)
}

enum DeckLinks {
    static let steamLinkAppStore = URL(string: "https://apps.apple.com/app/steam-link/id1246969117")!
    static let steamLink = steamLinkAppStore
    static let steamLinkScheme = URL(string: "steamlink://")!
    static let steamAPIKey = URL(string: "https://steamcommunity.com/dev/apikey")!
    static let moonlightAppStore = URL(string: "https://apps.apple.com/app/moonlight-game-streaming/id1000557388")!
    static let moonlightScheme = URL(string: "moonlight://")!
    static let xboxCloud = URL(string: "https://www.xbox.com/play")!
    static let xboxAppStore = URL(string: "https://apps.apple.com/app/xbox/id1491717838")!
    static let epicSite = URL(string: "https://store.epicgames.com/")!
    static let gogSite = URL(string: "https://www.gog.com/")!
    static let androidRelease = URL(string: "https://github.com/Droid-Deck/DroidDeck/releases/tag/0.8.0085")!
    static let upstream = URL(string: "https://github.com/Droid-Deck/DroidDeck")!
    static let site = URL(string: "https://droid-deck.dev/")!
    static let madeiraReleases = URL(string: "https://github.com/willfaust/Madeira/releases")!
    static let iDeckReleases = URL(string: "https://github.com/kuscholar/iDeck/releases")!
    static let madeiraRepo = URL(string: "https://github.com/willfaust/Madeira")!
    static let iDeckRepo = URL(string: "https://github.com/kuscholar/iDeck")!
}
