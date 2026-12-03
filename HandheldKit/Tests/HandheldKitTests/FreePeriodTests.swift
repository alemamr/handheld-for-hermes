import Foundation
import Testing

@testable import HandheldKit

@Suite struct FreePeriodTests {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/New_York")!
        return c
    }
    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    @Test(arguments: [
        ((2026, 12, 3), (2027, 2, 3)), ((2026, 12, 31), (2027, 2, 28)), ((2027, 12, 30), (2028, 2, 29)),
        ((2027, 1, 15), (2027, 3, 15)),
    ]) func lastsTwoMonths(_ from: (Int, Int, Int), _ to: (Int, Int, Int)) {
        let f = FreePeriod(since: day(from.0, from.1, from.2), calendar: cal)
        #expect(f.end == day(to.0, to.1, to.2))
    }

    @Test func countsDaysLikePeopleDo() {
        let f = FreePeriod(since: day(2026, 12, 3), calendar: cal)
        #expect(f.daysLeft(day(2026, 12, 3)) == 62)
        #expect(f.daysLeft(f.end.addingTimeInterval(-60)) == 1)
        #expect(f.daysLeft(f.end.addingTimeInterval(-86400)) == 1)
        #expect(f.daysLeft(f.end) == 0 && !f.isOpen(f.end) && f.isOpen(f.end.addingTimeInterval(-1)))
    }

    @Test func aClockSetWrongDoesNotCrash() {
        #expect(!FreePeriod(since: .distantPast).isOpen())
        _ = FreePeriod(since: .distantFuture).daysLeft()
        _ = FreePeriod(since: Date(timeIntervalSince1970: 0)).daysLeft(.distantPast)
    }
}
