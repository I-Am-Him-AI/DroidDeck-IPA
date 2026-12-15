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

            VStack {
                Spacer()
                Text(game.title)
                    .font(.title.weight(.bold))
                    .foregroundStyle(.white)
                Text("Session overlay demo")
                    .foregroundStyle(DeckTheme.muted)
                Text("No on-device game process — UI chrome only")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted.opacity(0.9))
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

    private var sessionMenu: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Session")
                .font(.headline)
                .foregroundStyle(.white)

            labeledSlider
            Toggle("Touch controls", isOn: $session.touchControlsEnabled)
                .tint(DeckTheme.steam)
                .foregroundStyle(.white)

            Picker("Performance", selection: $session.performancePreset) {
                Text("Cool").tag("Cool")
                Text("Balanced").tag("Balanced")
                Text("Max").tag("Max")
            }
            .pickerStyle(.segmented)

            Link(destination: DeckLinks.steamLink) {
                Label("Continue in Steam Link", systemImage: "arrow.up.right.square")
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

    private var labeledSlider: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Frame target")
                    .foregroundStyle(.white)
                Spacer()
                Text("\(session.fpsTarget) FPS")
                    .foregroundStyle(DeckTheme.steam)
                    .fontWeight(.semibold)
            }
            Slider(
                value: Binding(
                    get: { Double(session.fpsTarget) },
                    set: { session.fpsTarget = Int($0) }
                ),
                in: 30...120,
                step: 15
            )
            .tint(DeckTheme.steam)
        }
    }
}
