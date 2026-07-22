import Foundation
import ServiceManagement

@MainActor
final class SettingsStore: ObservableObject {
    @Published var refreshInterval: TimeInterval { didSet { defaults.set(refreshInterval, forKey: "refreshInterval") } }
    @Published var notifyOnReset: Bool { didSet { defaults.set(notifyOnReset, forKey: "notifyOnReset") } }
    @Published var notifyBeforeReset: Bool { didSet { defaults.set(notifyBeforeReset, forKey: "notifyBeforeReset") } }
    @Published var threshold: Double { didSet { defaults.set(threshold, forKey: "threshold") } }
    @Published var debugMode: Bool { didSet { defaults.set(debugMode, forKey: "debugMode") } }
    private let defaults = UserDefaults.standard
    init() {
        refreshInterval = max(30, defaults.object(forKey: "refreshInterval") as? Double ?? 60)
        notifyOnReset = defaults.object(forKey: "notifyOnReset") as? Bool ?? true
        notifyBeforeReset = defaults.object(forKey: "notifyBeforeReset") as? Bool ?? true
        threshold = defaults.object(forKey: "threshold") as? Double ?? 0.8
        debugMode = defaults.bool(forKey: "debugMode")
    }
    var launchesAtLogin: Bool { SMAppService.mainApp.status == .enabled }
    func setLaunchAtLogin(_ enabled: Bool) throws { enabled ? try SMAppService.mainApp.register() : try SMAppService.mainApp.unregister() }
}
