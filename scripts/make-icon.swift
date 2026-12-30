// Draws the app icon. Run from the repository root: swift scripts/make-icon.swift
import AppKit

let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }

func png(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(pixels) / 1024
    let transform = NSAffineTransform()
    transform.scale(by: scale)
    transform.concat()

    NSColor(red: 0.13, green: 0.36, blue: 0.62, alpha: 1).setFill()
    NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185).fill()
    NSColor(white: 0.78, alpha: 1).setFill()
    NSBezierPath(roundedRect: NSRect(x: 252, y: 226, width: 520, height: 540), xRadius: 100, yRadius: 100).fill()
    NSColor.white.setFill()
    NSBezierPath(roundedRect: NSRect(x: 252, y: 272, width: 520, height: 520), xRadius: 100, yRadius: 100).fill()

    let symbol = NSAttributedString(string: "⌘", attributes: [
        .font: NSFont.systemFont(ofSize: 340, weight: .medium),
        .foregroundColor: NSColor(white: 0.15, alpha: 1),
    ])
    let size = symbol.size()
    symbol.draw(at: NSPoint(x: 512 - size.width / 2, y: 532 - size.height / 2))
    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}

for points in [16, 32, 128, 256, 512] {
    try png(pixels: points).write(to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try png(pixels: points * 2).write(to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
precondition(iconutil.terminationStatus == 0, "iconutil failed")
