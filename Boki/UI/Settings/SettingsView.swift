import SwiftUI

struct SettingsView: View {

    @ObservedObject private var settings = AppSettings.shared

    @State private var deeplKeyInput:  String = ""
    @State private var claudeKeyInput: String = ""
    @State private var googleKeyInput: String = ""

    @State private var deeplKeySaved  = false
    @State private var claudeKeySaved = false
    @State private var googleKeySaved = false

    @State private var accessibilityGranted    = false
    @State private var screenRecordingGranted  = false

    private let permissionsManager = PermissionsManager()

    var body: some View {
        Form {
            // MARK: Translation Provider
            Section("Translation Provider") {
                Picker("Provider", selection: $settings.translationProvider) {
                    ForEach(TranslationProvider.allCases) { provider in
                        Text(provider.displayName).tag(provider)
                    }
                }
                .pickerStyle(.radioGroup)
            }

            // MARK: API Keys
            Section("API Keys") {
                apiKeyRow(
                    label: "DeepL API Key",
                    placeholder: "…:fx  (free) or pro key",
                    input: $deeplKeyInput,
                    saved: $deeplKeySaved,
                    service: KeychainHelper.deeplService
                )
                apiKeyRow(
                    label: "Anthropic API Key",
                    placeholder: "sk-ant-…",
                    input: $claudeKeyInput,
                    saved: $claudeKeySaved,
                    service: KeychainHelper.claudeService
                )
                apiKeyRow(
                    label: "Google Translate API Key",
                    placeholder: "AIza…",
                    input: $googleKeyInput,
                    saved: $googleKeySaved,
                    service: KeychainHelper.googleService
                )
            }

            // MARK: Target Language
            Section("Translation") {
                HStack {
                    Text("Target Language")
                    Spacer()
                    TextField("e.g. Chinese, English, Japanese", text: $settings.targetLanguage)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 200)
                }
            }

            // MARK: Permissions
            Section("Permissions") {
                HStack {
                    Label("Accessibility", systemImage: "figure.wave")
                    Spacer()
                    permissionBadge(granted: accessibilityGranted)
                    if !accessibilityGranted {
                        Button("Request") {
                            permissionsManager.requestAccessibilityPermission()
                            refreshPermissions()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }

                HStack {
                    Label("Screen Recording", systemImage: "camera.viewfinder")
                    Spacer()
                    permissionBadge(granted: screenRecordingGranted)
                    if !screenRecordingGranted {
                        Button("Request") {
                            permissionsManager.requestScreenRecordingPermission()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                refreshPermissions()
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }

            // MARK: Shortcuts
            Section("Shortcuts") {
                HStack {
                    Text("Translate Selection")
                    Spacer()
                    Text("⌥D").foregroundColor(.secondary)
                }
                HStack {
                    Text("OCR + Translate")
                    Spacer()
                    Text("⌥S").foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 480)
        .onAppear {
            refreshPermissions()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshPermissions()
        }
    }

    // MARK: - Reusable API key row

    private func apiKeyRow(
        label: String,
        placeholder: String,
        input: Binding<String>,
        saved: Binding<Bool>,
        service: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.subheadline)
            HStack {
                SecureField(placeholder, text: input)
                    .textFieldStyle(.roundedBorder)
                Button("Save") {
                    KeychainHelper.save(input.wrappedValue, service: service)
                    input.wrappedValue = ""
                    saved.wrappedValue = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        saved.wrappedValue = false
                    }
                }
                if saved.wrappedValue {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            if let masked = maskedKey(service: service) {
                Text("Saved: \(masked)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Helpers

    private func permissionBadge(granted: Bool) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(granted ? Color.green : Color.red)
                .frame(width: 8, height: 8)
            Text(granted ? "Granted" : "Not Granted")
                .font(.caption)
                .foregroundColor(granted ? .green : .red)
        }
    }

    private func maskedKey(service: String) -> String? {
        guard let key = KeychainHelper.load(service: service), !key.isEmpty else { return nil }
        let visible = key.prefix(6)
        return "\(visible)…\(key.suffix(4))"
    }

    private func refreshPermissions() {
        accessibilityGranted = permissionsManager.checkAccessibilityPermission()
        Task {
            screenRecordingGranted = await permissionsManager.checkScreenRecordingPermissionAsync()
        }
    }
}

#Preview {
    SettingsView()
}
