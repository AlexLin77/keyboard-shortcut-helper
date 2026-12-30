import AppKit
import ShortcutCore

enum KeyLabel {
    private static let names = [
        "command": "⌘ Command", "option": "⌥ Option", "shift": "⇧ Shift", "control": "⌃ Control",
        "left": "←", "right": "→", "up": "↑", "down": "↓", "space": "Space", "return": "Return ↩",
        "delete": "Delete ⌫", "escape": "Esc", "tab": "Tab ⇥", "pageup": "Page Up", "pagedown": "Page Down",
        "forwarddelete": "Forward Delete",
    ]

    static func text(for key: String) -> String {
        names[key] ?? key.prefix(1).uppercased() + key.dropFirst()
    }

    static func text(for input: UserInput) -> String {
        var parts = Modifier.allCases.filter(input.modifiers.contains).map { text(for: $0.rawValue) }
        switch input.action {
        case let .key(name): parts.append(text(for: name))
        case let .click(count): parts.append(count == 2 ? "Double-click" : "Click")
        }
        return parts.joined(separator: " + ")
    }
}

final class KeycapView: NSView {
    private let label: NSTextField

    init(key: String) {
        label = NSTextField(labelWithString: KeyLabel.text(for: key))
        super.init(frame: .zero)
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            widthAnchor.constraint(equalTo: label.widthAnchor, constant: 22),
            widthAnchor.constraint(greaterThanOrEqualToConstant: 36),
            heightAnchor.constraint(equalToConstant: 36),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    // Drawn rather than layer-backed so the colors follow light and dark mode.
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 7, yRadius: 7)
        NSColor.controlBackgroundColor.setFill()
        path.fill()
        NSColor.tertiaryLabelColor.setStroke()
        path.stroke()
    }
}
