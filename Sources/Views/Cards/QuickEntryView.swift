import SwiftUI

/// 「记一笔」：只更新余额与剩余流量，不碰别的字段。
struct QuickEntryView: View {
    let card: SimCard

    @EnvironmentObject private var store: CardStore
    @Environment(\.dismiss) private var dismiss

    @State private var balanceText: String
    @State private var dataText: String
    @State private var errorText: String = ""

    private let feeDeltas: [Double] = [-10, -5, -1, 1, 5, 10]
    private let dataDeltas: [Double] = [-5, -1, -0.5, 0.5, 1, 5]

    init(card: SimCard) {
        self.card = card
        _balanceText = State(initialValue: String(format: "%.2f", card.balance))
        _dataText = State(initialValue: Self.text(card.dataLeftGB))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cardRow

                    VStack(alignment: .leading, spacing: 8) {
                        Text("话费余额（\(card.currency.symbol)）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.ink2)
                        TextField("0.00", text: $balanceText)
                            .keyboardType(.decimalPad)
                            .font(Theme.mono(19, weight: .bold))
                            .padding(.horizontal, 12)
                            .frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
                        quickRow(feeDeltas, unit: card.currency.symbol) { delta in
                            balanceText = adjusted(balanceText, delta: delta, min: 0, max: nil, decimals: 2)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("剩余流量（GB）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.ink2)
                        TextField("0", text: $dataText)
                            .keyboardType(.decimalPad)
                            .font(Theme.mono(19, weight: .bold))
                            .padding(.horizontal, 12)
                            .frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
                        quickRow(dataDeltas, unit: "GB") { delta in
                            dataText = adjusted(dataText, delta: delta, min: 0,
                                                max: card.dataTotalGB > 0 ? card.dataTotalGB : nil,
                                                decimals: 1)
                        }
                        if card.dataTotalGB > 0 {
                            Text("套餐总量 \(Money.gigabytes(card.dataTotalGB)) GB，记的数不能超过它。")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.muted)
                        }
                    }

                    if !errorText.isEmpty {
                        Text(errorText)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Theme.danger)
                    }

                    Button {
                        save()
                    } label: {
                        Text("保存更新")
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .foregroundStyle(Theme.paper)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.teal))
                    }
                    .buttonStyle(.plain)

                    Text("只改这一张卡的余额和流量，「更新于」会记下现在的时间。")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("记一笔 · 余额 / 流量")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .presentationDetents([.large])
    }

    private var cardRow: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(card.displayLabel)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.teal)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Theme.tealSoft))
                    Circle()
                        .fill(Color(hex: card.carrier.colorHex))
                        .frame(width: 6, height: 6)
                    Text("\(card.carrier.name) · \(card.carrier.region.label)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                }
                Text(Phone.full(card.number))
                    .font(Theme.mono(16, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 4)
            Text(Money.exact(card.balance, currency: card.currency))
                .font(Theme.mono(14, weight: .semibold))
                .foregroundStyle(Theme.ink2)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card2))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.rule, lineWidth: 1))
    }

    private func quickRow(_ deltas: [Double], unit: String, action: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 6) {
            ForEach(deltas, id: \.self) { delta in
                Button {
                    action(delta)
                } label: {
                    Text("\(delta > 0 ? "+" : "")\(Self.text(delta))")
                        .font(Theme.mono(12, weight: .bold))
                        .foregroundStyle(Theme.ink2)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Theme.card))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func adjusted(_ text: String, delta: Double, min: Double, max: Double?, decimals: Int) -> String {
        let current = Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0
        var next = current + delta
        if next < min { next = min }
        if let max, next > max { next = max }
        return String(format: "%.\(decimals)f", next)
    }

    private func save() {
        let balance = Double(balanceText.replacingOccurrences(of: ",", with: ".")) ?? 0
        let data = Double(dataText.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard balance >= 0, data >= 0 else {
            errorText = "余额和流量都不能为负数"
            return
        }
        if card.dataTotalGB > 0, data > card.dataTotalGB {
            errorText = "剩余流量不能大于套餐总流量（\(Money.gigabytes(card.dataTotalGB)) GB）"
            return
        }
        store.updateReading(id: card.id, balance: balance, dataLeftGB: data)
        dismiss()
    }

    private static func text(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.05 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.1f", value)
    }
}
