import Foundation
import SwiftUI

struct Game: Identifiable, Hashable {
    let id: String
    let title: String
    let store: Storefront
    let accentRed: Double
    let accentGreen: Double
    let accentBlue: Double
    let subtitle: String
    let playtimeHours: Double
    let lastPlayed: String
    let tags: [String]

    var accent: Color {
        Color(red: accentRed, green: accentGreen, blue: accentBlue)
    }

    /// Same store list as Android DroidDeck’s left filter.
    enum Storefront: String, CaseIterable, Hashable, Identifiable {
        case steam = "Steam"
        case epic = "Epic"
        case ea = "EA"
        case xbox = "Xbox"
        case gog = "GOG"
        case rockstar = "Rockstar"
        case itch = "Itch.io"
        case ubisoft = "Ubisoft"
        case amazon = "Amazon"
        case battleNet = "Battle.net"
        case gameJolt = "Game Jolt"
        case custom = "Custom games"

        var id: String { rawValue }

        var badgeLabel: String {
            switch self {
            case .epic: return "Epic Games"
            case .custom: return "Custom"
            default: return rawValue
            }
        }

        var dotColor: Color {
            switch self {
            case .steam: return Color(red: 0.10, green: 0.62, blue: 1.0)
            case .epic: return Color(red: 0.85, green: 0.85, blue: 0.88)
            case .ea: return Color(red: 0.90, green: 0.15, blue: 0.18)
            case .xbox: return Color(red: 0.10, green: 0.72, blue: 0.25)
            case .gog: return Color(red: 0.55, green: 0.25, blue: 0.75)
            case .rockstar: return Color(red: 0.95, green: 0.45, blue: 0.10)
            case .itch: return Color(red: 0.90, green: 0.25, blue: 0.40)
            case .ubisoft: return Color(red: 0.92, green: 0.92, blue: 0.95)
            case .amazon: return Color(red: 0.55, green: 0.35, blue: 0.15)
            case .battleNet: return Color(red: 0.05, green: 0.45, blue: 0.90)
            case .gameJolt: return Color(red: 0.55, green: 0.85, blue: 0.25)
            case .custom: return Color(red: 0.55, green: 0.58, blue: 0.62)
            }
        }

        var playBlurb: String {
            switch self {
            case .steam:
                return "Steam Link to your PC. On-screen controls in Steam Link if you have no controller."
            case .xbox:
                return "Xbox Cloud Gaming, or Moonlight if it’s installed on your PC (Game Pass)."
            case .epic, .ea, .gog, .rockstar, .itch, .ubisoft, .amazon, .battleNet, .gameJolt, .custom:
                return "Install with this launcher on your PC, then stream with Moonlight (Sunshine) or Steam Link as a non-Steam game."
            }
        }

        /// Default remote path — mirrors Android multi-store coverage via PC stream / cloud.
        var defaultRemote: RemotePlayMethod {
            switch self {
            case .steam: return .steamLink
            case .xbox: return .xboxCloud
            default: return .moonlight
            }
        }
    }
}

@MainActor
final class LibraryStore: ObservableObject {
    @Published var query = ""
    @Published var selectedStore: Game.Storefront?
    @Published var showStoreMenu = false
    @Published var games: [Game] = []
    @Published var favorites: Set<String>
    @Published var usingSteamLibrary = false
    @Published var isSyncing = false
    @Published var syncError: String?

    private var steamGames: [Game] = SampleLibrary.steamSamples

    init() {
        favorites = ["220", "620", "epic-fortnite", "xbox-forza", "ea-fifa"]
        rebuild(accounts: nil)
    }

    var filterTitle: String {
        selectedStore?.rawValue ?? "All"
    }

    var filtered: [Game] {
        games.filter { game in
            let storeOK = selectedStore.map { game.store == $0 } ?? true
            let queryOK =
                query.isEmpty
                || game.title.localizedCaseInsensitiveContains(query)
                || game.tags.contains { $0.localizedCaseInsensitiveContains(query) }
            return storeOK && queryOK
        }
    }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) {
            favorites.remove(id)
        } else {
            favorites.insert(id)
        }
    }

    func rebuild(accounts: AccountStore?) {
        var merged: [Game] = []
        merged.append(contentsOf: usingSteamLibrary ? steamGames : SampleLibrary.steamSamples)

        guard let accounts else {
            games = dedupe(merged)
            return
        }

        // Always show a shelf for every Android-parity store once linked (or Custom always available).
        for store in Game.Storefront.allCases where store != .steam {
            if accounts.isLinked(store) {
                merged.append(contentsOf: SampleLibrary.shelf(for: store, accountLabel: accounts.displayName(for: store)))
            }
        }

        games = dedupe(merged)
    }

    func syncSteamLibrary(accounts: AccountStore) async {
        syncError = nil
        guard let steamID = accounts.steamID64 else {
            syncError = "Sign in with Steam first."
            return
        }
        guard let apiKey = accounts.apiKey() else {
            syncError = "Add your Steam Web API key in Accounts."
            return
        }
        isSyncing = true
        defer { isSyncing = false }
        do {
            let remote = try await SteamAPI.fetchOwnedGames(steamID: steamID, apiKey: apiKey)
            if remote.isEmpty {
                syncError = "Steam returned 0 games. Profile library may be private — set Game details to Public."
                steamGames = SampleLibrary.steamSamples
                usingSteamLibrary = false
            } else {
                steamGames = remote
                usingSteamLibrary = true
            }
            rebuild(accounts: accounts)
            try? await accounts.refreshProfile(apiKey: apiKey)
        } catch {
            syncError = error.localizedDescription
        }
    }

    func restoreSampleLibrary(accounts: AccountStore) {
        steamGames = SampleLibrary.steamSamples
        usingSteamLibrary = false
        syncError = nil
        rebuild(accounts: accounts)
    }

    private func dedupe(_ items: [Game]) -> [Game] {
        var seen = Set<String>()
        return items.filter { seen.insert($0.id).inserted }
    }
}

