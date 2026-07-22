import SwiftUI

struct MenuBarLabel: View {
    let state: UsageState; let now: Date; let isPreview: Bool
    var body: some View {
        Group {
            if isPreview { Text("Demo") }
            else if case let .available(snapshot) = state { Text(UsageFormat.countdown(to: snapshot.currentSession.resetsAt, now: now)) }
            else { Image(systemName: "chart.bar") }
        }
        .accessibilityLabel(isPreview ? "Claude Bar preview data" : "Claude Bar usage status")
    }
}

struct UsageCard: View {
    let limit: UsageLimit; let now: Date; var emphasis = false
    var body: some View { VStack(alignment: .leading, spacing: 9) { HStack(alignment: .firstTextBaseline) { Text(limit.name).font(emphasis ? .headline : .subheadline.weight(.semibold)); Spacer(); Text(limit.isReady ? "Ready" : "\(limit.remainingPercent)% left").font(.subheadline.monospacedDigit()).foregroundStyle(limit.isReady ? .green : .primary) }; ProgressView(value: min(max(limit.usedFraction, 0), 1)).tint(limit.usedFraction >= 0.9 ? .red : limit.usedFraction >= 0.75 ? .orange : .accentColor).accessibilityLabel("\(limit.name), \(limit.usedPercent) percent used"); HStack { Label("\(limit.usedPercent)% used", systemImage: "chart.pie"); Spacer(); Label(UsageFormat.countdown(to: limit.resetsAt, now: now), systemImage: "clock") }.font(.caption).foregroundStyle(.secondary); if emphasis { Text("Resets \(UsageFormat.resetTime(limit.resetsAt))").font(.caption2).foregroundStyle(.secondary) } }.padding(13).background(emphasis ? Color.primary.opacity(0.06) : Color.clear, in: RoundedRectangle(cornerRadius: 13, style: .continuous)) }
}

struct UsageRow: View { let limit: UsageLimit; let now: Date; var body: some View { VStack(alignment: .leading, spacing: 5) { HStack { Text(limit.name); Spacer(); Text("\(limit.usedPercent)%").monospacedDigit().foregroundStyle(.secondary) }; ProgressView(value: limit.usedFraction).controlSize(.small); Text(UsageFormat.countdown(to: limit.resetsAt, now: now)).font(.caption2).foregroundStyle(.secondary) } } }
