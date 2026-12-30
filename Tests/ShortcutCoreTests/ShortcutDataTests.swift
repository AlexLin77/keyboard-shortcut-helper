import Foundation
import ShortcutCore
import Testing

/// Checks the shortcuts that ship with the app.
@Suite struct ShortcutDataTests {
    private let tips: [Tip]

    init() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        tips = try TipLibrary.load(from: root.appendingPathComponent("Resources/shortcuts.json"))
    }

    @Test func idsAreUnique() {
        #expect(!tips.isEmpty)
        #expect(Set(tips.map(\.id)).count == tips.count)
    }

    @Test func everyTipIsComplete() {
        for tip in tips {
            #expect(!tip.app.isEmpty && !tip.title.isEmpty && !tip.detail.isEmpty && !tip.keys.isEmpty, "\(tip.id)")
        }
    }

    @Test func correctInputMatches() {
        for tip in tips where tip.check != .none {
            guard let input = correctInput(for: tip) else {
                Issue.record("\(tip.id) has no input that Try It can detect")
                continue
            }
            #expect(TryIt.outcome(of: input, modifiers: tip.modifiers, for: tip) == .matched, "\(tip.id)")
        }
    }

    @Test func wrongModifiersDoNotMatch() {
        for tip in tips {
            guard let input = correctInput(for: tip) else { continue }
            let modifiers = tip.modifiers.symmetricDifference([.control])
            #expect(TryIt.outcome(of: input, modifiers: modifiers, for: tip) != .matched, "\(tip.id)")
        }
    }

    /// What the keyboard sends for keys that don't type a character.
    private let namedKeyCodes: [String: UInt16] = [
        "return": 36, "tab": 48, "space": 49, "delete": 51, "escape": 53, "home": 115, "end": 119,
        "pageup": 116, "pagedown": 121, "left": 123, "right": 124, "down": 125, "up": 126,
    ]

    /// The input a user would produce by following the tip, or nil if Try It couldn't detect it.
    private func correctInput(for tip: Tip) -> TryIt.RawInput? {
        guard tip.mainKeys.count == 1, let key = tip.mainKeys.first else { return nil }
        switch tip.check {
        case .key:
            if let code = namedKeyCodes[key] { return .key(code: code, characters: nil) }
            return key.count == 1 ? .key(code: .max, characters: key) : nil
        case .click: return key == "click" ? .click(count: 1) : nil
        case .doubleClick: return key == "double-click" ? .click(count: 2) : nil
        case .none: return nil
        }
    }
}
