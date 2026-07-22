import Foundation

/// Provider façade retained as the single UI-facing service boundary.
actor ClaudeUsageService: UsageProviding {
    private let provider: any UsageProviding
    init(provider: any UsageProviding) { self.provider = provider }
    func fetchUsage() async throws -> UsageSnapshot { try await provider.fetchUsage() }
}

struct LocalUsageSnapshotProvider: UsageProviding {
    private let fileURL: URL
    init(fileURL: URL = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/ClaudeBar/usage.json")) {
        self.fileURL = fileURL
    }
    func fetchUsage() async throws -> UsageSnapshot {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { throw UsageProviderError.noSupportedSource }
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder.claudeBar.decode(UsageSnapshot.self, from: data)
        } catch is DecodingError { throw UsageProviderError.corruptSnapshot }
        catch { throw UsageProviderError.unavailable }
    }
}

struct PreviewUsageProvider: UsageProviding {
    func fetchUsage() async throws -> UsageSnapshot {
        let now = Date()
        return UsageSnapshot(
            currentSession: UsageLimit(name: "Current session", usedFraction: 0.47, resetsAt: now.addingTimeInterval(8_280)),
            weeklyUsage: UsageLimit(name: "Weekly · all models", usedFraction: 0.31, resetsAt: now.addingTimeInterval(234_000)),
            modelUsage: [
                UsageLimit(name: "Claude Code", usedFraction: 0.47, resetsAt: now.addingTimeInterval(8_280)),
                UsageLimit(name: "All models", usedFraction: 0.31, resetsAt: now.addingTimeInterval(234_000))
            ],
            updatedAt: now)
    }
}

extension JSONDecoder {
    static var claudeBar: JSONDecoder { let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601; return decoder }
}
