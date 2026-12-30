import ShortcutCore
import Testing

@Suite struct TryItTests {
    private let keyTip = makeTip("key", keys: ["command", "shift", "."])
    private let doubleClickTip = makeTip("double", keys: ["option", "double-click"], check: .doubleClick)
    private let escape = TryIt.RawInput.key(code: 53, characters: "\u{1B}")

    @Test("Esc to stop") func escapeStops() {
        #expect(TryIt.outcome(of: escape, modifiers: [], for: keyTip) == .stopped)
    }

    @Test func escapeCountsWhenItIsPartOfTheShortcut() {
        let tip = makeTip("escape", keys: ["command", "escape"])
        #expect(TryIt.outcome(of: escape, modifiers: [.command], for: tip) == .matched)
    }

    @Test func wrongKeyIsReportedBack() {
        let outcome = TryIt.outcome(of: .key(code: 40, characters: "k"), modifiers: [.command], for: keyTip)
        #expect(outcome == .wrong(UserInput(modifiers: [.command], action: .key("k"))))
    }

    @Test func keyTipsIgnoreClicks() {
        #expect(TryIt.outcome(of: .click(count: 1), modifiers: [], for: keyTip) == .unrelated)
    }

    @Test func halfADoubleClickIsNotWrong() {
        #expect(TryIt.outcome(of: .click(count: 1), modifiers: [.option], for: doubleClickTip) == .waiting)
    }

    @Test func doubleClickMatches() {
        #expect(TryIt.outcome(of: .click(count: 2), modifiers: [.option], for: doubleClickTip) == .matched)
    }
}
