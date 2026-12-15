import SwiftUI

struct BuildHelpView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Export this app as an IPA on a Mac with Xcode. Free Apple IDs work for 7-day sideloads.")
                        .foregroundStyle(DeckTheme.muted)

                    step(1, title: "Open in Xcode", body: "File → Open → ios/DroidDeckIOS.xcodeproj (generate with ./generate-xcode.sh if missing). Set your Team under Signing & Capabilities.")
                    step(2, title: "Archive", body: "Select Any iOS Device, then Product → Archive. From the Organizer, Distribute App → Development or Ad Hoc.")
                    step(3, title: "Install", body: "Use AltStore, Sideloadly, or Xcode’s Devices window to put the IPA on your iPhone.")

                    Link(destination: PortConstants.upstreamURL) {
                        Text("Upstream Android source (GPL-3.0)")
                            .fontWeight(.semibold)
                            .foregroundStyle(DeckTheme.steam)
                    }
                    .padding(.top, 8)
                }
                .padding(24)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Build IPA")
        }
    }

    private func step(_ number: Int, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(number). \(title)")
                .font(.headline)
                .foregroundStyle(DeckTheme.steam)
            Text(body)
                .foregroundStyle(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
    }
}
