import SwiftUI

struct GameDetailView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var session: SessionController
    let game: Game

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                playRow
                metaGrid
                about
            }
            .padding(16)
        }
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    library.toggleFavorite(game.id)
                } label: {
                    Image(systemName: library.favorites.contains(game.id) ? "star.fill" : "star")
                        .foregroundStyle(DeckTheme.steam)
                }
            }
        }
    }

    private var hero: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [game.accent, DeckTheme.panel],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: 220)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.store.rawValue.uppercased())
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white.opacity(0.8))
                    Text(game.title)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(game.subtitle)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(18)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(DeckTheme.border, lineWidth: 1)
            )
    }

    private var playRow: some View {
        VStack(spacing: 10) {
            Button {
                session.requestPlay(for: game)
            } label: {
                Label("Play", systemImage: "play.fill")
                    .font(.headline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(.black)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(DeckTheme.steam)
                    )
            }
            .buttonStyle(.plain)

            Text("On-device Proton/Steam (Android DroidDeck) is not available on stock iOS. Play opens the sideload path: Steam Link / Remote Play host.")
                .font(.footnote)
                .foregroundStyle(DeckTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var metaGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 12
        ) {
            metaTile(title: "Playtime", value: String(format: "%.1fh", game.playtimeHours))
            metaTile(title: "Last played", value: game.lastPlayed)
            metaTile(title: "Store", value: game.store.rawValue)
            metaTile(title: "Tags", value: game.tags.joined(separator: ", "))
        }
    }

    private func metaTile(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(DeckTheme.muted)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("About this build")
                .font(.headline)
                .foregroundStyle(.white)
            Text("This sideloaded iOS app mirrors DroidDeck’s launcher flow (library, game page, session chrome). The Android app’s Linux Steam + Proton runtime cannot ship inside a normal iPhone IPA.")
                .font(.subheadline)
                .foregroundStyle(DeckTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }
}
