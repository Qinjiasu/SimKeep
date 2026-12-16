import SwiftUI
import UIKit

/// 微信 / 支付宝直充：SimKeep 只把号码交给你，充值在官方 App 里完成。
struct RechargeView: View {
    let card: SimCard

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var copied = false
    @State private var openedApp: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    numberBlock

                    HStack(spacing: 6) {
                        Image(systemName: copied ? "checkmark.circle.fill" : "info.circle")
                            .font(.system(size: 12))
                        Text(copied ? "号码已复制，去微信 / 支付宝粘贴充值即可" : "点下面按钮会复制号码并尝试打开对应 App")
                            .font(.system(size: 12))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(copied ? Theme.ok : Theme.muted)

                    payCard(app: .weChat)
                    payCard(app: .alipay)

                    if card.carrier.region != .mainland {
                        WarningLine(text: "香港 / 海外号码：微信、支付宝部分入口可能不支持跨境充值，建议改用运营商官方 App 或官网充值。")
                    }

                    Text("SimKeep 不收款、不存银行卡、不存支付密码。App 里没有付款入口，钱只在微信 / 支付宝的官方页面上支付；到账时间与优惠由运营商和支付平台决定。")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("微信 / 支付宝充话费")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .presentationDetents([.large])
    }

    private var numberBlock: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("充值号码（可长按选中）")
                    .font(.system(size: 10.5))
                    .tracking(0.4)
                    .foregroundStyle(Theme.muted)
                Text(Phone.full(card.number))
                    .font(Theme.mono(19, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 4)
            Button {
                copyNumber()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 11.5, weight: .semibold))
                    Text("复制号码")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(Theme.ink2)
                .padding(.horizontal, 10)
                .frame(height: 34)
                .background(RoundedRectangle(cornerRadius: 9).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.card2)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                )
        )
    }

    private enum PayApp {
        case weChat
        case alipay

        var title: String {
            switch self {
            case .weChat: return "微信充值"
            case .alipay: return "支付宝充值"
            }
        }

        var badge: String {
            switch self {
            case .weChat: return "微"
            case .alipay: return "支"
            }
        }

        var color: Color {
            switch self {
            case .weChat: return Color(hex: "1AAD19")
            case .alipay: return Color(hex: "1677FF")
            }
        }

        var steps: [String] {
            switch self {
            case .weChat:
                return ["复制号码后回到桌面，打开微信 → 我 → 服务 → 手机充值",
                        "粘贴号码 → 选择金额 → 微信支付"]
            case .alipay:
                return ["复制号码后回到桌面，打开支付宝 → 首页 → 充值中心",
                        "粘贴号码 → 选择金额 → 立即充值"]
            }
        }

        var url: URL? {
            switch self {
            case .weChat: return AppLinks.weChat
            case .alipay: return AppLinks.alipay
            }
        }
    }

    private func payCard(app: PayApp) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 9) {
                Text(app.badge)
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(RoundedRectangle(cornerRadius: 9).fill(app.color))
                Text(app.title)
                    .font(.system(size: 14.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 4)
                Button {
                    copyNumber()
                    openApp(app)
                } label: {
                    Text("复制 · 去\(app == .weChat ? "微信" : "支付宝")")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.teal)
                        .padding(.horizontal, 10)
                        .frame(height: 32)
                        .background(RoundedRectangle(cornerRadius: 9).fill(Theme.tealSoft))
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(app.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 6) {
                        Text("\(index + 1)")
                            .font(Theme.mono(10.5, weight: .bold))
                            .foregroundStyle(Theme.muted)
                            .frame(width: 12)
                        Text(step)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 1))
    }

    private func copyNumber() {
        UIPasteboard.general.string = Phone.digits(card.number)
        copied = true
    }

    private func openApp(_ app: PayApp) {
        guard let url = app.url else { return }
        if UIApplication.shared.canOpenURL(url) {
            openURL(url)
            openedApp = app.title
        } else {
            openedApp = nil
        }
    }
}
