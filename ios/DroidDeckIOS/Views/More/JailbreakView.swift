import SwiftUI

struct JailbreakView: View {
    @EnvironmentObject private var jailbreak: JailbreakEnvironment
    @EnvironmentObject private var runtime: LocalRuntimeStore

    var body: some View {
        List {
            Section {
                LabeledContent("Detected") {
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
            } header: {
                Text("Environment")
            }

            Section("Local runtime (on-device)") {
                LabeledContent("Bootstrapped") {
                    Text(runtime.bootstrapped ? "Yes" : "No")
                }
                Text(runtime.rootURL.path)
                    .font(.caption.monospaced())
                    .foregroundStyle(DeckTheme.muted)
                Button(runtime.isBusy ? "Working…" : "Install / refresh local runtime") {
                    Task { await runtime.bootstrap(jailbreak: jailbreak) }
                }
                .disabled(runtime.isBusy || !jailbreak.experimentalRuntimeUnlocked)
                if let error = runtime.lastError {
                    Text(error).font(.footnote).foregroundStyle(DeckTheme.danger)
                }
                ForEach(runtime.components) { component in
                    HStack(alignment: .top) {
                        Image(systemName: component.installed ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(component.installed ? DeckTheme.success : DeckTheme.muted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(component.title).foregroundStyle(.white)
                            Text(component.detail).font(.caption).foregroundStyle(DeckTheme.muted)
                        }
                    }
                    .listRowBackground(DeckTheme.panel)
                }
            }

            Section("Roadmap") {
                ForEach(ExperimentalRuntime.Stage.allCases) { stage in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: stage.ready(bootstrapped: runtime.bootstrapped) ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(stage.ready(bootstrapped: runtime.bootstrapped) ? DeckTheme.success : DeckTheme.muted)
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
                Button("Re-scan device") { jailbreak.refresh() }
            } footer: {
                Text("Local play requires root/jailbreak. This app never installs a jailbreak. FEX/Proton game EXEs need future runtime packs.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Jailbreak")
        .task {
            if jailbreak.experimentalRuntimeUnlocked {
                await runtime.bootstrap(jailbreak: jailbreak)
            }
        }
    }
}
