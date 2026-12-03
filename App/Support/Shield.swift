import SwiftUI
import UIKit

/// Covers the whole screen, including open sheets and alerts, when the app is locked or on its way to the app switcher.
final class Shield {
    static let shared = Shield()
    private var window: UIWindow?
    func show<V: View>(_ view: V) {
        guard
            let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState != .unattached })
        else { return }
        if window == nil {
            let w = UIWindow(windowScene: scene)
            w.windowLevel = .alert + 1
            window = w
        }
        let host = UIHostingController(rootView: view)
        host.view.backgroundColor = .systemBackground
        window?.rootViewController = host
        window?.isHidden = false
    }

    func hide() {
        window?.isHidden = true
        window?.rootViewController = nil
        window = nil
    }
}
