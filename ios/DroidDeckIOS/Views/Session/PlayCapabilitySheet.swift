import SwiftUI

struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var native: NativeRuntimeBridge
    let game: Game
    @State private var nativeReport: ExperimentalRuntime.LaunchReport?

    private var flavor: AppFlavor { .current }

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

                    Text(flavor.shortBlurb)
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    if flavor.isRemote {
                        remoteOnlyUI
                    } else {
                        nativeOnlyUI
                    }
                }
                .padding(20)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle(flavor.isRemote ? "Remote Play" : "Native Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { session.showCapabilitySheet = false }
                }
            }
            .onAppear { native.refresh() }
        }
    }

    // MARK: - Remote IPA

    private var remoteOnlyUI: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Stream from your PC")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)

            Button { session.launchDefaultRemote(for: game) } label: {
                labelButton(remotePrimaryTitle, systemImage: remotePrimaryIcon, filled: true)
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

            tip("No controller → on-screen controls in Steam Link / Moonlight / Cloud")
            tip("This IPA is sideload-only remote — use DroidDeck Native for on-device play")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))
    }

    // MARK: - Native IPA

    private var nativeOnlyUI: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(game.store == .steam ? "On-device Steam (iDeck / Madeira)" : "On-device via Madeira")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)

            if !jailbreak.experimentalRuntimeUnlocked {
                Text("This build requires jailbreak or TrollStore. Root the phone, install iDeck/Madeira with TrollStore, enable JIT.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.danger)
            }

            Text(native.statusLine)
                .font(.caption)
                .foregroundStyle(DeckTheme.steam)

            Button { startNative() } label: {
                labelButton(
                    native.primaryNativeButtonTitle(for: game.store),
                    systemImage: "cpu",
                    filled: true
                )
            }
            .buttonStyle(.plain)
            .disabled(!jailbreak.experimentalRuntimeUnlocked && !native.anyNativeRuntimeInstalled)

            if !native.anyNativeRuntimeInstalled {
                Button("Get iDeck (Steam)") { native.openInstallPage(preferIDeck: true) }
                Button("Get Madeira (all stores)") { native.openInstallPage(preferIDeck: false) }
            }

            if let nativeReport, !nativeReport.allowed {
                Text(nativeReport.message)
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.danger)
            }
            if let msg = native.lastMessage {
                Text(msg).font(.caption).foregroundStyle(DeckTheme.muted)
            }

            tip("Steam → iDeck Big Picture after JIT")
            tip("Other stores → Madeira + Windows .exe folder")
            tip("This IPA has no remote streaming — use DroidDeck Remote for that")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))
    }

    private var remotePrimaryTitle: String {
        switch game.store.defaultRemote {
        case .steamLink: return "Play via Steam Link"
        case .moonlight: return "Play via Moonlight"
        case .xboxCloud: return "Play via Xbox Cloud"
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
        nativeReport = report
        let opened = native.launchNative(for: game, jailbreak: jailbreak)
        if opened {
            session.lastRuntimeReport = report
            session.showCapabilitySheet = false
            session.activeGame = game
            session.mode = .remotePlay
            session.launchMessage = native.lastMessage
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
