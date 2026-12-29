import Foundation

/// The last tip shown automatically, and the day it was shown.
public struct DailyRecord: Codable, Equatable, Sendable {
    public let day: String
    public let tipID: String
    /// Keeps our place in the list if the tip is later removed from it.
    public let index: Int

    public init(day: String, tipID: String, index: Int) {
        self.day = day
        self.tipID = tipID
        self.index = index
    }
}

public enum DailyTip {
    /// The local calendar day, e.g. `2026-12-28`.
    public static func day(for date: Date, timeZone: TimeZone = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    /// Today's record: unchanged if already set today, otherwise the next tip in the list.
    /// `tips` must not be empty.
    public static func record(for day: String, after last: DailyRecord?, in tips: [Tip]) -> DailyRecord {
        let index: Int
        if let last = last {
            let position = tips.firstIndex { $0.id == last.tipID }
            if last.day == day, position != nil { return last }
            // A removed tip's old index now holds the tip that followed it.
            index = (position.map { $0 + 1 } ?? max(last.index, 0)) % tips.count
        } else {
            index = 0
        }
        return DailyRecord(day: day, tipID: tips[index].id, index: index)
    }
}
