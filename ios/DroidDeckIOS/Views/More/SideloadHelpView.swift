import SwiftUI

struct SideloadHelpView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Download & install the IPA")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text("Jailbreak the phone first (Dopamine / RootHide / etc.), then install this app with TrollStore or a Sileo .deb. This screen does not unlock a device.")
                    .foregroundStyle(DeckTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)

                step(1, "Get the build", "Use your hosted IPA URL, or build from this repo on a Mac with Xcode + jb signing.")
                step(2, "Install", "TrollStore / Sileo / Zebra. Entitlements must keep dynamic-codesigning for the JIT probe.")
                step(3, "Open DroidDeck", "Finish Setup → Steam sign-in → sync → download → play.")

                TextField("IPA / releases URL", text: $appModel.ipaReleaseURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.panel))

                Link(destination: appModel.ipaURL) {
                    Label("Open download page", systemImage: "arrow.down.app")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .foregroundStyle(.black)
                        .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.steam))
                }
            }
            .padding(16)
        }
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Get IPA")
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
        .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(DeckTheme.border, lineWidth: 1))
    }
}
