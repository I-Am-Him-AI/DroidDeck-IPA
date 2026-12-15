import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "gamecontroller") }
            StatusView()
                .tabItem { Label("Status", systemImage: "waveform.path.ecg") }
            BuildHelpView()
                .tabItem { Label("Build", systemImage: "hammer") }
        }
        .tint(DeckTheme.steam)
        .background(DeckTheme.background.ignoresSafeArea())
    }
}

#Preview {
    RootView()
}
