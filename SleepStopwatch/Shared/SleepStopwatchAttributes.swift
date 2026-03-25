import ActivityKit
import Foundation

struct SleepStopwatchAttributes: ActivityAttributes, Sendable {
    public struct ContentState: Codable, Hashable, Sendable {
        var phase: TimerPhase
        var startDate: Date
        var accumulatedSeconds: TimeInterval
    }
}
