import SwiftUI
import SwiftData
import BackgroundTasks

@main
struct SleepStopwatchApp: App {
    @Environment(\.scenePhase) private var scenePhase

    let modelContainer: ModelContainer

    init() {
        BackgroundTaskManager.register()

        let schema = Schema([SleepEntry.self])
        let config = ModelConfiguration(
            "SleepStopwatch",
            schema: schema,
            groupContainer: .identifier(SharedDefaults.suiteName)
        )
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                TimerManager.shared.checkAutoStart()
                BackgroundTaskManager.scheduleAutoStart()
                NotificationManager.requestPermission()
                NotificationManager.scheduleDailyReminder()
                Task { try? await HealthKitManager.shared.requestAuthorization() }
            }
        }
    }
}
