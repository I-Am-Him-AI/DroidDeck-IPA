import Foundation

/// Build flavor — set in each target’s Info.plist as `DDAppFlavor`.
enum AppFlavor: String {
    /// Sideload IPA — Steam Link / Moonlight / Xbox Cloud only.
    case remote
    /// Rooted / TrollStore IPA — Madeira / iDeck native only.
    case native

    static var current: AppFlavor {
        let raw = Bundle.main.object(forInfoDictionaryKey: "DDAppFlavor") as? String
        return AppFlavor(rawValue: raw ?? "remote") ?? .remote
    }

    var isRemote: Bool { self == .remote }
    var isNative: Bool { self == .native }

    var displayProductName: String {
        switch self {
        case .remote: return "DroidDeck Remote"
        case .native: return "DroidDeck Native"
        }
    }

    var shortBlurb: String {
        switch self {
        case .remote:
            return "Sideload build — games stream from your PC (or Xbox Cloud)."
        case .native:
            return "Rooted / TrollStore build — Madeira’s FEX+Wine+Metal runtime is embedded. No other apps."
        }
    }
}