enum SampleLibrary {
    static let steamSamples: [Game] = [
        Game(id: "620", title: "Portal 2", store: .steam,
             accentRed: 0.95, accentGreen: 0.55, accentBlue: 0.15,
             subtitle: "Steam", playtimeHours: 42.5, lastPlayed: "2 days ago", tags: ["Puzzle"]),
        Game(id: "220", title: "Half-Life 2", store: .steam,
             accentRed: 0.85, accentGreen: 0.35, accentBlue: 0.12,
             subtitle: "Steam", playtimeHours: 28.1, lastPlayed: "Yesterday", tags: ["FPS"]),
        Game(id: "292030", title: "The Witcher 3", store: .steam,
             accentRed: 0.2, accentGreen: 0.45, accentBlue: 0.25,
             subtitle: "Steam", playtimeHours: 110, lastPlayed: "5 days ago", tags: ["RPG"]),
        Game(id: "1245620", title: "Elden Ring", store: .steam,
             accentRed: 0.55, accentGreen: 0.35, accentBlue: 0.15,
             subtitle: "Steam", playtimeHours: 67.3, lastPlayed: "Last week", tags: ["Action"]),
        Game(id: "1145360", title: "Hades", store: .steam,
             accentRed: 0.7, accentGreen: 0.15, accentBlue: 0.2,
             subtitle: "Steam", playtimeHours: 33, lastPlayed: "3 days ago", tags: ["Roguelike"]),
    ]

    static var games: [Game] { steamSamples }

    static func shelf(for store: Game.Storefront, accountLabel: String) -> [Game] {
        let label = accountLabel
        switch store {
        case .steam:
            return steamSamples
        case .epic:
            return [
                g("epic-fortnite", "Fortnite", .epic, 0.15, 0.2, 0.55, label),
                g("epic-rocket", "Rocket League", .epic, 0.1, 0.45, 0.85, label),
                g("epic-gta", "GTA V (Epic)", .epic, 0.2, 0.55, 0.25, label),
            ]
        case .ea:
            return [
                g("ea-fifa", "EA Sports FC", .ea, 0.85, 0.1, 0.15, label),
                g("ea-apex", "Apex Legends", .ea, 0.7, 0.15, 0.2, label),
                g("ea-bf", "Battlefield 2042", .ea, 0.55, 0.1, 0.1, label),
            ]
        case .xbox:
            return [
                g("xbox-forza", "Forza Horizon 5", .xbox, 0.1, 0.7, 0.3, label),
                g("xbox-halo", "Halo Infinite", .xbox, 0.05, 0.45, 0.85, label),
                g("xbox-sea", "Sea of Thieves", .xbox, 0.05, 0.55, 0.55, label),
                g("xbox-starfield", "Starfield", .xbox, 0.15, 0.25, 0.45, label),
            ]
        case .gog:
            return [
                g("gog-witcher", "The Witcher 3 (GOG)", .gog, 0.45, 0.2, 0.7, label),
                g("gog-cyberpunk", "Cyberpunk 2077", .gog, 0.9, 0.75, 0.1, label),
                g("gog-disco", "Disco Elysium", .gog, 0.6, 0.15, 0.2, label),
            ]
        case .rockstar:
            return [
                g("rstar-gta", "Grand Theft Auto V", .rockstar, 0.9, 0.4, 0.1, label),
                g("rstar-rdr2", "Red Dead Redemption 2", .rockstar, 0.55, 0.2, 0.1, label),
            ]
        case .itch:
            return [
                g("itch-celeste", "Celeste", .itch, 0.9, 0.3, 0.45, label),
                g("itch-hades-like", "Indie shelf title", .itch, 0.85, 0.2, 0.35, label),
            ]
        case .ubisoft:
            return [
                g("ubi-ac", "Assassin's Creed", .ubisoft, 0.7, 0.7, 0.75, label),
                g("ubi-rainbow", "Rainbow Six Siege", .ubisoft, 0.5, 0.55, 0.6, label),
            ]
        case .amazon:
            return [
                g("amz-newworld", "New World", .amazon, 0.5, 0.3, 0.15, label),
                g("amz-lostark", "Lost Ark", .amazon, 0.45, 0.25, 0.1, label),
            ]
        case .battleNet:
            return [
                g("bnet-wow", "World of Warcraft", .battleNet, 0.05, 0.4, 0.85, label),
                g("bnet-ow", "Overwatch 2", .battleNet, 0.1, 0.5, 0.9, label),
                g("bnet-diablo", "Diablo IV", .battleNet, 0.4, 0.05, 0.1, label),
            ]
        case .gameJolt:
            return [
                g("gj-indie1", "Game Jolt title", .gameJolt, 0.5, 0.8, 0.2, label),
            ]
        case .custom:
            return [
                g("custom-1", "Custom / non-store EXE", .custom, 0.45, 0.48, 0.52, label),
                g("custom-2", "Emulator shortcut", .custom, 0.4, 0.42, 0.48, label),
            ]
        }
    }

    private static func g(
        _ id: String, _ title: String, _ store: Game.Storefront,
        _ r: Double, _ g: Double, _ b: Double, _ account: String
    ) -> Game {
        Game(
            id: id, title: title, store: store,
            accentRed: r, accentGreen: g, accentBlue: b,
            subtitle: "\(account) · PC stream",
            playtimeHours: 0, lastPlayed: "On PC",
            tags: [store.rawValue]
        )
    }
}
