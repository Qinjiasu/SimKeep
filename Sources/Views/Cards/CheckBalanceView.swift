import SwiftUI
import UIKit

/// 查余额：国内卡给短信指令与热线，港澳卡给官方 App / 官网的指路。
///
/// 全程只用运营商公开的查询短信、语音热线和官网，不涉及任何密码。
struct CheckBalanceView: View {
    let card: SimCard

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var showQuickEntry = false
    @State private var copiedCode: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    CardIdentityRow(card: card)

                    if card.carrier.region == .mainland {
                        mainlandContent
                    } else {
                        overseasContent
                    }

                    Button {
                        showQuickEntry = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 14, weight: .semibold))
                            Text(card.carrier.region == .mainland ? "收到回复，去记一笔" : "去记一笔余额 / 流量")
                                .font(.system(size: 15.5, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .foregroundStyle(Theme.paper)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.teal))
                    }
                    .buttonStyle(.plain)

                    Text("查询结果以运营商官方为准。SimKeep 只把指令和热线交给你，不读取运营商短信，也不需要服务密码。")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("查余额 · 官方渠道")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                }
            }
            .sheet(isPresented: $showQuickEntry) {
                QuickEntryView(card: card)
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - 国内

    private var mainlandContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("用这张卡的本机号码发一条查询短信（运营商查询短信免费），或在下面直接拨热线按语音提示查。收到回复后点最下方「去记一笔」把数字更新进来。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)

            if let feeCode = card.carrier.feeCode, let hotline = card.carrier.hotline {
                commandCard(title: "查话费", code: feeCode, note: card.carrier.feeNote,
                            hotline: hotline, smsBody: feeCode)
            }
            if let dataCode = card.carrier.dataCode, let hotline = card.carrier.hotline {
                commandCard(title: "查流量", code: dataCode, note: nil,
                            hotline: hotline, smsBody: dataCode)
            }

            WarningLine(text: "各省短信指令可能略有差异，请以运营商回复为准。全程只用短信指令与热线，不涉及任何密码或银行卡。")
        }
    }

    private func commandCard(title: String, code: String, note: String?, hotline: String, smsBody: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
                Spacer(minLength: 6)
                Text(code)
                    .font(Theme.mono(17, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text("→ \(hotline)")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
            }
            if let note {
                Text(note)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
            }
            HStack(spacing: 7) {
                miniButton(title: copiedCode == code ? "已复制" : "复制指令", icon: "doc.on.doc", tint: Theme.teal) {
                    UIPasteboard.general.string = code
                    copiedCode = code
                }
                miniButton(title: "发这条短信", icon: "message", tint: Theme.ink2) {
                    if let url = AppLinks.sms(to: hotline, body: smsBody) {
                        openURL(url)
                    }
                }
                miniButton(title: "拨 \(hotline)", icon: "phone", tint: Theme.ink2) {
                    if let url = AppLinks.tel(hotline) {
                        openURL(url)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card2))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.rule, lineWidth: 1))
    }

    // MARK: - 港澳 / 海外

    private var overseasContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(overseasLead)
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 9) {
                HStack(alignment: .firstTextBaseline) {
                    Text("快捷操作")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                    Spacer(minLength: 6)
                    Text(Phone.masked(card.number))
                        .font(Theme.mono(15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                }
                HStack(spacing: 7) {
                    miniButton(title: "复制号码", icon: "doc.on.doc", tint: Theme.teal) {
                        UIPasteboard.general.string = Phone.digits(card.number)
                        copiedCode = "number"
                    }
                    if let site = card.carrier.site, let url = URL(string: site) {
                        miniButton(title: "打开官网", icon: "arrow.up.right.square", tint: Theme.ink2) {
                            openURL(url)
                        }
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card2))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.rule, lineWidth: 1))

            WarningLine(text: "查询结果以运营商官方为准；卡号、有效期与保号规则可在官方 App 里确认，别把服务密码告诉任何第三方。")
        }
    }

    private var overseasLead: String {
        switch card.carrier.region {
        case .hk:
            return "香港储值卡 / 保号卡通常没有统一的查询短信指令，请在运营商官方 App 或官网查询余额与有效期。部分卡背印有 USSD 代码（如 *109#），可在电话键盘拨出后等屏幕回显。"
        case .overseas:
            return "海外号码请通过运营商官方 App 或官网查询余额与有效期。"
        case .mainland:
            return ""
        }
    }

    private func miniButton(title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11.5, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 9)
            .frame(height: 34)
            .background(RoundedRectangle(cornerRadius: 9).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

/// 表单里共用的一行「这是哪张卡」。
struct CardIdentityRow: View {
    let card: SimCard

    var body: some View {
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
            VStack(alignment: .trailing, spacing: 2) {
                Text(Money.exact(card.balance, currency: card.currency))
                    .font(Theme.mono(14, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
                Text(card.status.label)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card2))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.rule, lineWidth: 1))
    }
}
