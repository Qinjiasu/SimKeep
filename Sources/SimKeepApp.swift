import SwiftUI

@main
struct SimKeepApp: App {
    @StateObject private var store = CardStore()
    @StateObject private var storeManager = StoreManager.shared
    @StateObject private var scheduler = NotificationScheduler.shared
    @StateObject private var appearance = AppearanceStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(storeManager)
                .environmentObject(scheduler)
                .environmentObject(appearance)
                .tint(Theme.teal)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}
