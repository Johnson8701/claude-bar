import Foundation

@MainActor
final class UsageViewModel: ObservableObject {
    @Published private(set) var state: UsageState = .loading
    @Published private(set) var now = Date()
    @Published private(set) var isRefreshing = false
    @Published private(set) var lastCheckedAt: Date?
    let isPreview: Bool
    let settings: SettingsStore
    private let service: ClaudeUsageService
    private let notifier: NotificationManager
    private var refreshTask: Task<Void, Never>?
    private var lastReady = false
    private var sentNotificationIDs = Set<String>()

    init(provider: any UsageProviding, settings: SettingsStore, notifier: NotificationManager) {
        self.service = ClaudeUsageService(provider: provider); self.settings = settings; self.notifier = notifier
        self.isPreview = provider is PreviewUsageProvider
        start()
    }
    deinit { refreshTask?.cancel() }
    func start() { refreshTask?.cancel(); refreshTask = Task { [weak self] in
        guard let self else { return }; await self.refresh()
        while !Task.isCancelled { try? await Task.sleep(for: .seconds(1)); self.now = .now
            if Int(self.now.timeIntervalSince1970) % Int(self.settings.refreshInterval) == 0 { await self.refresh() }
            await self.handleResetIfNeeded()
        }
    }}
    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        defer { lastCheckedAt = .now }
        do { state = .available(try await service.fetchUsage()) }
        catch let error as UsageProviderError { state = .unavailable(error.localizedDescription) }
        catch { state = .unavailable("Couldn’t refresh usage. Try again shortly.") }
    }
    func requestNotificationPermission() { Task { _ = await notifier.requestPermission() } }
    private func handleResetIfNeeded() async {
        guard case let .available(snapshot) = state else { return }
        let limit = snapshot.currentSession
        let ready = limit.isReady
        if ready && !lastReady && settings.notifyOnReset { await notifier.send(title: "Claude usage is ready", body: "Your current session has reset.", id: "usage-reset") }
        if settings.notifyBeforeReset, let reset = limit.resetsAt, reset.timeIntervalSince(now) > 0, reset.timeIntervalSince(now) <= 300 {
            await notifyOnce(id: "before-reset-\(Int(reset.timeIntervalSince1970))", title: "Claude usage resets soon", body: "Your current session resets in \(UsageFormat.countdown(to: reset, now: now)).")
        }
        if limit.usedFraction >= settings.threshold {
            await notifyOnce(id: "threshold-\(Int(resetDate(for: limit)))", title: "Claude usage warning", body: "Your current session is \(limit.usedPercent)% used.")
        }
        lastReady = ready
    }
    private func resetDate(for limit: UsageLimit) -> TimeInterval { limit.resetsAt?.timeIntervalSince1970 ?? 0 }
    private func notifyOnce(id: String, title: String, body: String) async {
        guard sentNotificationIDs.insert(id).inserted else { return }
        await notifier.send(title: title, body: body, id: id)
    }
}
