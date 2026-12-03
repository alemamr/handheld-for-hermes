import Foundation

/// The first two months, in which everything is open. It starts when the app was first downloaded, needs no account and
/// nothing renews when it ends.
public struct FreePeriod: Sendable, Hashable {
    public static let months = 2
    public let end: Date

    public init(since start: Date, calendar: Calendar = .current) {
        end = calendar.date(byAdding: .month, value: Self.months, to: start) ?? start.addingTimeInterval(61 * 86400)
    }

    public func isOpen(_ now: Date = .now) -> Bool { now < end }

    /// Whole days left, counted the way people do: the last day is 1.
    public func daysLeft(_ now: Date = .now) -> Int {
        guard now < end else { return 0 }
        return (end.timeIntervalSince(now) / 86400).rounded(.up).clampedInt
    }
}
