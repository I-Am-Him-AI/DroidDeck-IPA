import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Stores") {
                    NavigationLink("Steam / GOG / Epic / Xbox") {
                        StoresView()
                    }
                }

                Section("System") {
                    NavigationLink("Jailbreak") {
                        JailbreakView()
                    }
                    NavigationLink("Settings") {
                        SettingsView()
                    }
                    NavigationLink("Build & install (jb)") {
                        SideloadHelpView()
                    }
                }

                Section("Upstream") {
                    Link("DroidDeck Android \(PortVersion.current)", destination: DeckLinks.androidRelease)
                    Link("Source (GPL-3.0)", destination: DeckLinks.upstream)
                    Link("droid-deck.dev", destination: DeckLinks.site)
                }

                Section("About") {
                    Text("Community iOS sideload shell inspired by DroidDeck’s launcher. Not affiliated with Valve or Apple. Not a conversion of the Android APK.")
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
