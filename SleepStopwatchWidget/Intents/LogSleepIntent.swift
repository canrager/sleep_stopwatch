import AppIntents
import ActivityKit
import SwiftData

struct LogSleepIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Log Sleep"
    static var description: IntentDescription = "Saves the sleep duration and ends the timer"

    func perform() async throws -> some IntentResult {
        let state = SharedDefaults.timerState
        let duration = state.accumulatedSeconds
        let endDate = Date.now
        let startDate = endDate.addingTimeInterval(-duration)

        // Save to SwiftData via shared App Group container
        if duration > 0 {
            let schema = Schema([SleepEntry.self])
            let config = ModelConfiguration(
                "SleepStopwatch",
                schema: schema,
                groupContainer: .identifier(SharedDefaults.suiteName)
            )
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)

            let entry = SleepEntry(date: endDate, duration: duration)
            context.insert(entry)
            try context.save()

            // Save to Apple Health
            try? await HealthKitManager.shared.saveSleep(start: startDate, end: endDate)
        }

        // Reset timer state
        SharedDefaults.timerState = .empty

        // End all Live Activities
        let contentState = SleepStopwatchAttributes.ContentState(
            phase: .idle,
            startDate: .now,
            accumulatedSeconds: 0
        )
        for activity in Activity<SleepStopwatchAttributes>.activities {
            await activity.end(
                ActivityContent(state: contentState, staleDate: nil),
                dismissalPolicy: .immediate
            )
        }

        return .result()
    }
}
