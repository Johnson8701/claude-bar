#if canImport(XCTest)
import XCTest
@testable import ClaudeBar

final class ClaudeBarTests: XCTestCase {
    func testCountdownFormatsRemainingTime() {
        let now = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(UsageFormat.countdown(to: now.addingTimeInterval(7_260), now: now), "2h 01m")
        XCTAssertEqual(UsageFormat.countdown(to: now.addingTimeInterval(-1), now: now), "Ready")
    }

    func testPercentageIsBounded() {
        let limit = UsageLimit(name: "Test", usedFraction: 0.82, resetsAt: nil)
        XCTAssertEqual(limit.usedPercent, 82)
        XCTAssertEqual(limit.remainingPercent, 18)
    }
}
#endif
