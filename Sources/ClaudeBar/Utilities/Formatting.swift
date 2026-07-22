import Foundation

enum UsageFormat {
    static func countdown(to date: Date?, now: Date = .now) -> String {
        guard let date else { return "—" }
        let seconds = Int(date.timeIntervalSince(now))
        guard seconds > 0 else { return "Ready" }
        let hours = seconds / 3_600, minutes = seconds % 3_600 / 60, remainder = seconds % 60
        if hours > 0 { return "\(hours)h \(String(format: "%02dm", minutes))" }
        if minutes > 0 { return "\(minutes)m" }
        return "\(remainder)s"
    }
    static func resetTime(_ date: Date?) -> String { date?.formatted(date: .abbreviated, time: .shortened) ?? "Not available" }
}
