import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @ObservedObject var viewModel: UsageViewModel
    @ObservedObject private var settings: SettingsStore
    @AppStorage("theme") private var theme = AppTheme.system
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var launchError: String?

    init(viewModel: UsageViewModel) {
        self.viewModel = viewModel
        _settings = ObservedObject(wrappedValue: viewModel.settings)
    }

    var body: some View {
        Form {
            Section("General") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
                Picker("Refresh interval", selection: $settings.refreshInterval) {
                    Text("30 seconds").tag(30.0)
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                }
                Picker("Appearance", selection: $theme) {
                    ForEach(AppTheme.allCases) { Text($0.rawValue.capitalized).tag($0) }
                }
            }
            Section("Notifications") {
                Toggle("Notify when usage resets", isOn: $settings.notifyOnReset)
                    .onChange(of: settings.notifyOnReset) { viewModel.requestNotificationPermission() }
                Toggle("Notify five minutes before reset", isOn: $settings.notifyBeforeReset)
                HStack {
                    Text("Usage warning")
                    Slider(value: $settings.threshold, in: 0.5...1, step: 0.05)
                    Text("\(Int(settings.threshold * 100))%").monospacedDigit().frame(width: 38)
                }
            }
            Section("Advanced") {
                Toggle("Debug mode", isOn: $settings.debugMode)
                LabeledContent("Version", value: "1.0.0")
            }
            if let launchError { Text(launchError).font(.caption).foregroundStyle(.red) }
        }
        .formStyle(.grouped)
        .padding()
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do { try settings.setLaunchAtLogin(enabled); launchError = nil }
        catch { launchError = error.localizedDescription }
    }
}
