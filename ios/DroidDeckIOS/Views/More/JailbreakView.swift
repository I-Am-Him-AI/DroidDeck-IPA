import SwiftUI

/// Rooted / native play hub — Madeira + iDeck handoff (keeps remote play elsewhere).
struct JailbreakView: View {
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var runtime: LocalRuntimeStore
    @EnvironmentObject private var native: NativeRuntimeBridge

    var body: some View {
        List {
            Section {
                Text("Remote Play still works on sideload. Native on-device Windows games use Madeira (FEX+Wine+Metal) or iDeck (Steam Big Picture on Madeira) — preferred with jailbreak/TrollStore + JIT.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }

            Section("Environment") {
                LabeledContent("Jailbreak / root") {
                    Text(jailbreak.isJailbroken ? "Yes" : "No")
                        .foregroundStyle(jailbreak.isJailbroken ? DeckTheme.success : DeckTheme.danger)
                        .fontWeight(.semibold)
                }
                LabeledContent("Channel") { Text(jailbreak.channel.rawValue) }
                LabeledContent("JIT / RWX") {
                    Text(jailbreak.jitProbe.writableExecutable ? "Available" : "Unavailable")
                        .foregroundStyle(jailbreak.jitProbe.writableExecutable ? DeckTheme.success : DeckTheme.danger)
                }
                Text(jailbreak.jitProbe.detail)
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }

            Section("Native runtime (Madeira / iDeck)") {
                LabeledContent("Status") { Text(native.statusLine) }
                LabeledContent("Madeira") {
                    Text(native.madeiraInstalled ? "Installed" : "Missing")
                        .foregroundStyle(native.madeiraInstalled ? DeckTheme.success : DeckTheme.muted)
                }
                LabeledContent("iDeck") {
                    Text(native.iDeckInstalled ? "Installed" : "Missing")
                        .foregroundStyle(native.iDeckInstalled ? DeckTheme.success : DeckTheme.muted)
                }
                LabeledContent("StikDebug") {
                    Text(native.stikDebugInstalled ? "Installed" : "Optional")
                        .foregroundStyle(native.stikDebugInstalled ? DeckTheme.success : DeckTheme.muted)
                }

                if native.iDeckInstalled {
                    Button("Open iDeck (native Steam)") {
                        _ = native.launchNative(
                            for: Game(
                                id: "0", title: "Steam", store: .steam,
                                accentRed: 0.1, accentGreen: 0.5, accentBlue: 0.9,
                                subtitle: "", playtimeHours: 0, lastPlayed: "", tags: []
                            ),
                            jailbreak: jailbreak,
                            preferIDeck: true
                        )
                    }
                    .disabled(!jailbreak.experimentalRuntimeUnlocked)
                } else {
                    Button("Get iDeck IPA") { native.openInstallPage(preferIDeck: true) }
                    Link("iDeck on GitHub", destination: DeckLinks.iDeckRepo)
                }

                if native.madeiraInstalled {
                    Button("Open Madeira (native PC games)") {
                        _ = native.launchNative(
                            for: Game(
                                id: "0", title: "Game", store: .steam,
                                accentRed: 0.1, accentGreen: 0.5, accentBlue: 0.9,
                                subtitle: "", playtimeHours: 0, lastPlayed: "", tags: []
                            ),
                            jailbreak: jailbreak,
                            preferIDeck: false
                        )
                    }
                    .disabled(!jailbreak.experimentalRuntimeUnlocked)
                } else {
                    Button("Get Madeira IPA") { native.openInstallPage(preferIDeck: false) }
                    Link("Madeira on GitHub", destination: DeckLinks.madeiraRepo)
                }

                if let msg = native.lastMessage {
                    Text(msg).font(.footnote).foregroundStyle(DeckTheme.muted)
                }
            }

            Section("Local host folders") {
                LabeledContent("Bootstrapped") {
                    Text(runtime.bootstrapped ? "Yes" : "No")
                }
                Text(runtime.rootURL.path)
                    .font(.caption.monospaced())
                    .foregroundStyle(DeckTheme.muted)
                Button(runtime.isBusy ? "Working…" : "Install / refresh local host") {
                    Task { await runtime.bootstrap(jailbreak: jailbreak) }
                }
                .disabled(runtime.isBusy || !jailbreak.experimentalRuntimeUnlocked)
            }

            Section("Native stack roadmap") {
                ForEach(ExperimentalRuntime.Stage.allCases) { stage in
                    let ok = stage.ready(
                        bootstrapped: runtime.bootstrapped,
                        native: native,
                        jailbreak: jailbreak
                    )
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: ok ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(ok ? DeckTheme.success : DeckTheme.muted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(stage.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                            Text(stage.note)
                                .font(.caption)
                                .foregroundStyle(DeckTheme.muted)
                        }
                    }
                    .listRowBackground(DeckTheme.panel)
                }
            }

            Section {
                Toggle("Developer override (UI testing)", isOn: $jailbreak.forceDeveloperOverride)
                Button("Re-scan device") {
                    jailbreak.refresh()
                    native.refresh()
                }
            } footer: {
                Text("Native EXE play lives in Madeira/iDeck (GPL). DroidDeck keeps multi-store remote play and opens those apps when rooted. Prefer TrollStore installs on jailbreak.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Native Play")
        .onAppear { native.refresh() }
        .task {
            if jailbreak.experimentalRuntimeUnlocked {
                await runtime.bootstrap(jailbreak: jailbreak)
            }
        }
    }
}
