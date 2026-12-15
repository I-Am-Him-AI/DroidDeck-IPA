import SwiftUI

@main
struct DroidDeckIOSApp: App {
    @StateObject private var library = LibraryStore()
    @StateObject private var session = SessionController()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(library)
                .environmentObject(session)
                .preferredColorScheme(.dark)
                .tint(DeckTheme.steam)
        }
    }
}
