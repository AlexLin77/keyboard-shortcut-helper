import AppKit
import ShortcutCore

/// Captures keys and clicks sent to the window while Try It is on, so they don't trigger anything.
final class TryItSession {
    private var monitor: Any?

    /// `onInput` receives nil when the user presses Esc to stop.
    init(tip: Tip, window: NSWindow, onInput: @escaping (UserInput?) -> Void) {
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown]) { [weak window] event in
            guard let window = window, event.window === window else { return event }
            let modifiers = Self.modifiers(of: event)

            if event.type == .keyDown {
                if event.isARepeat { return nil }
                let name = KeyName.name(keyCode: event.keyCode, characters: event.characters(byApplyingModifiers: []))
                if name == "escape", !tip.keys.contains("escape") {
                    onInput(nil)
                } else {
                    onInput(UserInput(modifiers: modifiers, action: .key(name)))
                }
                return nil
            }

            guard tip.check == .click || tip.check == .doubleClick,
                  let content = window.contentView,
                  content.frame.contains(event.locationInWindow),
                  !(content.hitTest(event.locationInWindow) is NSButton) else { return event }
            // The first half of a double-click isn't a wrong answer.
            if tip.check == .click || event.clickCount == 2 {
                onInput(UserInput(modifiers: modifiers, action: .click(count: event.clickCount)))
            }
            return nil
        }
    }

    deinit { stop() }

    func stop() {
        if let monitor = monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }

    private static func modifiers(of event: NSEvent) -> Set<Modifier> {
        let flags: [(NSEvent.ModifierFlags, Modifier)] = [
            (.command, .command), (.option, .option), (.shift, .shift), (.control, .control),
        ]
        return Set(flags.filter { event.modifierFlags.contains($0.0) }.map { $0.1 })
    }
}
