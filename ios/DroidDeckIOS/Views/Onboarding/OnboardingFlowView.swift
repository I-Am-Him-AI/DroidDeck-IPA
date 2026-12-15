import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var library: LibraryStore

    @State private var step = 0
    @State private var apiKeyDraft = ""
    @State private var busy = false

    private var flavor: AppFlavor { .current }
    private var lastStep: Int { 4 }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                ProgressView(value: Double(step + 1), total: Double(lastStep + 1))
                    .tint(DeckTheme.steam)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                Group {
                    switch step {
                    case 0: welcomeStep
                    case 1: flavorGateStep
                    case 2: ipaStep
                    case 3: steamStep
                    default: finishStep
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                HStack {
                    if step > 0 {
                        Button("Back") { step -= 1 }
                            .foregroundStyle(DeckTheme.muted)
                    }
                    Spacer()
                    Button(step == lastStep ? "Enter library" : "Continue") {
                        Task { await advance() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(DeckTheme.steam)
                    .foregroundStyle(.black)
                    .disabled(busy || !canContinue)
                }
                .padding(20)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Setup")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var canContinue: Bool {
        switch step {
        case 1:
            if flavor.isNative {
                return jailbreak.experimentalRuntimeUnlocked
            }
            return true
        case 3:
            return accounts.isSteamSignedIn && accounts.apiKeyConfigured
        default:
            return true
        }
    }

    private var welcomeStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(flavor.displayProductName)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(flavor.isRemote ? "Sideload · remote play" : "Rooted · native play")
                .font(.title2.weight(.bold))
                .foregroundStyle(DeckTheme.steam)
            Text(flavor.shortBlurb)
                .foregroundStyle(DeckTheme.muted)
            if flavor.isRemote {
                bullet("Install with AltStore, Sideloadly, or similar — no jailbreak")
                bullet("Steam Link / Moonlight / Xbox Cloud stream from PC or cloud")
                bullet("Steam login syncs your library; Play opens the remote client")
            } else {
                bullet("TrollStore / jailbreak recommended")
                bullet("Madeira’s FEX+Wine+Metal runtime is already inside this IPA")
                bullet("Enable JIT, then install and play games in-app — no other apps")
            }
        }
    }

    private var flavorGateStep: some View {
        Group {
            if flavor.isNative {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Confirm jailbreak")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Native IPA needs TrollStore or a jailbreak. We probe bootstrap markers and JIT/RWX.")
                        .foregroundStyle(DeckTheme.muted)

                    statusRow(
                        title: jailbreak.isJailbroken ? "Jailbreak signals found" : "No jailbreak detected",
                        ok: jailbreak.isJailbroken
                    )
                    statusRow(
                        title: jailbreak.jitProbe.writableExecutable ? "JIT/RWX available" : "JIT/RWX unavailable",
                        ok: jailbreak.jitProbe.writableExecutable
                    )
                    Text(jailbreak.channel.rawValue)
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.muted)

                    Toggle("Developer override (UI testing only)", isOn: $jailbreak.forceDeveloperOverride)
                        .tint(DeckTheme.steam)

                    Button("Re-scan") { jailbreak.refresh() }
                        .foregroundStyle(DeckTheme.steam)
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Remote play ready")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("This IPA is for stock / sideloaded devices. No jailbreak check.")
                        .foregroundStyle(DeckTheme.muted)
                    bullet("PC awake with the game installed (or use Xbox Cloud)")
                    bullet("Install Steam Link and Moonlight from the App Store")
                    bullet("Same Wi‑Fi as the PC, or Remote Play Anywhere / Sunshine WAN")
                }
            }
        }
    }

    private var ipaStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(flavor.isRemote ? "Sideload this IPA" : "Install with TrollStore")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text(
                flavor.isRemote
                    ? "Use AltStore, Sideloadly, or Scarlet. You’re already in the app if install worked."
                    : "Prefer TrollStore on a rooted device so entitlements and JIT stick. You’re already in if install worked."
            )
            .foregroundStyle(DeckTheme.muted)

            TextField("IPA / releases URL", text: $appModel.ipaReleaseURL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

            Link("Open download page", destination: appModel.ipaURL)
                .font(.headline)
                .foregroundStyle(DeckTheme.steam)
        }
    }

    private var steamStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Sign in to Steam")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("OpenID signs you in. A Steam Web API key pulls your owned games (steamcommunity.com/dev/apikey).")
                .foregroundStyle(DeckTheme.muted)

            Button {
                Task {
                    busy = true
                    await accounts.signInWithSteam()
                    busy = false
                }
            } label: {
                Label(
                    accounts.isSteamSignedIn ? "Signed in as \(accounts.personaName ?? "Steam")" : "Sign in with Steam",
                    systemImage: "person.crop.circle.badge.checkmark"
                )
                .frame(maxWidth: .infinity)
                .padding(14)
                .foregroundStyle(.black)
                .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.steam))
            }

            SecureField("Steam Web API key", text: $apiKeyDraft)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

            Button("Save API key") {
                accounts.saveAPIKey(apiKeyDraft)
            }
            .disabled(apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            if let error = accounts.lastError {
                Text(error).font(.footnote).foregroundStyle(DeckTheme.danger)
            }
            if accounts.apiKeyConfigured {
                Text("API key saved in Keychain.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.success)
            }
        }
    }

    private var finishStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(flavor.isRemote ? "Stream & play" : "Native & play")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            if flavor.isRemote {
                Text("Library → any store → Play opens Steam Link, Moonlight, or Xbox Cloud.")
                    .foregroundStyle(DeckTheme.muted)
                bullet("Steam Link + Moonlight (App Store)")
                bullet("PC on with the game installed (Xbox Cloud optional)")
                bullet("On-screen controls in the streaming app")
            } else {
                Text("Library → Play runs on-device through the embedded Madeira runtime.")
                    .foregroundStyle(DeckTheme.muted)
                bullet("Enable JIT with the built-in helper")
                bullet("Install Steam / store games inside this app")
                bullet("Or copy Windows game folders into Files → this app")
            }
        }
    }

    private func advance() async {
        if step < lastStep {
            if step == 3 {
                busy = true
                await library.syncSteamLibrary(accounts: accounts)
                busy = false
            }
            step += 1
            return
        }
        if !library.usingSteamLibrary {
            await library.syncSteamLibrary(accounts: accounts)
        }
        appModel.didCompleteOnboarding = true
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").foregroundStyle(DeckTheme.steam)
            Text(text).foregroundStyle(DeckTheme.muted)
        }
    }

    private func statusRow(title: String, ok: Bool) -> some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(ok ? DeckTheme.success : DeckTheme.danger)
            Text(title).foregroundStyle(.white)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))
    }
}
