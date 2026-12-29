import Foundation

/// Opens the app at login. A LaunchAgent is used because `SMAppService` needs macOS 13.
enum LoginItem {
    static let launchArgument = "--login"

    private static let label = Bundle.main.bundleIdentifier ?? "com.alexlin77.shortcut-of-the-day"

    private static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(label).plist")
    }

    /// False on a disk image, or when macOS runs a downloaded app from a temporary read-only copy.
    static var appHasPermanentLocation: Bool {
        let url = Bundle.main.bundleURL
        if url.path.contains("/AppTranslocation/") { return false }
        let values = try? url.resourceValues(forKeys: [.volumeIsReadOnlyKey])
        return values?.volumeIsReadOnly != true
    }

    /// Takes effect at the next login.
    static func setEnabled(_ enabled: Bool) throws {
        let files = FileManager.default
        guard enabled else {
            if files.fileExists(atPath: plistURL.path) { try files.removeItem(at: plistURL) }
            return
        }
        let plist: [String: Any] = [
            "Label": label,
            "ProgramArguments": ["/usr/bin/open", "-g", Bundle.main.bundlePath, "--args", launchArgument],
            "RunAtLoad": true,
            "AssociatedBundleIdentifiers": label,
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        if (try? Data(contentsOf: plistURL)) == data { return }
        try files.createDirectory(at: plistURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: plistURL, options: .atomic)
    }
}
