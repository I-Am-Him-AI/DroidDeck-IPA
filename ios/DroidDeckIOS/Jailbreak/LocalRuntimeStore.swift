import Foundation

/// Jailbreak-only on-device runtime host.
/// Creates local directories, installs a stub runtime pack, and prepares per-game local payloads.
/// Full Steam/Proton/FEX binaries are still future components — this makes *local* play the primary path on rooted phones.
@MainActor
final class LocalRuntimeStore: ObservableObject {
    struct Component: Identifiable, Hashable {
        let id: String
        let title: String
        var installed: Bool
        var detail: String
    }

    @Published private(set) var rootURL: URL
    @Published private(set) var usingJailbreakPrefix: Bool
    @Published private(set) var components: [Component] = []
    @Published private(set) var lastError: String?
    @Published private(set) var bootstrapped = false
    @Published var isBusy = false

    private let fileManager = FileManager.default

    init() {
        let docs = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("DroidDeck", isDirectory: true)
        rootURL = docs
        usingJailbreakPrefix = false
    }

    var gamesURL: URL { rootURL.appendingPathComponent("games", isDirectory: true) }
    var runtimeURL: URL { rootURL.appendingPathComponent("runtime", isDirectory: true) }
    var logsURL: URL { rootURL.appendingPathComponent("logs", isDirectory: true) }

    func bootstrap(jailbreak: JailbreakEnvironment) async {
        isBusy = true
        lastError = nil
        defer { isBusy = false }

        guard jailbreak.experimentalRuntimeUnlocked else {
            lastError = "Local runtime is jailbreak/rooted only."
            bootstrapped = false
            refreshComponents()
            return
        }

        // Prefer rootless jb prefix when writable; fall back to app container (still on-device local).
        let jbCandidate = URL(fileURLWithPath: "/var/jb/var/mobile/Library/DroidDeck", isDirectory: true)
        if ensureDir(jbCandidate) {
            rootURL = jbCandidate
            usingJailbreakPrefix = true
        } else {
            _ = ensureDir(
                fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                    .appendingPathComponent("DroidDeck", isDirectory: true)
            )
            rootURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                .appendingPathComponent("DroidDeck", isDirectory: true)
            usingJailbreakPrefix = false
            if !jailbreak.forceDeveloperOverride {
                // Still allow local stub sessions from container on jb devices that block /var/jb writes.
            }
        }

        _ = ensureDir(gamesURL)
        _ = ensureDir(runtimeURL)
        _ = ensureDir(logsURL)
        _ = ensureDir(runtimeURL.appendingPathComponent("bin", isDirectory: true))
        _ = ensureDir(runtimeURL.appendingPathComponent("lib", isDirectory: true))
        _ = ensureDir(runtimeURL.appendingPathComponent("proton", isDirectory: true))

        installStubRuntime()
        bootstrapped = true
        refreshComponents()
    }

    func installGamePayload(_ game: Game) throws -> URL {
        let gameDir = gamesURL.appendingPathComponent(game.id, isDirectory: true)
        _ = ensureDir(gameDir)
        _ = ensureDir(gameDir.appendingPathComponent("compatdata", isDirectory: true))
        _ = ensureDir(gameDir.appendingPathComponent("shadercache", isDirectory: true))

        let manifest: [String: Any] = [
            "appid": game.id,
            "title": game.title,
            "store": game.store.rawValue,
            "installedAt": ISO8601DateFormatter().string(from: Date()),
            "mode": "local-jb",
            "runtime": "stub-0.2",
        ]
        let data = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted])
        try data.write(to: gameDir.appendingPathComponent("manifest.json"), options: .atomic)

        let readme = """
        Local on-device install for \(game.title) (appid \(game.id)).
        Jailbreak/rooted iPhone only.

        This folder is the local game prefix. Future FEX/Proton builds drop binaries
        under runtime/ and launch through LocalRuntimeStore.
        """
        try readme.write(to: gameDir.appendingPathComponent("README.txt"), atomically: true, encoding: .utf8)
        return gameDir
    }

    func hasLocalInstall(_ gameID: String) -> Bool {
        let manifest = gamesURL.appendingPathComponent(gameID).appendingPathComponent("manifest.json")
        return fileManager.fileExists(atPath: manifest.path)
    }

    func canLaunchLocal(jailbreak: JailbreakEnvironment) -> (Bool, String) {
        guard jailbreak.experimentalRuntimeUnlocked else {
            return (false, "Root/jailbreak required for local play.")
        }
        guard jailbreak.jitProbe.writableExecutable || jailbreak.forceDeveloperOverride else {
            return (false, "JIT/RWX required. Re-sign IPA with jailbreak entitlements (dynamic-codesigning).")
        }
        guard bootstrapped else {
            return (false, "Local runtime not bootstrapped yet.")
        }
        guard fileManager.fileExists(atPath: runtimeURL.appendingPathComponent("stub.json").path) else {
            return (false, "Runtime stub missing — open Jailbreak → Install local runtime.")
        }
        return (true, "Local host ready (stub runtime).")
    }

    func refreshComponents() {
        let stub = fileManager.fileExists(atPath: runtimeURL.appendingPathComponent("stub.json").path)
        components = [
            Component(id: "jb", title: "Jailbreak gate", installed: usingJailbreakPrefix || bootstrapped, detail: usingJailbreakPrefix ? rootURL.path : "App container fallback: \(rootURL.path)"),
            Component(id: "stub", title: "Local runtime stub", installed: stub, detail: stub ? "stub.json present" : "Not installed"),
            Component(id: "userspace", title: "Linux userspace", installed: false, detail: "Not packaged yet"),
            Component(id: "fex", title: "FEX / JIT translator", installed: false, detail: "Needs RWX + future binary pack"),
            Component(id: "proton", title: "Proton / Wine", installed: false, detail: "Not packaged yet"),
            Component(id: "steam", title: "Steam client", installed: false, detail: "Not packaged yet"),
        ]
    }

    private func installStubRuntime() {
        let stub: [String: Any] = [
            "name": "droiddeck-local-stub",
            "version": "0.2.0-jb",
            "mode": "local-on-device",
            "requiresJailbreak": true,
            "notes": "Stub host for local sessions until FEX/Proton packs ship.",
        ]
        if let data = try? JSONSerialization.data(withJSONObject: stub, options: [.prettyPrinted]) {
            try? data.write(to: runtimeURL.appendingPathComponent("stub.json"), options: .atomic)
        }
        let launcher = """
        #!/bin/sh
        # Placeholder local launcher. Future builds exec FEX/Proton here.
        echo "DroidDeck local stub launcher"
        exit 0
        """
        let bin = runtimeURL.appendingPathComponent("bin/droiddeck-local")
        try? launcher.write(to: bin, atomically: true, encoding: .utf8)
    }

    @discardableResult
    private func ensureDir(_ url: URL) -> Bool {
        do {
            try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }
}
