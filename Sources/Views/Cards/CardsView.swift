import SwiftUI
import UIKit

/// 主页：号码总览、筛选、号码卡列表与新增。
struct CardsView: View {
    @EnvironmentObject private var store: CardStore
    @EnvironmentObject private var storeManager: StoreManager

    @AppStorage("simkeep.tip.dismissed") private var tipDismissed = false
    /// 分享卡上一次露面的时间：三天内不再打扰。
    @AppStorage("simkeep.shareNudge.shownAt") private var shareNudgeShownAt: Double = 0

    @State private var filter: CardFilter = .all
    @State private var sheet: CardSheet?
    @State private var showPaywall = false
    @State private var paywallReason = ""
    @State private var deleteTarget: SimCard?
    @State private var toastText: String?
    @State private var toastTask: Task<Void, Never>?
    @State private var shareItems: ShareItems?
    @State private var showShareNudge = false

    private var summary: SimSummary {
        store.summary()
    }

    private var visibleCards: [SimCard] {
        store.sorted(filter: filter)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.paper.ignoresSafeArea()

            VStack(spacing: 0) {
                AppHeader(title: "SimKeep", subtitle: "多号在网 · 话费流量管家") {
                    HStack(spacing: 7) {
                        ThemeToggleButton(size: 30, corner: 7)
                        ProChip(isPro: storeManager.isPro) {
                            if !storeManager.isPro {
                                openPaywall("解锁无限号码与本地提醒")
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 8)
                .background(Theme.paper)

                ScrollView {
                    VStack(spacing: 13) {
                        SummaryCard(summary: summary)

                    if showShareNudge {
                        shareNudgeCard
                    }

                    if !tipDismissed {
                        tipBar
                    }

                    filterRow

                    addButton

                    LazyVStack(spacing: 12) {
                        ForEach(visibleCards) { card in
                            CardTile(card: card,
                                     onQuick: { sheet = .quick(card) },
                                     onCheck: { sheet = .check(card) },
                                     onRecharge: { sheet = .recharge(card) },
                                     onEdit: { sheet = .editor(card) },
                                     onDelete: { deleteTarget = card },
                                     onCopy: { copyNumber(card) })
                        }
                    }

                    if store.cards.isEmpty {
                        emptyState
                    } else if visibleCards.isEmpty {
                        filteredEmptyState
                    }

                    privacyCard

                    XFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 100)
            }
            .clipped()
            .scrollIndicators(.hidden)
            }

            if let toastText {
                HintToast(text: toastText, onClose: hideToast)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: toastText)
        .sheet(item: $sheet) { item in
            sheetContent(item)
                .appAppearance()
        }
        .sheet(isPresented: $showPaywall) {
            ProPaywallView(reason: paywallReason)
                .appAppearance()
        }
        .sheet(item: $shareItems) { payload in
            ActivityShareSheet(items: payload.items)
                .appAppearance()
        }
        .onChange(of: store.lastSavedAt) { _, saved in
            guard saved != nil else { return }
            let now = Date().timeIntervalSince1970
            guard now - shareNudgeShownAt > 3 * 86_400 else { return }
            shareNudgeShownAt = now
            withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                showShareNudge = true
            }
        }
        .alert("删除这个号码？",
               isPresented: Binding(get: { deleteTarget != nil },
                                    set: { if !$0 { deleteTarget = nil } })) {
            Button("删除", role: .destructive) {
                if let card = deleteTarget {
                    store.delete(card.id)
                    showToast("已删除「\(card.displayLabel)」")
                }
                deleteTarget = nil
            }
            Button("取消", role: .cancel) { deleteTarget = nil }
        } message: {
            Text("余额、流量、保号日期和绑定备忘都会一起删掉，不能恢复。")
        }
    }

    // MARK: - 零件

    /// 记完一笔之后递上来的分享卡：自愿转发，关掉也不会少任何功能。
    private var shareNudgeCard: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Theme.tealSoft)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.teal)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 7) {
                Text("一起管好几张卡，就不容易欠费")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text("把这本多号台账分享给家人 / 朋友，谁都能少一次停机补号。")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    Button {
                        shareItems = ShareItems(items: [Invite.afterSavingCard])
                        dismissShareNudge()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 11, weight: .semibold))
                            Text("分享给家人 / 朋友")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundStyle(Theme.paper)
                        .padding(.horizontal, 11)
                        .frame(height: 30)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Theme.teal))
                    }
                    .buttonStyle(.plain)

                    Button {
                        dismissShareNudge()
                    } label: {
                        Text("先不用")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                            .padding(.horizontal, 8)
                            .frame(height: 30)
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)

            Button {
                dismissShareNudge()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关掉这张分享卡")
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 15).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Theme.teal.opacity(0.28), lineWidth: 1))
    }

    private var tipBar: some View {
        HStack(spacing: 8) {
            Text("点号码可看全号 · 「记一笔」更新余额与流量 · 查余额只发短信或打热线")
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button {
                tipDismissed = true
            } label: {
                Text("知道了")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.amber)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.amberSoft))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        )
    }

    private var filterRow: some View {
        HStack(spacing: 7) {
            ForEach(CardFilter.allCases) { item in
                FilterChip(title: item.label,
                           count: store.count(for: item),
                           isOn: filter == item) {
                    filter = item
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var addButton: some View {
        Button {
            startNewCard()
        } label: {
            HStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(Theme.teal)
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 22, height: 22)

                Text("新增号码")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)

                Spacer(minLength: 4)

                Text(quotaText)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.line, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            )
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 7) {
            Image(systemName: "simcard")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.teal)
                .frame(width: 54, height: 54)
                .background(RoundedRectangle(cornerRadius: 16).fill(Theme.tealSoft))
            Text("还没有登记号码")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.ink)
            Text("把名下的手机号、保号卡登记进来，余额、流量和扣费日期一屏看清。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            Button {
                startNewCard()
            } label: {
                Text("新增号码")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.paper)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Theme.teal))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        )
    }

    private var filteredEmptyState: some View {
        VStack(spacing: 7) {
            Text("这个分类下没有号码")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.ink)
            Text("换个筛选看看，或把漏掉的号码补进来。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
            Button {
                filter = .all
            } label: {
                Text("看全部号码")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Theme.teal)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Theme.tealSoft))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        )
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.teal)
                Text("隐私与合规承诺")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            ForEach(["只记录号码、话费、流量、月租日期与用途备忘",
                     "坚决不存银行卡、信用卡、支付密码或运营商服务密码",
                     "数据只保存在这台 iPhone，不上传服务器"], id: \.self) { line in
                HStack(alignment: .top, spacing: 6) {
                    Circle()
                        .fill(Theme.teal.opacity(0.6))
                        .frame(width: 4, height: 4)
                        .padding(.top, 6)
                    Text(line)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 15).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Theme.line, lineWidth: 1))
    }

    private var quotaText: String {
        if storeManager.isPro { return "不限号码" }
        if store.freeSlotsLeft > 0 { return "免费版再可加 \(store.freeSlotsLeft) 个" }
        return "免费额度已满"
    }

    // MARK: - 动作

    private func dismissShareNudge() {
        withAnimation(.easeOut(duration: 0.2)) {
            showShareNudge = false
        }
    }

    @ViewBuilder
    private func sheetContent(_ item: CardSheet) -> some View {
        switch item {
        case .editor(let card):
            CardEditorView(card: card)
        case .quick(let card):
            QuickEntryView(card: card)
        case .check(let card):
            CheckBalanceView(card: card)
        case .recharge(let card):
            RechargeView(card: card)
        }
    }

    private func startNewCard() {
        if store.canAddCard(isPro: storeManager.isPro) {
            sheet = .editor(nil)
        } else {
            openPaywall("免费版最多 \(SimLimits.freeCards) 个号码")
        }
    }

    private func openPaywall(_ reason: String) {
        paywallReason = reason
        showPaywall = true
    }

    private func copyNumber(_ card: SimCard) {
        UIPasteboard.general.string = Phone.digits(card.number)
        showToast("已复制 \(Phone.full(card.number))")
    }

    private func showToast(_ text: String) {
        toastTask?.cancel()
        withAnimation {
            toastText = text
        }
        toastTask = Task {
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation { toastText = nil }
            }
        }
    }

    private func hideToast() {
        toastTask?.cancel()
        withAnimation { toastText = nil }
    }
}

