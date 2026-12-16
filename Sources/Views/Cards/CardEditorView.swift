import SwiftUI

/// 新增 / 编辑一个号码。只登记台账字段，没有任何银行卡或密码的位置。
struct CardEditorView: View {
    let card: SimCard?

    @EnvironmentObject private var store: CardStore
    @Environment(\.dismiss) private var dismiss

    @State private var label: String
    @State private var number: String
    @State private var carrier: Carrier
    @State private var currency: Currency
    @State private var balance: String
    @State private var dataLeft: String
    @State private var dataTotal: String
    @State private var monthlyFee: String
    @State private var threshold: String
    @State private var boundTo: String
    @State private var stopped: Bool
    @State private var hasKeepAlive: Bool
    @State private var keepAlive: Date
    @State private var errorText: String = ""
    @State private var showDeleteConfirm = false

    private let labelPresets = ["主号", "副卡", "工作号", "HK保号", "注册专用", "流量卡"]

    init(card: SimCard?) {
        self.card = card
        _label = State(initialValue: card?.label ?? "")
        _number = State(initialValue: card.map { Phone.digits($0.number) } ?? "")
        _carrier = State(initialValue: card?.carrier ?? .cmcc)
        _currency = State(initialValue: card?.currency ?? .cny)
        _balance = State(initialValue: card.map { Self.text($0.balance) } ?? "")
        _dataLeft = State(initialValue: card.map { Self.text($0.dataLeftGB) } ?? "0")
        _dataTotal = State(initialValue: card.map { Self.text($0.dataTotalGB) } ?? "0")
        _monthlyFee = State(initialValue: card.map { Self.text($0.monthlyFee) } ?? "")
        _threshold = State(initialValue: card.map { Self.text($0.lowBalanceThreshold) } ?? "10")
        _boundTo = State(initialValue: card?.boundTo ?? "")
        _stopped = State(initialValue: card?.stopped ?? false)
        _hasKeepAlive = State(initialValue: card?.keepAliveDate != nil)
        _keepAlive = State(initialValue: card?.keepAliveDate ?? DateText.addDays(DateText.today(), 30))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    labelField
                    numberField

                    HStack(alignment: .top, spacing: 10) {
                        carrierField
                        regionField
                    }

                    HStack(alignment: .top, spacing: 10) {
                        currencyField
                        moneyField(title: "当前话费余额", text: $balance, placeholder: "0.00")
                    }

                    HStack(alignment: .top, spacing: 10) {
                        numberField(title: "剩余流量（GB）", text: $dataLeft)
                        numberField(title: "套餐总量（GB）", text: $dataTotal, placeholder: "0 = 不设总量")
                    }

                    HStack(alignment: .top, spacing: 10) {
                        moneyField(title: "月租 / 保号费", text: $monthlyFee, placeholder: "0.00")
                        moneyField(title: "低余额警戒线", text: $threshold, placeholder: "10.00")
                    }

                    keepAliveField
                    boundField

                    Toggle(isOn: $stopped) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("手动标记为「已停机」")
                                .font(.system(size: 14))
                            Text("不打开则按余额与日期自动判断状态")
                                .font(.system(size: 11.5))
                                .foregroundStyle(Theme.muted)
                        }
                    }
                    .tint(Theme.teal)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card2))

                    if !errorText.isEmpty {
                        Text(errorText)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Theme.danger)
                    }

                    VStack(spacing: 9) {
                        Button {
                            save()
                        } label: {
                            Text(card == nil ? "保存号码" : "保存修改")
                                .font(.system(size: 16, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .foregroundStyle(Theme.paper)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.teal))
                        }
                        .buttonStyle(.plain)

                        if let card {
                            Button {
                                showDeleteConfirm = true
                            } label: {
                                Label("删除这个号码", systemImage: "trash")
                                    .font(.system(size: 14, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .foregroundStyle(Theme.danger)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.dangerSoft))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 4)

                    Text("SimKeep 不采集、不存储任何银行卡、信用卡、支付密码或运营商服务密码。这里的字段就是全部。")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle(card == nil ? "新增号码" : "编辑号码")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                }
            }
            .alert("删除这个号码？", isPresented: $showDeleteConfirm) {
                Button("删除", role: .destructive) {
                    if let card {
                        store.delete(card.id)
                    }
                    dismiss()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("余额、流量、保号日期和备忘都会一起删掉，不能恢复。")
            }
        }
    }

    // MARK: - 字段

    private var labelField: some View {
        VStack(alignment: .leading, spacing: 7) {
            fieldLabel("备注标签")
            TextField("例如：主号 / HK保号 / 注册专用", text: $label)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(labelPresets, id: \.self) { preset in
                        Button {
                            label = preset
                        } label: {
                            Text(preset)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(label == preset ? Theme.teal : Theme.ink2)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(label == preset ? Theme.tealSoft : Theme.card))
                                .overlay(Capsule().stroke(label == preset ? Color.clear : Theme.line, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var numberField: some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("手机号码")
            TextField("例如 138 0013 8000 或 5123 4567", text: $number)
                .keyboardType(.phonePad)
                .font(Theme.mono(16, weight: .semibold))
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
            Text("只存号码本身，用来复制、发短信查余额和充值，不会自动拨号。")
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
        }
    }

    private var carrierField: some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("运营商")
            Menu {
                Section("国内运营商") {
                    ForEach(Carrier.mainlandOptions) { item in
                        Button(item.name + (item.hotline.map { " · \($0)" } ?? "")) { pick(item) }
                    }
                }
                Section("香港 / 海外") {
                    ForEach(Carrier.overseasOptions) { item in
                        Button(item.name) { pick(item) }
                    }
                }
            } label: {
                HStack {
                    Text(carrier.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
            }
        }
    }

    private var regionField: some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("地区（随运营商）")
            Text(carrier.region.label)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(Theme.ink2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card2))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.rule, lineWidth: 1))
        }
    }

    private var currencyField: some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("币种")
            Menu {
                ForEach(Currency.allCases) { item in
                    Button(item.pickerTitle) { currency = item }
                }
            } label: {
                HStack {
                    Text(currency.pickerTitle)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
            }
        }
    }

    private var keepAliveField: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                fieldLabel("下次扣费 / 保号日")
                Spacer()
                Toggle("", isOn: $hasKeepAlive)
                    .labelsHidden()
                    .tint(Theme.teal)
            }

            if hasKeepAlive {
                DatePicker("日期", selection: $keepAlive, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .font(.system(size: 13.5))
                HStack(spacing: 6) {
                    ForEach([7, 15, 30, 90], id: \.self) { days in
                        Button {
                            keepAlive = DateText.addDays(DateText.today(), days)
                        } label: {
                            Text("\(days) 天后")
                                .font(Theme.mono(11.5, weight: .semibold))
                                .foregroundStyle(Theme.ink2)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Theme.card))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
                Text("不设日期时，「待保号」判断与保号提醒都不启用。")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
            }
        }
    }

    private var boundField: some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("绑定用途备忘")
            TextField("例如：X · 银行预留 · Apple ID", text: $boundTo)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
        }
    }

    private func moneyField(title: String, text: Binding<String>, placeholder: String = "0.00") -> some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel("\(title)（\(currency.symbol)）")
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .font(Theme.mono(15, weight: .semibold))
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
        }
    }

    private func numberField(title: String, text: Binding<String>, placeholder: String = "0") -> some View {
        VStack(alignment: .leading, spacing: 5) {
            fieldLabel(title)
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .font(Theme.mono(15, weight: .semibold))
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Theme.ink2)
    }

    // MARK: - 动作

    private func pick(_ item: Carrier) {
        let wasNew = card == nil
        carrier = item
        if wasNew {
            switch item.region {
            case .mainland: currency = .cny
            case .hk: currency = .hkd
            case .overseas: currency = .usd
            }
        }
    }

    private func save() {
        let digits = Phone.digits(number)
        guard digits.count >= 5, digits.count <= 15 else {
            errorText = "请填写有效的手机号码（5–15 位数字）"
            return
        }
        let balanceValue = Self.value(balance)
        let dataLeftValue = Self.value(dataLeft)
        let dataTotalValue = Self.value(dataTotal)
        let feeValue = Self.value(monthlyFee)
        let thresholdValue = Self.value(threshold)

        guard balanceValue >= 0, feeValue >= 0, thresholdValue >= 0 else {
            errorText = "余额、月租和警戒线都不能为负数"
            return
        }
        guard dataLeftValue >= 0, dataTotalValue >= 0 else {
            errorText = "流量不能为负数"
            return
        }
        guard dataTotalValue <= 0 || dataLeftValue <= dataTotalValue else {
            errorText = "剩余流量不能大于套餐总流量"
            return
        }

        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        var updated = card ?? SimCard()
        updated.label = trimmedLabel
        updated.number = digits
        updated.carrier = carrier
        updated.currency = currency
        updated.balance = (balanceValue * 100).rounded() / 100
        updated.dataLeftGB = (dataLeftValue * 10).rounded() / 10
        updated.dataTotalGB = (dataTotalValue * 10).rounded() / 10
        updated.monthlyFee = (feeValue * 100).rounded() / 100
        updated.lowBalanceThreshold = (thresholdValue * 100).rounded() / 100
        updated.keepAliveDate = hasKeepAlive ? DateText.startOfDay(keepAlive) : nil
        updated.boundTo = boundTo.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.stopped = stopped
        updated.updatedAt = Date()

        if card == nil {
            updated.isDemo = false
            updated.createdAt = Date()
            store.add(updated)
        } else {
            store.update(updated)
        }
        dismiss()
    }

    // MARK: - 小工具

    private static func text(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.005 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.2f", value)
    }

    private static func value(_ raw: String) -> Double {
        let cleaned = raw.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned.trimmingCharacters(in: .whitespaces)) ?? 0
    }
}
