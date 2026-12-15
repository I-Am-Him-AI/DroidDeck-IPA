import SwiftUI

struct SettingsView: View {
    @AppStorage("dd_theme_gradient") private var gradientTheme = true
    @AppStorage("dd_haptics") private var haptics = true
    @AppStorage("dd_tab_layout") private var tabLayout = "Tabs"
    @EnvironmentObject private var session: SessionController

    var body: some View {
        Form {
            Section("Launcher") {
                Toggle("Gradient atmosphere", isOn: $gradientTheme)
                Toggle("Haptics", isOn: $haptics)
                Picker("Tab layout", selection: $tabLayout) {
                    Text("Tabs").tag("Tabs")
                    Text("Dropdown").tag("Dropdown")
                }
            }

            Section("Session defaults") {
                Stepper("Frame target: \(session.fpsTarget)", value: $session.fpsTarget, in: 30...120, step: 15)
                Picker("Performance", selection: $session.performancePreset) {
                    Text("Cool").tag("Cool")
                    Text("Balanced").tag("Balanced")
                    Text("Max").tag("Max")
                }
                Toggle("Touch controls", isOn: $session.touchControlsEnabled)
            }

            Section("Reality check") {
                Text("These settings style the iOS shell. They do not unlock Android’s Proton/FEX runtime on iPhone.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Settings")
    }
}
