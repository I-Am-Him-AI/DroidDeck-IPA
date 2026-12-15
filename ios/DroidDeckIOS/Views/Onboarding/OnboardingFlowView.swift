import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var library: LibraryStore

    @State private var step = 0
    @State private var apiKeyDraft = ""
    @State private var busy = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                ProgressView(value: Double(step + 1), total: 5)
                    .tint(DeckTheme.steam)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                Group {
                    switch step {
                    case 0: welcomeStep
                    case 1: jailbreakStep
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
                    Button(step == 4 ? "Enter library" : "Continue") {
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
            return jailbreak.experimentalRuntimeUnlocked
        case 3:
            return accounts.isSteamSignedIn && accounts.apiKeyConfigured
        default:
            return true
        }
    }

    private var welcomeStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("DroidDeck")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("iOS · jailbreak")
                .font(.title2.weight(.bold))
                .foregroundStyle(DeckTheme.steam)
            Text("After your phone is rooted/jailbroken, this app is the funnel: install the IPA → sign in → sync games → download → play.")
                .foregroundStyle(DeckTheme.muted)
            bullet("Rooted / jailbroken iPhone required for local on-device play")
            bullet("Steam login + library sync, then download games onto the phone")
            bullet("Play locally on device (stub runtime now; FEX/Proton packs next)")
        }
    }

    private var jailbreakStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Confirm jailbreak")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("We look for bootstrap markers and probe JIT/RWX. This app will not jailbreak the phone for you.")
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
    }

    private var ipaStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Get the IPA")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("Build or download the jailbreak-signed IPA, then install with TrollStore / Sileo. You’re already in the app if install worked.")
                .foregroundStyle(DeckTheme.muted)

            TextField("IPA / releases URL", text: $appModel.ipaReleaseURL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

            Link("Open download page", destination: appModel.ipaURL)
                .font(.headline)
                .foregroundStyle(DeckTheme.steam)

            Text("Until you host your own release asset, this points at a placeholder releases page. Replace the URL with your IPA link.")
                .font(.footnote)
                .foregroundStyle(DeckTheme.muted)
        }
    }

    private var steamStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Sign in to Steam")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("OpenID signs you in. A Steam Web API key is required to pull your owned games (steamcommunity.com/dev/apikey).")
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
            Text("Sync & play")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("Link Steam / Xbox / Epic / GOG in Accounts. Library shows each store. Play streams: Steam Link, Xbox Cloud, or Moonlight.")
                .foregroundStyle(DeckTheme.muted)
            bullet("Steam Link + Moonlight from the App Store")
            bullet("PC on for Steam/Epic/GOG; Xbox can use Cloud without a PC")
            bullet("On-screen controls live in those apps when you have no controller")
        }
    }

    private func advance() async {
        if step < 4 {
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
