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
                    Text(game.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    Text("Local play is rooted/jailbreak only and runs on this iPhone. Remote Steam Link is optional fallback.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        capabilityRow(ok: jailbreak.experimentalRuntimeUnlocked, title: "Root / jailbreak", detail: jailbreak.channel.rawValue)
                        capabilityRow(ok: jailbreak.jitProbe.writableExecutable || jailbreak.forceDeveloperOverride, title: "JIT / RWX", detail: jailbreak.jitProbe.detail)
                        capabilityRow(ok: runtime.bootstrapped, title: "Local runtime host", detail: runtime.bootstrapped ? runtime.rootURL.path : "Not bootstrapped")
                        capabilityRow(ok: downloads.isInstalled(game.id) || runtime.hasLocalInstall(game.id), title: "Local game install", detail: downloads.job(for: game.id)?.detail ?? "Download first")
                    }

                    Button {
                        Task { await playLocal() }
                    } label: {
                        labelButton(busy ? "Starting local…" : "Play locally on iPhone", systemImage: "iphone", filled: true)
                    }
                    .buttonStyle(.plain)
                    .disabled(busy)

                    Button {
                        session.launchSteamLink(for: game)
                    } label: {
                        labelButton("Remote fallback: Steam Link", systemImage: "play.rectangle.fill", filled: false)
                    }
                    .buttonStyle(.plain)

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
            .task {
                if jailbreak.experimentalRuntimeUnlocked && !runtime.bootstrapped {
                    await runtime.bootstrap(jailbreak: jailbreak)
                }
            }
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

    private func capabilityRow(ok: Bool, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(ok ? DeckTheme.success : DeckTheme.danger)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(DeckTheme.muted)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))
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
