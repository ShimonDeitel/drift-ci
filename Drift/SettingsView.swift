import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var appModel: AppModel
    @AppStorage("drift.theme") private var themeRaw = AppTheme.system.rawValue
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $themeRaw) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.label).tag(theme.rawValue)
                        }
                    }
                }

                Section("Drift Pro") {
                    if store.isPro {
                        Label("Pro Unlocked", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Color.driftAccent)
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            Label("Unlock Drift Pro", systemImage: "lock.open.fill")
                        }
                        Button("Restore Purchase") {
                            Task { await store.restore() }
                        }
                    }
                }

                Section("Data") {
                    HStack {
                        Text("Total Expenses Logged")
                        Spacer()
                        Text("\(appModel.expenses.count)")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}
