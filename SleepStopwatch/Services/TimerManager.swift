import ActivityKit
import Foundation
import SwiftData

@Observable
final class TimerManager {
    static let shared = TimerManager()

    private(set) var currentActivity: Activity<SleepStopwatchAttributes>?

    private init() {
        // Reconnect to any existing activity on launch
        if let existing = Activity<SleepStopwatchAttributes>.activities.first {
            currentActivity = existing
        }
    }

    func startActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        guard currentActivity == nil else { return }

        let state = SleepStopwatchAttributes.ContentState(
            phase: .running,
            startDate: .now,
            accumulatedSeconds: 0
        )
        let attributes = SleepStopwatchAttributes()
        let content = ActivityContent(state: state, staleDate: nil)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            currentActivity = activity

            SharedDefaults.timerState = TimerStateData(
                phase: .running,
                startDate: .now,
                accumulatedSeconds: 0,
                pauseDate: nil
            )
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    func endActivity() {
        Task {
            let state = SleepStopwatchAttributes.ContentState(
                phase: .idle,
                startDate: .now,
                accumulatedSeconds: 0
            )
            await currentActivity?.end(
                ActivityContent(state: state, staleDate: nil),
                dismissalPolicy: .immediate
            )
            currentActivity = nil
            SharedDefaults.timerState = .empty
        }
    }

    func checkAutoStart() {
        let state = SharedDefaults.timerState
        guard state.phase == .idle else { return }
        guard currentActivity == nil else { return }

        let calendar = Calendar.current
        let now = Date.now
        let hour = calendar.component(.hour, from: now)
        let minute = calendar.component(.minute, from: now)

        let targetHour = SharedDefaults.autoStartHour
        let targetMinute = SharedDefaults.autoStartMinute

        let currentMinutes = hour * 60 + minute
        let targetMinutes = targetHour * 60 + targetMinute

        // Auto-start if we're past the target time (and before 6 AM next day)
        if currentMinutes >= targetMinutes || currentMinutes < 360 {
            startActivity()
        }
    }
}
