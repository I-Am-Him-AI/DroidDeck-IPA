import SwiftUI

struct DownloadsView: View {
    @EnvironmentObject private var downloads: DownloadManager

    var body: some View {
        NavigationStack {
            Group {
                if downloads.jobs.isEmpty {
                    ContentUnavailableView(
                        "No downloads yet",
                        systemImage: "arrow.down.circle",
                        description: Text("Open a game in Library and tap Download. Jobs show up here.")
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
                                Text(job.bytesLabel)
                                    .font(.caption2)
                                    .foregroundStyle(DeckTheme.muted)
                                if job.status == .downloading || job.status == .queued {
                                    Button("Cancel", role: .destructive) {
                                        downloads.cancel(job.id)
                                    }
                                }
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
        case .readyRemotePlay: return "Ready"
        case .blockedNeedsRuntime: return "Needs runtime"
        case .failed: return "Failed"
        }
    }

    private func statusColor(_ status: DownloadJob.Status) -> Color {
        switch status {
        case .readyRemotePlay: return DeckTheme.success
        case .blockedNeedsRuntime: return DeckTheme.steam
        case .failed: return DeckTheme.danger
        default: return DeckTheme.muted
        }
    }
}
