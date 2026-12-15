import Foundation
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var didCompleteOnboarding: Bool {
        didSet { UserDefaults.standard.set(didCompleteOnboarding, forKey: Self.onboardingKey) }
    }
    @Published var ipaReleaseURL: String {
        didSet { UserDefaults.standard.set(ipaReleaseURL, forKey: Self.ipaURLKey) }
    }

    /// Public placeholder until you publish a real IPA/release asset.
    static let defaultIPAURL = "https://github.com/I-Am-Him-AI/DroidDeck-IPA/releases"

    private static var onboardingKey: String {
        "dd_onboarding_done_\(AppFlavor.current.rawValue)"
    }
    private static var ipaURLKey: String {
        "dd_ipa_release_url_\(AppFlavor.current.rawValue)"
    }

    init() {
        didCompleteOnboarding = UserDefaults.standard.bool(forKey: Self.onboardingKey)
        ipaReleaseURL = UserDefaults.standard.string(forKey: Self.ipaURLKey) ?? Self.defaultIPAURL
    }

    var ipaURL: URL { URL(string: ipaReleaseURL) ?? URL(string: Self.defaultIPAURL)! }
}
