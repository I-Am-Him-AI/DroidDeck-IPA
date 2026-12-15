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
            ZStack(alignment: .topLeading) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        filterBar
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

                if library.showStoreMenu {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.2)) {
                                library.showStoreMenu = false
                            }
                        }

                    storeMenu
                        .padding(.top, 56)
                        .padding(.leading, 12)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
            }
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
            Text("\(library.filtered.count) games · \(accounts.linkedStoreCount) stores · filter like Android DroidDeck")
                .font(.subheadline)
                .foregroundStyle(DeckTheme.muted)
        }
    }

    private var filterBar: some View {
        HStack {
            Button {
                withAnimation(.easeOut(duration: 0.2)) {
                    library.showStoreMenu.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2.fill")
                    Text(library.filterTitle)
                        .fontWeight(.semibold)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(DeckTheme.steam))
            }
            .buttonStyle(.plain)

            Spacer()

            Image(systemName: "slider.horizontal.3")
                .foregroundStyle(DeckTheme.muted)
                .padding(10)
                .background(Circle().fill(DeckTheme.panel))
        }
    }

    /// Android-style left store list (All, Steam, Epic, EA, Xbox, …).
    private var storeMenu: some View {
        VStack(alignment: .leading, spacing: 0) {
            storeRow(title: "All", color: DeckTheme.steam, selected: library.selectedStore == nil) {
                library.selectedStore = nil
            }
            ForEach(Game.Storefront.allCases) { store in
                storeRow(title: store.rawValue, color: store.dotColor, selected: library.selectedStore == store) {
                    library.selectedStore = store
                }
            }
        }
        .padding(.vertical, 8)
        .frame(width: 210)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(red: 0.12, green: 0.14, blue: 0.16))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.45), radius: 16, y: 8)
    }

    private func storeRow(title: String, color: Color, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            withAnimation(.easeOut(duration: 0.2)) {
                library.showStoreMenu = false
            }
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
                Text(title)
                    .font(.subheadline.weight(selected ? .bold : .regular))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(selected ? Color.white.opacity(0.08) : Color.clear)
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
