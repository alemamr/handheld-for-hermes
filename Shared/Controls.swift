import AppIntents
import Foundation

/// What a control asked for, left where the app finds it as it opens.
nonisolated enum PendingAction {
    private static var url: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSnapshot.group)?.appending(
            path: "action.txt")
    }

    static func set(_ s: String) { if let url { try? Data(s.utf8).write(to: url, options: .atomic) } }
    static func take() -> String? {
        guard let url, let d = try? Data(contentsOf: url) else { return nil }
        try? FileManager.default.removeItem(at: url)
        return String(data: d, encoding: .utf8)
    }
}

nonisolated struct AskHermesControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Ask Hermes"
    static let isDiscoverable = false
    static let supportedModes: IntentModes = .foreground(.immediate)
    func perform() async throws -> some IntentResult {
        PendingAction.set("new")
        return .result()
    }
}
