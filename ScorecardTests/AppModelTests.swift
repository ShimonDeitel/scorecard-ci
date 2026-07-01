import XCTest
@testable import Scorecard

@MainActor
final class AppModelTests: XCTestCase {
    func testAddOrUpdateToday() {
        let model = AppModel()
        model.addOrUpdateToday(score: 8, note: "Good day")
        XCTAssertEqual(model.todayEntry?.score, 8)
        XCTAssertEqual(model.todayEntry?.note, "Good day")
    }

    func testMonthlyAverage() {
        let model = AppModel()
        model.addOrUpdateToday(score: 6, note: nil)
        XCTAssertNotNil(model.monthlyAverage)
    }
}
