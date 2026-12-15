import Foundation

@MainActor
final class AccountStore: ObservableObject {
    @Published var steamID64: String?
    @Published var personaName: String?
    @Published var avatarURL: URL?
    @Published var apiKeyConfigured: Bool = false
    @Published var isRefreshing = false
    @Published var lastError: String?

    @Published var gogLinked = false
    @Published var gogName = ""
    @Published var epicLinked = false
    @Published var epicName = ""
    @Published var xboxLinked = false
    @Published var xboxGamertag = ""

    private let steamIDKey = "steam_id64"
    private let personaKey = "steam_persona"
    private let avatarKey = "steam_avatar"
    private let apiKeyAccount = "steam_web_api_key"
    private let loginPresenter = SteamLoginPresenter()

    var isSteamSignedIn: Bool { steamID64 != nil }

    var linkedStoreCount: Int {
        [isSteamSignedIn, gogLinked, epicLinked, xboxLinked].filter(\.self).count
    }

    init() {
        steamID64 = KeychainStore.get(account: steamIDKey)
        personaName = KeychainStore.get(account: personaKey)
        if let avatar = KeychainStore.get(account: avatarKey) {
            avatarURL = URL(string: avatar)
        }
        apiKeyConfigured = KeychainStore.get(account: apiKeyAccount) != nil
        gogLinked = UserDefaults.standard.bool(forKey: "dd_gog_linked")
        epicLinked = UserDefaults.standard.bool(forKey: "dd_epic_linked")
        xboxLinked = UserDefaults.standard.bool(forKey: "dd_xbox_linked")
        gogName = UserDefaults.standard.string(forKey: "dd_gog_name") ?? ""
        epicName = UserDefaults.standard.string(forKey: "dd_epic_name") ?? ""
        xboxGamertag = UserDefaults.standard.string(forKey: "dd_xbox_gamertag") ?? ""
    }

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

    func linkGOG(name: String) {
        gogName = normalized(name, fallback: "GOG account")
        gogLinked = true
        UserDefaults.standard.set(true, forKey: "dd_gog_linked")
        UserDefaults.standard.set(gogName, forKey: "dd_gog_name")
    }

    func unlinkGOG() {
        gogLinked = false
        gogName = ""
        UserDefaults.standard.set(false, forKey: "dd_gog_linked")
        UserDefaults.standard.set("", forKey: "dd_gog_name")
    }

    func linkEpic(name: String) {
        epicName = normalized(name, fallback: "Epic account")
        epicLinked = true
        UserDefaults.standard.set(true, forKey: "dd_epic_linked")
        UserDefaults.standard.set(epicName, forKey: "dd_epic_name")
    }

    func unlinkEpic() {
        epicLinked = false
        epicName = ""
        UserDefaults.standard.set(false, forKey: "dd_epic_linked")
        UserDefaults.standard.set("", forKey: "dd_epic_name")
    }

    func linkXbox(gamertag: String) {
        xboxGamertag = normalized(gamertag, fallback: "Xbox account")
        xboxLinked = true
        UserDefaults.standard.set(true, forKey: "dd_xbox_linked")
        UserDefaults.standard.set(xboxGamertag, forKey: "dd_xbox_gamertag")
    }

    func unlinkXbox() {
        xboxLinked = false
        xboxGamertag = ""
        UserDefaults.standard.set(false, forKey: "dd_xbox_linked")
        UserDefaults.standard.set("", forKey: "dd_xbox_gamertag")
    }

    private func normalized(_ value: String, fallback: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }
}
