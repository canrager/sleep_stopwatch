# Sleep Stopwatch

A simple iOS app for tracking sleep duration using a Live Activity on the lock screen.

## How It Works

1. **Auto-start** — A Live Activity appears on your lock screen at your configured time (default 9:30 PM) with a running timer
2. **Before bed** — Tap **Reset** to restart the timer from zero
3. **On wake** — Tap **Pause**, then buttons change to **Continue** and **Log**
4. **Log sleep** — Tap **Log** to save the duration. Open the app to see your sleep history

## Requirements

- iOS 17.0+
- Xcode 15.0+

## Xcode Project Setup

Since this repo contains source files only (no `.xcodeproj`), follow these steps to create the Xcode project:

### 1. Create the Main App

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Settings:
   - Product Name: `SleepStopwatch`
   - Bundle Identifier: `com.yourname.sleepstopwatch`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
4. Save the project in this repo's root directory

### 2. Add Widget Extension Target

1. **File → New → Target**
2. Choose **Widget Extension**
3. Settings:
   - Product Name: `SleepStopwatchWidget`
   - **Check** "Include Live Activity"
4. Delete any template files Xcode generates and use the files from `SleepStopwatchWidget/`

### 3. Add Source Files

1. In the Project Navigator, delete the template `ContentView.swift` and `SleepStopwatchApp.swift` that Xcode created
2. Drag the contents of `SleepStopwatch/` into the main app group
3. Drag the contents of `SleepStopwatchWidget/` into the widget extension group

### 4. Configure Shared File Target Membership

Select each of these files and check **both** targets (SleepStopwatch + SleepStopwatchWidget) in the File Inspector:

- `Shared/SharedDefaults.swift`
- `Shared/SleepStopwatchAttributes.swift`
- `Models/TimerState.swift`

### 5. Configure App Groups

1. Select the **SleepStopwatch** target → **Signing & Capabilities** → **+ Capability** → **App Groups**
2. Add: `group.com.sleepstopwatch.shared`
3. Select the **SleepStopwatchWidget** target → repeat the same steps with the same group name

### 6. Enable Background Modes

1. Select the **SleepStopwatch** target → **Signing & Capabilities** → **+ Capability** → **Background Modes**
2. Check **Background fetch**

### 7. Info.plist Configuration

Add to the **main app** target's Info.plist:

```xml
<key>NSSupportsLiveActivities</key>
<true/>
<key>BGTaskSchedulerPermittedIdentifiers</key>
<array>
    <string>com.sleepstopwatch.autostart</string>
</array>
```

### 8. Set Deployment Target

Set the deployment target to **iOS 17.0** for both targets.

### 9. Build & Run

Build and run on a physical device (Live Activities don't work in the Simulator's lock screen).

## Project Structure

```
SleepStopwatch/                          # Main app target
├── SleepStopwatchApp.swift              # App entry point, BGTask setup
├── ContentView.swift                    # Sleep log list + settings
├── Models/
│   ├── SleepEntry.swift                 # SwiftData model
│   └── TimerState.swift                 # Timer state enum + data (shared)
├── Services/
│   ├── TimerManager.swift               # Live Activity lifecycle
│   ├── BackgroundTaskManager.swift      # Auto-start scheduling
│   └── NotificationManager.swift        # Daily reminder notification
└── Shared/
    ├── SharedDefaults.swift             # App Group UserDefaults (shared)
    └── SleepStopwatchAttributes.swift   # ActivityAttributes (shared)

SleepStopwatchWidget/                    # Widget extension target
├── SleepStopwatchWidgetBundle.swift     # Widget bundle entry point
├── SleepStopwatchLiveActivity.swift     # Lock screen + Dynamic Island UI
└── Intents/
    ├── ResetTimerIntent.swift           # Reset button action
    ├── PauseTimerIntent.swift           # Pause button action
    ├── ContinueTimerIntent.swift        # Continue button action
    └── LogSleepIntent.swift             # Log button action (saves to SwiftData)
```

## Architecture

- **Live Activities (ActivityKit)** — Real-time timer on lock screen with interactive buttons
- **App Intents (LiveActivityIntent)** — Button actions that run in the widget extension process
- **SwiftData** — Sleep log persistence in shared App Group container
- **BGTaskScheduler** — Background task to auto-start the Live Activity
- **UserNotifications** — Fallback daily notification at the configured time
