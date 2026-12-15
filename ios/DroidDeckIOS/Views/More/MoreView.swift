import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var appModel: AppModel

    private var flavor: AppFlavor { .current }

    var body: some View {
        NavigationStack {
            List {
                Section("Accounts") {
                    NavigationLink("Steam & stores") {
                        AccountsView()
                    }
                }

                Section("System") {
                    if flavor.isNative {
                        NavigationLink("Native runtime") {
                            JailbreakView()
                        }
                    }
                    NavigationLink("Settings") {
                        SettingsView()
                    }
                    NavigationLink(flavor.isRemote ? "Get Remote IPA" : "Get Native IPA") {
                        SideloadHelpView()
                    }
                    Button("Replay setup wizard") {
                        appModel.didCompleteOnboarding = false
                    }
                }

                Section("Upstream") {
                    Link("DroidDeck Android \(PortVersion.current)", destination: DeckLinks.androidRelease)
                    if flavor.isNative {
                        Link("Madeira (native FEX+Wine)", destination: DeckLinks.madeiraRepo)
                        Link("iDeck (Steam on Madeira)", destination: DeckLinks.iDeckRepo)
                    } else {
                        Link("Steam Link (App Store)", destination: DeckLinks.steamLinkAppStore)
                        Link("Moonlight (App Store)", destination: DeckLinks.moonlightAppStore)
                    }
                    Link("Steam Web API key", destination: DeckLinks.steamAPIKey)
                    Link("Source (GPL-3.0)", destination: DeckLinks.upstream)
                }

                Section("About") {
                    Text(
                        flavor.isRemote
                            ? "DroidDeck Remote — sideload-only. Streams via Steam Link / Moonlight / Xbox Cloud. For on-device play, install DroidDeck Native on a rooted/TrollStore device."
                            : "DroidDeck Native — rooted/TrollStore only. Opens iDeck (Steam) or Madeira (other stores). For PC streaming without jailbreak, install DroidDeck Remote."
                    )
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
    static let current = "0.9.0"
}
