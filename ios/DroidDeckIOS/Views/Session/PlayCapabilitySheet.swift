import SwiftUI

struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var downloads: DownloadManager
    let game: Game

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(game.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    Text("Choose how to play. On-device Proton is jailbreak-only and not fully wired yet — Steam Link is the working play path.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        capabilityRow(ok: downloads.isInstalled(game.id), title: "Downloaded / installed", detail: downloads.job(for: game.id)?.detail ?? (downloads.isInstalled(game.id) ? "Install record present" : "Download first"))
                        capabilityRow(ok: jailbreak.experimentalRuntimeUnlocked, title: "Jailbreak gate", detail: jailbreak.channel.rawValue)
                        capabilityRow(ok: jailbreak.jitProbe.writableExecutable, title: "JIT / RWX", detail: jailbreak.jitProbe.detail)
                        capabilityRow(ok: false, title: "On-device Steam + Proton", detail: "Runtime milestone not shipped")
                    }

                    Button {
                        session.launchSteamLink(for: game)
                    } label: {
                        labelButton("Play via Steam Link / steam://", systemImage: "play.rectangle.fill", filled: true)
                    }
                    .buttonStyle(.plain)

                    Button {
                        let report = ExperimentalRuntime.evaluateLaunch(gameTitle: game.title, env: jailbreak)
                        session.lastRuntimeReport = report
                        if report.allowed {
                            session.armExperimental(report: report)
                        }
                    } label: {
                        labelButton("Arm jb on-device path", systemImage: "bolt.fill", filled: false)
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
