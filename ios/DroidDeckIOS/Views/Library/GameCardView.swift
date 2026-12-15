import SwiftUI

struct GameCardView: View {
    let game: Game
    let isFavorite: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [game.accent, game.accent.opacity(0.45), DeckTheme.panel],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 170)
                    .overlay(alignment: .bottomLeading) {
                        Text(String(game.title.prefix(1)))
                            .font(.system(size: 64, weight: .black, design: .rounded))
                            .foregroundStyle(.white.opacity(0.18))
                            .padding(12)
                    }

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.black)
                        .padding(6)
                        .background(Circle().fill(DeckTheme.steam))
                        .padding(10)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(game.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .frame(minHeight: 36, alignment: .topLeading)
                Text(game.store.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DeckTheme.steam)
            }
            .padding(10)
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
    }
}
