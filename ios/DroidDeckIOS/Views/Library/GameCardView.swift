import SwiftUI

struct GameCardView: View {
    let game: Game
    let isFavorite: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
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

                Text(game.store.badgeLabel)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.black.opacity(0.55)))
                    .overlay(Capsule().stroke(game.store.dotColor.opacity(0.8), lineWidth: 1))
                    .padding(10)

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.black)
                        .padding(6)
                        .background(Circle().fill(DeckTheme.steam))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(10)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(game.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .frame(minHeight: 36, alignment: .topLeading)
                HStack(spacing: 6) {
                    Circle().fill(game.store.dotColor).frame(width: 7, height: 7)
                    Text(game.store.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DeckTheme.muted)
                }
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
