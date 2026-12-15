import SwiftUI

struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    let game: Game

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(game.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    Text("Stock iPhone cannot run DroidDeck’s on-device Steam + Proton stack (no FEX JIT, no proot Linux session, Metal instead of Vulkan).")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        capabilityRow(
                            ok: false,
                            title: "On-device Windows games via Proton",
                            detail: "Blocked on stock iOS"
                        )
                        capabilityRow(
                            ok: true,
                            title: "DroidDeck-style launcher UI",
                            detail: "This IPA — library, game page, session chrome"
                        )
                        capabilityRow(
                            ok: true,
                            title: "Steam Link / Remote Play",
                            detail: "Stream from a PC, Deck, or Android DroidDeck host"
                        )
                    }

                    Link(destination: DeckLinks.steamLink) {
                        labelButton("Open Steam Link", systemImage: "play.rectangle.fill", filled: true)
                    }

                    Button {
                        session.beginRemotePlayHint()
                    } label: {
                        labelButton("Show session overlay demo", systemImage: "rectangle.connected.to.line.below", filled: false)
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationTitle("Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { session.showCapabilitySheet = false }
                }
            }
        }
    }

    private func capabilityRow(ok: Bool, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(ok ? DeckTheme.success : DeckTheme.danger)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(DeckTheme.muted)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(DeckTheme.panel)
        )
    }

    private func labelButton(_ title: String, systemImage: String, filled: Bool) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title).fontWeight(.semibold)
            Spacer()
        }
        .foregroundStyle(filled ? Color.black : DeckTheme.steam)
        .padding(14)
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
