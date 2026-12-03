import Foundation

/// The folder the share sheet and the app both use.
nonisolated enum CaptureBox {
    static var root: URL? {
        guard
            let u = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSnapshot.group)?
                .appending(path: "captures")
        else { return nil }
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        var v = URLResourceValues()
        v.isExcludedFromBackup = true
        var w = u
        try? w.setResourceValues(v)
        return u
    }

    static func folder(_ id: String) -> URL? { root?.appending(path: id) }
    static func remove(_ id: String) { if let f = folder(id) { try? FileManager.default.removeItem(at: f) } }
}

/// A playbook as the share sheet needs it.
nonisolated struct SharedPlaybook: Codable, Identifiable, Hashable, Sendable {
    var id: String, title: String, icon: String, steps: [String], blank: String?
    private static var url: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSnapshot.group)?.appending(
            path: "playbooks.json")
    }

    static func load() -> [SharedPlaybook] {
        url.flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode([SharedPlaybook].self, from: $0) }
            ?? []
    }

    static func save(_ p: [SharedPlaybook]) {
        if let url, let d = try? JSONEncoder().encode(p) {
            try? d.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }
}
