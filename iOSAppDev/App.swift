import SwiftUI
import SwiftData
import UserNotifications

@main
struct iOSAppDevApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: ChronoItem.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
    }
}
