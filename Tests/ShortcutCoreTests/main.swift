import Foundation
import ShortcutCore

var checks = 0
var failures = 0

func expect(_ condition: Bool, _ message: String, line: Int = #line) {
    checks += 1
    if !condition {
        failures += 1
        print("FAILED line \(line): \(message)")
    }
}

func tip(_ id: String, _ keys: [String] = ["command", "k"], _ check: Check = .key) -> Tip {
    Tip(id: id, app: "Test", keys: keys, title: id, detail: id, check: check)
}

// MARK: Daily selection

let tips = [tip("a"), tip("b"), tip("c")]

func next(_ day: String, after tipID: String, index: Int) -> DailyRecord {
    DailyTip.record(for: day, after: DailyRecord(day: "2026-01-01", tipID: tipID, index: index), in: tips)
}

expect(DailyTip.record(for: "2026-01-01", after: nil, in: tips).tipID == "a", "first run starts at the beginning")
expect(next("2026-01-01", after: "b", index: 1).tipID == "b", "same day keeps the tip")
expect(next("2026-01-02", after: "a", index: 0) == DailyRecord(day: "2026-01-02", tipID: "b", index: 1),
       "next day advances by one")
expect(next("2026-01-09", after: "a", index: 0).tipID == "b", "days away skip nothing")
expect(next("2026-01-02", after: "c", index: 2).tipID == "a", "wraps at the end")
expect(next("2026-01-02", after: "gone", index: 1).tipID == "b", "removed tip continues from its place")
expect(next("2026-01-02", after: "gone", index: 3).tipID == "a", "removed last tip wraps")

let halfPastMidnightUTC = Date(timeIntervalSince1970: 1_767_227_400)
expect(DailyTip.day(for: halfPastMidnightUTC, timeZone: TimeZone(identifier: "UTC")!) == "2026-01-01", "UTC day")
expect(DailyTip.day(for: halfPastMidnightUTC, timeZone: TimeZone(identifier: "America/New_York")!) == "2025-12-31",
       "day uses local time")

// MARK: Matching

let hidden = tip("hidden", ["command", "shift", "."])
expect(hidden.matches(UserInput(modifiers: [.shift, .command], action: .key("."))), "exact shortcut matches")
expect(!hidden.matches(UserInput(modifiers: [.command], action: .key("."))), "missing modifier")
expect(!hidden.matches(UserInput(modifiers: [.command, .shift, .option], action: .key("."))), "extra modifier")
expect(!hidden.matches(UserInput(modifiers: [.command, .shift], action: .key(","))), "wrong key")

let click = tip("click", ["option", "click"], .click)
expect(click.matches(UserInput(modifiers: [.option], action: .click(count: 1))), "click matches")
expect(!click.matches(UserInput(modifiers: [.option], action: .click(count: 2))), "double-click is not a click")
expect(!click.matches(UserInput(modifiers: [], action: .click(count: 1))), "click without modifier")

expect(KeyName.name(keyCode: 123, characters: "\u{F702}") == "left", "special keys use their key code")
expect(KeyName.name(keyCode: 13, characters: "W") == "w", "letters are lowercased")

// MARK: Tip data

let dataURL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Resources/shortcuts.json")
let namedKeys: Set<String> = [
    "return", "tab", "space", "delete", "escape", "home", "end", "pageup", "pagedown",
    "left", "right", "up", "down",
]

do {
    let library = try TipLibrary.load(from: dataURL)
    expect(!library.isEmpty, "the list has tips")
    expect(Set(library.map(\.id)).count == library.count, "tip IDs are unique")
    for tip in library {
        expect(!tip.app.isEmpty && !tip.title.isEmpty && !tip.detail.isEmpty && !tip.keys.isEmpty,
               "\(tip.id) is complete")
        switch tip.check {
        case .key:
            let key = tip.mainKeys.first ?? ""
            expect(tip.mainKeys.count == 1 && (key.count == 1 || namedKeys.contains(key)) && key == key.lowercased(),
                   "\(tip.id) has one key Try It can detect")
        case .click: expect(tip.mainKeys == ["click"], "\(tip.id) is a click")
        case .doubleClick: expect(tip.mainKeys == ["double-click"], "\(tip.id) is a double-click")
        case .none: break
        }
    }
    print("Checked \(library.count) tips")
} catch {
    expect(false, "shortcuts.json loads: \(error)")
}

print(failures == 0 ? "All \(checks) checks passed" : "\(failures) of \(checks) checks failed")
exit(failures == 0 ? 0 : 1)
