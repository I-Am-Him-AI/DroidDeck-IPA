import Foundation

@MainActor
final class AccountStore: ObservableObject {
    @Published var steamID64: String?
    @Published var personaName: String?
    @Published var avatarURL: URL?
    @Published var apiKeyConfigured: Bool = false
    @Published var isRefreshing = false
    @Published var lastError: String?

    /// Linked labels for every Android-parity store (except Steam, which uses OpenID).
    @Published var linkedNames: [Game.Storefront: String] = [:]

    private let steamIDKey = "steam_id64"
    private let personaKey = "steam_persona"
    private let avatarKey = "steam_avatar"
    private let apiKeyAccount = "steam_web_api_key"
    private let loginPresenter = SteamLoginPresenter()
    private let linkedKey = "dd_linked_stores_v2"

    var isSteamSignedIn: Bool { steamID64 != nil }

    var linkedStoreCount: Int {
        var n = isSteamSignedIn ? 1 : 0
        for store in Game.Storefront.allCases where store != .steam {
            if isLinked(store) { n += 1 }
        }
        return n
    }

    init() {
        steamID64 = KeychainStore.get(account: steamIDKey)
        personaName = KeychainStore.get(account: personaKey)
        if let avatar = KeychainStore.get(account: avatarKey) {
            avatarURL = URL(string: avatar)
        }
        apiKeyConfigured = KeychainStore.get(account: apiKeyAccount) != nil
        loadLinked()
        migrateLegacyFlags()
        enableAllStoresForRemotePlay()
    }

    /// Every Android storefront is available for remote play out of the box.
    func enableAllStoresForRemotePlay() {
        for store in Game.Storefront.allCases where store != .steam {
            if linkedNames[store] == nil {
                linkedNames[store] = store.rawValue
            }
        }
        saveLinked()
    }

    func isLinked(_ store: Game.Storefront) -> Bool {
        if store == .steam { return true } // Steam shelf always shown; sync when signed in
        return linkedNames[store] != nil || store == .custom
    }

    func displayName(for store: Game.Storefront) -> String {
        if store == .steam { return personaName ?? "Steam" }
        return linkedNames[store] ?? store.rawValue
    }

    func link(_ store: Game.Storefront, name: String) {
        guard store != .steam else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        linkedNames[store] = trimmed.isEmpty ? store.rawValue : trimmed
        saveLinked()
    }

    func unlink(_ store: Game.Storefront) {
        guard store != .steam else { return }
        linkedNames.removeValue(forKey: store)
        saveLinked()
    }

    // MARK: Steam

    func apiKey() -> String? {
        KeychainStore.get(account: apiKeyAccount)
    }

    func saveAPIKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        KeychainStore.set(trimmed, account: apiKeyAccount)
        apiKeyConfigured = true
    }

    func clearAPIKey() {
        KeychainStore.remove(account: apiKeyAccount)
        apiKeyConfigured = false
    }

    func signInWithSteam() async {
        lastError = nil
        do {
            let steamID = try await loginPresenter.signIn()
            steamID64 = steamID
            KeychainStore.set(steamID, account: steamIDKey)
            if let key = apiKey() {
                try await refreshProfile(apiKey: key)
            } else {
                personaName = "Steam \(steamID.suffix(4))"
                KeychainStore.set(personaName ?? "Steam", account: personaKey)
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func refreshProfile(apiKey: String? = nil) async throws {
        guard let steamID = steamID64 else { return }
        let key = apiKey ?? self.apiKey()
        guard let key else {
            throw SteamAPIError(message: "Add a Steam Web API key to load your profile and library.")
        }
        let profile = try await SteamAPI.fetchProfile(steamID: steamID, apiKey: key)
        personaName = profile.personaName
        avatarURL = profile.avatarURL
        KeychainStore.set(profile.personaName, account: personaKey)
        if let avatar = profile.avatarURL?.absoluteString {
            KeychainStore.set(avatar, account: avatarKey)
        }
        saveAPIKey(key)
    }

    func signOutSteam() {
        steamID64 = nil
        personaName = nil
        avatarURL = nil
        KeychainStore.remove(account: steamIDKey)
        KeychainStore.remove(account: personaKey)
        KeychainStore.remove(account: avatarKey)
    }

    // MARK: Persistence

    private func saveLinked() {
        var dict: [String: String] = [:]
        for (store, name) in linkedNames {
            dict[store.rawValue] = name
        }
        UserDefaults.standard.set(dict, forKey: linkedKey)
    }

    private func loadLinked() {
        guard let dict = UserDefaults.standard.dictionary(forKey: linkedKey) as? [String: String] else { return }
        var mapped: [Game.Storefront: String] = [:]
        for store in Game.Storefront.allCases {
            if let name = dict[store.rawValue] {
                mapped[store] = name
            }
        }
        linkedNames = mapped
    }

    private func migrateLegacyFlags() {
        if UserDefaults.standard.bool(forKey: "dd_xbox_linked"), linkedNames[.xbox] == nil {
            linkedNames[.xbox] = UserDefaults.standard.string(forKey: "dd_xbox_gamertag") ?? "Xbox"
        }
        if UserDefaults.standard.bool(forKey: "dd_epic_linked"), linkedNames[.epic] == nil {
            linkedNames[.epic] = UserDefaults.standard.string(forKey: "dd_epic_name") ?? "Epic"
        }
        if UserDefaults.standard.bool(forKey: "dd_gog_linked"), linkedNames[.gog] == nil {
            linkedNames[.gog] = UserDefaults.standard.string(forKey: "dd_gog_name") ?? "GOG"
        }
        if linkedNames[.custom] == nil {
            linkedNames[.custom] = "Custom"
        }
        saveLinked()
    }
}
