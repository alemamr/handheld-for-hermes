import SwiftUI

enum AccentTheme: String, CaseIterable, Identifiable {
    case bronze, iris, ocean, forest, ember, rose, gold, graphite
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var color: Color {
        switch self {
        case .bronze: .accentColor
        case .iris: .indigo
        case .ocean: .blue
        case .forest: .green
        case .ember: .orange
        case .rose: .pink
        case .gold: Color(red: 0.72, green: 0.53, blue: 0.04)
        case .graphite: Color(.systemGray)
        }
    }
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

extension Color {
    init(board name: String) {
        self =
            switch name.lowercased() {
            case "green": .green
            case "orange": .orange
            case "red": .red
            case "purple": .purple
            case "pink": .pink
            case "mint": .mint
            case "indigo": .indigo
            case "teal": .teal
            case "yellow": .yellow
            case "gray", "grey": .gray
            default: .blue
            }
    }

    init(tone: String) {
        self =
            switch tone.lowercased() {
            case "good", "up", "success": .green
            case "bad", "down", "error": .red
            case "warn", "warning": .orange
            default: .secondary
            }
    }

    /// A stable color for a status word, so “Interview” looks the same on every board.
    init(status s: String) {
        let t = s.lowercased()
        if ["offer", "done", "accepted", "complete", "won", "hired", "active", "paid"].contains(where: t.contains) {
            self = .green
        } else if ["reject", "fail", "lost", "blocked", "overdue", "declined", "expired", "closed"].contains(
            where: t.contains)
        {
            self = .red
        } else if ["interview", "progress", "doing", "review", "screen", "pending", "waiting"].contains(
            where: t.contains)
        {
            self = .orange
        } else if ["applied", "sent", "submitted", "todo", "to do", "backlog", "open"].contains(where: t.contains) {
            self = .blue
        } else {
            let palette: [Color] = [.indigo, .teal, .purple, .pink, .cyan, .brown]
            self = palette[Int(t.unicodeScalars.reduce(0) { ($0 &* 31 &+ $1.value) & 0xFFFF }) % palette.count]
        }
    }
}

/// A phone with Hermes's wing, the same mark as the app icon. `tools/icon.swift` draws it from the same numbers.
struct AppMark: View {
    @ScaledMetric private var size: Double

    init(points: Double = 64) { _size = ScaledMetric(wrappedValue: points, relativeTo: .largeTitle) }

    var body: some View {
        MarkShape().fill(.tint, style: FillStyle(eoFill: true))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

private nonisolated struct MarkShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.addRoundedRect(in: CGRect(x: 520, y: 176, width: 316, height: 672), cornerSize: CGSize(width: 82, height: 82))
        p.addRoundedRect(in: CGRect(x: 628, y: 220, width: 100, height: 32), cornerSize: CGSize(width: 16, height: 16))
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
        p = p.applying(
            CGAffineTransform(translationX: 512, y: 512).rotated(by: .pi / 18).translatedBy(x: -512, y: -512))
        let box = p.boundingRect
        let k = min(r.width / box.width, r.height / box.height)
        return p.applying(
            CGAffineTransform(translationX: r.midX, y: r.midY).scaledBy(x: k, y: k).translatedBy(
                x: -box.midX, y: -box.midY))
    }
}

/// An icon that is easy to hit: the whole square answers, not only the drawing.
struct IconTap: ButtonStyle {
    var width = 44.0, height = 44.0
    var style = AnyShapeStyle(.tint)
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .foregroundStyle(enabled ? style : AnyShapeStyle(.tertiary))
            .frame(width: width, height: height)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

extension View {
    /// Lines stay short enough to read on an iPad.
    func readable() -> some View { frame(maxWidth: 860).frame(maxWidth: .infinity) }
}
