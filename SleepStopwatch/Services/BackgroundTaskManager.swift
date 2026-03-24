import BackgroundTasks
import Foundation

struct BackgroundTaskManager {
    static let autoStartTaskID = "com.sleepstopwatch.autostart"

    static func register() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: autoStartTaskID,
            using: nil
        ) { task in
            handleAutoStart(task: task as! BGAppRefreshTask)
        }
    }

    static func scheduleAutoStart() {
        let request = BGAppRefreshTaskRequest(identifier: autoStartTaskID)

        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: .now)
        components.hour = SharedDefaults.autoStartHour
        components.minute = SharedDefaults.autoStartMinute

        var targetDate = calendar.date(from: components)!

        // If the target time has already passed today, schedule for tomorrow
        if targetDate <= .now {
            targetDate = calendar.date(byAdding: .day, value: 1, to: targetDate)!
        }

        request.earliestBeginDate = targetDate

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Failed to schedule background task: \(error)")
        }
    }

    private static func handleAutoStart(task: BGAppRefreshTask) {
        // Schedule the next occurrence
        scheduleAutoStart()

        TimerManager.shared.startActivity()
        task.setTaskCompleted(success: true)
    }
}
