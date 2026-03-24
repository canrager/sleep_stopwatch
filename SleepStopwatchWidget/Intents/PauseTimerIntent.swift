import AppIntents
import ActivityKit

struct PauseTimerIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Pause Sleep Timer"
    static var description: IntentDescription = "Pauses the sleep timer"

    func perform() async throws -> some IntentResult {
        var state = SharedDefaults.timerState
        let elapsed = Date.now.timeIntervalSince(state.startDate)
        state.accumulatedSeconds += elapsed
        state.phase = .paused
        state.pauseDate = .now
        SharedDefaults.timerState = state

        let contentState = SleepStopwatchAttributes.ContentState(
            phase: .paused,
            startDate: .now,
            accumulatedSeconds: state.accumulatedSeconds
        )

        for activity in Activity<SleepStopwatchAttributes>.activities {
            await activity.update(
                ActivityContent(state: contentState, staleDate: nil)
            )
        }

        return .result()
    }
}
