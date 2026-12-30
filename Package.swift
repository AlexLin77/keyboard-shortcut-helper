// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ShortcutHelper",
    platforms: [.macOS(.v12)],
    targets: [
        .target(name: "ShortcutCore"),
        .executableTarget(name: "ShortcutHelper", dependencies: ["ShortcutCore"]),
        .testTarget(name: "ShortcutCoreTests", dependencies: ["ShortcutCore"]),
    ]
)
