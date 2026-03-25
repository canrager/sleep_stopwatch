import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

struct SleepStopwatchLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SleepStopwatchAttributes.self) { context in
            // Lock Screen / Banner UI
            lockScreenView(context: context)
                .padding()
                .activityBackgroundTint(.black.opacity(0.7))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "moon.zzz.fill")
                        .foregroundStyle(.indigo)
                        .font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    timerDisplay(context: context)
                        .font(.title2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    buttonRow(context: context)
                }
            } compactLeading: {
                Image(systemName: "moon.zzz.fill")
                    .foregroundStyle(.indigo)
            } compactTrailing: {
                timerDisplay(context: context)
                    .monospacedDigit()
                    .font(.caption)
            } minimal: {
                Image(systemName: "moon.fill")
                    .foregroundStyle(.indigo)
            }
        }
    }

    // MARK: - Lock Screen View

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<SleepStopwatchAttributes>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "moon.zzz.fill")
                        .foregroundStyle(.indigo)
                    Text(SharedDefaults.widgetTitle)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                timerDisplay(context: context)
                    .font(.title)
                    .fontWeight(.bold)
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
            Spacer()
            buttonRow(context: context)
        }
    }

    // MARK: - Timer Display

    @ViewBuilder
    private func timerDisplay(context: ActivityViewContext<SleepStopwatchAttributes>) -> some View {
        let state = context.state
        switch state.phase {
        case .running:
            // .timer counts up from a past date. We need:
            // displayed = accumulatedSeconds + (now - startDate)
            // so virtualStart = startDate - accumulatedSeconds
            let virtualStart = state.startDate.addingTimeInterval(-state.accumulatedSeconds)
            Text(virtualStart, style: .timer)
        case .paused:
            Text(formatDuration(state.accumulatedSeconds))
        case .idle:
            Text("0:00:00")
        }
    }

    // MARK: - Button Row

    @ViewBuilder
    private func buttonRow(context: ActivityViewContext<SleepStopwatchAttributes>) -> some View {
        let state = context.state
        switch state.phase {
        case .running:
            HStack(spacing: 8) {
                circleButton(intent: ResetTimerIntent(), icon: "arrow.counterclockwise", color: .orange)
                circleButton(intent: PauseTimerIntent(), icon: "pause.fill", color: .blue)
            }

        case .paused:
            HStack(spacing: 8) {
                circleButton(intent: ContinueTimerIntent(), icon: "play.fill", color: .green)
                circleButton(intent: LogSleepIntent(), icon: "checkmark.circle.fill", color: .indigo)
            }

        case .idle:
            EmptyView()
        }
    }

    private func circleButton<I: LiveActivityIntent>(intent: I, icon: String, color: Color) -> some View {
        Button(intent: intent) {
            Image(systemName: icon)
                .font(.title2)
                .fontWeight(.semibold)
                .frame(width: 48, height: 48)
        }
        .tint(color)
        .clipShape(Circle())
    }

    // MARK: - Helpers

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let h = Int(seconds) / 3600
        let m = (Int(seconds) % 3600) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d:%02d", h, m, s)
    }
}
