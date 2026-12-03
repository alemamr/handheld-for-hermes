import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(Shop.self) private var shop
    @Environment(Router.self) private var router
    @Environment(\.dismiss) private var dismiss
    @State private var selected = Shop.monthly
    @State private var buying = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Handheld Pro").font(.largeTitle.bold())
                        if shop.isFree && !shop.hasBought, let f = shop.free {
                            Label(
                                "Free for you until \(f.end.formatted(date: .long, time: .omitted))",
                                systemImage: "gift.fill"
                            )
                            .font(.headline)
                            .foregroundStyle(.tint)
                            Text("Nothing to sign up for, and nothing to cancel. You won’t be charged when it ends.")
                                .font(.subheadline)
                        } else if !shop.isPro, !shop.products.isEmpty {
                            Text("Pay monthly, or once and keep it forever.").font(.headline)
                        }
                        Text(
                            router.paywallReason
                                ?? "Chat, approvals, alerts and managing Hermes are always free. Pro keeps things from slipping."
                        )
                        .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 16) {
                        Perk(
                            icon: "link", title: "Loose ends",
                            text:
                                "Finds replies that never came, dates coming up and results you missed, and has Hermes draft the next step"
                        )
                        Perk(
                            icon: "bell.and.waves.left.and.right.fill", title: "Unlimited board alerts",
                            text: "A price drops, a status changes, something new appears")
                        Perk(
                            icon: "sun.horizon.fill", title: "Morning brief and date reminders",
                            text: "Read it, hear it, or ask Siri for it")
                        Perk(
                            icon: "bolt.fill", title: "Unlimited playbooks",
                            text: "Multi-step tasks in one tap, from Siri or the share sheet")
                        Perk(
                            icon: "clock.arrow.circlepath", title: "Full board history",
                            text: "Charts and every change since the start. Free shows the last 7 days")
                        Perk(
                            icon: "target", title: "Unlimited goals and boards",
                            text: "Free includes two boards, two playbooks, one alert and one goal")
                        Perk(icon: "square.and.arrow.up.fill", title: "Export", text: "PDF and spreadsheets")
                    }
                    if shop.hasBought {
                        Label("You have Pro. Thank you.", systemImage: "checkmark.seal.fill")
                            .font(.headline)
                            .foregroundStyle(.tint)
                    } else if shop.products.isEmpty {
                        if shop.loadFailed {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Prices couldn’t be loaded.").foregroundStyle(.secondary)
                                Button("Try again") { Task { await shop.load() } }
                            }
                        } else {
                            ProgressView().frame(maxWidth: .infinity)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            if shop.isFree { Text("To keep Pro after that").font(.headline) }
                            ForEach(shop.products) { p in
                                PlanRow(product: p, selected: selected == p.id) { selected = p.id }
                            }
                        }
                    }
                    if let m = shop.message { Text(m).font(.footnote).foregroundStyle(.secondary) }
                }
                .padding(24)
            }
            .safeAreaInset(edge: .bottom) {
                if !shop.hasBought, let p = shop.products.first(where: { $0.id == selected }) {
                    VStack(spacing: 8) {
                        Button {
                            Task {
                                buying = true
                                await shop.buy(p)
                                buying = false
                                if shop.hasBought { dismiss() }
                            }
                        } label: {
                            Group {
                                if buying {
                                    ProgressView()
                                } else {
                                    Text(
                                        p.type == .autoRenewable
                                            ? "Subscribe for \(p.displayPrice) a month"
                                            : "Buy once for \(p.displayPrice)")
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large).disabled(buying)
                        Text(
                            (shop.isFree ? "You don’t need this yet. Paying starts today. " : "")
                                + (p.type == .autoRenewable
                                    ? "Renews monthly until cancelled. Cancel any time in Settings."
                                    : "One payment of \(p.displayPrice). Nothing renews, ever.")
                        )
                        .multilineTextAlignment(.center)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        HStack(spacing: 16) {
                            Button("Restore purchases") { Task { await shop.restore() } }
                            Link("Terms", destination: Links.terms)
                            if let u = Links.privacy { Link("Privacy policy", destination: u) }
                        }
                        .font(.caption)
                    }
                    .padding(.horizontal, 24).padding(.vertical, 12).background(.bar)
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .task { if shop.products.isEmpty { await shop.load() } }
        }
    }

    private struct Perk: View {
        let icon: String, title: String, text: String
        var body: some View {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(width: 30)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private struct PlanRow: View {
        let product: Product, selected: Bool
        private var monthly: Bool { product.type == .autoRenewable }
        let tap: () -> Void
        var body: some View {
            Button(action: tap) {
                HStack {
                    Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                        .foregroundStyle(selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    VStack(alignment: .leading) {
                        Text(monthly ? "Monthly" : "Forever").font(.headline)
                        Text(monthly ? "Cancel any time" : "Pay once, never again")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(product.displayPrice).font(.headline).monospacedDigit()
                        Text(monthly ? "a month" : "once").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(16).frame(minHeight: 44).contentShape(.rect)
                .overlay {
                    RoundedRectangle(cornerRadius: 16).strokeBorder(
                        selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary), lineWidth: selected ? 2 : 1)
                }
            }
            .buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
        }
    }
}
