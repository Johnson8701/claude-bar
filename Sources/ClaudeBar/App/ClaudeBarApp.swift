import SwiftUI

@main
struct ClaudeBarApp: App {
    @StateObject private var viewModel: UsageViewModel
    @StateObject private var settingsWindow = SettingsWindowManager()
    @AppStorage("theme") private var theme = AppTheme.system

    init() {
        let settings = SettingsStore()
        let provider: any UsageProviding = ProcessInfo.processInfo.arguments.contains("--preview")
            ? PreviewUsageProvider()
            : LocalUsageSnapshotProvider()
        _viewModel = StateObject(wrappedValue: UsageViewModel(
            provider: provider, settings: settings,
            notifier: NotificationManager()))
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(viewModel: viewModel) {
                settingsWindow.show(viewModel: viewModel)
            }
            .preferredColorScheme(theme.colorScheme)
        } label: {
            MenuBarLabel(state: viewModel.state, now: viewModel.now, isPreview: viewModel.isPreview)
        }
        .menuBarExtraStyle(.window)
    }
}
