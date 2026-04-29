import SwiftUI

struct SettingsScreen: View {
    @ObservedObject var settings: SettingsStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Mode") {
                    Picker("Data source", selection: $settings.mode) {
                        ForEach(OrbitMode.allCases) { mode in
                            Text(mode.rawValue.capitalized).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Button("Use Demo Mode") {
                        settings.useDemoMode()
                    }
                }

                Section("GitHub Token") {
                    SecureField("github_pat_...", text: $settings.tokenDraft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Save Token") {
                        settings.saveToken()
                    }
                    Text("Tokens are stored in Keychain. Demo mode works without credentials.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let lastError = settings.lastError {
                    Section("Error") {
                        Text(lastError)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

