import SwiftUI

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
                    HStack {
                        Text(game.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Text(game.store.badgeLabel.uppercased())
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(game.store.dotColor.opacity(0.25)))
                            .foregroundStyle(game.store.dotColor)
                    }

                    Text("Remote play ready for \(game.store.rawValue). \(game.store.playBlurb)")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        session.launchDefaultRemote(for: game)
                    } label: {
                        labelButton(primaryTitle, systemImage: primaryIcon, filled: true)
                    }
                    .buttonStyle(.plain)

                    // Every store can use either streamer as a fallback.
                    Button { session.launchSteamLink(for: game) } label: {
                        labelButton("Steam Link", systemImage: "play.rectangle.fill", filled: false)
                    }
                    .buttonStyle(.plain)

                    Button { session.launchMoonlight(for: game) } label: {
                        labelButton("Moonlight (PC)", systemImage: "desktopcomputer", filled: false)
                    }
                    .buttonStyle(.plain)

                    Button { session.launchXboxCloud(for: game) } label: {
                        labelButton("Xbox Cloud Gaming", systemImage: "cloud.fill", filled: false)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 8) {
                        tip("PC on + game installed in \(game.store.rawValue) launcher (skip PC for Xbox Cloud)")
                        tip("No controller → on-screen controls in Steam Link / Moonlight / Cloud")
                        tip("Remote Play tab installs Steam Link + Moonlight if missing")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

                    DisclosureGroup("Experimental local (jailbreak)") {
                        Button {
                            Task { await playLocal() }
                        } label: {
                            labelButton(busy ? "Starting…" : "Try local stub", systemImage: "bolt.fill", filled: false)
                        }
                        .buttonStyle(.plain)
                        .disabled(busy)
                        if let report = session.lastRuntimeReport, !report.allowed {
                            Text(report.message)
                                .font(.footnote)
                                .foregroundStyle(DeckTheme.danger)
                        }
                    }
                    .foregroundStyle(DeckTheme.muted)
                }
                .padding(20)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Remote Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { session.showCapabilitySheet = false }
                }
            }
        }
    }

    private var primaryTitle: String {
        switch game.store.defaultRemote {
        case .steamLink: return "Start remote play (Steam Link)"
        case .moonlight: return "Start remote play (Moonlight)"
        case .xboxCloud: return "Start remote play (Xbox Cloud)"
        }
    }

    private var primaryIcon: String {
        switch game.store.defaultRemote {
        case .steamLink: return "play.rectangle.fill"
        case .moonlight: return "desktopcomputer"
        case .xboxCloud: return "cloud.fill"
        }
    }

    private func tip(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle").foregroundStyle(DeckTheme.success)
            Text(text).font(.footnote).foregroundStyle(DeckTheme.muted).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func playLocal() async {
        busy = true
        defer { busy = false }
        if !runtime.bootstrapped {
            await runtime.bootstrap(jailbreak: jailbreak)
        }
        let report = ExperimentalRuntime.evaluateLocalLaunch(
            game: game, env: jailbreak, runtime: runtime, downloads: downloads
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
                .fill(filled ? game.store.dotColor : DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(DeckTheme.border, lineWidth: filled ? 0 : 1)
        )
    }
}
