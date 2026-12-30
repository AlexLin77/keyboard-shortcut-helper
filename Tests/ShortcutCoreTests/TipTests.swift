import ShortcutCore
import Testing

@Suite struct TipTests {
    private let tip = makeTip("hidden", keys: ["command", "shift", "."])

    @Test func exactShortcutMatches() {
        #expect(tip.matches(UserInput(modifiers: [.shift, .command], action: .key("."))))
    }

    @Test(arguments: [[Modifier.command], [.command, .shift, .option], []])
    func wrongModifiersDoNotMatch(modifiers: [Modifier]) {
        #expect(!tip.matches(UserInput(modifiers: Set(modifiers), action: .key("."))))
    }

    @Test func wrongKeyDoesNotMatch() {
        #expect(!tip.matches(UserInput(modifiers: [.command, .shift], action: .key(","))))
    }

    @Test func doubleClickIsNotAClick() {
        let click = makeTip("click", keys: ["option", "click"], check: .click)
        #expect(click.matches(UserInput(modifiers: [.option], action: .click(count: 1))))
        #expect(!click.matches(UserInput(modifiers: [.option], action: .click(count: 2))))
    }

    @Test func specialKeysUseTheirKeyCode() {
        #expect(KeyName.name(keyCode: 123, characters: "\u{F702}") == "left")
    }

    @Test func lettersAreLowercased() {
        #expect(KeyName.name(keyCode: 13, characters: "W") == "w")
    }
}
