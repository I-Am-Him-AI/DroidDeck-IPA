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
    @StateObject private var native = NativeRuntimeBridge()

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
            .environmentObject(native)
            .preferredColorScheme(.dark)
            .tint(DeckTheme.steam)
            .task {
                native.refresh()
                if jailbreak.experimentalRuntimeUnlocked {
                    await runtime.bootstrap(jailbreak: jailbreak)
                }
            }
        }
    }
}
