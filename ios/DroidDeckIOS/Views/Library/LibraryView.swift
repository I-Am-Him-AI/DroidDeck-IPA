import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var downloads: DownloadManager

    private let columns = [
        GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    storeChips
                    searchField
                    if let error = library.syncError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(DeckTheme.danger)
                    }
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(library.filtered) { game in
                            NavigationLink(value: game) {
                                GameCardView(
                                    game: game,
                                    isFavorite: library.favorites.contains(game.id)
                                )
                                .overlay(alignment: .bottomTrailing) {
                                    if downloads.isInstalled(game.id) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(DeckTheme.success)
                                            .padding(8)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .background(atmosphere.ignoresSafeArea())
            .navigationDestination(for: Game.self) { game in
                GameDetailView(game: game)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 0) {
                        Text("DroidDeck")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                        Text(" iOS")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(DeckTheme.steam)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await library.syncSteamLibrary(accounts: accounts) }
                    } label: {
                        Image(systemName: library.isSyncing ? "arrow.triangle.2.circlepath" : "arrow.clockwise")
                    }
                    .disabled(library.isSyncing)
                }
            }
            .onAppear { library.rebuild(accounts: accounts) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Library")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(libraryHeaderSubtitle)
                .font(.subheadline)
                .foregroundStyle(DeckTheme.muted)
        }
    }

    private var libraryHeaderSubtitle: String {
        let linked = accounts.linkedStoreCount
        if linked == 0 {
            return "\(library.filtered.count) games · link Steam / Xbox / Epic / GOG in Accounts"
        }
        return "\(library.filtered.count) games · \(linked) store(s) linked"
    }

    private var storeChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("All", selected: library.selectedStore == nil) {
                    library.selectedStore = nil
                }
                ForEach(Game.Storefront.allCases) { store in
                    chip(store.rawValue, selected: library.selectedStore == store) {
                        library.selectedStore = store
                    }
                }
            }
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(selected ? Color.black : .white)
                .background(
                    Capsule()
                        .fill(selected ? DeckTheme.steam : DeckTheme.panelElevated)
                )
                .overlay(
                    Capsule()
                        .stroke(DeckTheme.border, lineWidth: selected ? 0 : 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DeckTheme.muted)
            TextField("Search games", text: $library.query)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
    }

    private var atmosphere: some View {
        ZStack {
            DeckTheme.background
            RadialGradient(
                colors: [DeckTheme.steamDeep.opacity(0.18), .clear],
                center: .topTrailing,
                startRadius: 40,
                endRadius: 480
            )
        }
    }
}
