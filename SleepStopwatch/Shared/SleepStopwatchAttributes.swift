import ActivityKit
import Foundation

struct SleepStopwatchAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var phase: TimerPhase
        var startDate: Date
        var accumulatedSeconds: TimeInterval
    }
}
