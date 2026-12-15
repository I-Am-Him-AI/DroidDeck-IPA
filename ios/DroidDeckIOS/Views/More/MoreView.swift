import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        NavigationStack {
            List {
                Section("Accounts") {
                    NavigationLink("Steam & stores") {
                        AccountsView()
                    }
                }

                Section("System") {
                    NavigationLink("Jailbreak") {
                        JailbreakView()
                    }
                    NavigationLink("Settings") {
                        SettingsView()
                    }
                    NavigationLink("Get IPA / install") {
                        SideloadHelpView()
                    }
                    Button("Replay setup wizard") {
                        appModel.didCompleteOnboarding = false
                    }
                }

                Section("Upstream") {
                    Link("DroidDeck Android \(PortVersion.current)", destination: DeckLinks.androidRelease)
                    Link("Steam Web API key", destination: DeckLinks.steamAPIKey)
                    Link("Source (GPL-3.0)", destination: DeckLinks.upstream)
                }

                Section("About") {
                    Text("Sideload DroidDeck → sign in → sync library → Play via Steam Link (PC streams to phone). Jailbreak not required for remote play.")
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.muted)
                }
            }
            .scrollContentBackground(.hidden)
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("More")
        }
    }
}

enum PortVersion {
    static let current = "0.8.0085"
}
