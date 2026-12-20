import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleCompletion(for item: ChronoItem) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "⏱️ \(item.title)"
        content.body = item.mode == .eventCountdown ? "Your event is here!" : "Time's up!"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, item.currentRemaining), repeats: false)
        let req = UNNotificationRequest(identifier: "complete-\(item.id.uuidString)", content: content, trigger: trigger)
        center.add(req)
    }

    func scheduleReminder(for item: ChronoItem, offset: TimeInterval, label: String) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = item.title
        content.body = label
        content.sound = .default
        let t = max(1, item.currentRemaining - offset)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: t, repeats: false)
        let req = UNNotificationRequest(identifier: "remind-\(item.id.uuidString)-\(Int(offset))", content: content, trigger: trigger)
        center.add(req)
    }

    func cancel(for item: ChronoItem) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["complete-\(item.id.uuidString)"])
    }
}
