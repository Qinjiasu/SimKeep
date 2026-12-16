import SwiftUI

/// 顶部品牌行：SIM 小图标、标题、副题，右侧挂一个 PRO / FREE 小章。
struct AppHeader<Accessory: View>: View {
    let title: String
    let subtitle: String
    let accessory: Accessory

    init(title: String, subtitle: String, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [Color(hex: "11463A"), Color(hex: "07211A")],
                                         startPoint: .topLeading,
                                         endPoint: .bottomTrailing))
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                Image(systemName: "simcard.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(hex: "D9B155"))
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.display(24, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .tracking(0.6)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)
            accessory
        }
    }
}

extension AppHeader where Accessory == EmptyView {
    init(title: String, subtitle: String) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

/// 右上角的 PRO / FREE 小章。
struct ProChip: View {
    let isPro: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(isPro ? "PRO" : "FREE")
                .font(Theme.mono(12, weight: .bold))
                .tracking(1)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .foregroundStyle(isPro ? Color(hex: "241D14") : Theme.muted)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(isPro
                              ? AnyShapeStyle(LinearGradient(colors: [Theme.proGoldSoft, Theme.proGold],
                                                             startPoint: .top,
                                                             endPoint: .bottom))
                              : AnyShapeStyle(Theme.card))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(isPro ? Theme.proGold : Theme.line, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

/// 筛选条上的一颗胶囊按钮。
struct FilterChip: View {
    let title: String
    let count: Int
    let isOn: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Text("\(count)")
                    .font(Theme.mono(11, weight: .semibold))
                    .foregroundStyle(isOn ? Theme.paper.opacity(0.75) : Theme.muted)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 7)
            .foregroundStyle(isOn ? Theme.paper : Theme.ink2)
            .background(Capsule().fill(isOn ? Theme.ink : Theme.card))
            .overlay(Capsule().stroke(isOn ? Color.clear : Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

/// 小标题：等宽字距，下面一条细线。
struct SectionLabel: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.mono(11, weight: .medium))
                .tracking(1.8)
                .foregroundStyle(Theme.muted)
            Spacer(minLength: 8)
            if let trailing {
                Text(trailing)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
    }
}

/// 状态小胶囊：正常 / 低余额 / 待保号 / 已停机。
struct StatusPill: View {
    let status: SimStatus

    private var tint: Color {
        switch status {
        case .ok: return Theme.ok
        case .low: return Theme.danger
        case .due: return Theme.amber
        case .stopped: return Theme.muted
        }
    }

    private var background: Color {
        switch status {
        case .ok: return Theme.okSoft
        case .low: return Theme.dangerSoft
        case .due: return Theme.amberSoft
        case .stopped: return Theme.paper2
        }
    }

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(tint).frame(width: 6, height: 6)
            Text(status.label)
                .font(.system(size: 11.5, weight: .bold))
                .lineLimit(1)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(background))
    }
}

/// 一条细虚线，像卡面上的分隔。
struct DashedLine: View {
    var color: Color = Theme.line

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0.5))
                path.addLine(to: CGPoint(x: proxy.size.width, y: 0.5))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        }
        .frame(height: 1)
    }
}

/// 流量进度条：绿 → 琥珀 → 红。
struct DataBar: View {
    let percent: Double?
    var height: CGFloat = 6

    private var fill: LinearGradient {
        guard let percent else {
            return LinearGradient(colors: [Theme.teal, Theme.teal2], startPoint: .leading, endPoint: .trailing)
        }
        if percent < 15 {
            return LinearGradient(colors: [Theme.danger, Color(hex: "DE6B5D")], startPoint: .leading, endPoint: .trailing)
        }
        if percent < 40 {
            return LinearGradient(colors: [Theme.amber, Color(hex: "E0A13C")], startPoint: .leading, endPoint: .trailing)
        }
        return LinearGradient(colors: [Theme.teal, Theme.teal2], startPoint: .leading, endPoint: .trailing)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.paper2)
                Capsule()
                    .fill(fill)
                    .frame(width: proxy.size.width * CGFloat(min(100, max(0, percent ?? 0)) / 100))
            }
        }
        .frame(height: height)
    }
}

/// 底部一行安静小字，含常驻的 @Qgg1688 入口。
struct XFooter: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 8) {
            Button {
                if let url = URL(string: AppLinks.xProfile) {
                    openURL(url)
                }
            } label: {
                HStack(spacing: 7) {
                    Text("𝕏").font(.system(size: 15, weight: .bold))
                    Text("Follow").font(.system(size: 13.5))
                    Text("@Qgg1688").font(Theme.mono(13.5, weight: .bold))
                    Text("on X").font(.system(size: 13.5))
                }
                .foregroundStyle(Theme.ink2)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Theme.card))
                .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)

            Text("号码只存在这台 iPhone 上 · 不采集银行卡、不联网")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
    }
}

/// 底部黑色提示条，用来确认「已复制」「已保存」。
struct HintToast: View {
    let text: String
    var onClose: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.paper.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .padding(.vertical, 10)
        .foregroundStyle(Theme.paper)
        .background(Capsule().fill(Theme.ink))
        .shadow(color: .black.opacity(0.22), radius: 12, y: 6)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
}

/// 「运营商官方渠道」这类提醒用的小黄条。
struct WarningLine: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .bold))
            Text(text)
                .font(.system(size: 12))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Theme.amber)
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 11).fill(Theme.amberSoft))
    }
}
