import SwiftUI
import UIKit

/// 设置：Pro 状态、提醒、导出、数据与本机信息，底部常驻 @Qgg1688。
struct SettingsView: View {
    @EnvironmentObject private var store: CardStore
    @EnvironmentObject private var storeManager: StoreManager
    @EnvironmentObject private var scheduler: NotificationScheduler
    @Environment(\.openURL) private var openURL

    @State private var showPaywall = false
    @State private var showRestoreConfirm = false
    @State private var showClearConfirm = false
    @State private var safariTarget: SafariTarget?
    @State private var sharePayload: SharePayload?
    @State private var shareItems: ShareItems?
    @State private var exportError: String?

    private var isPro: Bool { storeManager.isPro }

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    proCard
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }

                appearanceSection
                reminderSection
                exportSection
                dataSection
                aboutSection
                contactSection

                Section {
                    VStack(spacing: 5) {
                        Text("号码只存在这台 iPhone 上")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                        Text("不联网、不需要账号，也不采集银行卡、信用卡或运营商服务密码。")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle("设置")
            .sheet(isPresented: $showPaywall) {
                ProPaywallView(reason: "解锁不限号码、本地提醒与 CSV 导出")
                    .appAppearance()
            }
            .sheet(item: $safariTarget) { target in
                SafariView(url: target.url)
                    .ignoresSafeArea()
            }
            .sheet(item: $sharePayload) { payload in
                ShareSheet(url: payload.url)
            }
            .sheet(item: $shareItems) { payload in
                ActivityShareSheet(items: payload.items)
                    .appAppearance()
            }
            .alert("恢复示例号码？", isPresented: $showRestoreConfirm) {
                Button("恢复", role: .destructive) { store.restoreDemo() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("现有的号码会被 3 条示例号码替换，不能恢复。")
            }
            .alert("清空全部号码？", isPresented: $showClearConfirm) {
                Button("清空", role: .destructive) { store.clearAll() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("所有号码、余额、流量与备忘都会删除，不能恢复。")
            }
            .alert("导出失败", isPresented: Binding(get: { exportError != nil },
                                                  set: { if !$0 { exportError = nil } })) {
                Button("好", role: .cancel) { exportError = nil }
            } message: {
                Text(exportError ?? "")
            }
        }
    }

    // MARK: - Pro 卡

    private var proCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isPro ? "LIFETIME · ACTIVE" : "ONE-TIME · LIFETIME")
                .font(Theme.mono(10.5, weight: .semibold))
                .tracking(2)
                .foregroundStyle(Theme.proGold.opacity(0.85))

            VStack(alignment: .leading, spacing: 4) {
                Text(isPro ? "Pro 已解锁" : "免费版 · 最多 \(SimLimits.freeCards) 个号码")
                    .font(Theme.display(23))
                    .foregroundStyle(Theme.proText)
                Text(isPro ? "不限号码 · 本地提醒 · CSV 导出，全部已生效"
                           : "\(storeManager.displayPrice) 一次性买断，终身使用，不是订阅")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.proText.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 7) {
                ForEach(["无限号码（免费版 \(SimLimits.freeCards) 个）",
                         "保号临期与低余额本地提醒",
                         "号码台账 CSV 导出",
                         "后续版本功能不再收费"], id: \.self) { feature in
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.proGold)
                        Text(feature)
                            .font(.system(size: 13.5))
                            .foregroundStyle(Theme.proText.opacity(0.92))
                    }
                }
            }

            if isPro {
                Button {
                    Task { await storeManager.restorePurchases() }
                } label: {
                    Text(storeManager.isPurchasing ? "正在同步…" : "恢复购买")
                        .font(.system(size: 14.5, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundStyle(Theme.proText)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.12)))
                }
                .buttonStyle(.plain)
                .disabled(storeManager.isPurchasing)
            } else {
                Button {
                    showPaywall = true
                } label: {
                    Text("解锁 Pro · \(storeManager.displayPrice)")
                        .font(.system(size: 15.5, weight: .heavy))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .foregroundStyle(Color(hex: "241D14"))
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(LinearGradient(colors: [Theme.proGoldSoft, Theme.proGold],
                                                     startPoint: .top,
                                                     endPoint: .bottom))
                        )
                }
                .buttonStyle(.plain)
            }

            if let error = storeManager.errorMessage {
                Text(error)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.proText.opacity(0.8))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [Theme.proTop, Theme.proBottom],
                                     startPoint: .topLeading,
                                     endPoint: .bottomTrailing))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16).stroke(Theme.proGold.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - 外观

    private var appearanceSection: some View {
        Section {
            AppearancePicker()
                .padding(.vertical, 2)
        } header: {
            Text("外观")
        } footer: {
            Text("「白天 / 晚上」是手动切的，不跟着手机变；选「跟随系统」就按 iPhone 的深色模式走。顶栏右上角那颗 ☀️ / 🌙 也能一键换。")
        }
    }

    // MARK: - 提醒

    private var reminderSection: some View {
        Section {
            HStack {
                Label("本地提醒", systemImage: "bell.badge.fill")
                    .font(.system(size: 14))
                Spacer()
                Text(isPro ? scheduler.statusText : "Pro 功能")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(isPro ? (scheduler.isAuthorized ? Theme.ok : Theme.danger) : Theme.gold)
            }

            if isPro && scheduler.isAuthorized {
                HStack {
                    Label("已排定的提醒", systemImage: "calendar.badge.clock")
                        .font(.system(size: 14))
                    Spacer()
                    Text("\(scheduler.scheduledCount) 条")
                        .font(Theme.mono(13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                }
            } else if isPro {
                Button {
                    if scheduler.status == .denied {
                        openSystemSettings()
                    } else {
                        Task { await enableNotifications() }
                    }
                } label: {
                    Text(scheduler.status == .denied ? "提醒被关掉了，去系统设置打开" : "开启本地提醒")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.teal)
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    Text("解锁 Pro 开启提醒")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                }
            }
        } header: {
            Text("提醒")
        } footer: {
            Text("提醒是系统本地通知：保号日前 3 天、1 天与当天早上各一次，余额低于警戒线次日上午 9 点一次。示例号码不发提醒。")
        }
    }

    // MARK: - 导出

    private var exportSection: some View {
        Section {
            Button {
                exportCSV()
            } label: {
                HStack {
                    Label("导出号码台账 CSV", systemImage: "square.and.arrow.up")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Text(isPro ? "\(store.cards.count) 行" : "Pro")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                }
            }
        } header: {
            Text("导出")
        } footer: {
            Text("导出的只有号码与台账字段（余额、流量、月租、保号日、备忘）；没有银行卡、没有密码。")
        }
    }

    // MARK: - 数据

    private var dataSection: some View {
        Section {
            Button {
                showRestoreConfirm = true
            } label: {
                Label("恢复示例号码", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.ink2)
            }

            Button {
                showClearConfirm = true
            } label: {
                Label("清空所有号码", systemImage: "trash")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.danger)
            }
        } header: {
            Text("数据")
        } footer: {
            Text("号码存在本机的 UserDefaults 里，卸载 App 会一起删除；想留档请先导出 CSV。")
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        Section {
            LabeledContent("版本", value: version)
                .font(.system(size: 13.5))
            LabeledContent("内购", value: isPro ? "Pro 已解锁" : "免费版")
                .font(.system(size: 13.5))
            LabeledContent("号码", value: "\(store.cards.count) 个（自建 \(store.customCount) 个）")
                .font(.system(size: 13.5))
            LabeledContent("剩余流量合计", value: "\(String(format: "%.1f", store.totalDataLeftGB)) GB")
                .font(.system(size: 13.5))
        } header: {
            Text("关于")
        } footer: {
            Text("SimKeep 是一本多号台账：余额、流量、月租与保号日一屏看清，查余额只走运营商官方短信、热线与官网。")
        }
    }

    // MARK: - 联系

    private var contactSection: some View {
        Section {
            Button {
                shareItems = ShareItems(items: [Invite.message])
            } label: {
                HStack(spacing: 6) {
                    Label("推荐给朋友", systemImage: "square.and.arrow.up")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.teal)
                    Spacer(minLength: 6)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.teal.opacity(0.7))
                }
            }

            Button {
                openSafari(AppLinks.xProfile)
            } label: {
                HStack {
                    Label("Follow @Qgg1688 on X", systemImage: "at")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.muted)
                }
            }

            Button {
                if let url = AppLinks.mailto {
                    openURL(url)
                }
            } label: {
                HStack {
                    Label("写信给作者", systemImage: "envelope")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Text(AppLinks.mail)
                        .font(Theme.mono(10.5))
                        .foregroundStyle(Theme.muted)
                }
            }

            Button {
                openSafari(AppLinks.privacy)
            } label: {
                Label("隐私政策", systemImage: "hand.raised")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }

            Button {
                openSafari(AppLinks.support)
            } label: {
                Label("技术支持", systemImage: "questionmark.circle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }
        } header: {
            Text("联系与支持")
        } footer: {
            Text("分享是自愿的：不分享也照旧能用全部功能，额度与提醒都不会因此变化。\n© 2026 xiangqin cao")
        }
    }

    // MARK: - 动作

    private func exportCSV() {
        guard isPro else {
            showPaywall = true
            return
        }
        do {
            let url = try CSVExporter.write(cards: store.cards)
            sharePayload = SharePayload(url: url)
        } catch {
            exportError = error.localizedDescription
        }
    }

    private func enableNotifications() async {
        let granted = await scheduler.requestAuthorization()
        if granted {
            await scheduler.sync(cards: store.cards, isPro: isPro)
        } else if scheduler.status == .denied {
            openSystemSettings()
        }
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func openSafari(_ address: String) {
        guard let url = URL(string: address) else { return }
        safariTarget = SafariTarget(url: url)
    }
}
