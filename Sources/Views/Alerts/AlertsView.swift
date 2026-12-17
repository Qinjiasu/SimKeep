import SwiftUI
import UIKit

/// 提醒页：哪些号码要关注，以及 Pro 的本地提醒开关。
struct AlertsView: View {
    @EnvironmentObject private var store: CardStore
    @EnvironmentObject private var storeManager: StoreManager
    @EnvironmentObject private var scheduler: NotificationScheduler

    @State private var showPaywall = false
    @State private var reason = ""

    private var isPro: Bool { storeManager.isPro }

    private var lowCards: [SimCard] {
        store.cards.filter { $0.status == .low }
    }

    private var dueCards: [SimCard] {
        store.cards.filter { $0.status == .due }
    }

    private var stoppedCards: [SimCard] {
        store.cards.filter { $0.stopped }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                AppHeader(title: "提醒", subtitle: "低余额 · 保号临期") {
                    ProChip(isPro: isPro) {
                        if !isPro { openPaywall("解锁本地提醒") }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 8)
                .background(Theme.paper)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        notificationCard

                    if store.cards.isEmpty {
                        emptyCard
                    } else {
                        if !lowCards.isEmpty {
                            groupBlock(title: "低余额", icon: "exclamationmark.triangle.fill", tint: Theme.danger, cards: lowCards)
                        }
                        if !dueCards.isEmpty {
                            groupBlock(title: "待保号 / 临期扣费", icon: "clock.badge.exclamationmark", tint: Theme.amber, cards: dueCards)
                        }
                        if !stoppedCards.isEmpty {
                            groupBlock(title: "已停机", icon: "pause.circle", tint: Theme.muted, cards: stoppedCards)
                        }
                        if lowCards.isEmpty && dueCards.isEmpty && stoppedCards.isEmpty {
                            allGoodCard
                        }
                    }

                    XFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 30)
            }
            .clipped()
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showPaywall) {
                ProPaywallView(reason: reason)
            }
            .task {
                await scheduler.refreshStatus()
            }
        }
    }

    // MARK: - 提醒开关卡

    private var notificationCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.teal)
                Text("本地提醒")
                    .font(.system(size: 14.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 4)
                Text(isPro ? scheduler.statusText : "Pro 功能")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isPro ? (scheduler.isAuthorized ? Theme.ok : Theme.danger) : Theme.gold)
            }

            Text("保号日、扣月租日前 3 天与 1 天各提醒一次，当天早上 8 点再提；余额低于警戒线时，次日上午 9 点提醒。全部由系统本地通知发出，不经过任何服务器。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)

            if isPro {
                HStack(spacing: 7) {
                    if scheduler.isAuthorized {
                        Label("已排定 \(scheduler.scheduledCount) 条提醒", systemImage: "calendar.badge.clock")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.ink2)
                    } else {
                        Button {
                            if scheduler.status == .denied {
                                openSystemSettings()
                            } else {
                                Task { await enableNotifications() }
                            }
                        } label: {
                            Text(scheduler.status == .denied ? "提醒被关掉了，去系统设置打开" : "开启本地提醒")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(Theme.paper)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(Theme.teal))
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer(minLength: 0)
                }
            } else {
                Button {
                    openPaywall("本地提醒是 Pro 功能")
                } label: {
                    Text("解锁 Pro 开启提醒")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Theme.goldSoft))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line, lineWidth: 1))
    }

    // MARK: - 分组

    private func groupBlock(title: String, icon: String, tint: Color, cards: [SimCard]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "\(title) · \(cards.count)")
            ForEach(cards) { card in
                HStack(spacing: 10) {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 26, height: 26)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Theme.paper2))

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(card.displayLabel)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.ink)
                            Text(Phone.masked(card.number))
                                .font(Theme.mono(11.5))
                                .foregroundStyle(Theme.muted)
                        }
                        Text(detail(for: card))
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 4)
                    StatusPill(status: card.status)
                }
                .padding(11)
                .background(RoundedRectangle(cornerRadius: 13).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(Theme.line, lineWidth: 1))
            }
        }
    }

    private func detail(for card: SimCard) -> String {
        switch card.status {
        case .low:
            return "余额 \(Money.exact(card.balance, currency: card.currency))，警戒线 \(Money.exact(card.lowBalanceThreshold, currency: card.currency))"
        case .due:
            let days = card.daysToKeepAlive ?? 0
            let date = card.keepAliveDate.map { DateText.label($0) } ?? "未设"
            if days < 0 {
                return "保号日 \(date) 已过 \(-days) 天"
            }
            if days == 0 {
                return "今天就该保号 / 扣月租（\(date)）"
            }
            return "还有 \(days) 天保号 / 扣月租（\(date)）"
        case .stopped:
            return "已手动标记停机，余额与日期都不再提醒"
        case .ok:
            return "一切正常"
        }
    }

    private var allGoodCard: some View {
        VStack(spacing: 7) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 24))
                .foregroundStyle(Theme.ok)
            Text("名下号码都还稳")
                .font(.system(size: 15.5, weight: .bold))
                .foregroundStyle(Theme.ink)
            Text("没有低余额，也没有 5 天内要保号的卡。")
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line, lineWidth: 1))
    }

    private var emptyCard: some View {
        VStack(spacing: 6) {
            Text("还没有号码可提醒")
                .font(.system(size: 15.5, weight: .bold))
                .foregroundStyle(Theme.ink)
            Text("先在「号码」里登记几张卡，这里就会告诉你哪张快没钱、哪天要保号。")
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .padding(.horizontal, 16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        )
    }

    // MARK: - 动作

    private func openPaywall(_ text: String) {
        reason = text
        showPaywall = true
    }

    private func enableNotifications() async {
        let granted = await scheduler.requestAuthorization()
        if granted {
            await scheduler.sync(cards: store.cards, isPro: isPro)
        } else if scheduler.status == .denied {
            openSystemSettings()
        }
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
