import SwiftUI

struct AccountsView: View {
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var library: LibraryStore
    @State private var apiKeyDraft = ""
    @State private var busy = false
    @State private var gogDraft = ""
    @State private var epicDraft = ""
    @State private var xboxDraft = ""

    var body: some View {
        List {
            Section {
                Text("Link stores like DroidDeck. Steam syncs for real. Xbox / Epic / GOG unlock those shelves and Play routes (Cloud / Moonlight / Steam Link). Games still run on PC or Xbox Cloud — not Proton on the phone.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
                Text("\(accounts.linkedStoreCount) store(s) linked · \(library.games.count) titles in library")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DeckTheme.steam)
            }

            Section("Steam") {
                if accounts.isSteamSignedIn {
                    LabeledContent("Account", value: accounts.personaName ?? accounts.steamID64 ?? "—")
                    Button(busy ? "Working…" : "Refresh Steam library") {
                        Task {
                            busy = true
                            await library.syncSteamLibrary(accounts: accounts)
                            busy = false
                        }
                    }
                    Button("Sign out", role: .destructive) {
                        accounts.signOutSteam()
                        library.restoreSampleLibrary(accounts: accounts)
                    }
                } else {
                    Button("Sign in with Steam") {
                        Task {
                            busy = true
                            await accounts.signInWithSteam()
                            library.rebuild(accounts: accounts)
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
                    Text("API key saved.")
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.success)
                }
                if let error = accounts.lastError ?? library.syncError {
                    Text(error).font(.footnote).foregroundStyle(DeckTheme.danger)
                }
            }

            Section("Xbox") {
                if accounts.xboxLinked {
                    LabeledContent("Gamertag", value: accounts.xboxGamertag)
                    Text("Play → Xbox Cloud Gaming, or Moonlight if the game is installed on your PC.")
                        .font(.caption)
                        .foregroundStyle(DeckTheme.muted)
                    Button("Unlink Xbox", role: .destructive) {
                        accounts.unlinkXbox()
                        library.rebuild(accounts: accounts)
                    }
                } else {
                    TextField("Gamertag", text: $xboxDraft)
                        .textInputAutocapitalization(.never)
                    Button("Link Xbox") {
                        accounts.linkXbox(gamertag: xboxDraft)
                        xboxDraft = ""
                        library.rebuild(accounts: accounts)
                    }
                }
                Link("Open Xbox Cloud Gaming", destination: DeckLinks.xboxCloud)
            }

            Section("Epic Games") {
                if accounts.epicLinked {
                    LabeledContent("Account", value: accounts.epicName)
                    Text("Install titles with Epic on the PC, then Play → Moonlight (or Steam Link as non-Steam).")
                        .font(.caption)
                        .foregroundStyle(DeckTheme.muted)
                    Button("Unlink Epic", role: .destructive) {
                        accounts.unlinkEpic()
                        library.rebuild(accounts: accounts)
                    }
                } else {
                    TextField("Epic display name", text: $epicDraft)
                    Button("Link Epic") {
                        accounts.linkEpic(name: epicDraft)
                        epicDraft = ""
                        library.rebuild(accounts: accounts)
                    }
                }
                Link("Epic Games Store", destination: DeckLinks.epicSite)
            }

            Section("GOG") {
                if accounts.gogLinked {
                    LabeledContent("Account", value: accounts.gogName)
                    Button("Unlink GOG", role: .destructive) {
                        accounts.unlinkGOG()
                        library.rebuild(accounts: accounts)
                    }
                } else {
                    TextField("GOG display name", text: $gogDraft)
                    Button("Link GOG") {
                        accounts.linkGOG(name: gogDraft)
                        gogDraft = ""
                        library.rebuild(accounts: accounts)
                    }
                }
                Link("GOG.com", destination: DeckLinks.gogSite)
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Accounts")
        .onAppear { library.rebuild(accounts: accounts) }
    }
}
