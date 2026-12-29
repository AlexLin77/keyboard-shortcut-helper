import Foundation

public enum Modifier: String, CaseIterable, Sendable {
    case control, option, shift, command
}

/// What Try It listens for. `none` means macOS handles the input before an app can see it.
public enum Check: String, Codable, Sendable {
    case key, click, doubleClick, none
}

public struct Tip: Codable, Equatable, Sendable {
    public let id: String
    public let app: String
    /// Modifier names plus one key or gesture, e.g. `["command", "shift", "."]`.
    public let keys: [String]
    public let title: String
    public let detail: String
    public let check: Check

    public init(id: String, app: String, keys: [String], title: String, detail: String, check: Check) {
        self.id = id
        self.app = app
        self.keys = keys
        self.title = title
        self.detail = detail
        self.check = check
    }

    public var modifiers: Set<Modifier> {
        Set(keys.compactMap(Modifier.init(rawValue:)))
    }

    /// The keys that are not modifiers.
    public var mainKeys: [String] {
        keys.filter { Modifier(rawValue: $0) == nil }
    }

    public func matches(_ input: UserInput) -> Bool {
        guard input.modifiers == modifiers else { return false }
        switch (check, input.action) {
        case let (.key, .key(name)): return mainKeys == [name]
        case (.click, .click(count: 1)), (.doubleClick, .click(count: 2)): return true
        default: return false
        }
    }
}

public struct UserInput: Equatable, Sendable {
    public enum Action: Equatable, Sendable {
        case key(String)
        case click(count: Int)
    }

    public let modifiers: Set<Modifier>
    public let action: Action

    public init(modifiers: Set<Modifier>, action: Action) {
        self.modifiers = modifiers
        self.action = action
    }
}

public enum KeyName {
    private static let special: [UInt16: String] = [
        36: "return", 48: "tab", 49: "space", 51: "delete", 53: "escape", 76: "return",
        115: "home", 116: "pageup", 117: "forwarddelete", 119: "end", 121: "pagedown",
        123: "left", 124: "right", 125: "down", 126: "up",
    ]

    /// `characters` must be what the key types with no modifiers held.
    public static func name(keyCode: UInt16, characters: String?) -> String {
        special[keyCode] ?? (characters ?? "").lowercased()
    }
}

public enum TipLibrary {
    public static func load(from url: URL) throws -> [Tip] {
        try JSONDecoder().decode([Tip].self, from: Data(contentsOf: url))
    }
}
