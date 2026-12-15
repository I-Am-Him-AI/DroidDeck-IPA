import SwiftUI

struct DownloadsView: View {
    @EnvironmentObject private var downloads: DownloadManager

    var body: some View {
        NavigationStack {
            Group {
                if downloads.jobs.isEmpty {
                    ContentUnavailableView(
                        "No local downloads yet",
                        systemImage: "arrow.down.circle",
                        description: Text("Open a game → Download locally. Jobs install on-device prefixes (jailbreak required).")
                    )
                    .foregroundStyle(DeckTheme.muted)
                } else {
                    List {
                        ForEach(downloads.jobs) { job in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(job.title)
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                    Spacer()
                                    Text(statusLabel(job.status))
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(statusColor(job.status))
                                }
                                ProgressView(value: job.progress)
                                    .tint(DeckTheme.steam)
                                Text(job.detail)
                                    .font(.caption)
                                    .foregroundStyle(DeckTheme.muted)
                            }
                            .listRowBackground(DeckTheme.panel)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Downloads")
        }
    }

    private func statusLabel(_ status: DownloadJob.Status) -> String {
        switch status {
        case .queued: return "Queued"
        case .downloading: return "Downloading"
        case .readyLocal: return "Local ready"
        case .blockedNeedsJailbreak: return "Needs root"
        case .failed: return "Failed"
        }
    }

    private func statusColor(_ status: DownloadJob.Status) -> Color {
        switch status {
        case .readyLocal: return DeckTheme.success
        case .blockedNeedsJailbreak: return DeckTheme.danger
        case .failed: return DeckTheme.danger
        default: return DeckTheme.muted
        }
    }
}
