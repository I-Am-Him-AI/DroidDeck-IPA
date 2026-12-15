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
                        Link("Madeira source (embedded runtime)", destination: DeckLinks.madeiraRepo)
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
                            ? "DroidDeck Remote — sideload streaming only. For on-device play without a PC, install DroidDeck Native (Madeira embedded)."
                            : "DroidDeck Native — Madeira FEX+Wine+Metal is inside this IPA. No separate Madeira/iDeck install. For PC streaming, use DroidDeck Remote."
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
    static let current = "0.9.1"
}
