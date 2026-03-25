import Foundation

enum TimerPhase: String, Codable, Sendable {
    case idle
    case running
    case paused
}

struct TimerStateData: Codable, Sendable {
    var phase: TimerPhase
    var startDate: Date
    var accumulatedSeconds: TimeInterval
    var pauseDate: Date?

    nonisolated static let empty = TimerStateData(
        phase: .idle,
        startDate: .now,
        accumulatedSeconds: 0,
        pauseDate: nil
    )

    var totalElapsed: TimeInterval {
        switch phase {
        case .idle:
            return 0
        case .running:
            return accumulatedSeconds + Date.now.timeIntervalSince(startDate)
        case .paused:
            return accumulatedSeconds
        }
    }
}
