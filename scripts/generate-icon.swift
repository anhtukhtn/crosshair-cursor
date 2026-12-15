// Draws the app icon and writes Resources/AppIcon.icns.
// Usage: swift scripts/generate-icon.swift
import AppKit

/// Design values on a 1024 x 1024 canvas with a bottom-left origin.
enum Design {
    static let canvas: CGFloat = 1024
    static let plate = CGRect(x: 100, y: 100, width: 824, height: 824)
    static let plateRadius: CGFloat = 185
    static let plateTop = NSColor(srgbRed: 0.23, green: 0.25, blue: 0.31, alpha: 1)
    static let plateBottom = NSColor(srgbRed: 0.08, green: 0.09, blue: 0.12, alpha: 1)

    static let lineColor = NSColor(srgbRed: 1, green: 0.23, blue: 0.19, alpha: 1)
    static let lineWidth: CGFloat = 32

    /// The lines cross here, and the arrow tip is here.
    static let origin = CGPoint(x: 430, y: 610)

    /// Arrow outline relative to the tip. The y axis points down.
    static let arrow: [CGPoint] = [
        CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 17), CGPoint(x: 4, y: 13.2), CGPoint(x: 6.6, y: 19.2),
        CGPoint(x: 9.2, y: 18.1), CGPoint(x: 6.7, y: 12.2), CGPoint(x: 12, y: 12),
    ]
    static let arrowScale: CGFloat = 21
}

func drawIcon() {
    let plate = NSBezierPath(roundedRect: Design.plate, xRadius: Design.plateRadius, yRadius: Design.plateRadius)
    NSGradient(starting: Design.plateBottom, ending: Design.plateTop)?.draw(in: plate, angle: 90)
    plate.addClip()

    let half = Design.lineWidth / 2
    Design.lineColor.setFill()
    CGRect(x: 0, y: Design.origin.y - half, width: Design.canvas, height: Design.lineWidth).fill()
    CGRect(x: Design.origin.x - half, y: 0, width: Design.lineWidth, height: Design.canvas).fill()

    let arrow = NSBezierPath()
    let points = Design.arrow.map {
        CGPoint(x: Design.origin.x + $0.x * Design.arrowScale, y: Design.origin.y - $0.y * Design.arrowScale)
    }
    arrow.move(to: points[0])
    points.dropFirst().forEach(arrow.line(to:))
    arrow.close()
    NSColor.white.setFill()
    arrow.fill()
}

func png(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!.retagging(with: .sRGB)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(pixels) / Design.canvas
    NSGraphicsContext.current?.cgContext.scaleBy(x: scale, y: scale)
    drawIcon()
    NSGraphicsContext.current?.flushGraphics()
    return bitmap.representation(using: .png, properties: [:])!
}

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let output = root.appending(path: "Resources/AppIcon.icns")
let iconset = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }

for points in [16, 32, 128, 256, 512] {
    try png(pixels: points).write(to: iconset.appending(path: "icon_\(points)x\(points).png"))
    try png(pixels: points * 2).write(to: iconset.appending(path: "icon_\(points)x\(points)@2x.png"))
}

let iconutil = try Process.run(
    URL(fileURLWithPath: "/usr/bin/iconutil"),
    arguments: ["--convert", "icns", "--output", output.path, iconset.path]
)
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { fatalError("iconutil failed with status \(iconutil.terminationStatus)") }
print("Wrote: \(output.path)")
