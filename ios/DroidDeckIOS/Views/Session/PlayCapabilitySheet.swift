import SwiftUI

struct PlayCapabilitySheet: View {
    @EnvironmentObject private var session: SessionController
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    let game: Game

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(game.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    Text("This fork targets jailbreak / privileged install only for on-device work. Stock iOS stays launcher + Steam Link.")
                        .foregroundStyle(DeckTheme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    statusBanner

                    VStack(alignment: .leading, spacing: 10) {
                        capabilityRow(
                            ok: true,
                            title: "Launcher UI",
                            detail: "Library, game page, session chrome"
                        )
                        capabilityRow(
                            ok: jailbreak.experimentalRuntimeUnlocked,
                            title: "Jailbreak gate",
                            detail: jailbreak.experimentalRuntimeUnlocked
                                ? "\(jailbreak.channel.rawValue) — experimental path unlocked"
                                : "Not detected — install on a jb device or enable developer override"
                        )
                        capabilityRow(
                            ok: jailbreak.jitProbe.writableExecutable,
                            title: "JIT / RWX probe",
                            detail: jailbreak.jitProbe.detail
                        )
                        capabilityRow(
                            ok: false,
                            title: "Steam + Proton session",
                            detail: "Not wired yet — next milestones after userspace + FEX + Metal"
                        )
                    }

                    Button {
                        let report = ExperimentalRuntime.evaluateLaunch(
                            gameTitle: game.title,
                            env: jailbreak
                        )
                        if report.allowed {
                            session.armExperimental(report: report)
                        } else {
                            session.lastRuntimeReport = report
                        }
                    } label: {
                        labelButton(
                            jailbreak.experimentalRuntimeUnlocked
                                ? "Arm experimental on-device path"
                                : "Try experimental path (needs jailbreak)",
                            systemImage: "bolt.fill",
                            filled: true
                        )
                    }
                    .buttonStyle(.plain)

                    if let report = session.lastRuntimeReport, !report.allowed {
                        Text(report.message)
                            .font(.footnote)
                            .foregroundStyle(DeckTheme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Link(destination: DeckLinks.steamLink) {
                        labelButton("Fallback: Open Steam Link", systemImage: "play.rectangle.fill", filled: false)
                    }

                    Button {
                        session.beginRemotePlayHint()
                    } label: {
                        labelButton("Session overlay demo", systemImage: "rectangle.connected.to.line.below", filled: false)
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

    private var statusBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: jailbreak.experimentalRuntimeUnlocked ? "lock.open.fill" : "lock.fill")
                .foregroundStyle(jailbreak.experimentalRuntimeUnlocked ? DeckTheme.success : DeckTheme.steam)
            VStack(alignment: .leading, spacing: 4) {
                Text(jailbreak.experimentalRuntimeUnlocked ? "Jailbreak mode" : "Stock / locked")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Text(jailbreak.channel.rawValue)
                    .font(.caption)
                    .foregroundStyle(DeckTheme.muted)
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(DeckTheme.panel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(DeckTheme.border, lineWidth: 1)
        )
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
