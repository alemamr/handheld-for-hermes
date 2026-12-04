import AppKit

// Puts a line of text above each App Store screenshot: swift tools/captions.swift store/screenshots store/appstore
// The order here is the order in the store. The first three are what most people see.
let shots: [(file: String, text: String)] = [
    ("2-board", "A page that keeps\nitself up to date"),
    ("3-today", "See what needs you"),
    ("1-live", "Watch each step\nas it happens"),
    ("6-chat", "Start a task\nfrom anywhere"),
    ("4-manage", "Manage Hermes\nwithout a terminal"),
    ("5-brief", "A brief of what changed"),
    ("8-privacy", "Only you can read it"),
]
let from = URL(fileURLWithPath: CommandLine.arguments[1]), to = URL(fileURLWithPath: CommandLine.arguments[2])
let w = 1320.0, h = 2868.0
try FileManager.default.createDirectory(at: to, withIntermediateDirectories: true)

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255, alpha: 1)
}

for (n, shot) in shots.enumerated() {
    guard let picture = NSImage(contentsOf: from.appendingPathComponent(shot.file + ".png"))?
        .cgImage(forProposedRect: nil, context: nil, hints: nil)
    else { fatalError("no \(shot.file)") }
    let c = CGContext(
        data: nil, width: Int(w), height: Int(h), bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let field = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(0x12897F), rgb(0x07433F)] as CFArray,
        locations: [0, 1])!
    c.drawLinearGradient(field, start: CGPoint(x: 0, y: h), end: .zero, options: [])

    let serif = NSFont.systemFont(ofSize: 112, weight: .semibold).fontDescriptor.withDesign(.serif)!
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    style.lineHeightMultiple = 0.95
    let line = NSAttributedString(
        string: shot.text,
        attributes: [
            .font: NSFont(descriptor: serif, size: 112)!, .foregroundColor: NSColor.white, .paragraphStyle: style,
            .kern: -1.5,
        ])
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
    let size = line.boundingRect(with: CGSize(width: w - 160, height: 600), options: .usesLineFragmentOrigin).size
    let top = 150.0, room = 400.0
    line.draw(
        with: CGRect(x: 80, y: h - top - (room + size.height) / 2, width: w - 160, height: size.height),
        options: .usesLineFragmentOrigin)

    let width = 1060.0, height = width * Double(picture.height) / Double(picture.width)
    let frame = CGRect(x: (w - width) / 2, y: h - top - room - 90 - height, width: width, height: height)
    c.setShadow(offset: CGSize(width: 0, height: -24), blur: 80, color: CGColor(gray: 0, alpha: 0.35))
    c.addPath(CGPath(roundedRect: frame, cornerWidth: 88, cornerHeight: 88, transform: nil))
    c.setFillColor(.white)
    c.fillPath()
    c.setShadow(offset: .zero, blur: 0, color: nil)
    c.addPath(CGPath(roundedRect: frame, cornerWidth: 88, cornerHeight: 88, transform: nil))
    c.clip()
    c.interpolationQuality = .high
    c.draw(picture, in: frame)
    let png = NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
    try png.write(to: to.appendingPathComponent("\(n + 1)-\(shot.file.dropFirst(2)).png"))
}
