import StoreKit
import StoreKitTest
import XCTest

@testable import Handheld

@MainActor final class ShopTests: XCTestCase {
    private func session() throws -> SKTestSession {
        let s = try SKTestSession(configurationFileNamed: "Handheld")
        s.resetToDefaultState()
        s.disableDialogs = true
        s.clearTransactions()
        return s
    }

    /// Right after an install the simulated store can need a moment, as the real one can.
    private func load(_ shop: Shop) async throws {
        for _ in 0..<20 {
            await shop.load()
            if !shop.products.isEmpty { return }
            try await Task.sleep(for: .milliseconds(300))
        }
    }

    func testPricesAndMonthlyThenExpiry() async throws {
        let s = try session()
        let shop = Shop()
        try await load(shop)
        await shop.refresh()
        XCTAssertEqual(shop.products.map(\.id), [Shop.monthly, Shop.lifetime])
        XCTAssertEqual(shop.products.map { "\($0.price)" }, ["1.99", "29.99"])
        XCTAssertFalse(shop.isPro)
        XCTAssertFalse(shop.hasBought)
        guard let month = shop.products.first else { return }
        await shop.buy(month)
        XCTAssertTrue(shop.isPro)
        XCTAssertFalse(shop.isLifetime)
        // Cancel, then let the paid month run out, as a real customer would.
        let t = try XCTUnwrap(s.allTransactions().first { $0.productIdentifier == Shop.monthly })
        try s.disableAutoRenewForTransaction(identifier: t.identifier)
        try s.expireSubscription(productIdentifier: Shop.monthly)
        for _ in 0..<20 where shop.isPro {
            try await Task.sleep(for: .milliseconds(250))
            await shop.refresh()
        }
        XCTAssertEqual(
            shop.owned, [],
            "an expired subscription must not unlock Pro; state: \(s.allTransactions().map { "\($0.productIdentifier) \($0.state.rawValue) exp \(String(describing: $0.expirationDate)) renew \($0.autoRenewingEnabled)" })"
        )
    }

    func testLifetimeThenRefund() async throws {
        let s = try session()
        let shop = Shop()
        try await load(shop)
        let life = try XCTUnwrap(shop.products.first { $0.id == Shop.lifetime })
        await shop.buy(life)
        XCTAssertTrue(shop.isLifetime)
        let again = Shop()
        await again.refresh()
        XCTAssertTrue(again.isPro, "must survive a relaunch")
        let t = try XCTUnwrap(s.allTransactions().first)
        try s.refundTransaction(identifier: t.identifier)
        for _ in 0..<20 where shop.isPro {
            try await Task.sleep(for: .milliseconds(250))
            await shop.refresh()
        }
        XCTAssertFalse(shop.isPro, "a refunded purchase must not unlock Pro")
    }

    func testTwoFreeMonthsWithoutBuying() async throws {
        _ = try session()
        let shop = Shop()
        var told = 0
        shop.changed = { told += 1 }
        shop.begin(.now)
        XCTAssertTrue(shop.isPro)
        XCTAssertFalse(shop.hasBought, "nothing was bought, and nothing will be charged")
        XCTAssertEqual(told, 1)
        let end = try XCTUnwrap(shop.free?.end)
        shop.checkFree(end.addingTimeInterval(-1))
        XCTAssertTrue(shop.isPro)
        shop.checkFree(end.addingTimeInterval(1))
        XCTAssertFalse(shop.isPro, "after two months the paid features close")
        XCTAssertEqual(told, 2, "the rest of the app hears about it")
        // Apple's date is earlier than this install's: someone who deleted the app and came back.
        shop.begin(.now.addingTimeInterval(-100 * 86400))
        XCTAssertFalse(shop.isPro)
        // Buying afterwards opens it again.
        try await load(shop)
        await shop.buy(try XCTUnwrap(shop.products.first { $0.id == Shop.lifetime }))
        XCTAssertTrue(shop.isPro && shop.hasBought)
    }

    func testBuyingDuringTheFreeMonthsOutlivesThem() async throws {
        _ = try session()
        let shop = Shop()
        shop.begin(.now)
        try await load(shop)
        await shop.buy(try XCTUnwrap(shop.products.first { $0.id == Shop.lifetime }))
        shop.checkFree(.now.addingTimeInterval(90 * 86400))
        XCTAssertTrue(shop.isPro)
    }
}
