import AppKit
import ShortcutCore

/// Captures keys and clicks sent to the window while Try It is on, so they don't trigger anything.
final class TryItSession {
    private var monitor: Any?

    init(tip: Tip, window: NSWindow, onOutcome: @escaping (TryIt.Outcome) -> Void) {
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown]) { [weak window] event in
            guard let window = window, event.window === window else { return event }
            let input: TryIt.RawInput
            if event.type == .keyDown {
                if event.isARepeat { return nil }
                input = .key(code: event.keyCode, characters: event.characters(byApplyingModifiers: []))
            } else {
                // Leave the title bar and buttons working.
                guard let content = window.contentView,
                      content.frame.contains(event.locationInWindow),
                      !(content.hitTest(event.locationInWindow) is NSButton) else { return event }
                input = .click(count: event.clickCount)
            }

            let outcome = TryIt.outcome(of: input, modifiers: Self.modifiers(of: event), for: tip)
            if outcome == .unrelated { return event }
            onOutcome(outcome)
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
