import UserNotifications

struct NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound]
        ) { _, error in
            if let error {
                print("Notification permission error: \(error)")
            }
        }
    }

    static func scheduleDailyReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["sleepTimerReminder"])

        let content = UNMutableNotificationContent()
        content.title = "Sleep Timer"
        content.body = "Your sleep timer has started. Tap to open."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = SharedDefaults.autoStartHour
        dateComponents.minute = SharedDefaults.autoStartMinute

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: "sleepTimerReminder",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }
}
