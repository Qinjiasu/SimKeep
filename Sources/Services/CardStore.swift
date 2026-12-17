import Combine
import Foundation

/// 号码清单筛选：全部 / 需关注 / 国内 / 香港海外。
enum CardFilter: String, CaseIterable, Identifiable {
    case all
    case attention
    case mainland
    case abroad

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "全部"
        case .attention: return "需关注"
        case .mainland: return "国内"
        case .abroad: return "香港海外"
        }
    }

    func matches(_ card: SimCard) -> Bool {
        switch self {
        case .all: return true
        case .attention: return card.needsAttention
        case .mainland: return card.carrier.region == .mainland
        case .abroad: return card.carrier.region != .mainland
        }
    }
}

/// 号码台账存在本机 `UserDefaults` 里的一份 JSON，不出手机、不需要账号。
@MainActor
final class CardStore: ObservableObject {
    @Published private(set) var cards: [SimCard] = []

    /// 最近一次「新增号码 / 记一笔 / 改号码」的时间：主页用它决定要不要递上分享卡。
    @Published private(set) var lastSavedAt: Date?

    private let defaults: UserDefaults
    private static let cardsKey = "simkeep.cards.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let stored = Self.load(from: defaults) {
            cards = stored
        } else {
            cards = DemoCards.make()
            persist()
        }
    }

    // MARK: - 读取

    func card(id: UUID) -> SimCard? {
        cards.first { $0.id == id }
    }

    /// 自己建的号码条数，示例卡不算。
    var customCount: Int {
        cards.filter { !$0.isDemo }.count
    }

    var freeSlotsLeft: Int {
        max(0, SimLimits.freeCards - customCount)
    }

    /// 免费版 2 条；已经存在自己的卡时续用不算新增。
    func canAddCard(isPro: Bool) -> Bool {
        isPro || customCount < SimLimits.freeCards
    }

    func sorted(filter: CardFilter) -> [SimCard] {
        cards
            .filter { filter.matches($0) }
            .sorted { lhs, rhs in
                if lhs.needsAttention != rhs.needsAttention { return lhs.needsAttention }
                return lhs.createdAt < rhs.createdAt
            }
    }

    func count(for filter: CardFilter) -> Int {
        cards.filter { filter.matches($0) }.count
    }

    func summary() -> SimSummary {
        SimSummary.make(from: cards)
    }

    var attentionCards: [SimCard] {
        cards
            .filter(\.needsAttention)
            .sorted { lhs, rhs in
                let left = lhs.daysToKeepAlive ?? Int.max
                let right = rhs.daysToKeepAlive ?? Int.max
                if left != right { return left < right }
                return lhs.createdAt < rhs.createdAt
            }
    }

    /// 合计所有币种的剩余流量（GB），只做参考。
    var totalDataLeftGB: Double {
        cards.reduce(0) { $0 + max(0, $1.dataLeftGB) }
    }

    // MARK: - 写入

    func add(_ card: SimCard) {
        cards.append(card)
        persist()
        lastSavedAt = Date()
    }

    func update(_ card: SimCard) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
        cards[index] = card
        persist()
        lastSavedAt = Date()
    }

    func delete(_ id: UUID) {
        cards.removeAll { $0.id == id }
        persist()
    }

    /// 「记一笔」：只改余额、流量与更新时间。
    func updateReading(id: UUID, balance: Double, dataLeftGB: Double) {
        guard let index = cards.firstIndex(where: { $0.id == id }) else { return }
        cards[index].balance = (balance * 100).rounded() / 100
        cards[index].dataLeftGB = (dataLeftGB * 10).rounded() / 10
        cards[index].updatedAt = Date()
        persist()
        lastSavedAt = Date()
    }

    func clearAll() {
        cards = []
        persist()
        lastSavedAt = nil
    }

    func restoreDemo() {
        cards = DemoCards.make()
        persist()
        lastSavedAt = nil
    }

    // MARK: - 存档

    private func persist() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(cards) else { return }
        defaults.set(data, forKey: Self.cardsKey)
    }

    private static func load(from defaults: UserDefaults) -> [SimCard]? {
        guard let data = defaults.data(forKey: cardsKey) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode([SimCard].self, from: data)
    }
}
