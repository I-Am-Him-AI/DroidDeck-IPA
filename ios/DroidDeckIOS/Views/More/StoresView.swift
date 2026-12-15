import SwiftUI

struct StoresView: View {
    private let rows: [(String, String, Bool)] = [
        ("Steam", "Sign-in + library live inside Android’s nested Steam client.", false),
        ("GOG", "Bridge exists on Android; iOS needs a native or remote path.", false),
        ("Epic Games", "Same — Android runtime only today.", false),
        ("Xbox", "Android integrates nexus-backend; not in this IPA.", false),
        ("Steam Link", "Available on iPhone now — stream from a host.", true),
    ]

    var body: some View {
        List {
            ForEach(rows, id: \.0) { row in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: row.2 ? "checkmark.circle.fill" : "pause.circle")
                        .foregroundStyle(row.2 ? DeckTheme.success : DeckTheme.muted)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(row.0)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(row.1)
                            .font(.subheadline)
                            .foregroundStyle(DeckTheme.muted)
                    }
                }
                .listRowBackground(DeckTheme.panel)
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Stores")
    }
}
