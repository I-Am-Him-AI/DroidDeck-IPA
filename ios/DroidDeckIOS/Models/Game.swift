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
    }
}

@MainActor
final class LibraryStore: ObservableObject {
    @Published var query = ""
    @Published var selectedStore: Game.Storefront?
    @Published var games: [Game]
    @Published var favorites: Set<String>
    @Published var usingSteamLibrary = false
    @Published var isSyncing = false
    @Published var syncError: String?

    init() {
        games = SampleLibrary.games
        favorites = ["220", "620", "292030"]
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
            }
            games = remote.isEmpty ? SampleLibrary.games : remote
            usingSteamLibrary = !remote.isEmpty
            try? await accounts.refreshProfile(apiKey: apiKey)
        } catch {
            syncError = error.localizedDescription
        }
    }

    func restoreSampleLibrary() {
        games = SampleLibrary.games
        usingSteamLibrary = false
        syncError = nil
    }
}

enum SampleLibrary {
    static let games: [Game] = [
        Game(
            id: "620",
            title: "Portal 2",
            store: .steam,
            accentRed: 0.95,
            accentGreen: 0.55,
            accentBlue: 0.15,
            subtitle: "Sample · replace by syncing Steam",
            playtimeHours: 42.5,
            lastPlayed: "2 days ago",
            tags: ["Puzzle", "Co-op"]
        ),
        Game(
            id: "220",
            title: "Half-Life 2",
            store: .steam,
            accentRed: 0.85,
            accentGreen: 0.35,
            accentBlue: 0.12,
            subtitle: "Sample · replace by syncing Steam",
            playtimeHours: 28.1,
            lastPlayed: "Yesterday",
            tags: ["FPS", "Story"]
        ),
        Game(
            id: "292030",
            title: "The Witcher 3",
            store: .steam,
            accentRed: 0.2,
            accentGreen: 0.45,
            accentBlue: 0.25,
            subtitle: "Sample · replace by syncing Steam",
            playtimeHours: 110.0,
            lastPlayed: "5 days ago",
            tags: ["RPG", "Open World"]
        ),
        Game(
            id: "1245620",
            title: "Elden Ring",
            store: .steam,
            accentRed: 0.55,
            accentGreen: 0.35,
            accentBlue: 0.15,
            subtitle: "Sample · replace by syncing Steam",
            playtimeHours: 67.3,
            lastPlayed: "Last week",
            tags: ["Action", "RPG"]
        ),
        Game(
            id: "1145360",
            title: "Hades",
            store: .steam,
            accentRed: 0.7,
            accentGreen: 0.15,
            accentBlue: 0.2,
            subtitle: "Sample · replace by syncing Steam",
            playtimeHours: 33.0,
            lastPlayed: "3 days ago",
            tags: ["Roguelike", "Action"]
        ),
    ]
}
