import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: CardStore
    @EnvironmentObject private var storeManager: StoreManager
    @EnvironmentObject private var scheduler: NotificationScheduler

    @State private var selection: AppTab = .cards

    var body: some View {
        TabView(selection: $selection) {
            CardsView()
                .tabItem { Label("号码", systemImage: "simcard.fill") }
                .tag(AppTab.cards)

            AlertsView()
                .tabItem { Label("提醒", systemImage: "bell.badge.fill") }
                .tag(AppTab.alerts)

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(Theme.teal)
        .onAppear {
            Task { await syncNotifications() }
        }
        .onChange(of: store.cards) { _, _ in
            Task { await syncNotifications() }
        }
        .onChange(of: storeManager.isPro) { _, _ in
            Task { await syncNotifications() }
        }
        .onChange(of: scheduler.status) { _, _ in
            Task { await syncNotifications() }
        }
    }

    private func syncNotifications() async {
        await scheduler.sync(cards: store.cards, isPro: storeManager.isPro)
    }
}

enum AppTab: Hashable {
    case cards
    case alerts
    case settings
}
