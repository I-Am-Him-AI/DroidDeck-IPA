import SwiftUI

struct SideloadHelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Jailbreak install")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text("On-device experimental features need a phone that is already jailbroken (or TrollStore-privileged). This app does not jailbreak your device.")
                    .foregroundStyle(DeckTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)

                step(1, "Build on a Mac", "cd ios && ./generate-xcode.sh && open DroidDeckIOS.xcodeproj. The target uses DroidDeckIOS.entitlements.")
                step(2, "Sign for jb", "Stock free-dev signing strips JIT entitlements. Use your bootstrap’s signing path (ldid / TrollStore / rootless package) so dynamic-codesigning sticks.")
                step(3, "Install", "Ship as IPA via TrollStore or as a .deb for Sileo/Zebra. See ios/packaging/README.md.")
                step(4, "Verify", "More → Jailbreak. Confirm detection + JIT/RWX probe before expecting experimental Play to arm.")
            }
            .padding(16)
        }
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Build")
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
