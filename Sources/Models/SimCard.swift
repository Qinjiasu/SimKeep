import Foundation

/// 面值币种：话费余额、月租都用这一个。
enum Currency: String, Codable, CaseIterable, Identifiable {
    case cny
    case hkd
    case usd

    var id: String { rawValue }

    var code: String {
        switch self {
        case .cny: return "CNY"
        case .hkd: return "HKD"
        case .usd: return "USD"
        }
    }

    var symbol: String {
        switch self {
        case .cny: return "¥"
        case .hkd: return "HK$"
        case .usd: return "US$"
        }
    }

    var name: String {
        switch self {
        case .cny: return "人民币"
        case .hkd: return "港币"
        case .usd: return "美元"
        }
    }

    var pickerTitle: String { "\(code) · \(name) \(symbol)" }
}

/// 大区：只用来分组筛选，也决定「查余额」给出的那套办法。
enum Region: String, Codable {
    case mainland
    case hk
    case overseas

    var label: String {
        switch self {
        case .mainland: return "国内"
        case .hk: return "香港"
        case .overseas: return "海外"
        }
    }
}

/// 运营商：短信查询指令、热线与官网都挂在它身上。
enum Carrier: String, Codable, CaseIterable, Identifiable {
    case cmcc
    case unicom
    case telecom
    case cbn
    case cmhk
    case csl
    case three
    case hkOther
    case other

    var id: String { rawValue }

    var name: String {
        switch self {
        case .cmcc: return "中国移动"
        case .unicom: return "中国联通"
        case .telecom: return "中国电信"
        case .cbn: return "中国广电"
        case .cmhk: return "香港 CMHK"
        case .csl: return "香港 CSL"
        case .three: return "香港 3HK"
        case .hkOther: return "香港其他"
        case .other: return "其他 / 海外"
        }
    }

    var region: Region {
        switch self {
        case .cmcc, .unicom, .telecom, .cbn: return .mainland
        case .cmhk, .csl, .three, .hkOther: return .hk
        case .other: return .overseas
        }
    }

    var colorHex: String {
        switch self {
        case .cmcc: return "1F8FE0"
        case .unicom: return "E5484D"
        case .telecom: return "2F7FD8"
        case .cbn: return "E8891C"
        case .cmhk: return "E5484D"
        case .csl: return "0FA3A0"
        case .three: return "F08A24"
        case .hkOther: return "8A6FD1"
        case .other: return "7C918A"
        }
    }

    /// 查话费短信指令（港澳卡多为空，走官方 App）。
    var feeCode: String? {
        switch self {
        case .cmcc: return "YE"
        case .unicom: return "CXHF"
        case .telecom: return "102"
        case .cbn: return "CXHF"
        default: return nil
        }
    }

    var feeNote: String? {
        switch self {
        case .cmcc: return "也可发 CXHF 查当月话费"
        case .unicom: return "也可发 CXYE 查余额"
        case .telecom: return "也可发 101 查话费"
        default: return nil
        }
    }

    /// 查流量短信指令。
    var dataCode: String? {
        switch self {
        case .cmcc, .unicom, .cbn: return "CXLL"
        case .telecom: return "108"
        default: return nil
        }
    }

    var hotline: String? {
        switch self {
        case .cmcc: return "10086"
        case .unicom: return "10010"
        case .telecom: return "10001"
        case .cbn: return "10099"
        default: return nil
        }
    }

    var site: String? {
        switch self {
        case .cmcc: return "https://www.10086.cn"
        case .unicom: return "https://www.10010.com"
        case .telecom: return "https://www.189.cn"
        case .cbn: return "https://www.10099.com.cn"
        case .cmhk: return "https://www.cmhk.com"
        case .csl: return "https://www.hkcsl.com"
        case .three: return "https://www.three.com.hk"
        default: return nil
        }
    }

    /// 国内四家单独排一组，港澳与海外排另一组。
    static var mainlandOptions: [Carrier] { [.cmcc, .unicom, .telecom, .cbn] }
    static var overseasOptions: [Carrier] { [.cmhk, .csl, .three, .hkOther, .other] }
}

/// 一张卡的当前状态：停机 > 低余额 > 保号临期 > 正常。
enum SimStatus: String {
    case ok
    case low
    case due
    case stopped

    var label: String {
        switch self {
        case .ok: return "正常"
        case .low: return "低余额预警"
        case .due: return "待保号"
        case .stopped: return "已停机"
        }
    }
}

/// 免费版能自己建几条号码；示例卡不计入。
enum SimLimits {
    static let freeCards = 2
    /// 保号临期提醒的门槛：还有几天就算「待保号」。
    static let dueSoonDays = 5
}

/// 一张手机卡的全部台账信息。
///
/// 只有号码、话费、流量、月租日期和用途备忘——**没有**银行卡、信用卡、
/// 支付密码或运营商服务密码，结构上就不留这些字段的位置。
struct SimCard: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var label: String = ""
    /// 纯数字，不带空格和加号。
    var number: String = ""
    var carrier: Carrier = .cmcc
    var currency: Currency = .cny
    var balance: Double = 0
    var dataLeftGB: Double = 0
    var dataTotalGB: Double = 0
    var monthlyFee: Double = 0
    var keepAliveDate: Date? = nil
    var lowBalanceThreshold: Double = 10
    var boundTo: String = ""
    var stopped: Bool = false
    var isDemo: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var displayLabel: String {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "号码" : trimmed
    }

    var status: SimStatus {
        if stopped { return .stopped }
        if balance < lowBalanceThreshold { return .low }
        if let date = keepAliveDate, DateText.daysUntil(date) <= SimLimits.dueSoonDays { return .due }
        return .ok
    }

    var needsAttention: Bool {
        status != .ok
    }

    var daysToKeepAlive: Int? {
        keepAliveDate.map { DateText.daysUntil($0) }
    }

    /// 剩余流量占套餐的百分比，未设套餐总量时为 nil。
    var dataPercent: Double? {
        guard dataTotalGB > 0 else { return nil }
        return min(100, max(0, dataLeftGB / dataTotalGB * 100))
    }
}

/// 一种币种的合计。
struct CurrencyTotal: Identifiable, Hashable {
    let currency: Currency
    let amount: Double

    var id: String { currency.rawValue }
}

/// 一屏总览：几张卡、几张要关注、合计话费与剩余流量。
struct SimSummary {
    let total: Int
    let attention: Int
    let dataLeftGB: Double
    /// 分币种合计，界面按 CNY → HKD → USD 的顺序显示。
    let balances: [CurrencyTotal]

    static func make(from cards: [SimCard]) -> SimSummary {
        var totals: [Currency: Double] = [:]
        var data: Double = 0
        for card in cards {
            totals[card.currency, default: 0] += card.balance
            data += max(0, card.dataLeftGB)
        }
        let order: [Currency] = [.cny, .hkd, .usd]
        var balances: [CurrencyTotal] = []
        for currency in order {
            if let amount = totals[currency] {
                balances.append(CurrencyTotal(currency: currency, amount: amount))
            }
        }
        return SimSummary(total: cards.count,
                          attention: cards.filter(\.needsAttention).count,
                          dataLeftGB: data,
                          balances: balances)
    }
}
