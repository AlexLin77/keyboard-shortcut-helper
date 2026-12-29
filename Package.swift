// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ShortcutHelper",
    platforms: [.macOS(.v12)],
    targets: [
        .target(name: "ShortcutCore"),
        .executableTarget(name: "ShortcutHelper", dependencies: ["ShortcutCore"]),
        // A plain executable, because the Command Line Tools have no usable test framework.
        .executableTarget(name: "ShortcutCoreTests", dependencies: ["ShortcutCore"], path: "Tests/ShortcutCoreTests"),
    ]
)
