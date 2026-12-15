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
            subtitle: "Co-op puzzle classic",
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
            subtitle: "Orange Box era FPS",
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
            subtitle: "Open-world RPG",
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
            subtitle: "FromSoftware epic",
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
            subtitle: "Roguelike dungeon crawl",
            playtimeHours: 33.0,
            lastPlayed: "3 days ago",
            tags: ["Roguelike", "Action"]
        ),
        Game(
            id: "812140",
            title: "Assassin's Creed Odyssey",
            store: .other,
            accentRed: 0.15,
            accentGreen: 0.45,
            accentBlue: 0.7,
            subtitle: "Installed via store bridge",
            playtimeHours: 19.4,
            lastPlayed: "2 weeks ago",
            tags: ["Action", "Open World"]
        ),
        Game(
            id: "gog-witcher2",
            title: "The Witcher 2",
            store: .gog,
            accentRed: 0.45,
            accentGreen: 0.2,
            accentBlue: 0.55,
            subtitle: "GOG library entry",
            playtimeHours: 14.2,
            lastPlayed: "Never on this device",
            tags: ["RPG"]
        ),
        Game(
            id: "epic-control",
            title: "Control",
            store: .epic,
            accentRed: 0.25,
            accentGreen: 0.55,
            accentBlue: 0.85,
            subtitle: "Epic Games library",
            playtimeHours: 8.0,
            lastPlayed: "Never on this device",
            tags: ["Action", "Third-person"]
        ),
        Game(
            id: "xbox-forza",
            title: "Forza Horizon 5",
            store: .xbox,
            accentRed: 0.1,
            accentGreen: 0.65,
            accentBlue: 0.35,
            subtitle: "Xbox / PC Game Pass title",
            playtimeHours: 22.7,
            lastPlayed: "Last month",
            tags: ["Racing"]
        ),
    ]
}
