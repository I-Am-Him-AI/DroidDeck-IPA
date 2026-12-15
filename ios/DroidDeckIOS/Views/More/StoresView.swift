import SwiftUI

struct StoresView: View {
    var body: some View {
        List {
            Section {
                Text("Matches Android DroidDeck’s left store filter. Each store can be linked; Play routes to Steam Link, Xbox Cloud, or Moonlight.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }
            ForEach(Game.Storefront.allCases) { store in
                HStack(alignment: .top, spacing: 12) {
                    Circle()
                        .fill(store.dotColor)
                        .frame(width: 12, height: 12)
                        .padding(.top, 4)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(store.rawValue)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(store.playBlurb)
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
