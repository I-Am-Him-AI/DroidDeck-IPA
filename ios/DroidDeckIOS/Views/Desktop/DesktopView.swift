import SwiftUI
import UIKit

/// Remote Play setup — required apps so every storefront can stream.
struct DesktopView: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var accounts: AccountStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Remote Play")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Install these once. Then Library → any store (Steam, Epic, EA, Xbox, …) → Play streams that game from your PC or Xbox Cloud.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    setupCard(
                        title: "1. Steam Link",
                        detail: "Steam games + any title added as non-Steam on the PC. Deck-style on-screen controls when no controller.",
                        button: "Open / get Steam Link"
                    ) {
                        if UIApplication.shared.canOpenURL(DeckLinks.steamLinkScheme) {
                            UIApplication.shared.open(DeckLinks.steamLinkScheme)
                        } else {
                            UIApplication.shared.open(DeckLinks.steamLinkAppStore)
                        }
                    }

                    setupCard(
                        title: "2. Moonlight",
                        detail: "Epic, EA, GOG, Rockstar, Ubisoft, Battle.net, Amazon, Itch, Game Jolt, Custom — PC needs Sunshine (or GeForce Experience).",
                        button: "Open / get Moonlight"
                    ) {
                        if UIApplication.shared.canOpenURL(DeckLinks.moonlightScheme) {
                            UIApplication.shared.open(DeckLinks.moonlightScheme)
                        } else {
                            UIApplication.shared.open(DeckLinks.moonlightAppStore)
                        }
                    }

                    setupCard(
                        title: "3. Xbox Cloud (optional)",
                        detail: "Xbox / Game Pass titles in the browser — no PC required for cloud games.",
                        button: "Open Xbox Cloud Gaming"
                    ) {
                        UIApplication.shared.open(DeckLinks.xboxCloud)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Store → Play routing")
                            .font(.headline)
                            .foregroundStyle(.white)
                        ForEach(Game.Storefront.allCases) { store in
                            HStack(spacing: 10) {
                                Circle().fill(store.dotColor).frame(width: 8, height: 8)
                                Text(store.rawValue)
                                    .foregroundStyle(.white)
                                    .frame(width: 100, alignment: .leading)
                                Text(routeLabel(store))
                                    .font(.caption)
                                    .foregroundStyle(DeckTheme.muted)
                                Spacer()
                            }
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(DeckTheme.panel))

                    Text("PC checklist: awake, game installed in that launcher, same Wi‑Fi (or Remote Play Anywhere / Sunshine WAN). Then tap Play on any title.")
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.muted)
                }
                .padding(16)
            }
            .background(DeckTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                accounts.enableAllStoresForRemotePlay()
                library.rebuild(accounts: accounts)
            }
        }
    }

    private func routeLabel(_ store: Game.Storefront) -> String {
        switch store.defaultRemote {
        case .steamLink: return "Steam Link"
        case .moonlight: return "Moonlight"
        case .xboxCloud: return "Xbox Cloud"
        }
    }

    private func setupCard(title: String, detail: String, button: String, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(DeckTheme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: action) {
                Text(button)
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(.black)
                    .background(RoundedRectangle(cornerRadius: 12).fill(DeckTheme.steam))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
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
