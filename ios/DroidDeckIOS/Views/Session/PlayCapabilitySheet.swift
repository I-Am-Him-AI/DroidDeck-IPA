import SwiftUI

struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var downloads: DownloadManager
    @EnvironmentObject private var runtime: LocalRuntimeStore
    @EnvironmentObject private var native: NativeRuntimeBridge
    let game: Game
    @State private var busy = false
    @State private var nativeReport: ExperimentalRuntime.LaunchReport?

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

                    Text("Remote play (any sideload) or native on-device via Madeira/iDeck (jailbreak / TrollStore).")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        session.launchDefaultRemote(for: game)
                    } label: {
                        labelButton(primaryTitle, systemImage: primaryIcon, filled: true)
                    }
                    .buttonStyle(.plain)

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

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Native (rooted / TrollStore)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                        Text("Uses Madeira (FEX+Wine+Metal) or iDeck (Steam Big Picture on Madeira). Not bundled in this IPA.")
                            .font(.footnote)
                            .foregroundStyle(DeckTheme.muted)
                        Text(native.statusLine)
                            .font(.caption)
                            .foregroundStyle(DeckTheme.steam)

                        Button {
                            let report = ExperimentalRuntime.evaluateNativeMadeira(
                                game: game, env: jailbreak, native: native
                            )
                            nativeReport = report
                            session.lastRuntimeReport = report
                            if report.allowed {
                                _ = native.launchNative(for: game, jailbreak: jailbreak, preferIDeck: true)
                                session.showCapabilitySheet = false
                                session.activeGame = game
                                session.mode = .remotePlay
                                session.launchMessage = native.lastMessage
                            }
                        } label: {
                            labelButton(
                                native.anyNativeRuntimeInstalled
                                    ? "Play natively (open iDeck / Madeira)"
                                    : "Native needs Madeira/iDeck IPA",
                                systemImage: "cpu",
                                filled: false
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!jailbreak.experimentalRuntimeUnlocked)

                        if !native.anyNativeRuntimeInstalled {
                            Button("Get iDeck IPA") { native.openInstallPage(preferIDeck: true) }
                            Button("Get Madeira IPA") { native.openInstallPage(preferIDeck: false) }
                        }
                        if let nativeReport, !nativeReport.allowed {
                            Text(nativeReport.message)
                                .font(.footnote)
                                .foregroundStyle(DeckTheme.danger)
                        }
                        if let msg = native.lastMessage {
                            Text(msg).font(.caption).foregroundStyle(DeckTheme.muted)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

                    VStack(alignment: .leading, spacing: 8) {
                        tip("Remote: PC on + game in that store’s launcher")
                        tip("Native: root/TrollStore + Madeira/iDeck + JIT")
                        tip("On-screen controls: Steam Link / Moonlight / Madeira / iDeck")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panelElevated))

                    DisclosureGroup("Local stub (jailbreak UI proof)") {
                        Button {
                            Task { await playLocal() }
                        } label: {
                            labelButton(busy ? "Starting…" : "Interactive stub session", systemImage: "bolt.fill", filled: false)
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
            .navigationTitle("Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { session.showCapabilitySheet = false }
                }
            }
            .onAppear { native.refresh() }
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
