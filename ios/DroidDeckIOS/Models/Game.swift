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

    enum Storefront: String, CaseIterable, Hashable, Identifiable {
        case steam = "Steam"
        case gog = "GOG"
        case epic = "Epic"
        case xbox = "Xbox"
        case other = "Other"

        var id: String { rawValue }

        var playBlurb: String {
            switch self {
            case .steam:
                return "Streams with Steam Link. PC needs Steam + Remote Play. On-screen controls in Steam Link if you have no controller."
            case .xbox:
                return "Xbox Cloud Gaming in the browser, or stream a PC Game Pass install with Moonlight / Steam Link."
            case .epic:
                return "Install with Epic on your PC, then stream with Moonlight (Sunshine) or add as a non-Steam game + Steam Link."
            case .gog:
                return "Install with GOG Galaxy on your PC, then stream with Moonlight or Steam Link (non-Steam shortcut)."
            case .other:
                return "Whatever is on the PC can be streamed once Steam Link or Moonlight is paired."
            }
        }
    }
}

@MainActor
final class LibraryStore: ObservableObject {
    @Published var query = ""
    @Published var selectedStore: Game.Storefront?
    @Published var games: [Game] = []
    @Published var favorites: Set<String>
    @Published var usingSteamLibrary = false
    @Published var isSyncing = false
    @Published var syncError: String?

    private var steamGames: [Game] = SampleLibrary.steamSamples

    init() {
        favorites = ["220", "620", "292030", "xbox-forza", "epic-fortnite", "gog-cyberpunk"]
        rebuild(accounts: nil)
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

        if accounts?.gogLinked == true {
            merged.append(contentsOf: SampleLibrary.gogShelf(for: accounts?.gogName ?? "GOG"))
        }
        if accounts?.epicLinked == true {
            merged.append(contentsOf: SampleLibrary.epicShelf(for: accounts?.epicName ?? "Epic"))
        }
        if accounts?.xboxLinked == true {
            merged.append(contentsOf: SampleLibrary.xboxShelf(for: accounts?.xboxGamertag ?? "Xbox"))
        }

        var seen = Set<String>()
        games = merged.filter { seen.insert($0.id).inserted }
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
}

enum SampleLibrary {
    static let steamSamples: [Game] = [
        Game(id: "620", title: "Portal 2", store: .steam,
             accentRed: 0.95, accentGreen: 0.55, accentBlue: 0.15,
             subtitle: "Steam · sync to replace samples", playtimeHours: 42.5, lastPlayed: "2 days ago",
             tags: ["Puzzle", "Co-op"]),
        Game(id: "220", title: "Half-Life 2", store: .steam,
             accentRed: 0.85, accentGreen: 0.35, accentBlue: 0.12,
             subtitle: "Steam · sync to replace samples", playtimeHours: 28.1, lastPlayed: "Yesterday",
             tags: ["FPS", "Story"]),
        Game(id: "292030", title: "The Witcher 3", store: .steam,
             accentRed: 0.2, accentGreen: 0.45, accentBlue: 0.25,
             subtitle: "Steam · sync to replace samples", playtimeHours: 110.0, lastPlayed: "5 days ago",
             tags: ["RPG", "Open World"]),
        Game(id: "1245620", title: "Elden Ring", store: .steam,
             accentRed: 0.55, accentGreen: 0.35, accentBlue: 0.15,
             subtitle: "Steam · sync to replace samples", playtimeHours: 67.3, lastPlayed: "Last week",
             tags: ["Action", "RPG"]),
        Game(id: "1145360", title: "Hades", store: .steam,
             accentRed: 0.7, accentGreen: 0.15, accentBlue: 0.2,
             subtitle: "Steam · sync to replace samples", playtimeHours: 33.0, lastPlayed: "3 days ago",
             tags: ["Roguelike", "Action"]),
    ]

    /// Back-compat for older call sites.
    static var games: [Game] { steamSamples }

    static func gogShelf(for account: String) -> [Game] {
        [
            Game(id: "gog-witcher", title: "The Witcher 3 (GOG)", store: .gog,
                 accentRed: 0.45, accentGreen: 0.2, accentBlue: 0.7,
                 subtitle: "\(account) · install on PC → Moonlight / Steam Link", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["GOG", "RPG"]),
            Game(id: "gog-cyberpunk", title: "Cyberpunk 2077", store: .gog,
                 accentRed: 0.9, accentGreen: 0.75, accentBlue: 0.1,
                 subtitle: "\(account) · install on PC → Moonlight / Steam Link", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["GOG", "RPG"]),
            Game(id: "gog-disco", title: "Disco Elysium", store: .gog,
                 accentRed: 0.6, accentGreen: 0.15, accentBlue: 0.2,
                 subtitle: "\(account) · install on PC → stream", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["GOG", "RPG"]),
        ]
    }

    static func epicShelf(for account: String) -> [Game] {
        [
            Game(id: "epic-fortnite", title: "Fortnite", store: .epic,
                 accentRed: 0.15, accentGreen: 0.2, accentBlue: 0.55,
                 subtitle: "\(account) · Epic on PC → Moonlight / Steam Link", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["Epic", "Battle Royale"]),
            Game(id: "epic-rocket", title: "Rocket League", store: .epic,
                 accentRed: 0.1, accentGreen: 0.45, accentBlue: 0.85,
                 subtitle: "\(account) · Epic on PC → stream", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["Epic", "Sports"]),
            Game(id: "epic-gta", title: "GTA V (Epic)", store: .epic,
                 accentRed: 0.2, accentGreen: 0.55, accentBlue: 0.25,
                 subtitle: "\(account) · Epic on PC → stream", playtimeHours: 0, lastPlayed: "On PC",
                 tags: ["Epic", "Open World"]),
        ]
    }

    static func xboxShelf(for gamertag: String) -> [Game] {
        [
            Game(id: "xbox-forza", title: "Forza Horizon 5", store: .xbox,
                 accentRed: 0.1, accentGreen: 0.7, accentBlue: 0.3,
                 subtitle: "\(gamertag) · Cloud or PC Game Pass → stream", playtimeHours: 0, lastPlayed: "Cloud / PC",
                 tags: ["Xbox", "Racing", "Cloud"]),
            Game(id: "xbox-halo", title: "Halo Infinite", store: .xbox,
                 accentRed: 0.05, accentGreen: 0.45, accentBlue: 0.85,
                 subtitle: "\(gamertag) · Cloud or PC → stream", playtimeHours: 0, lastPlayed: "Cloud / PC",
                 tags: ["Xbox", "FPS", "Cloud"]),
            Game(id: "xbox-sea", title: "Sea of Thieves", store: .xbox,
                 accentRed: 0.05, accentGreen: 0.55, accentBlue: 0.55,
                 subtitle: "\(gamertag) · Cloud or PC → stream", playtimeHours: 0, lastPlayed: "Cloud / PC",
                 tags: ["Xbox", "Adventure", "Cloud"]),
            Game(id: "xbox-starfield", title: "Starfield", store: .xbox,
                 accentRed: 0.15, accentGreen: 0.25, accentBlue: 0.45,
                 subtitle: "\(gamertag) · Game Pass → Cloud or PC stream", playtimeHours: 0, lastPlayed: "Cloud / PC",
                 tags: ["Xbox", "RPG", "Cloud"]),
        ]
    }
}
