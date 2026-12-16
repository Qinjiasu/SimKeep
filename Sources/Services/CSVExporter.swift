import Foundation

/// 把号码台账导出成 CSV（Pro 功能）。
///
/// 只导出号码与台账字段；文件里不会出现任何银行卡、密码，
/// 因为 App 本来就没有存这些。
enum CSVExporter {
    static let header = [
        "标签", "号码", "运营商", "地区", "币种", "话费余额", "剩余流量GB",
        "套餐总量GB", "月租", "下次扣费保号日", "低余额警戒线", "绑定用途", "状态", "更新时间"
    ]

    static func make(cards: [SimCard]) -> String {
        var lines: [String] = [header.joined(separator: ",")]
        for card in cards {
            let row = [
                escape(card.displayLabel),
                escape(Phone.split(card.number).local.isEmpty ? card.number : Phone.full(card.number)),
                escape(card.carrier.name),
                escape(card.carrier.region.label),
                card.currency.code,
                Money.csv(card.balance),
                String(format: "%.1f", card.dataLeftGB),
                String(format: "%.1f", card.dataTotalGB),
                Money.csv(card.monthlyFee),
                card.keepAliveDate.map { DateText.day($0) } ?? "",
                Money.csv(card.lowBalanceThreshold),
                escape(card.boundTo),
                escape(card.status.label),
                DateText.day(card.updatedAt)
            ]
            lines.append(row.joined(separator: ","))
        }
        return lines.joined(separator: "\r\n") + "\r\n"
    }

    /// 写进临时目录，带 BOM，Excel / Numbers 双击就开。
    static func write(cards: [SimCard]) throws -> URL {
        let body = make(cards: cards)
        let name = "SimKeep-\(DateText.day(Date())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        var data = Data([0xEF, 0xBB, 0xBF])
        data.append(Data(body.utf8))
        try data.write(to: url, options: .atomic)
        return url
    }

    private static func escape(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains(",") || trimmed.contains("\"") || trimmed.contains("\n") else {
            return trimmed
        }
        let escaped = trimmed.replacingOccurrences(of: "\"", with: "\"\"")
        return "\"\(escaped)\""
    }
}
