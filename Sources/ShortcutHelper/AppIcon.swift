import AppKit

/// The logos shown beside a tip's app name. App icons come from the user's Mac, so none are bundled.
enum AppIcon {
    private enum Source {
        /// `fallback` is the symbol used when the app isn't installed.
        case app(bundleID: String, fallback: String)
        case symbol(String)
    }

    private static let safari = Source.app(bundleID: "com.apple.Safari", fallback: "safari")
    private static let chrome = Source.app(bundleID: "com.google.Chrome", fallback: "globe")

    private static let sources: [String: [Source]] = [
        "Finder": [.app(bundleID: "com.apple.finder", fallback: "folder")],
        "Safari": [safari],
        "Chrome": [chrome],
        "Safari and Chrome": [safari, chrome],
        "Screenshots": [.app(bundleID: "com.apple.screenshot.launcher", fallback: "camera.viewfinder")],
        "macOS": [.symbol("applelogo")],
        "Trackpad": [.symbol("hand.tap")],
        "Text editing": [.symbol("character.cursor.ibeam")],
        "Most apps": [.symbol("square.grid.2x2")],
    ]

    static func images(for app: String) -> [NSImage] {
        (sources[app] ?? [.symbol("app")]).compactMap(image)
    }

    static func view(for image: NSImage) -> NSImageView {
        let view = NSImageView(image: image)
        view.imageScaling = .scaleProportionallyUpOrDown
        view.contentTintColor = .secondaryLabelColor
        // The app's name is beside the logo, so VoiceOver doesn't need to read it twice.
        view.setAccessibilityElement(false)
        NSLayoutConstraint.activate([
            view.widthAnchor.constraint(equalToConstant: 22),
            view.heightAnchor.constraint(equalToConstant: 22),
        ])
        return view
    }

    private static func image(for source: Source) -> NSImage? {
        switch source {
        case let .app(bundleID, fallback):
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                return NSWorkspace.shared.icon(forFile: url.path)
            }
            return image(for: .symbol(fallback))
        case let .symbol(name):
            return NSImage(systemSymbolName: name, accessibilityDescription: nil)
        }
    }
}
