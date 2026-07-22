import Foundation

protocol UsageProviding: Sendable {
    func fetchUsage() async throws -> UsageSnapshot
}

enum UsageProviderError: LocalizedError, Equatable {
    case noSupportedSource
    case corruptSnapshot
    case unavailable
    var errorDescription: String? {
        switch self {
        case .noSupportedSource: "No supported Claude usage source is available."
        case .corruptSnapshot: "The local usage snapshot could not be read."
        case .unavailable: "Usage is temporarily unavailable."
        }
    }
}
