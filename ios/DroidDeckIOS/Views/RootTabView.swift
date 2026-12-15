import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var session: SessionController

    private var flavor: AppFlavor { .current }

    var body: some View {
        ZStack {
            DeckTheme.background.ignoresSafeArea()

            TabView {
                LibraryView()
                    .tabItem { Label("Library", systemImage: "square.grid.2x2.fill") }

                if flavor.isRemote {
                    DownloadsView()
                        .tabItem { Label("Downloads", systemImage: "arrow.down.circle.fill") }

                    DesktopView()
                        .tabItem { Label("Remote Play", systemImage: "play.rectangle.fill") }
                } else {
                    JailbreakView()
                        .tabItem { Label("Native", systemImage: "cpu") }
                }

                MoreView()
                    .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
            }

            if session.mode == .localPlay, let game = session.activeGame {
                LocalPlayView(game: game)
                    .transition(.opacity)
                    .zIndex(2)
            } else if session.mode == .remotePlay, let game = session.activeGame {
                SessionOverlayView(game: game)
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .sheet(isPresented: $session.showCapabilitySheet) {
            if let game = session.activeGame {
                PlayCapabilitySheet(game: game)
                    .presentationDetents([.large, .medium])
            }
        }
    }
}
