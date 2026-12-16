@preconcurrency import UserNotifications
import Combine
import Foundation

/// 一条排定好的提醒：哪张卡、因为什么、什么时候响。
struct SimAlert: Hashable {
    let cardID: UUID
    let kind: Kind
    let fireDate: Date

    enum Kind: Hashable {
        /// 保号 / 扣费日还有几天。
        case keepAlive(daysBefore: Int)
        /// 余额已经低于警戒线。
        case lowBalance
    }

    var identifierSuffix: String {
        switch kind {
        case .keepAlive(let days): return "keep\(days)"
        case .lowBalance: return "low"
        }
    }
}

/// 本地通知：低余额与保号临期，上午 9 点响。
///
/// 全部由 `UNUserNotificationCenter` 在本机排定，不经过任何服务器；
/// 提醒是 Pro 功能，示例卡不发通知。
@MainActor
final class NotificationScheduler: ObservableObject {
    static let shared = NotificationScheduler()

    @Published private(set) var status: UNAuthorizationStatus = .notDetermined
    @Published private(set) var scheduledCount: Int = 0

    private let prefix = "simkeep.card."
    private let center = UNUserNotificationCenter.current()

    var isAuthorized: Bool {
        switch status {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    var statusText: String {
        switch status {
        case .authorized, .provisional, .ephemeral:
            return "已开启"
        case .denied:
            return "已关闭"
        case .notDetermined:
            return "未开启"
        @unknown default:
            return "未知"
        }
    }

    func refreshStatus() async {
        let settings = await center.notificationSettings()
        status = settings.authorizationStatus
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            await refreshStatus()
            return granted
        } catch {
            await refreshStatus()
            return false
        }
    }

    /// 某张卡该在哪些天的上午 9 点提醒（已经过去的跳过）。
    nonisolated static func alerts(for card: SimCard, now: Date = Date()) -> [SimAlert] {
        var alerts: [SimAlert] = []
        let calendar = DateText.calendar

        if let keepAlive = card.keepAliveDate {
            for days in [3, 1] {
                guard let day = calendar.date(byAdding: .day, value: -days, to: keepAlive) else { continue }
                guard let fire = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) else { continue }
                guard fire > now else { continue }
                alerts.append(SimAlert(cardID: card.id, kind: .keepAlive(daysBefore: days), fireDate: fire))
            }
            // 保号当天早上 8 点再提一次，太晚充值可能赶不上当天扣费。
            if let fire = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: keepAlive), fire > now {
                alerts.append(SimAlert(cardID: card.id, kind: .keepAlive(daysBefore: 0), fireDate: fire))
            }
        }

        if card.balance < card.lowBalanceThreshold {
            let base = calendar.startOfDay(for: now)
            guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: base),
                  let fire = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) else {
                return alerts
            }
            alerts.append(SimAlert(cardID: card.id, kind: .lowBalance, fireDate: fire))
        }

        return alerts.sorted { $0.fireDate < $1.fireDate }
    }

    nonisolated static func title(for card: SimCard) -> String {
        switch card.carrier.region {
        case .mainland: return "号码提醒 · \(card.displayLabel)"
        case .hk: return "香港卡提醒 · \(card.displayLabel)"
        case .overseas: return "海外卡提醒 · \(card.displayLabel)"
        }
    }

    nonisolated static func body(for card: SimCard, kind: SimAlert.Kind) -> String {
        switch kind {
        case .keepAlive(let days):
            let when: String
            switch days {
            case 0: when = "今天要保号 / 扣月租"
            case 1: when = "明天要保号 / 扣月租"
            default: when = "还有 \(days) 天要保号 / 扣月租"
            }
            let date = card.keepAliveDate.map { DateText.label($0) } ?? "未设日期"
            return "\(Phone.masked(card.number)) \(when)（\(date)）· 余额 \(Money.exact(card.balance, currency: card.currency))"
        case .lowBalance:
            return "\(Phone.masked(card.number)) 余额 \(Money.exact(card.balance, currency: card.currency))，已低于警戒线 \(Money.exact(card.lowBalanceThreshold, currency: card.currency))"
        }
    }

    /// 按当前号码重排全部提醒：先撤掉旧的，再排新的。
    func sync(cards: [SimCard], isPro: Bool, now: Date = Date()) async {
        await refreshStatus()
        await cancelScheduled()
        guard isPro, isAuthorized else {
            scheduledCount = 0
            return
        }

        var count = 0
        for card in cards where !card.isDemo {
            for alert in Self.alerts(for: card, now: now) {
                let content = UNMutableNotificationContent()
                content.title = Self.title(for: card)
                content.body = Self.body(for: card, kind: alert.kind)
                content.sound = .default
                content.userInfo = ["cardID": card.id.uuidString]

                var components = DateText.calendar.dateComponents([.year, .month, .day], from: alert.fireDate)
                components.hour = DateText.calendar.component(.hour, from: alert.fireDate)
                components.minute = 0
                components.second = 0
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(prefix)\(card.id.uuidString).\(alert.identifierSuffix)",
                    content: content,
                    trigger: trigger
                )

                do {
                    try await center.add(request)
                    count += 1
                } catch {
                    continue
                }
            }
        }
        scheduledCount = count
    }

    func cancelScheduled() async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        guard !ids.isEmpty else { return }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
