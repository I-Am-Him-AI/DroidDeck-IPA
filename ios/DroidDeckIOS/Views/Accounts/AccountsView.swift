import SwiftUI

struct AccountsView: View {
    @EnvironmentObject private var accounts: AccountStore
    @EnvironmentObject private var library: LibraryStore
    @State private var apiKeyDraft = ""
    @State private var busy = false
    @State private var drafts: [Game.Storefront: String] = [:]

    private var otherStores: [Game.Storefront] {
        Game.Storefront.allCases.filter { $0 != .steam }
    }

    var body: some View {
        List {
            Section {
                Text("Same store list as Android DroidDeck (left filter). Link each one to show its shelf. Play streams via Steam Link / Xbox Cloud / Moonlight — games run on PC or cloud.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
                Text("\(accounts.linkedStoreCount) stores · \(library.games.count) titles")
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
                if let error = accounts.lastError ?? library.syncError {
                    Text(error).font(.footnote).foregroundStyle(DeckTheme.danger)
                }
            }

            ForEach(otherStores) { store in
                Section {
                    if store != .custom, accounts.linkedNames[store] != nil {
                        HStack {
                            Circle().fill(store.dotColor).frame(width: 10, height: 10)
                            Text(accounts.displayName(for: store))
                            Spacer()
                        }
                        Text(store.playBlurb)
                            .font(.caption)
                            .foregroundStyle(DeckTheme.muted)
                        if store != .custom {
                            Button("Unlink \(store.rawValue)", role: .destructive) {
                                accounts.unlink(store)
                                library.rebuild(accounts: accounts)
                            }
                        }
                    } else if store == .custom {
                        HStack {
                            Circle().fill(store.dotColor).frame(width: 10, height: 10)
                            Text("Custom / non-store shortcuts")
                        }
                        Text(store.playBlurb)
                            .font(.caption)
                            .foregroundStyle(DeckTheme.muted)
                    } else {
                        TextField("\(store.rawValue) name / gamertag", text: binding(for: store))
                        Button("Link \(store.rawValue)") {
                            accounts.link(store, name: drafts[store] ?? "")
                            drafts[store] = ""
                            library.rebuild(accounts: accounts)
                        }
                    }
                } header: {
                    HStack(spacing: 8) {
                        Circle().fill(store.dotColor).frame(width: 8, height: 8)
                        Text(store.rawValue)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Accounts")
        .onAppear { library.rebuild(accounts: accounts) }
    }

    private func binding(for store: Game.Storefront) -> Binding<String> {
        Binding(
            get: { drafts[store] ?? "" },
            set: { drafts[store] = $0 }
        )
    }
}
