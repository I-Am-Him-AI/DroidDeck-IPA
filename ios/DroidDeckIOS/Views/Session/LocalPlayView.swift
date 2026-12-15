import SwiftUI

/// On-device local session UI. Runs entirely on the iPhone (jailbreak path).
struct LocalPlayView: View {
    @EnvironmentObject private var session: SessionController
    let game: Game
    @State private var pulse = false
    @State private var menuOpen = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [game.accent.opacity(0.7), DeckTheme.background, .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Local "compositor" plane — proves rendering is on-device.
            RoundedRectangle(cornerRadius: 0)
                .fill(game.accent.opacity(pulse ? 0.35 : 0.18))
                .scaleEffect(pulse ? 1.02 : 1.0)
                .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: pulse)
                .ignoresSafeArea()
                .onAppear { pulse = true }

            VStack(spacing: 10) {
                Spacer()
                Text("LOCAL")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(DeckTheme.success.opacity(0.25)))
                    .foregroundStyle(DeckTheme.success)
                Text(game.title)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text("Running on this iPhone · jailbreak/rooted only")
                    .foregroundStyle(DeckTheme.steam)
                if let msg = session.launchMessage {
                    Text(msg)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(DeckTheme.muted)
                        .padding(.horizontal, 24)
                }
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(session.localBootLog, id: \.self) { line in
                        Text("• \(line)")
                            .font(.caption.monospaced())
                            .foregroundStyle(DeckTheme.muted)
                    }
                }
                .padding(.top, 8)
                Spacer()
            }

            VStack {
                HStack {
                    Button {
                        withAnimation { menuOpen.toggle() }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Circle().fill(DeckTheme.panel.opacity(0.9)))
                    }
                    Spacer()
                    Button {
                        session.endSession()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Circle().fill(DeckTheme.panel.opacity(0.9)))
                    }
                }
                .padding(16)
                Spacer()
            }

            if menuOpen {
                VStack {
                    Spacer()
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Local session")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Toggle("Touch controls", isOn: $session.touchControlsEnabled)
                            .tint(DeckTheme.steam)
                            .foregroundStyle(.white)
                        Picker("Performance", selection: $session.performancePreset) {
                            Text("Cool").tag("Cool")
                            Text("Balanced").tag("Balanced")
                            Text("Max").tag("Max")
                        }
                        .pickerStyle(.segmented)
                        Text("This frame is drawn locally on device. Full Windows game EXE execution needs the future FEX/Proton runtime pack.")
                            .font(.caption)
                            .foregroundStyle(DeckTheme.muted)
                    }
                    .padding(18)
                    .background(RoundedRectangle(cornerRadius: 20).fill(DeckTheme.panel.opacity(0.96)))
                    .padding(16)
                }
            }
        }
    }
}
