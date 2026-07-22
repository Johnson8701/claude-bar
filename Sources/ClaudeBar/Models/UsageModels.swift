import Foundation
import SwiftUI

struct UsageSnapshot: Codable, Sendable, Equatable {
    var currentSession: UsageLimit
    var weeklyUsage: UsageLimit?
    var modelUsage: [UsageLimit]
    var updatedAt: Date
}

struct UsageLimit: Codable, Identifiable, Sendable, Equatable {
    var id: String { name }
    let name: String
    /// 0...1, where 1 means the limit has been consumed.
    let usedFraction: Double
    let resetsAt: Date?
    var usedPercent: Int { Int((usedFraction * 100).rounded()) }
    var remainingPercent: Int { max(0, 100 - usedPercent) }
    var isReady: Bool { resetsAt.map { $0 <= .now } ?? false }
}

enum UsageState: Equatable {
    case loading
    case available(UsageSnapshot)
    case unavailable(String)
    case offline(UsageSnapshot?)
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var colorScheme: ColorScheme? { self == .system ? nil : self == .light ? .light : .dark }
}
