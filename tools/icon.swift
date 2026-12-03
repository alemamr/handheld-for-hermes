import AppKit

// Draws the app icon: a phone with Hermes's wing. Three pictures, for light, dark and tinted Home Screens.
// swift tools/icon.swift App/Assets.xcassets/AppIcon.appiconset
let n = 1024.0

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
}

// The same numbers as AppMark in the app.
func mark() -> CGPath {
    let p = CGMutablePath()
    p.addRoundedRect(in: CGRect(x: 520, y: 176, width: 316, height: 672), cornerWidth: 82, cornerHeight: 82)
    p.addRoundedRect(in: CGRect(x: 628, y: 220, width: 100, height: 32), cornerWidth: 16, cornerHeight: 16)
    for (y, l, rise) in [(292.0, 410.0, 135.0), (442.0, 322.0, 48.0), (592.0, 228.0, 22.0)] {
        let x = 488.0
        let h = 120.0
        p.move(to: CGPoint(x: x, y: y))
        p.addLine(to: CGPoint(x: x - l * 0.3, y: y))
        p.addCurve(
            to: CGPoint(x: x - l, y: y - rise), control1: CGPoint(x: x - l * 0.62, y: y),
            control2: CGPoint(x: x - l * 0.86, y: y - rise * 0.3))
        p.addCurve(
            to: CGPoint(x: x - l * 0.34, y: y + h), control1: CGPoint(x: x - l, y: y + h * 0.3 - rise * 0.15),
            control2: CGPoint(x: x - l * 0.8, y: y + h))
        p.addLine(to: CGPoint(x: x, y: y + h))
        p.closeSubpath()
    }
    var t = CGAffineTransform(translationX: 512, y: 512).rotated(by: .pi / 18).translatedBy(x: -512, y: -512)
    let turned = p.copy(using: &t)!
    let b = turned.boundingBoxOfPath
    let k = 690 / max(b.width, b.height)
    var fit = CGAffineTransform(translationX: 512, y: 512).scaledBy(x: k, y: k).translatedBy(x: -b.midX, y: -b.midY)
    return turned.copy(using: &fit)!
}

func draw(_ name: String, _ top: UInt32, _ bottom: UInt32, _ ink: UInt32) {
    let c = CGContext(
        data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let g = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(top), rgb(bottom)] as CFArray, locations: [0, 1])!
    c.drawLinearGradient(g, start: CGPoint(x: 0, y: n), end: .zero, options: [])
    c.translateBy(x: 0, y: n)
    c.scaleBy(x: 1, y: -1)
    c.setFillColor(rgb(ink))
    c.addPath(mark())
    c.fillPath(using: .evenOdd)
    let png = NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
    try! png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent(name))
}

draw("icon.png", 0x12897F, 0x07433F, 0xFFF4DE)
draw("dark.png", 0x1C2B2A, 0x060D0D, 0x7FE0D0)
draw("tinted.png", 0x303030, 0x101010, 0xFFFFFF)
