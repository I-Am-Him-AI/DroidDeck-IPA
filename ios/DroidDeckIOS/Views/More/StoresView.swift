import SwiftUI

struct StoresView: View {
    private let rows: [(String, String, Bool)] = [
        ("Steam", "Sign in + sync library. Play → Steam Link (PC stream + on-screen controls).", true),
        ("Xbox", "Link gamertag. Play → Xbox Cloud Gaming, or Moonlight for PC Game Pass.", true),
        ("Epic Games", "Link account. Install on PC, Play → Moonlight or Steam Link (non-Steam).", true),
        ("GOG", "Link account. Install on PC, Play → Moonlight or Steam Link.", true),
        ("On-device Proton", "Android DroidDeck only for now — not in this IPA.", false),
    ]

    var body: some View {
        List {
            Section {
                Text("Multi-store remote play is wired for sideload. Games run on PC / Xbox Cloud; the phone is the screen.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }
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
