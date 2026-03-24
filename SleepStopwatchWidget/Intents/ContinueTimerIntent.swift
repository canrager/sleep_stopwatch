import AppIntents
import ActivityKit

struct ContinueTimerIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Continue Sleep Timer"
    static var description: IntentDescription = "Resumes the sleep timer"

    func perform() async throws -> some IntentResult {
        var state = SharedDefaults.timerState
        state.phase = .running
        state.startDate = .now
        state.pauseDate = nil
        // accumulatedSeconds stays as-is from the pause
        SharedDefaults.timerState = state

        let contentState = SleepStopwatchAttributes.ContentState(
            phase: .running,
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
