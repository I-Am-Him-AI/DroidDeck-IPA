import SwiftUI

struct AccountsView: View {
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var library: LibraryStore
    @State private var apiKeyDraft = ""
    @State private var busy = false

    var body: some View {
        List {
            Section("Steam") {
                if accounts.isSteamSignedIn {
                    LabeledContent("Account", value: accounts.personaName ?? accounts.steamID64 ?? "—")
                    LabeledContent("SteamID64", value: accounts.steamID64 ?? "—")
                    Button(busy ? "Working…" : "Refresh library") {
                        Task {
                            busy = true
                            await library.syncSteamLibrary(accounts: accounts)
                            busy = false
                        }
                    }
                    Button("Sign out", role: .destructive) {
                        accounts.signOutSteam()
                        library.restoreSampleLibrary()
                    }
                } else {
                    Button("Sign in with Steam") {
                        Task {
                            busy = true
                            await accounts.signInWithSteam()
                            busy = false
                        }
                    }
                }

                SecureField("Steam Web API key", text: $apiKeyDraft)
                Button("Save API key") {
                    accounts.saveAPIKey(apiKeyDraft)
                    apiKeyDraft = ""
                }
                if accounts.apiKeyConfigured {
                    Text("Keychain has an API key.")
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.success)
                }
                if let error = accounts.lastError ?? library.syncError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.danger)
                }
            }

            Section("Other stores") {
                Toggle("GOG linked (placeholder)", isOn: Binding(
                    get: { accounts.gogLinked },
                    set: { accounts.setGOGLinked($0) }
                ))
                Toggle("Epic linked (placeholder)", isOn: Binding(
                    get: { accounts.epicLinked },
                    set: { accounts.setEpicLinked($0) }
                ))
                Toggle("Xbox linked (placeholder)", isOn: Binding(
                    get: { accounts.xboxLinked },
                    set: { accounts.setXboxLinked($0) }
                ))
                Text("Full GOG/Epic/Xbox auth lands with each store’s native bridge. Steam is the working path in this milestone.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Accounts")
    }
}
