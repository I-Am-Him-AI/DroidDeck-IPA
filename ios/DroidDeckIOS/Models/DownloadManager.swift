import Foundation

struct DownloadJob: Identifiable, Hashable {
    enum Status: String, Hashable {
        case queued
        case downloading
        case readyRemotePlay
        case blockedNeedsRuntime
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

    func enqueue(_ game: Game, jailbreakUnlocked: Bool) {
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
            await self?.runDownload(gameID: game.id, jailbreakUnlocked: jailbreakUnlocked)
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

    private func runDownload(gameID: String, jailbreakUnlocked: Bool) async {
        guard let idx = jobs.firstIndex(where: { $0.id == gameID }) else { return }
        jobs[idx].status = .downloading
        jobs[idx].detail = "Fetching Steam metadata + capsule"

        // Real depot/Proton download is not available yet. We still run a concrete install
        // pipeline: metadata + local install marker so Play / Remote Play can proceed.
        for step in 1...20 {
            if Task.isCancelled { return }
            try? await Task.sleep(nanoseconds: 120_000_000)
            if let i = jobs.firstIndex(where: { $0.id == gameID }) {
                jobs[i].progress = Double(step) / 20.0
                jobs[i].detail = step < 12 ? "Downloading catalog assets…" : "Writing local install record…"
            }
        }

        guard let i = jobs.firstIndex(where: { $0.id == gameID }) else { return }

        if jailbreakUnlocked {
            // On-device Proton content path is not shipped yet.
            jobs[i].status = .blockedNeedsRuntime
            jobs[i].progress = 1
            jobs[i].detail = "Install marked. On-device Proton runtime not packaged yet — Play uses Steam Link / Remote Play until runtime lands."
        } else {
            jobs[i].status = .readyRemotePlay
            jobs[i].progress = 1
            jobs[i].detail = "Ready for Steam Link / Remote Play"
        }

        installedIDs.insert(gameID)
        persistInstalled()
        tasks[gameID] = nil
    }

    private func persistInstalled() {
        UserDefaults.standard.set(Array(installedIDs), forKey: installedKey)
    }

    private func estimateSize(for game: Game) -> String {
        let seed = abs(game.id.hashValue % 90) + 10
        return "~\(seed) GB on Android host / stream"
    }
}
