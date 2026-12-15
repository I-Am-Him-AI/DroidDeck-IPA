import SwiftUI

struct SideloadHelpView: View {
    @EnvironmentObject private var appModel: AppModel

    private var flavor: AppFlavor { .current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(flavor.isRemote ? "Install DroidDeck Remote" : "Install DroidDeck Native")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text(
                    flavor.isRemote
                        ? "Sideload with AltStore, Sideloadly, or similar. No jailbreak. Pair with Steam Link / Moonlight for streaming."
                        : "Install with TrollStore. Madeira’s runtime is already inside the IPA — do not install Madeira or iDeck separately."
                )
                .foregroundStyle(DeckTheme.muted)
                .fixedSize(horizontal: false, vertical: true)

                if flavor.isRemote {
                    step(1, "Download Remote IPA", "Grab DroidDeck-Remote.ipa from Releases.")
                    step(2, "Sideload", "AltStore / Sideloadly — refresh the cert before it expires.")
                    step(3, "Stream", "Install Steam Link + Moonlight → Library → Play.")
                } else {
                    step(1, "Download Native IPA", "Grab DroidDeck-Native.ipa (~180 MB — Madeira runtime inside).")
                    step(2, "TrollStore", "Install this IPA only. Keep app extensions (JIT + Memory).")
                    step(3, "Play on device", "Enable JIT → install games in-app → Play. No Madeira/iDeck apps.")
                }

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
        .navigationTitle(flavor.isRemote ? "Remote IPA" : "Native IPA")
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
