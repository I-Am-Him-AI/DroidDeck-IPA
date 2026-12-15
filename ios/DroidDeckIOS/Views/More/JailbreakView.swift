import SwiftUI

/// Native hub — embedded Madeira runtime status (no separate Madeira/iDeck apps).
struct JailbreakView: View {
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var runtime: LocalRuntimeStore
    @EnvironmentObject private var native: NativeRuntimeBridge

    var body: some View {
        List {
            Section {
                Text("DroidDeck Native embeds Madeira’s FEX + Wine + Metal stack. Install only this IPA and your games — not Madeira or iDeck.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }

            Section("Environment") {
                LabeledContent("Jailbreak / TrollStore") {
                    Text(jailbreak.isJailbroken ? "Yes" : "Recommended")
                        .foregroundStyle(jailbreak.isJailbroken ? DeckTheme.success : DeckTheme.muted)
                        .fontWeight(.semibold)
                }
                LabeledContent("Channel") { Text(jailbreak.channel.rawValue) }
                LabeledContent("JIT / RWX") {
                    Text(jailbreak.jitProbe.writableExecutable ? "Available" : "Enable in-app")
                        .foregroundStyle(jailbreak.jitProbe.writableExecutable ? DeckTheme.success : DeckTheme.danger)
                }
                Text(jailbreak.jitProbe.detail)
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }

            Section("Embedded runtime") {
                LabeledContent("Status") { Text(native.statusLine) }
                LabeledContent("Madeira inside IPA") {
                    Text(native.anyNativeRuntimeInstalled ? "Yes" : "Dev shell only")
                        .foregroundStyle(native.anyNativeRuntimeInstalled ? DeckTheme.success : DeckTheme.muted)
                }
                LabeledContent("StikDebug (optional)") {
                    Text(native.stikDebugInstalled ? "Installed" : "Built-in JIT helper preferred")
                        .foregroundStyle(native.stikDebugInstalled ? DeckTheme.success : DeckTheme.muted)
                }
                if let msg = native.lastMessage {
                    Text(msg).font(.footnote).foregroundStyle(DeckTheme.muted)
                }
            }

            Section("Games") {
                Text("Steam, GOG, Epic, EA, itch and Windows .exe folders install inside this app (Files → DroidDeck Native → wine/drive_c for loose games).")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            }

            Section("Local host folders") {
                LabeledContent("Bootstrapped") {
                    Text(runtime.bootstrapped ? "Yes" : "No")
                }
                Text(runtime.rootURL.path)
                    .font(.caption.monospaced())
                    .foregroundStyle(DeckTheme.muted)
                Button(runtime.isBusy ? "Working…" : "Refresh local host folders") {
                    Task { await runtime.bootstrap(jailbreak: jailbreak) }
                }
                .disabled(runtime.isBusy)
            }

            Section("License") {
                Text("Embedded Madeira runtime is GPL-3.0-or-later. See vendor/NOTICE-MADEIRA.md and licenses inside the IPA.")
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
                Link("Madeira source (corresponding)", destination: DeckLinks.madeiraRepo)
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Native")
        .onAppear { native.refresh(); jailbreak.refresh() }
    }
}
