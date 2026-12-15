import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("DroidDeck")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("iOS")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(DeckTheme.steam)
                        Text("Community fork shell — not an APK conversion.")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .padding(.top, 6)
                        Text("LunaDL cleared an iOS fork under GPL-3.0. This app is phase 1: a sideloadable shell that tells the truth about what iPhone can run.")
                            .foregroundStyle(DeckTheme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        Link(destination: PortConstants.steamLinkURL) {
                            labelButton("Open Steam Link", systemImage: "play.rectangle.fill", filled: true)
                        }
                        Link(destination: PortConstants.androidReleaseURL) {
                            labelButton("Android \(PortConstants.androidVersion)", systemImage: "arrow.down.app", filled: false)
                        }
                    }
                }
                .padding(24)
            }
            .background(
                ZStack {
                    DeckTheme.background
                    RadialGradient(
                        colors: [DeckTheme.steam.opacity(0.18), .clear],
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 420
                    )
                }
                .ignoresSafeArea()
            )
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private func labelButton(_ title: String, systemImage: String, filled: Bool) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title)
                .fontWeight(.semibold)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.footnote.weight(.semibold))
        }
        .foregroundStyle(filled ? Color.black : DeckTheme.steam)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(filled ? DeckTheme.steam : DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: filled ? 0 : 1)
        )
    }
}
