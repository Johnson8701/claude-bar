import SwiftUI

struct MenuContentView: View {
    @ObservedObject var viewModel: UsageViewModel
    let showSettings: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            header
            if viewModel.isPreview {
                Label("Preview data — not connected to Claude", systemImage: "eye")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityLabel("Preview data. This is not your Claude usage.")
            }
            switch viewModel.state {
            case .loading: ProgressView("Updating usage…").frame(maxWidth: .infinity, minHeight: 180)
            case let .available(snapshot): UsageDashboard(snapshot: snapshot, now: viewModel.now, lastCheckedAt: viewModel.lastCheckedAt)
            case let .offline(snapshot): if let snapshot { UsageDashboard(snapshot: snapshot, now: viewModel.now, lastCheckedAt: viewModel.lastCheckedAt) } else { unavailable("You appear to be offline.") }
            case let .unavailable(message): unavailable(message)
            }
            Divider()
            HStack { Button { Task { await viewModel.refresh() } } label: {
                    Label(viewModel.isRefreshing ? "Refreshing…" : "Refresh", systemImage: "arrow.clockwise")
                }.disabled(viewModel.isRefreshing).keyboardShortcut("r")
                Spacer(); Button(action: showSettings) { Label("Settings…", systemImage: "gearshape") }.keyboardShortcut(",")
                Button("Quit") { NSApplication.shared.terminate(nil) }.keyboardShortcut("q") }
        }.padding(18).frame(width: 350).background(.thinMaterial)
    }
    private var header: some View { HStack { Image(systemName: "chart.bar.fill").foregroundStyle(.tint).font(.title2); VStack(alignment: .leading) { Text("Claude Bar").font(.headline); Text(viewModel.isPreview ? "Preview mode" : "Usage limits").font(.caption).foregroundStyle(.secondary) }; Spacer() } }
    private func unavailable(_ message: String) -> some View { ContentUnavailableView("Usage unavailable", systemImage: "chart.bar.xaxis", description: Text(message + "\n\nClaude Bar is ready when an approved usage provider is available.")) .frame(minHeight: 180) }
}

struct UsageDashboard: View {
    let snapshot: UsageSnapshot; let now: Date; let lastCheckedAt: Date?
    var body: some View { VStack(spacing: 14) { UsageCard(limit: snapshot.currentSession, now: now, emphasis: true); if let weekly = snapshot.weeklyUsage { UsageCard(limit: weekly, now: now) }; if !snapshot.modelUsage.isEmpty { VStack(alignment: .leading, spacing: 8) { Text("By product").font(.subheadline.weight(.semibold)); ForEach(snapshot.modelUsage) { UsageRow(limit: $0, now: now) } }.padding(.top, 2) }; VStack(alignment: .leading, spacing: 2) { Text(lastCheckedAt.map { "Last checked \($0.formatted(.relative(presentation: .named)))" } ?? "Checking usage…"); if snapshot.updatedAt < (lastCheckedAt ?? .now) { Text("Source updated \(snapshot.updatedAt.formatted(.relative(presentation: .named)))") } }.font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading) } }
}