/// 所有会从主页弹出的表单。
enum CardSheet: Identifiable {
    case editor(SimCard?)
    case quick(SimCard)
    case check(SimCard)
    case recharge(SimCard)

    var id: String {
        switch self {
        case .editor(let card): return "editor-\(card?.id.uuidString ?? "new")"
        case .quick(let card): return "quick-\(card.id.uuidString)"
        case .check(let card): return "check-\(card.id.uuidString)"
        case .recharge(let card): return "recharge-\(card.id.uuidString)"
        }
    }
}

/// 深青绿总览卡：合计话费、号码总数、需关注、剩余流量。
struct SummaryCard: View {
    let summary: SimSummary

    private var primary: CurrencyTotal {
        summary.balances.first ?? CurrencyTotal(currency: .cny, amount: 0)
    }

    private var others: [CurrencyTotal] {
        Array(summary.balances.dropFirst())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("SIM OVERVIEW · 号码总览")
                    .font(Theme.mono(10, weight: .medium))
                    .tracking(1.5)
                    .foregroundStyle(Theme.heroMuted)
                Spacer(minLength: 6)
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 10.5))
                    Text("零银行卡 · 零风控")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(Color(hex: "BFEBDD"))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color(hex: "78E1C4").opacity(0.12)))
                .overlay(Capsule().stroke(Color(hex: "78E1C4").opacity(0.26), lineWidth: 1))
            }

            Text("总剩余话费")
                .font(.system(size: 11.5))
                .tracking(0.6)
                .foregroundStyle(Theme.heroMuted)
                .padding(.top, 12)

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(Money.exact(primary.amount, currency: primary.currency))
                    .font(Theme.mono(32, weight: .bold))
                    .foregroundStyle(Theme.heroText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                ForEach(others) { item in
                    Text("另有 \(Money.exact(item.amount, currency: item.currency))")
                        .font(Theme.mono(13, weight: .semibold))
                        .foregroundStyle(Color(hex: "BFE3D6"))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 0) {
                stat(label: "号码总数", value: "\(summary.total)", unit: "个")
                    .frame(maxWidth: .infinity, alignment: .leading)
                stat(label: "需关注", value: "\(summary.attention)", unit: "个", hot: summary.attention > 0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Color.white.opacity(0.11))
                            .frame(width: 1)
                    }
                    .padding(.leading, 12)
                stat(label: "剩余流量", value: String(format: "%.1f", summary.dataLeftGB), unit: "GB")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Color.white.opacity(0.11))
                            .frame(width: 1)
                    }
                    .padding(.leading, 12)
            }
            .padding(.top, 13)
            .padding(.top, 11)
            .overlay(alignment: .top) {
                Rectangle().fill(Color.white.opacity(0.13)).frame(height: 1)
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(stops: [.init(color: Theme.heroTop, location: 0),
                                             .init(color: Theme.heroMid, location: 0.58),
                                             .init(color: Theme.heroBottom, location: 1)],
                                     startPoint: .topLeading,
                                     endPoint: .bottomTrailing))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color(hex: "0A2821").opacity(0.28), radius: 18, y: 10)
    }

    private func stat(label: String, value: String, unit: String, hot: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 10.5))
                .foregroundStyle(Theme.heroMuted)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(Theme.mono(17, weight: .semibold))
                    .foregroundStyle(hot ? Theme.heroGold : Theme.heroText)
                Text(unit)
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.heroMuted)
            }
        }
    }
}
