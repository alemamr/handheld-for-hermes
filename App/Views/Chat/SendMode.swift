import Foundation

/// What a message does when Hermes is already busy.
enum SendMode: String, CaseIterable, Identifiable {
    case queue, steer, redirect, aside, background

    var id: String { rawValue }
    var title: String {
        switch self {
        case .queue: "Next"
        case .steer: "Guide"
        case .redirect: "Change"
        case .aside: "Side question"
        case .background: "In background"
        }
    }

    var prompt: String {
        switch self {
        case .queue: "Message, or guide it as it works"
        case .steer: "Add guidance to what it’s doing"
        case .redirect: "Stop and do this instead"
        case .aside: "Ask without interrupting"
        case .background: "Start this separately"
        }
    }

    var icon: String {
        switch self {
        case .queue: "text.line.last.and.arrowtriangle.forward"
        case .steer: "arrow.turn.down.right"
        case .redirect: "arrow.triangle.swap"
        case .aside: "bubble.left.and.bubble.right"
        case .background: "moon.stars"
        }
    }

    var symbol: String {
        switch self {
        case .queue: "arrow.up.circle.fill"
        case .steer: "arrow.turn.down.right.circle.fill"
        case .redirect: "arrow.triangle.2.circlepath.circle.fill"
        case .aside: "bubble.circle.fill"
        case .background: "moon.circle.fill"
        }
    }
}
