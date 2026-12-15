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

    /// Steam native is the priority when iDeck/Madeira is present (or user is rooted).
    private var nativeFirst: Bool {
        native.anyNativeRuntimeInstalled || jailbreak.experimentalRuntimeUnlocked
    }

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

                    Text(headerBlurb)
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    if nativeFirst {
                        nativeBlock(filledPrimary: true)
                        remoteBlock(filledPrimary: false)
                    } else {
                        remoteBlock(filledPrimary: true)
                        nativeBlock(filledPrimary: false)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        tip("Steam native: iDeck IPA → JIT → Steam Big Picture → play \(game.store == .steam ? game.title : "games")")
                        tip("Other stores native: Madeira IPA → add Windows folder / .exe → JIT")
                        tip("Remote always available: Steam Link / Moonlight / Xbox Cloud")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panelElevated))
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

    private var headerBlurb: String {
        if game.store == .steam {
            return "Steam: prefer on-device via iDeck/Madeira (works with JIT). Remote Steam Link if you want the PC to run it."
        }
        return "\(game.store.rawValue): try Madeira on-device (Windows install on phone), or remote stream from your PC."
    }

    @ViewBuilder
    private func nativeBlock(filledPrimary: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(game.store == .steam ? "On-device Steam (iDeck / Madeira)" : "On-device (\(game.store.rawValue) → Madeira)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
            Text(native.statusLine)
                .font(.caption)
                .foregroundStyle(DeckTheme.steam)

            Button { startNative() } label: {
                labelButton(
                    native.primaryNativeButtonTitle(for: game.store),
                    systemImage: "cpu",
                    filled: filledPrimary
                )
            }
            .buttonStyle(.plain)

            if !native.anyNativeRuntimeInstalled {
                HStack(spacing: 12) {
                    Button("iDeck releases") { native.openInstallPage(preferIDeck: true) }
                    Button("Madeira releases") { native.openInstallPage(preferIDeck: false) }
                }
                .font(.footnote.weight(.semibold))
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
    }

    @ViewBuilder
    private func remoteBlock(filledPrimary: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Remote (PC / cloud)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)

            Button { session.launchDefaultRemote(for: game) } label: {
                labelButton(remotePrimaryTitle, systemImage: remotePrimaryIcon, filled: filledPrimary)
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
                labelButton("Xbox Cloud", systemImage: "cloud.fill", filled: false)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))
    }

    private var remotePrimaryTitle: String {
        switch game.store.defaultRemote {
        case .steamLink: return "Remote: Steam Link"
        case .moonlight: return "Remote: Moonlight"
        case .xboxCloud: return "Remote: Xbox Cloud"
        }
    }

    private var remotePrimaryIcon: String {
        switch game.store.defaultRemote {
        case .steamLink: return "play.rectangle.fill"
        case .moonlight: return "desktopcomputer"
        case .xboxCloud: return "cloud.fill"
        }
    }

    private func startNative() {
        let report = ExperimentalRuntime.evaluateNativeMadeira(
            game: game, env: jailbreak, native: native
        )
        // Allow launch when runtime IPAs are installed even if jb probe is false
        // (Madeira/iDeck use StikJIT on stock). Still surface the report.
        nativeReport = report
        let opened = native.launchNative(for: game, jailbreak: jailbreak)
        if opened {
            session.lastRuntimeReport = report
            session.showCapabilitySheet = false
            session.activeGame = game
            session.mode = .remotePlay
            session.launchMessage = native.lastMessage
        } else if !native.anyNativeRuntimeInstalled {
            session.lastRuntimeReport = report
        }
    }

    private func tip(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle").foregroundStyle(DeckTheme.success)
            Text(text).font(.footnote).foregroundStyle(DeckTheme.muted).fixedSize(horizontal: false, vertical: true)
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
