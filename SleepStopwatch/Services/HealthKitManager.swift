import HealthKit

final class HealthKitManager: Sendable {
    static let shared = HealthKitManager()

    private let healthStore = HKHealthStore()
    private let sleepType = HKCategoryType(.sleepAnalysis)

    private init() {}

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async throws {
        guard isAvailable else { return }
        try await healthStore.requestAuthorization(
            toShare: [sleepType],
            read: []
        )
    }

    func saveSleep(start: Date, end: Date) async throws {
        guard isAvailable else { return }

        let inBed = HKCategorySample(
            type: sleepType,
            value: HKCategoryValueSleepAnalysis.inBed.rawValue,
            start: start,
            end: end
        )
        let asleep = HKCategorySample(
            type: sleepType,
            value: HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            start: start,
            end: end
        )
        try await healthStore.save([inBed, asleep])
    }
}
