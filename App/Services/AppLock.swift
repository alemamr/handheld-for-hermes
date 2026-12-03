import Foundation
import LocalAuthentication
import Observation

@Observable final class AppLock {
    private(set) var locked = UserDefaults.standard.bool(forKey: Prefs.lock)
    private(set) var failed = false
    @ObservationIgnored private var left: Date?
    @ObservationIgnored private var asking = false
    var enabled: Bool { UserDefaults.standard.bool(forKey: Prefs.lock) }
    func leaving() { if enabled, !asking { left = left ?? .now } }
    func returning() {
        if enabled, let l = left, Date.now.timeIntervalSince(l) > 30 { locked = true }
        left = nil
    }

    func unlock() async {
        guard locked, !asking else { return }
        asking = true
        defer { asking = false }
        let c = LAContext()
        guard c.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else {
            locked = false
            return
        }
        if (try? await c.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your Hermes chats"))
            == true
        {
            locked = false
            failed = false
        } else {
            failed = true
        }
    }
}
