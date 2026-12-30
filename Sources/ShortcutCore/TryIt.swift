/// Decides what a key press or click means while Try It is on.
public enum TryIt {
    public enum RawInput: Equatable, Sendable {
        /// `characters` must be what the key types with no modifiers held.
        case key(code: UInt16, characters: String?)
        case click(count: Int)
    }

    public enum Outcome: Equatable, Sendable {
        case matched
        case wrong(UserInput)
        /// Esc was pressed to leave Try It.
        case stopped
        /// The first half of a double-click, which isn't a wrong answer.
        case waiting
        /// Not an attempt, so the window should handle it as usual.
        case unrelated
    }

    public static func outcome(of input: RawInput, modifiers: Set<Modifier>, for tip: Tip) -> Outcome {
        let action: UserInput.Action
        switch input {
        case let .key(code, characters):
            let name = KeyName.name(keyCode: code, characters: characters)
            if name == "escape", !tip.keys.contains("escape") { return .stopped }
            action = .key(name)
        case let .click(count):
            guard tip.check == .click || tip.check == .doubleClick else { return .unrelated }
            if tip.check == .doubleClick, count == 1 { return .waiting }
            action = .click(count: count)
        }
        let attempt = UserInput(modifiers: modifiers, action: action)
        return tip.matches(attempt) ? .matched : .wrong(attempt)
    }
}
