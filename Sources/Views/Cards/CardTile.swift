import SwiftUI

/// 一张号码卡：号码、余额、流量、保号日与三顆常用动作。
struct CardTile: View {
    let card: SimCard
    var onQuick: () -> Void
    var onCheck: () -> Void
    var onRecharge: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void
    var onCopy: () -> Void

    @State private var revealed = false

    init(card: SimCard,
         onQuick: @escaping () -> Void,
         onCheck: @escaping () -> Void,
         onRecharge: @escaping () -> Void,
         onEdit: @escaping () -> Void,
         onDelete: @escaping () -> Void,
         onCopy: @escaping () -> Void) {
        self.card = card
        self.onQuick = onQuick
        self.onCheck = onCheck
        self.onRecharge = onRecharge
        self.onEdit = onEdit
        self.onDelete = onDelete
        self.onCopy = onCopy
    }

    private var statusColor: Color {
        switch card.status {
        case .ok: return Theme.ok
        case .low: return Theme.danger
        case .due: return Theme.amber
        case .stopped: return Theme.muted
        }
    }

    private var lowBalance: Bool {
        card.balance < card.lowBalanceThreshold
    }

    private var dueChip: (text: String, tint: Color, background: Color) {
        guard let card_days = card.daysToKeepAlive else {
            return ("未设日期", Theme.muted, Theme.paper2)
        }
        if card_days < 0 {
            return ("已过期 \(-card_days) 天", Theme.danger, Theme.dangerSoft)
        }
        if card_days == 0 {
            return ("今天到期", Theme.danger, Theme.dangerSoft)
        }
        if card_days <= SimLimits.dueSoonDays {
            return ("\(card_days) 天后", Theme.amber, Theme.amberSoft)
        }
        return ("\(card_days) 天后", Theme.muted, Theme.paper2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            numberRow
            panel
            metaRows
            actions
            footer
        }
        .padding(.horizontal, 14)
        .padding(.top, 13)
        .padding(.bottom, 10)
        .background(RoundedRectangle(cornerRadius: 18).fill(Theme.card))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Theme.line, lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(statusColor)
                .frame(width: 3)
                .padding(.vertical, 14)
                .padding(.leading, 0)
        }
        .opacity(card.stopped ? 0.84 : 1)
        .shadow(color: Color.black.opacity(0.05), radius: 10, y: 6)
    }

    // MARK: - 头部

    private var header: some View {
        HStack(spacing: 8) {
            Text(card.displayLabel)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.teal)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 6).fill(Theme.tealSoft))

            HStack(spacing: 5) {
                Circle()
                    .fill(Color(hex: card.carrier.colorHex))
                    .frame(width: 7, height: 7)
                Text(card.carrier.name)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.ink2)
                Text("· \(card.carrier.region.label)")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)

            Spacer(minLength: 4)
            StatusPill(status: card.status)
        }
    }

    // MARK: - 号码行

    private var numberRow: some View {
        HStack(spacing: 6) {
            Text(revealed ? Phone.full(card.number) : Phone.masked(card.number))
                .font(Theme.mono(20, weight: .bold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .textSelection(.enabled)

            Spacer(minLength: 2)

            Button {
                revealed.toggle()
            } label: {
                Image(systemName: revealed ? "eye.slash" : "eye")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
                    .frame(width: 30, height: 30)
                    .background(RoundedRectangle(cornerRadius: 9).fill(Theme.card2))
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)

            Button(action: onCopy) {
                HStack(spacing: 4) {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 12, weight: .semibold))
                    Text("复制")
                        .font(.system(size: 11.5, weight: .semibold))
                }
                .foregroundStyle(Theme.ink2)
                .padding(.horizontal, 8)
                .frame(height: 30)
                .background(RoundedRectangle(cornerRadius: 9).fill(Theme.card2))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 10)
    }

    // MARK: - 余额与流量

    private var panel: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text("话费余额")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.muted)
                Text(Money.exact(card.balance, currency: card.currency))
                    .font(Theme.mono(21, weight: .bold))
                    .foregroundStyle(lowBalance ? Theme.danger : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("警戒线 \(Money.exact(card.lowBalanceThreshold, currency: card.currency))")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("剩余流量")
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.muted)
                    Text("\(Money.gigabytes(card.dataLeftGB)) / \(card.dataTotalGB > 0 ? Money.gigabytes(card.dataTotalGB) : "—") GB")
                        .font(Theme.mono(11.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                }
                DataBar(percent: card.dataPercent)
                    .padding(.top, 7)
                Text(dataCaption)
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 13).fill(Theme.card2))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(Theme.rule, lineWidth: 1))
        .padding(.top, 11)
    }

    private var dataCaption: String {
        if let percent = card.dataPercent {
            return "剩余 \(Int(percent.rounded()))% · 套餐 \(Money.gigabytes(card.dataTotalGB)) GB"
        }
        if card.dataLeftGB > 0 {
            return "剩余 \(Money.gigabytes(card.dataLeftGB)) GB"
        }
        return "未记录流量"
    }

    // MARK: - 元信息

    private var metaRows: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "clock")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 2)
                HStack(spacing: 3) {
                    Text("月租")
                        .foregroundStyle(Theme.ink2)
                    Text(card.monthlyFee > 0 ? Money.exact(card.monthlyFee, currency: card.currency) : "—")
                        .font(Theme.mono(12, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text("· 下次扣费/保号")
                        .foregroundStyle(Theme.ink2)
                    Text(card.keepAliveDate.map { DateText.monthDay($0) } ?? "未设")
                        .font(Theme.mono(12, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(dueChip.text)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(dueChip.tint)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 5).fill(dueChip.background))
                }
                .font(.system(size: 12.5))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }

            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "tag")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 2)
                Text("绑定：\(card.boundTo.isEmpty ? "未备注用途" : card.boundTo)")
                    .font(.system(size: 12.5, weight: card.boundTo.isEmpty ? .regular : .semibold))
                    .foregroundStyle(card.boundTo.isEmpty ? Theme.muted : Theme.ink)
                    .lineLimit(2)
            }
        }
        .padding(.top, 10)
    }

    // MARK: - 动作

    private var actions: some View {
        HStack(spacing: 7) {
            actionButton(title: "记一笔", icon: "square.and.pencil", style: .primary, action: onQuick)
            actionButton(title: "查余额", icon: "magnifyingglass", style: .ghost, action: onCheck)
            actionButton(title: "充值", icon: "creditcard", style: .gold, action: onRecharge)
        }
        .padding(.top, 12)
    }

    private enum ActionStyle {
        case primary
        case ghost
        case gold
    }

    private func actionButton(title: String, icon: String, style: ActionStyle, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(.system(size: 12.5, weight: .bold))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .foregroundStyle(foreground(style))
            .background(background(style))
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(border(style), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private func foreground(_ style: ActionStyle) -> Color {
        switch style {
        case .primary: return Theme.paper
        case .ghost: return Theme.ink
        case .gold: return Theme.gold
        }
    }

    private func background(_ style: ActionStyle) -> AnyShapeStyle {
        switch style {
        case .primary:
            return AnyShapeStyle(LinearGradient(colors: [Theme.teal, Theme.teal2],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing))
        case .ghost:
            return AnyShapeStyle(Theme.card)
        case .gold:
            return AnyShapeStyle(Theme.goldSoft)
        }
    }

    private func border(_ style: ActionStyle) -> Color {
        switch style {
        case .primary: return .clear
        case .ghost: return Theme.line
        case .gold: return Theme.gold.opacity(0.42)
        }
    }

    // MARK: - 底部

    private var footer: some View {
        HStack {
            Text("更新于 \(DateText.stamp(card.updatedAt))")
                .font(.system(size: 10.5))
                .foregroundStyle(Theme.muted)
            Spacer(minLength: 6)
            Button("编辑", action: onEdit)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.ink2)
            Button("删除", action: onDelete)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.danger)
        }
        .buttonStyle(.plain)
        .padding(.top, 8)
        .overlay(alignment: .top) {
            DashedLine(color: Theme.line)
        }
        .padding(.top, 9)
    }
}
