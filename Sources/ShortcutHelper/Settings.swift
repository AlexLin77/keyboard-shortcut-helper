import Foundation
import ShortcutCore

enum Settings {
    private static let defaults = UserDefaults.standard

    static var showEachDay: Bool {
        get { defaults.object(forKey: "showEachDay") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "showEachDay") }
    }

    static var lastRecord: DailyRecord? {
        get {
            guard let day = defaults.string(forKey: "lastDay"),
                  let tipID = defaults.string(forKey: "lastTipID") else { return nil }
            return DailyRecord(day: day, tipID: tipID, index: defaults.integer(forKey: "lastIndex"))
        }
        set {
            defaults.set(newValue?.day, forKey: "lastDay")
            defaults.set(newValue?.tipID, forKey: "lastTipID")
            defaults.set(newValue?.index, forKey: "lastIndex")
        }
    }
}
