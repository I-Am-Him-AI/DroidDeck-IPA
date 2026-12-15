import Foundation

struct DownloadJob: Identifiable, Hashable {
    enum Status: String, Hashable {
        case queued
        case downloading
        case readyLocal
        case blockedNeedsJailbreak
        case failed
    }

    let id: String
    var title: String
    var store: Game.Storefront
    var progress: Double
    var status: Status
    var detail: String
    var bytesLabel: String
}

@MainActor
final class DownloadManager: ObservableObject {
    @Published var jobs: [DownloadJob] = []
    @Published var installedIDs: Set<String> = []

    private let installedKey = "dd_installed_games"
    private var tasks: [String: Task<Void, Never>] = [:]

    init() {
        if let saved = UserDefaults.standard.array(forKey: installedKey) as? [String] {
            installedIDs = Set(saved)
        }
    }

    func isInstalled(_ id: String) -> Bool {
        installedIDs.contains(id)
    }

    func job(for id: String) -> DownloadJob? {
        jobs.first { $0.id == id }
    }

    func enqueue(
        _ game: Game,
        runtime: LocalRuntimeStore,
        jailbreak: JailbreakEnvironment
    ) {
        if tasks[game.id] != nil { return }
        if let existing = jobs.firstIndex(where: { $0.id == game.id }) {
            jobs[existing].status = .queued
            jobs[existing].progress = 0
            jobs[existing].detail = "Queued"
        } else {
            jobs.insert(
                DownloadJob(
                    id: game.id,
                    title: game.title,
                    store: game.store,
                    progress: 0,
                    status: .queued,
                    detail: "Queued",
                    bytesLabel: estimateSize(for: game)
                ),
                at: 0
            )
        }

        tasks[game.id] = Task { [weak self] in
            await self?.runDownload(game: game, runtime: runtime, jailbreak: jailbreak)
        }
    }

    func cancel(_ id: String) {
        tasks[id]?.cancel()
        tasks[id] = nil
        if let idx = jobs.firstIndex(where: { $0.id == id }) {
            jobs[idx].status = .failed
            jobs[idx].detail = "Cancelled"
        }
    }

    func uninstall(_ id: String) {
        cancel(id)
        installedIDs.remove(id)
        persistInstalled()
        jobs.removeAll { $0.id == id }
    }

    private func runDownload(
        game: Game,
        runtime: LocalRuntimeStore,
        jailbreak: JailbreakEnvironment
    ) async {
        guard let idx = jobs.firstIndex(where: { $0.id == game.id }) else { return }

        if !jailbreak.experimentalRuntimeUnlocked {
            jobs[idx].status = .blockedNeedsJailbreak
            jobs[idx].detail = "Local installs require a rooted/jailbroken iPhone."
            jobs[idx].progress = 1
            tasks[game.id] = nil
            return
        }

        if !runtime.bootstrapped {
            await runtime.bootstrap(jailbreak: jailbreak)
        }

        jobs[idx].status = .downloading
        jobs[idx].detail = "Writing local on-device game prefix…"

        for step in 1...16 {
            if Task.isCancelled { return }
            try? await Task.sleep(nanoseconds: 90_000_000)
            if let i = jobs.firstIndex(where: { $0.id == game.id }) {
                jobs[i].progress = Double(step) / 16.0
                jobs[i].detail = step < 8 ? "Allocating local compatdata…" : "Writing manifest to device storage…"
            }
        }

        do {
            let url = try runtime.installGamePayload(game)
            guard let i = jobs.firstIndex(where: { $0.id == game.id }) else { return }
            jobs[i].status = .readyLocal
            jobs[i].progress = 1
            jobs[i].detail = "Local install ready at \(url.path)"
            installedIDs.insert(game.id)
            persistInstalled()
        } catch {
            guard let i = jobs.firstIndex(where: { $0.id == game.id }) else { return }
            jobs[i].status = .failed
            jobs[i].detail = error.localizedDescription
        }
        tasks[game.id] = nil
    }

    private func persistInstalled() {
        UserDefaults.standard.set(Array(installedIDs), forKey: installedKey)
    }

    private func estimateSize(for game: Game) -> String {
        let seed = abs(game.id.hashValue % 90) + 10
        return "~\(seed) GB local (full depots later)"
    }
}
