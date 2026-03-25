import Foundation

enum SharedDefaults: Sendable {
    static let suiteName = "group.com.sleepstopwatch.shared"
    static let timerStateKey = "timerState"
    static let autoStartHourKey = "autoStartHour"
    static let autoStartMinuteKey = "autoStartMinute"
    static let widgetTitleKey = "widgetTitle"

    nonisolated static var suite: UserDefaults {
        UserDefaults(suiteName: suiteName)!
    }

    nonisolated static var timerState: TimerStateData {
        get {
            guard let data = suite.data(forKey: timerStateKey),
                  let state = try? JSONDecoder().decode(TimerStateData.self, from: data)
            else {
                return .empty
            }
            return state
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                suite.set(data, forKey: timerStateKey)
            }
        }
    }

    nonisolated static var autoStartHour: Int {
        get {
            let val = suite.integer(forKey: autoStartHourKey)
            return val == 0 && !suite.bool(forKey: "autoStartConfigured") ? 21 : val
        }
        set {
            suite.set(newValue, forKey: autoStartHourKey)
            suite.set(true, forKey: "autoStartConfigured")
        }
    }

    nonisolated static var autoStartMinute: Int {
        get {
            let val = suite.integer(forKey: autoStartMinuteKey)
            return val == 0 && !suite.bool(forKey: "autoStartConfigured") ? 30 : val
        }
        set {
            suite.set(newValue, forKey: autoStartMinuteKey)
            suite.set(true, forKey: "autoStartConfigured")
        }
    }

    nonisolated static var widgetTitle: String {
        get {
            suite.string(forKey: widgetTitleKey) ?? "Du Macher"
        }
        set {
            suite.set(newValue, forKey: widgetTitleKey)
        }
    }
}
