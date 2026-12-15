import SwiftUI

@main
struct DroidDeckIOSApp: App {
    @StateObject private var library = LibraryStore()
    @StateObject private var session = SessionController()
    @StateObject private var jailbreak = JailbreakEnvironment()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(library)
                .environmentObject(session)
                .environmentObject(jailbreak)
                .preferredColorScheme(.dark)
                .tint(DeckTheme.steam)
        }
    }
}
