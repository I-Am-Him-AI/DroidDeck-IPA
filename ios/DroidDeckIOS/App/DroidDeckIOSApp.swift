import SwiftUI

@main
struct DroidDeckIOSApp: App {
    @StateObject private var appModel = AppModel()
    @StateObject private var library = LibraryStore()
    @StateObject private var session = SessionController()
    @StateObject private var jailbreak = JailbreakEnvironment()
    @StateObject private var accounts = AccountStore()
    @StateObject private var downloads = DownloadManager()
    @StateObject private var runtime = LocalRuntimeStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if appModel.didCompleteOnboarding {
                    RootTabView()
                } else {
                    OnboardingFlowView()
                }
            }
            .environmentObject(appModel)
            .environmentObject(library)
            .environmentObject(session)
            .environmentObject(jailbreak)
            .environmentObject(accounts)
            .environmentObject(downloads)
            .environmentObject(runtime)
            .preferredColorScheme(.dark)
            .tint(DeckTheme.steam)
            .task {
                if jailbreak.experimentalRuntimeUnlocked {
                    await runtime.bootstrap(jailbreak: jailbreak)
                }
            }
        }
    }
}
