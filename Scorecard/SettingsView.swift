import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @AppStorage("scorecard.theme") private var themeRaw = AppTheme.system.rawValue
    @State private var showPaywall = false
    @State private var restoreMessage: String?

    private var theme: Binding<AppTheme> {
        Binding(
            get: { AppTheme(rawValue: themeRaw) ?? .system },
            set: { themeRaw = $0.rawValue }
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScorecardBackground()
                Form {
                    Section("Pro") {
                        if store.isPro {
                            Label("Scorecard Pro Unlocked", systemImage: "checkmark.seal.fill")
                                .foregroundStyle(Color.scorecardAccent)
                        } else {
                            Button {
                                showPaywall = true
                            } label: {
                                Label("Unlock Scorecard Pro", systemImage: "star.fill")
                            }
                        }

                        Button("Restore Purchases") {
                            Task {
                                await store.restore()
                                restoreMessage = store.isPro ? "Pro unlocked." : "No previous purchase found."
                            }
                        }
                        if let restoreMessage {
                            Text(restoreMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Section("Appearance") {
                        Picker("Theme", selection: theme) {
                            ForEach(AppTheme.allCases) { option in
                                Text(option.label).tag(option)
                            }
                        }
                    }

                    Section("About") {
                        LabeledContent("Version", value: appVersion)
                        Link("Privacy Policy", destination: URL(string: "https://shimondeitel.github.io/scorecard-privacy")!)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
}
