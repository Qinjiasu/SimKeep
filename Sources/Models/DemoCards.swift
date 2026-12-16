import Foundation

/// 首次打开时装进去的三条示例号码：让用户先看到台账长什么样，随时可删。
///
/// 示例卡带 `isDemo` 标记：不计入免费额度，也不发本地提醒，
/// 免得刚装上就被「HK保号」的提醒打扰。
enum DemoCards {
    static func make(now: Date = Date()) -> [SimCard] {
        let today = DateText.startOfDay(now)
        return [
            SimCard(label: "主号",
                    number: "13800138000",
                    carrier: .cmcc,
                    currency: .cny,
                    balance: 56.80,
                    dataLeftGB: 12.4,
                    dataTotalGB: 30,
                    monthlyFee: 58,
                    keepAliveDate: DateText.addDays(today, 7),
                    lowBalanceThreshold: 20,
                    boundTo: "X · 微信 · 银行预留",
                    isDemo: true,
                    createdAt: now.addingTimeInterval(-3000),
                    updatedAt: now.addingTimeInterval(-60 * 60 * 5)),
            SimCard(label: "HK保号",
                    number: "51234567",
                    carrier: .cmhk,
                    currency: .hkd,
                    balance: 12.50,
                    dataLeftGB: 0.4,
                    dataTotalGB: 2,
                    monthlyFee: 8,
                    keepAliveDate: DateText.addDays(today, 4),
                    lowBalanceThreshold: 30,
                    boundTo: "X · Apple ID · Telegram",
                    isDemo: true,
                    createdAt: now.addingTimeInterval(-2000),
                    updatedAt: now.addingTimeInterval(-60 * 60 * 26)),
            SimCard(label: "工作号",
                    number: "18900189000",
                    carrier: .telecom,
                    currency: .cny,
                    balance: 23.50,
                    dataLeftGB: 2.1,
                    dataTotalGB: 20,
                    monthlyFee: 39,
                    keepAliveDate: DateText.addDays(today, 3),
                    lowBalanceThreshold: 10,
                    boundTo: "注册专用 · 备用机",
                    isDemo: true,
                    createdAt: now.addingTimeInterval(-1000),
                    updatedAt: now.addingTimeInterval(-60 * 60 * 51))
        ]
    }
}
