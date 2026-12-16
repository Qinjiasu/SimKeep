import SwiftUI

/// 碰到免费额度或 Pro 功能时弹出来的付费墙。
struct ProPaywallView: View {
    let reason: String

    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text("SIMKEEP PRO")
                        .font(Theme.mono(10, weight: .medium))
                        .tracking(2.6)
                        .foregroundStyle(Theme.gold)

                    Text("\(storeManager.displayPrice) 终身版 · 一次买断")
                        .font(Theme.display(22, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)

                    Text("¥8.00 / $0.99 · 无订阅、无续费、支持家人共享")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)

                    Text(reason)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Theme.teal)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 2)
                }
                .padding(.top, 18)

                VStack(alignment: .leading, spacing: 13) {
                    featureRow(icon: "infinity",
                               title: "号码不限个数",
                               detail: "免费版 \(SimLimits.freeCards) 个，Pro 把国内、香港、海外的卡全放进来")
                    featureRow(icon: "bell.badge",
                               title: "低余额与保号临期提醒",
                               detail: "保号日前 3 天、1 天与当天各响一次；余额低于警戒线次日上午提醒")
                    featureRow(icon: "square.and.arrow.up",
                               title: "号码台账 CSV 导出",
                               detail: "带 BOM 的 UTF-8，Excel / Numbers 双击就开")
                    featureRow(icon: "lock.shield",
                               title: "依旧不碰银行卡",
                               detail: "Pro 也不会多要一项权限：不采集银行卡、密码，不联网上传")
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Theme.card)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line, lineWidth: 1))
                )
                .padding(.horizontal, 16)

                Spacer(minLength: 0)

                if let error = storeManager.errorMessage {
                    Text(error)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.danger)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                VStack(spacing: 12) {
                    Button {
                        Task {
                            let success = await storeManager.purchasePro()
                            if success { dismiss() }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if storeManager.isPurchasing {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(Theme.paper)
                            } else {
                                Text("以 \(storeManager.displayPrice) 解锁终身版")
                                    .font(.system(size: 16, weight: .bold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .foregroundStyle(Theme.paper)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.teal))
                    }
                    .buttonStyle(.plain)
                    .disabled(storeManager.isPurchasing)

                    HStack(spacing: 22) {
                        Button("恢复购买") {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPro { dismiss() }
                            }
                        }
                        Button("以后再说") { dismiss() }
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
            .background(Theme.paper.ignoresSafeArea())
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

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.teal)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
