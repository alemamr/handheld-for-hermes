import Foundation

extension Date {
    var relative: String {
        let s = Date.now.timeIntervalSince(self)
        if s >= 0, s < 60 { return "now" }
        return formatted(.relative(presentation: .named, unitsStyle: .abbreviated))
    }
}

extension Error {
    var friendly: String { (self as? LocalizedError)?.errorDescription ?? localizedDescription }
    var isCancellation: Bool { self is CancellationError || (self as? URLError)?.code == .cancelled }
}
