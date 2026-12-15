import SwiftUI

struct DesktopView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Desktop")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("On Android, DroidDeck can switch into a full Linux desktop (KDE). That nested Linux session is not available inside a normal iPhone IPA.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    featureRow(
                        icon: "terminal",
                        title: "Linux desktop session",
                        detail: "Blocked on stock iOS — needs the Android proot runtime."
                    )
                    featureRow(
                        icon: "shippingbox",
                        title: "Flathub / emulators",
                        detail: "Ship later only if a legal, iOS-native path exists per app."
                    )
                    featureRow(
                        icon: "rectangle.split.2x1",
                        title: "Dual-screen companion",
                        detail: "UI placeholder for a future remote-desktop companion mode."
                    )
                }
                .padding(16)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(DeckTheme.steam)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(DeckTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
    }
}
