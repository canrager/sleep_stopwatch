import AppIntents
import ActivityKit

struct ResetTimerIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Reset Sleep Timer"
    static var description: IntentDescription = "Resets the sleep timer to zero"

    func perform() async throws -> some IntentResult {
        print("🔴 ResetTimerIntent.perform() called")
        var state = SharedDefaults.timerState
        state.phase = .running
        state.startDate = .now
        state.accumulatedSeconds = 0
        state.pauseDate = nil
        SharedDefaults.timerState = state

        let contentState = SleepStopwatchAttributes.ContentState(
            phase: .running,
            startDate: .now,
            accumulatedSeconds: 0
        )

        for activity in Activity<SleepStopwatchAttributes>.activities {
            await activity.update(
                ActivityContent(state: contentState, staleDate: nil)
            )
        }

        return .result()
    }
}
