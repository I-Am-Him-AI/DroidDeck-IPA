import SwiftUI

struct JailbreakView: View {
    @EnvironmentObject private var jailbreak: JailbreakEnvironment

    var body: some View {
        List {
            Section {
                LabeledContent("Detected") {
                    Text(jailbreak.isJailbroken ? "Yes" : "No")
                        .foregroundStyle(jailbreak.isJailbroken ? DeckTheme.success : DeckTheme.danger)
                        .fontWeight(.semibold)
                }
                LabeledContent("Channel") {
                    Text(jailbreak.channel.rawValue)
                }
                LabeledContent("JIT / RWX") {
                    Text(jailbreak.jitProbe.writableExecutable ? "Available" : "Unavailable")
                        .foregroundStyle(
                            jailbreak.jitProbe.writableExecutable ? DeckTheme.success : DeckTheme.danger
                        )
                }
                Text(jailbreak.jitProbe.detail)
                    .font(.footnote)
                    .foregroundStyle(DeckTheme.muted)
            } header: {
                Text("Environment")
            }

            Section("Signals") {
                ForEach(jailbreak.signals) { signal in
                    HStack(alignment: .top) {
                        Image(systemName: signal.present ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(signal.present ? DeckTheme.success : DeckTheme.muted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(signal.title)
                                .foregroundStyle(.white)
                            Text(signal.detail)
                                .font(.caption)
                                .foregroundStyle(DeckTheme.muted)
                        }
                    }
                    .listRowBackground(DeckTheme.panel)
                }
            }

            Section("Roadmap") {
                ForEach(ExperimentalRuntime.Stage.allCases) { stage in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: stage.ready ? "checkmark.circle.fill" : "circle.dotted")
                            .foregroundStyle(stage.ready ? DeckTheme.success : DeckTheme.muted)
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
                Toggle("Developer override (Mac simulator / UI testing)", isOn: $jailbreak.forceDeveloperOverride)
                Button("Re-scan device") {
                    jailbreak.refresh()
                }
            } footer: {
                Text("Override only unlocks UI for development. Real FEX/Proton still needs a jailbroken device with working RWX entitlements. This app never installs a jailbreak.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(DeckTheme.background.ignoresSafeArea())
        .navigationTitle("Jailbreak")
    }
}
