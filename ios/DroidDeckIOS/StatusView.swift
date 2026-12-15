import SwiftUI

struct StatusView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Upstream DroidDeck runs Linux Steam + Proton on Android. Stock iOS cannot host that stack. Use this list when talking to contributors or opening a PR.")
                        .font(.subheadline)
                        .foregroundStyle(DeckTheme.muted)
                        .listRowBackground(DeckTheme.panel)
                }

                Section("Capabilities") {
                    ForEach(PortConstants.capabilities) { row in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(row.title)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(row.available ? "Yes" : "No")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule()
                                            .fill(row.available ? DeckTheme.steam.opacity(0.25) : Color.red.opacity(0.25))
                                    )
                                    .foregroundStyle(row.available ? DeckTheme.steam : Color.red.opacity(0.9))
                            }
                            Text(row.detail)
                                .font(.subheadline)
                                .foregroundStyle(DeckTheme.muted)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(DeckTheme.panel)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Status")
        }
    }
}
