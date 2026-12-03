import EventKitUI
import SwiftUI

/// Apple's own event editor. The person sees and saves the event, so the app never gets access to the calendar.
struct EventEditor: UIViewControllerRepresentable {
    let title: String, date: Date, allDay: Bool, notes: String
    let done: () -> Void
    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let store = EKEventStore()
        let e = EKEvent(eventStore: store)
        let c = EKEventEditViewController()
        e.title = title
        e.startDate = date
        e.endDate = allDay ? date : date.addingTimeInterval(3600)
        e.isAllDay = allDay
        e.notes = notes
        c.eventStore = store
        c.event = e
        c.editViewDelegate = context.coordinator
        return c
    }

    func updateUIViewController(_ c: EKEventEditViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(done) }
    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let done: () -> Void
        init(_ d: @escaping () -> Void) { done = d }
        func eventEditViewController(_ c: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            done()
        }
    }
}
