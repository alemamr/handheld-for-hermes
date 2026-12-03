import Foundation
import HandheldKit
import Observation
import StoreKit
import UIKit

@Observable final class Shop {
    static let monthly = "app.handheldforhermes.pro.monthly", lifetime = "app.handheldforhermes.pro.lifetime"
    static let freeBoards = 2, freeRules = 1, freeGoals = 1, freePlaybooks = 2
    private(set) var products: [Product] = []
    private(set) var owned: Set<String> = []
    private(set) var loaded = false
    /// Until Apple has answered once, "not Pro" only means "not known yet".
    private(set) var known = false
    /// Everything is open until then. No purchase, no account, nothing that renews.
    private(set) var free: FreePeriod?
    private(set) var isFree = false
    @ObservationIgnored var changed: () -> Void = {}
    private(set) var loadFailed = false
    var message: String?
    @ObservationIgnored private var updates: Task<Void, Never>?
    @ObservationIgnored private var ending: Task<Void, Never>?

    var isPro: Bool {
        #if SIDELOAD || BETA
            true
        #else
            !owned.isEmpty || isFree
        #endif
    }

    var hasBought: Bool { !owned.isEmpty }

    var isLifetime: Bool { owned.contains(Self.lifetime) }

    func start() {
        guard updates == nil else { return }
        #if DEBUG
            // The store tests set up their own store first; asking Apple before that would tie this process to the real one.
            if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil { return }
        #endif
        openFreely()
        updates = Task {
            for await r in StoreKit.Transaction.updates {
                if case .verified(let t) = r { await t.finish() }
                await refresh()
            }
        }
        Task {
            await refresh()
            await load()
        }
    }

    func load() async {
        loadFailed = false
        do {
            products = try await Product.products(for: [Self.monthly, Self.lifetime]).sorted { $0.price < $1.price }
            loadFailed = products.isEmpty
        } catch { loadFailed = true }
        loaded = true
    }

    // MARK: The free months

    /// Apple keeps the date this Apple Account first downloaded the app, so neither an account with us nor anything
    /// stored outside the app is needed, and installing again doesn't start over. Until Apple answers, the date of the
    /// first launch counts.
    private func openFreely() {
        #if DEBUG
            if let d = ProcessInfo.processInfo.environment["HANDHELD_OPENED"].flatMap(Double.init) {
                return begin(.now.addingTimeInterval(-d * 86400))
            }
        #endif
        let d = UserDefaults.standard
        if d.object(forKey: Prefs.firstOpened) == nil { d.set(Date.now, forKey: Prefs.firstOpened) }
        begin(d.object(forKey: Prefs.firstOpened) as? Date ?? .now)
        Task {
            guard case .verified(let t) = try? await AppTransaction.shared, t.environment == .production else { return }
            d.set(t.originalPurchaseDate, forKey: Prefs.firstOpened)
            begin(t.originalPurchaseDate)
        }
    }

    func begin(_ start: Date) {
        free = FreePeriod(since: start)
        checkFree()
    }

    /// Also when the app comes back after days, and at the moment the period ends while it is open.
    func checkFree(_ now: Date = .now) {
        let open = free?.isOpen(now) ?? false
        if open != isFree {
            isFree = open
            changed()
        }
        ending?.cancel()
        guard open, let end = free?.end else { return }
        ending = Task { [weak self] in
            try? await Task.sleep(for: .seconds(min(end.timeIntervalSinceNow + 1, 6 * 3600)))
            if !Task.isCancelled { self?.checkFree() }
        }
    }

    func refresh() async {
        var s: Set<String> = []
        for await r in StoreKit.Transaction.currentEntitlements {
            if case .verified(let t) = r, t.revocationDate == nil { s.insert(t.productID) }
        }
        let news = s != owned || !known
        owned = s
        known = true
        if news { changed() }
    }

    func buy(_ p: Product) async {
        message = nil
        do {
            // Apple shows its confirmation over this window.
            let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
                .sorted { $0.activationState.rawValue < $1.activationState.rawValue }
                .first { $0.activationState != .unattached }
            let result = if let scene { try await p.purchase(confirmIn: scene) } else { try await p.purchase() }
            switch result {
            case .success(.verified(let t)):
                await t.finish()
                await refresh()
                Haptics.success()
            case .success(.unverified):
                message = "Apple couldn’t verify this purchase. You were not charged by us; try again."
            case .pending: message = "Waiting for approval. Pro unlocks as soon as it’s approved."
            case .userCancelled: break
            @unknown default: break
            }
        } catch { message = error.localizedDescription }
    }

    func restore() async {
        message = nil
        do {
            try await AppStore.sync()
            await refresh()
            message = owned.isEmpty ? "No previous purchase was found for this Apple Account." : nil
        } catch { message = error.localizedDescription }
    }
}
