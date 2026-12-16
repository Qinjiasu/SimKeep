import Foundation

/// 金额：币种符号 + 两位小数（话费余额习惯带分）。
enum Money {
    private static let enUS = Locale(identifier: "en_US")

    static func plain(_ value: Double) -> String {
        let magnitude = abs(value)
        let sign = value < 0 ? "-" : ""
        if abs(magnitude.rounded() - magnitude) < 0.005 {
            return sign + magnitude.formatted(.number.locale(enUS).precision(.fractionLength(0)))
        }
        return sign + magnitude.formatted(.number.locale(enUS).precision(.fractionLength(2)))
    }

    /// `¥56.80` / `HK$12.50`
    static func text(_ value: Double, currency: Currency) -> String {
        currency.symbol + plain(value)
    }

    /// 固定两位小数，用于余额这类要「像账单」的数字。
    static func exact(_ value: Double, currency: Currency) -> String {
        currency.symbol + String(format: "%.2f", value)
    }

    static func csv(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    /// 流量：一位小数，整数不带小数点。
    static func gigabytes(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.05 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.1f", value)
    }
}

/// 日期一律按设备本地日历，只比较「天」。
enum DateText {
    static var calendar: Calendar { Calendar.current }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func today() -> Date {
        startOfDay(Date())
    }

    /// `2026-12-16`，也是 CSV 里的写法。
    static func day(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// `12-18`
    static func monthDay(_ date: Date) -> String {
        let parts = calendar.dateComponents([.month, .day], from: date)
        return String(format: "%02d-%02d", parts.month ?? 0, parts.day ?? 0)
    }

    /// `12月18日`；不在今年则带上年份。
    static func label(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        let year = parts.year ?? 0
        if year != calendar.component(.year, from: Date()) {
            return "\(year)年\(month)月\(day)日"
        }
        return "\(month)月\(day)日"
    }

    /// `12-18 09:30`，卡片底部的「更新于」。
    static func stamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }

    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        calendar.dateComponents([.day], from: startOfDay(from), to: startOfDay(to)).day ?? 0
    }

    static func daysUntil(_ date: Date) -> Int {
        daysBetween(today(), date)
    }

    static func addDays(_ date: Date, _ days: Int) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }
}

/// 号码的显示与拆解：+86 / +852 / +853 单独认出来，其余原样按四位分组。
enum Phone {
    static func digits(_ raw: String) -> String {
        raw.filter { $0.isNumber }
    }

    static func split(_ raw: String) -> (code: String, local: String) {
        let d = digits(raw)
        if d.count == 13, d.hasPrefix("86") { return ("+86", String(d.dropFirst(2))) }
        if d.count == 11, d.hasPrefix("852") { return ("+852", String(dropFirst(d, 3))) }
        if d.count == 12, d.hasPrefix("853") { return ("+853", String(dropFirst(d, 3))) }
        if d.count == 13, d.hasPrefix("886") { return ("+886", String(dropFirst(d, 3))) }
        return ("", d)
    }

    private static func dropFirst(_ value: String, _ count: Int) -> String {
        String(value.dropFirst(count))
    }

    /// `+86 138 0013 8000`
    static func full(_ raw: String) -> String {
        let parts = split(raw)
        let local = parts.local
        let body: String
        switch local.count {
        case 11:
            body = "\(local.prefix(3)) \(local.dropFirst(3).prefix(4)) \(local.suffix(4))"
        case 8:
            body = "\(local.prefix(4)) \(local.suffix(4))"
        default:
            body = local
        }
        return parts.code.isEmpty ? body : "\(parts.code) \(body)"
    }

    /// `+86 138 •••• 8000`
    static func masked(_ raw: String) -> String {
        let parts = split(raw)
        let local = parts.local
        let body: String
        if local.count == 11 {
            body = "\(local.prefix(3)) •••• \(local.suffix(4))"
        } else if local.count == 8 {
            body = "\(local.prefix(2))••••\(local.suffix(2))"
        } else if local.count > 4 {
            body = "\(local.prefix(2))••••\(local.suffix(2))"
        } else {
            body = local
        }
        return parts.code.isEmpty ? body : "\(parts.code) \(body)"
    }
}
