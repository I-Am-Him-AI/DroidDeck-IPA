import SwiftUI

struct SessionOverlayView: View {
    @EnvironmentObject private var session: SessionController
    let game: Game
    @State private var menuOpen = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [game.accent.opacity(0.55), DeckTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 8) {
                Spacer()
                Text(game.title)
                    .font(.title.weight(.bold))
                    .foregroundStyle(.white)
                Text(methodLabel)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(DeckTheme.steam.opacity(0.25)))
                    .foregroundStyle(DeckTheme.steam)

                Text(session.launchMessage ?? game.store.playBlurb)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(DeckTheme.muted)
                    .padding(.horizontal, 24)
                Spacer()
            }

            if menuOpen {
                VStack {
                    Spacer()
                    sessionMenu
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            VStack {
                HStack {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { menuOpen.toggle() }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Circle().fill(DeckTheme.panel.opacity(0.9)))
                    }
                    Spacer()
                    Button {
                        session.endSession()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Circle().fill(DeckTheme.panel.opacity(0.9)))
                    }
                }
                .padding(16)
                Spacer()
            }
        }
    }

    private var methodLabel: String {
        switch session.lastMethod {
        case .steamLink: return "STEAM LINK · TOUCH CONTROLS IN APP"
        case .moonlight: return "MOONLIGHT · PC STREAM"
        case .xboxCloud: return "XBOX CLOUD · TOUCH IN BROWSER"
        }
    }

    private var sessionMenu: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Resume / switch")
                .font(.headline)
                .foregroundStyle(.white)

            Button { session.launchDefaultRemote(for: game) } label: {
                menuButton("Open default for \(game.store.rawValue)", systemImage: "arrow.clockwise")
            }
            Button { session.launchSteamLink(for: game) } label: {
                menuButton("Steam Link", systemImage: "play.rectangle.fill")
            }
            Button { session.launchMoonlight(for: game) } label: {
                menuButton("Moonlight", systemImage: "desktopcomputer")
            }
            if game.store == .xbox {
                Button { session.launchXboxCloud(for: game) } label: {
                    menuButton("Xbox Cloud Gaming", systemImage: "cloud.fill")
                }
            }

            Text("Deck-style on-screen buttons appear inside Steam Link / Moonlight / Xbox Cloud — not in this chrome.")
                .font(.caption2)
                .foregroundStyle(DeckTheme.muted)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(DeckTheme.panel.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
        .padding(16)
    }

    private func menuButton(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundStyle(.black)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(DeckTheme.steam)
            )
    }
}
