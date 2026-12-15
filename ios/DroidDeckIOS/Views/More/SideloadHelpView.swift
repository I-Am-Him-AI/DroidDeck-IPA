import SwiftUI

struct SideloadHelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Build & sideload this IPA")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                step(1, "Mac + Xcode 16+", "Open ios/ after running ./generate-xcode.sh (needs XcodeGen). Set your Apple Team under Signing.")
                step(2, "Archive", "Product → Archive → Distribute App → Development or Ad Hoc → export the IPA.")
                step(3, "Install on iPhone", "AltStore, Sideloadly, or Xcode → Devices. Free Apple IDs resign every 7 days.")

                Text("This environment cannot compile or sign an IPA — Apple requires macOS + Xcode codesign.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
                    .padding(.top, 4)
            }
            .padding(16)
        }
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Sideload")
    }

    private func step(_ n: Int, _ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(n). \(title)")
                .font(.headline)
                .foregroundStyle(DeckTheme.steam)
            Text(body)
                .foregroundStyle(.white.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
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
