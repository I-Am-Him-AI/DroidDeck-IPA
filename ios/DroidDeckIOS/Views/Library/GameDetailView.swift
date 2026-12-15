import SwiftUI

struct GameDetailView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var downloads: DownloadManager
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var runtime: LocalRuntimeStore
    @EnvironmentObject private var native: NativeRuntimeBridge
    let game: Game

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                actionRow
                if let job = downloads.job(for: game.id) {
                    downloadStatus(job)
                }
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

    private var actionRow: some View {
        VStack(spacing: 10) {
            Button {
                session.requestPlay(for: game)
            } label: {
                Label("Play", systemImage: "play.fill")
                    .font(.headline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(.black)
                    .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.steam))
            }
            .buttonStyle(.plain)

            if AppFlavor.current.isRemote {
                Button {
                    session.launchDefaultRemote(for: game)
                } label: {
                    Label(quickLaunchTitle, systemImage: quickLaunchIcon)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundStyle(DeckTheme.steam)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(DeckTheme.border, lineWidth: 1)
                                .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))
                        )
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    _ = native.launchNative(for: game, jailbreak: jailbreak)
                } label: {
                    Label(
                        game.store == .steam ? "Open iDeck / Madeira" : "Open Madeira",
                        systemImage: "cpu"
                    )
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(DeckTheme.steam)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(DeckTheme.border, lineWidth: 1)
                            .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))
                    )
                }
                .buttonStyle(.plain)
            }

            Text(
                AppFlavor.current.isRemote
                    ? "Remote IPA: stream from your PC (Steam Link / Moonlight) or Xbox Cloud."
                    : "Native IPA: rooted/TrollStore — opens iDeck (Steam) or Madeira (other stores) on-device."
            )
            .font(.footnote)
            .foregroundStyle(DeckTheme.muted)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var quickLaunchTitle: String {
        switch game.store.defaultRemote {
        case .steamLink: return "Open Steam Link"
        case .xboxCloud: return "Open Xbox Cloud"
        case .moonlight: return "Open Moonlight"
        }
    }

    private var quickLaunchIcon: String {
        switch game.store.defaultRemote {
        case .steamLink: return "play.rectangle.fill"
        case .xboxCloud: return "cloud.fill"
        case .moonlight: return "desktopcomputer"
        }
    }

    private func downloadStatus(_ job: DownloadJob) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Download")
                .font(.headline)
                .foregroundStyle(.white)
            ProgressView(value: job.progress)
                .tint(DeckTheme.steam)
            Text(job.detail)
                .font(.caption)
                .foregroundStyle(DeckTheme.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))
    }

    private var metaGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            metaTile(title: "Playtime", value: String(format: "%.1fh", game.playtimeHours))
            metaTile(title: "Last played", value: game.lastPlayed)
            metaTile(title: "Store", value: game.store.rawValue)
            metaTile(title: "Install", value: downloads.isInstalled(game.id) ? "Ready" : "Not installed")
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
        .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(DeckTheme.border, lineWidth: 1))
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Play paths")
                .font(.headline)
                .foregroundStyle(.white)
            Text(
                AppFlavor.current.isRemote
                    ? game.store.playBlurb + "\n\nThis build only streams. Filter stores from All. For on-device play, install DroidDeck Native."
                    : game.store.playBlurb + "\n\nThis build only hands off to iDeck/Madeira. Filter stores from All. For PC streaming, install DroidDeck Remote."
            )
            .font(.subheadline)
            .foregroundStyle(DeckTheme.muted)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
