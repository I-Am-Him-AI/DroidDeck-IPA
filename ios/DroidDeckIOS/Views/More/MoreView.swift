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
                    NavigationLink("Native Play (rooted)") {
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
                    Link("Madeira (native FEX+Wine)", destination: DeckLinks.madeiraRepo)
                    Link("iDeck (Steam on Madeira)", destination: DeckLinks.iDeckRepo)
                    Link("Steam Web API key", destination: DeckLinks.steamAPIKey)
                    Link("Source (GPL-3.0)", destination: DeckLinks.upstream)
                }

                Section("About") {
                    Text("Remote Play works on sideload. Native on-device Windows games: install Madeira/iDeck (TrollStore on rooted phones) — More → Native Play.")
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
