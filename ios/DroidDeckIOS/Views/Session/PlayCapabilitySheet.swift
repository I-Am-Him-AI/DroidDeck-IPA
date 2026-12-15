import SwiftUI

/// Sideload play sheet — Steam Link remote play is the working path (like DroidDeck remote).
struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var downloads: DownloadManager
    @EnvironmentObject private var runtime: LocalRuntimeStore
    let game: Game
    @State private var busy = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(game.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    Text("Play works like DroidDeck remote: the game runs on your PC and streams to this iPhone with Steam Link. Sideload is enough — jailbreak not required.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 8) {
                        tip("PC: Steam open, game installed, Remote Play enabled")
                        tip("iPhone: free Steam Link app installed")
                        tip("Same Wi‑Fi (or Steam Remote Play Anywhere)")
                        tip("No controller: use Steam Link on-screen controls while streaming")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

                    Button {
                        session.launchSteamLink(for: game)
                    } label: {
                        labelButton("Play via Steam Link", systemImage: "play.rectangle.fill", filled: true)
                    }
                    .buttonStyle(.plain)

                    Button {
                        Task { await playLocal() }
                    } label: {
                        labelButton(busy ? "Starting…" : "Experimental local (jailbreak only)", systemImage: "bolt.fill", filled: false)
                    }
                    .buttonStyle(.plain)
                    .disabled(busy)

                    if let report = session.lastRuntimeReport, !report.allowed {
                        Text(report.message)
                            .font(.footnote)
                            .foregroundStyle(DeckTheme.danger)
                    }
                }
                .padding(20)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { session.showCapabilitySheet = false }
                }
            }
        }
    }

    private func tip(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle")
                .foregroundStyle(DeckTheme.success)
            Text(text)
                .font(.footnote)
                .foregroundStyle(DeckTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func playLocal() async {
        busy = true
        defer { busy = false }
        if !runtime.bootstrapped {
            await runtime.bootstrap(jailbreak: jailbreak)
        }
        let report = ExperimentalRuntime.evaluateLocalLaunch(
            game: game,
            env: jailbreak,
            runtime: runtime,
            downloads: downloads
        )
        session.lastRuntimeReport = report
        if report.allowed {
            session.startLocalPlay(game: game, report: report)
        }
    }

    private func labelButton(_ title: String, systemImage: String, filled: Bool) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title).fontWeight(.semibold)
            Spacer()
        }
        .foregroundStyle(filled ? Color.black : DeckTheme.steam)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(filled ? DeckTheme.steam : DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(DeckTheme.border, lineWidth: filled ? 0 : 1)
        )
    }
}
