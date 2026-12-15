import SwiftUI

/// On-device local session. Runs entirely on the iPhone (jailbreak path).
struct LocalPlayView: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var runtime: LocalRuntimeStore
    let game: Game

    @State private var ship = CGPoint(x: 180, y: 320)
    @State private var score = 0
    @State private var menuOpen = false
    @State private var jitRecheck = ""

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [game.accent.opacity(0.55), DeckTheme.background, .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Touch-driven local "game" plane — proves input + render on device.
                Circle()
                    .fill(DeckTheme.steam)
                    .frame(width: 44, height: 44)
                    .shadow(color: DeckTheme.steam.opacity(0.6), radius: 12)
                    .position(ship)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                guard session.touchControlsEnabled else { return }
                                ship = value.location
                            }
                            .onEnded { _ in
                                score += 1
                            }
                    )

                VStack(spacing: 8) {
                    HStack {
                        Label("LOCAL · ROOTED", systemImage: "lock.open.fill")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(DeckTheme.success.opacity(0.25)))
                            .foregroundStyle(DeckTheme.success)
                        Spacer()
                        Text("Score \(score)")
                            .font(.caption.monospaced().weight(.bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 56)

                    Text(game.title)
                        .font(.title.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)

                    Text(runtime.jitSmoke.detail)
                        .font(.caption)
                        .foregroundStyle(runtime.jitSmoke.ok ? DeckTheme.success : DeckTheme.danger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)

                    if !jitRecheck.isEmpty {
                        Text(jitRecheck)
                            .font(.caption2)
                            .foregroundStyle(DeckTheme.muted)
                            .padding(.horizontal, 16)
                    }

                    Spacer()

                    Text(session.touchControlsEnabled ? "Drag the orb — rendered locally on this iPhone" : "Touch controls off")
                        .font(.footnote)
                        .foregroundStyle(DeckTheme.muted)
                        .padding(.bottom, 24)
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
                            Button("Re-run JIT smoke test") {
                                let result = JITSmoke.run()
                                jitRecheck = result.detail
                                score += result.ok ? 10 : 0
                            }
                            .foregroundStyle(DeckTheme.steam)
                            Text("This proves on-device code + touch. Full Steam EXE play still needs FEX/Proton packs.")
                                .font(.caption)
                                .foregroundStyle(DeckTheme.muted)
                            ForEach(session.localBootLog, id: \.self) { line in
                                Text("• \(line)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(DeckTheme.muted)
                            }
                        }
                        .padding(18)
                        .background(RoundedRectangle(cornerRadius: 20).fill(DeckTheme.panel.opacity(0.96)))
                        .padding(16)
                    }
                }
            }
            .onAppear {
                ship = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
    }
}
