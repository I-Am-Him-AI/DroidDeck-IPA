import Foundation

/// Jailbreak-only on-device runtime host.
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
    @Published private(set) var jitSmoke: JITSmoke.Result = .mmapFailed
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

        let jbCandidate = URL(fileURLWithPath: "/var/jb/var/mobile/Library/DroidDeck", isDirectory: true)
        if ensureDir(jbCandidate) {
            rootURL = jbCandidate
            usingJailbreakPrefix = true
        } else {
            let fallback = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                .appendingPathComponent("DroidDeck", isDirectory: true)
            _ = ensureDir(fallback)
            rootURL = fallback
            usingJailbreakPrefix = false
        }

        _ = ensureDir(gamesURL)
        _ = ensureDir(runtimeURL)
        _ = ensureDir(logsURL)
        _ = ensureDir(runtimeURL.appendingPathComponent("bin", isDirectory: true))
        _ = ensureDir(runtimeURL.appendingPathComponent("lib", isDirectory: true))
        _ = ensureDir(runtimeURL.appendingPathComponent("proton", isDirectory: true))

        installStubRuntime()
        jitSmoke = JITSmoke.run()
        writeSmokeLog()
        bootstrapped = true
        refreshComponents()

        if !jitSmoke.ok && !jailbreak.forceDeveloperOverride {
            lastError = jitSmoke.detail
        }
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
            "runtime": "stub-0.3.1",
            "jitSmoke": jitSmoke.ok,
        ]
        let data = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted])
        try data.write(to: gameDir.appendingPathComponent("manifest.json"), options: .atomic)

        let readme = """
        Local on-device install for \(game.title) (appid \(game.id)).
        Jailbreak/rooted iPhone only. JIT smoke: \(jitSmoke.detail)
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
        guard bootstrapped else {
            return (false, "Local runtime not bootstrapped yet. Open More → Jailbreak.")
        }
        if !jitSmoke.ok && !jailbreak.forceDeveloperOverride {
            return (false, jitSmoke.detail)
        }
        guard fileManager.fileExists(atPath: runtimeURL.appendingPathComponent("stub.json").path) else {
            return (false, "Runtime stub missing — Install local runtime from Jailbreak tab.")
        }
        return (true, jitSmoke.detail)
    }

    func refreshComponents() {
        let stub = fileManager.fileExists(atPath: runtimeURL.appendingPathComponent("stub.json").path)
        components = [
            Component(id: "jb", title: "Jailbreak gate", installed: bootstrapped, detail: usingJailbreakPrefix ? rootURL.path : "Container: \(rootURL.path)"),
            Component(id: "jit", title: "JIT / RWX smoke test", installed: jitSmoke.ok, detail: jitSmoke.detail),
            Component(id: "stub", title: "Local runtime stub", installed: stub, detail: stub ? "stub.json present" : "Not installed"),
            Component(id: "userspace", title: "Linux userspace", installed: false, detail: "Not packaged yet"),
            Component(id: "fex", title: "FEX / JIT translator", installed: false, detail: "Needs future binary pack"),
            Component(id: "proton", title: "Proton / Wine", installed: false, detail: "Not packaged yet"),
            Component(id: "steam", title: "Steam client", installed: false, detail: "Not packaged yet"),
        ]
    }

    private func installStubRuntime() {
        let stub: [String: Any] = [
            "name": "droiddeck-local-stub",
            "version": "0.3.1-jb",
            "mode": "local-on-device",
            "requiresJailbreak": true,
        ]
        if let data = try? JSONSerialization.data(withJSONObject: stub, options: [.prettyPrinted]) {
            try? data.write(to: runtimeURL.appendingPathComponent("stub.json"), options: .atomic)
        }
    }

    private func writeSmokeLog() {
        let line = "\(ISO8601DateFormatter().string(from: Date())) jit=\(jitSmoke) \(jitSmoke.detail)\n"
        let url = logsURL.appendingPathComponent("jit-smoke.log")
        if let data = line.data(using: .utf8) {
            if fileManager.fileExists(atPath: url.path),
               let handle = try? FileHandle(forWritingTo: url) {
                defer { try? handle.close() }
                try? handle.seekToEnd()
                try? handle.write(contentsOf: data)
            } else {
                try? data.write(to: url)
            }
        }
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
