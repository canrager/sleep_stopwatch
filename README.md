# Sleep Stopwatch

A simple iOS app for tracking sleep duration using a Live Activity on the lock screen.

## How It Works

1. **Auto-start** — A Live Activity appears on your lock screen at your configured time (default 9:30 PM) with a running timer
2. **Before bed** — Tap **Reset** to restart the timer from zero
3. **On wake** — Tap **Pause**, then buttons change to **Continue** and **Log**
4. **Log sleep** — Tap **Log** to save the duration. Open the app to see your sleep history

## Requirements

- iOS 26.0+
- Xcode 26.0+

## Setup

1. Clone the repo
2. Open `SleepStopwatch.xcodeproj` in Xcode
3. Select your development team under **Signing & Capabilities** for both the `SleepStopwatch` and `SleepStopwatchWidget` targets
4. Build and run on a physical device (Live Activities don't work in the Simulator's lock screen)

## Project Structure

```
SleepStopwatch.xcodeproj                # Xcode project
SleepStopwatch/                         # Main app target
├── SleepStopwatchApp.swift             # App entry point, BGTask setup
├── ContentView.swift                   # Sleep log list + settings
├── Models/
│   ├── SleepEntry.swift                # SwiftData model
│   └── TimerState.swift                # Timer state enum + data (shared)
├── Services/
│   ├── TimerManager.swift              # Live Activity lifecycle
│   ├── BackgroundTaskManager.swift     # Auto-start scheduling
│   ├── NotificationManager.swift       # Daily reminder notification
│   └── HealthKitManager.swift          # Save sleep to Apple Health (shared)
└── Shared/
    ├── SharedDefaults.swift            # App Group UserDefaults (shared)
    └── SleepStopwatchAttributes.swift  # ActivityAttributes (shared)

SleepStopwatchWidget/                   # Widget extension target
├── SleepStopwatchWidgetBundle.swift    # Widget bundle entry point
├── SleepStopwatchLiveActivity.swift    # Lock screen + Dynamic Island UI
└── Intents/
    ├── ResetTimerIntent.swift          # Reset button action
    ├── PauseTimerIntent.swift          # Pause button action
    ├── ContinueTimerIntent.swift       # Continue button action
    └── LogSleepIntent.swift            # Log button action (saves to SwiftData)
```

## Architecture

- **Live Activities (ActivityKit)** — Real-time timer on lock screen with interactive buttons
- **App Intents (LiveActivityIntent)** — Button actions that run in the main app process (requires intent files in both targets)
- **SwiftData** — Sleep log persistence in shared App Group container
- **BGTaskScheduler** — Background task to auto-start the Live Activity
- **UserNotifications** — Fallback daily notification at the configured time
- **HealthKit** — Optionally saves sleep entries to Apple Health
