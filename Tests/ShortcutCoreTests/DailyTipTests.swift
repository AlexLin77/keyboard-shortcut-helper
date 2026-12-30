import Foundation
import ShortcutCore
import Testing

@Suite struct DailyTipTests {
    private let tips = [makeTip("a"), makeTip("b"), makeTip("c")]

    private func record(on day: String, after tipID: String, index: Int) -> DailyRecord {
        DailyTip.record(for: day, after: DailyRecord(day: "2026-01-01", tipID: tipID, index: index), in: tips)
    }

    @Test func firstRunStartsAtTheBeginning() {
        #expect(DailyTip.record(for: "2026-01-01", after: nil, in: tips).tipID == "a")
    }

    @Test func sameDayKeepsTheTip() {
        #expect(record(on: "2026-01-01", after: "b", index: 1).tipID == "b")
    }

    @Test(arguments: ["2026-01-02", "2026-01-09"])
    func laterDayAdvancesByOneTip(day: String) {
        #expect(record(on: day, after: "a", index: 0) == DailyRecord(day: day, tipID: "b", index: 1))
    }

    @Test func wrapsAtTheEnd() {
        #expect(record(on: "2026-01-02", after: "c", index: 2).tipID == "a")
    }

    @Test func removedTipContinuesFromItsPlace() {
        #expect(record(on: "2026-01-02", after: "gone", index: 1).tipID == "b")
    }

    @Test func removedLastTipWraps() {
        #expect(record(on: "2026-01-02", after: "gone", index: 3).tipID == "a")
    }

    @Test(arguments: [("UTC", "2026-01-01"), ("America/New_York", "2025-12-31")])
    func dayUsesLocalTime(zone: String, expected: String) throws {
        let halfPastMidnightUTC = Date(timeIntervalSince1970: 1_767_227_400)
        let timeZone = try #require(TimeZone(identifier: zone))
        #expect(DailyTip.day(for: halfPastMidnightUTC, timeZone: timeZone) == expected)
    }
}
