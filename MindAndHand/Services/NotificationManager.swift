import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    // MARK: - Authorization
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .badge, .sound]
        ) { granted, error in
            if let error = error {
                print("Notification auth error: \(error)")
            }
            print("Notification permission granted: \(granted)")
        }
    }

    // MARK: - Water Reminders (recurring daily)
    func scheduleWaterReminders(for todo: TodoItem) {
        let times = todo.reminderTimes.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }

        for (index, timeStr) in times.enumerated() {
            let components = timeStr.split(separator: ":").compactMap { Int($0) }
            guard components.count == 2 else { continue }

            let hour = components[0]
            let minute = components[1]

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = minute

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: dateComponents,
                repeats: true
            )

            let content = UNMutableNotificationContent()
            content.title = "该喝水了"
            content.body = "休息一下，喝杯水吧！记得打开应用记录哦～"
            content.sound = .default

            let identifier = "water_reminder_\(todo.id.uuidString)_\(index)"
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Failed to schedule water reminder: \(error)")
                }
            }
        }
    }

    // MARK: - One-time Reminder
    func scheduleOneTimeReminder(for todo: TodoItem, at date: Date) {
        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { return }

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: interval,
            repeats: false
        )

        let content = UNMutableNotificationContent()
        content.title = "待办提醒"
        content.body = todo.title
        content.sound = .default

        let identifier = "reminder_\(todo.id.uuidString)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule reminder: \(error)")
            }
        }
    }

    // MARK: - Cancel
    func cancelReminders(for todo: TodoItem) {
        let center = UNUserNotificationCenter.current()
        // Cancel all notifications for this todo (water has multiple, regular has one)
        let times = todo.reminderTimes.split(separator: ",")
        var identifiers = [String]()

        for index in 0..<times.count {
            identifiers.append("water_reminder_\(todo.id.uuidString)_\(index)")
        }
        identifiers.append("reminder_\(todo.id.uuidString)")

        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    // MARK: - Test Notification
    func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "测试通知"
        content.body = "通知系统工作正常！"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "test_notification",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
