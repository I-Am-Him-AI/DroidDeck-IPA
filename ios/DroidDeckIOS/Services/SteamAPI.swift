import AuthenticationServices
import Foundation
import UIKit

struct SteamProfile: Hashable {
    var steamID64: String
    var personaName: String
    var avatarURL: URL?
}

struct SteamAPIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

enum SteamAPI {
    /// Matches CFBundleURLSchemes in Info-Remote / Info-Native.
    static var callbackScheme: String {
        switch AppFlavor.current {
        case .remote: return "droiddeck-remote"
        case .native: return "droiddeck-native"
        }
    }

    static var returnURL: String { "\(callbackScheme)://auth/steam" }
    static var realm: String { "\(callbackScheme)://auth" }

    static func openIDLoginURL() -> URL {
        var components = URLComponents(string: "https://steamcommunity.com/openid/login")!
        components.queryItems = [
            URLQueryItem(name: "openid.ns", value: "http://specs.openid.net/auth/2.0"),
            URLQueryItem(name: "openid.mode", value: "checkid_setup"),
            URLQueryItem(name: "openid.return_to", value: returnURL),
            URLQueryItem(name: "openid.realm", value: realm),
            URLQueryItem(name: "openid.identity", value: "http://specs.openid.net/auth/2.0/identifier_select"),
            URLQueryItem(name: "openid.claimed_id", value: "http://specs.openid.net/auth/2.0/identifier_select"),
        ]
        return components.url!
    }

    static func steamID(fromOpenID callback: URL) -> String? {
        guard let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems else {
            return nil
        }
        let claimed = items.first(where: { $0.name == "openid.claimed_id" })?.value
            ?? items.first(where: { $0.name == "openid.identity" })?.value
        guard let claimed, let id = claimed.split(separator: "/").last else { return nil }
        return String(id)
    }

    static func fetchProfile(steamID: String, apiKey: String) async throws -> SteamProfile {
        var components = URLComponents(string: "https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/")!
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "steamids", value: steamID),
        ]
        let (data, response) = try await URLSession.shared.data(from: components.url!)
        try throwIfHTTPError(response)
        let decoded = try JSONDecoder().decode(PlayerSummariesResponse.self, from: data)
        guard let player = decoded.response.players.first else {
            throw SteamAPIError(message: "No Steam profile returned. Check API key + SteamID.")
        }
        return SteamProfile(
            steamID64: player.steamid,
            personaName: player.personaname,
            avatarURL: URL(string: player.avatarfull ?? player.avatarmedium ?? "")
        )
    }

    static func fetchOwnedGames(steamID: String, apiKey: String) async throws -> [Game] {
        var components = URLComponents(string: "https://api.steampowered.com/IPlayerService/GetOwnedGames/v1/")!
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "steamid", value: steamID),
            URLQueryItem(name: "include_appinfo", value: "1"),
            URLQueryItem(name: "include_played_free_games", value: "1"),
            URLQueryItem(name: "format", value: "json"),
        ]
        let (data, response) = try await URLSession.shared.data(from: components.url!)
        try throwIfHTTPError(response)
        let decoded = try JSONDecoder().decode(OwnedGamesResponse.self, from: data)
        let games = decoded.response.games ?? []
        return games.map { entry in
            let colors = accent(for: entry.appid)
            let hours = Double(entry.playtime_forever) / 60.0
            return Game(
                id: String(entry.appid),
                title: entry.name ?? "App \(entry.appid)",
                store: .steam,
                accentRed: colors.0,
                accentGreen: colors.1,
                accentBlue: colors.2,
                subtitle: "Steam · \(entry.appid)",
                playtimeHours: hours,
                lastPlayed: entry.rtime_last_played.map(relativeDate) ?? "Unknown",
                tags: ["Steam"]
            )
        }
        .sorted { $0.playtimeHours > $1.playtimeHours }
    }

    static func steamRunURL(appID: String) -> URL? {
        URL(string: "steam://rungameid/\(appID)")
    }

    private static func throwIfHTTPError(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200..<300).contains(http.statusCode) else {
            throw SteamAPIError(message: "Steam HTTP \(http.statusCode). If this is 403, your Web API key is wrong or restricted.")
        }
    }

    private static func accent(for appID: Int) -> (Double, Double, Double) {
        var value = UInt64(appID) &* 2654435761
        let r = Double((value >> 16) & 255) / 255.0
        value = value &* 1597334677
        let g = Double((value >> 8) & 255) / 255.0
        value = value &* 3812015801
        let b = Double(value & 255) / 255.0
        return (0.25 + r * 0.55, 0.25 + g * 0.55, 0.35 + b * 0.45)
    }

    private static func relativeDate(_ epoch: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(epoch))
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

private struct PlayerSummariesResponse: Decodable {
    struct Response: Decodable {
        let players: [Player]
    }
    struct Player: Decodable {
        let steamid: String
        let personaname: String
        let avatarfull: String?
        let avatarmedium: String?
    }
    let response: Response
}

private struct OwnedGamesResponse: Decodable {
    struct Response: Decodable {
        let game_count: Int?
        let games: [Entry]?
    }
    struct Entry: Decodable {
        let appid: Int
        let name: String?
        let playtime_forever: Int
        let rtime_last_played: Int?
    }
    let response: Response
}

@MainActor
final class SteamLoginPresenter: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    func signIn() async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let auth = ASWebAuthenticationSession(
                url: SteamAPI.openIDLoginURL(),
                callbackURLScheme: SteamAPI.callbackScheme
            ) { callbackURL, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let callbackURL, let steamID = SteamAPI.steamID(fromOpenID: callbackURL) else {
                    continuation.resume(throwing: SteamAPIError(message: "Steam OpenID did not return a SteamID."))
                    return
                }
                continuation.resume(returning: steamID)
            }
            auth.presentationContextProvider = self
            auth.prefersEphemeralWebBrowserSession = false
            if !auth.start() {
                continuation.resume(throwing: SteamAPIError(message: "Could not start Steam sign-in sheet."))
            }
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
