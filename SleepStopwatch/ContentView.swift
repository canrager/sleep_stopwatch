import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(sort: \SleepEntry.date, order: .reverse) private var entries: [SleepEntry]
    @Environment(\.modelContext) private var modelContext
    @State private var showSettings = false
    @State private var autoStartHour = SharedDefaults.autoStartHour
    @State private var autoStartMinute = SharedDefaults.autoStartMinute
    @State private var widgetTitle = SharedDefaults.widgetTitle

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No Sleep Logs",
                        systemImage: "moon.zzz",
                        description: Text("Your sleep timer will auto-start at \(formattedAutoStartTime). Hit Log when you wake up to record your sleep.")
                    )
                } else {
                    List {
                        ForEach(entries) { entry in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.formattedDate)
                                        .font(.headline)
                                    Text(entry.formattedDuration)
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.indigo)
                                    Text("\(entry.formattedStartTime) – \(entry.formattedEndTime)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "moon.fill")
                                    .foregroundStyle(.indigo.opacity(0.3))
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteEntries)
                    }
                }
            }
            .navigationTitle("Sleep Log")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                if !entries.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        TimerManager.shared.startActivity()
                    } label: {
                        Label("Start Timer", systemImage: "play.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(
                    autoStartHour: $autoStartHour,
                    autoStartMinute: $autoStartMinute,
                    widgetTitle: $widgetTitle
                )
            }
        }
    }

    private var formattedAutoStartTime: String {
        let hour = autoStartHour % 12 == 0 ? 12 : autoStartHour % 12
        let period = autoStartHour < 12 ? "AM" : "PM"
        return String(format: "%d:%02d %@", hour, autoStartMinute, period)
    }

    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }
    }
}

struct SettingsView: View {
    @Binding var autoStartHour: Int
    @Binding var autoStartMinute: Int
    @Binding var widgetTitle: String
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTime: Date
    @State private var editableTitle: String

    init(autoStartHour: Binding<Int>, autoStartMinute: Binding<Int>, widgetTitle: Binding<String>) {
        _autoStartHour = autoStartHour
        _autoStartMinute = autoStartMinute
        _widgetTitle = widgetTitle
        _editableTitle = State(initialValue: widgetTitle.wrappedValue)

        var components = DateComponents()
        components.hour = autoStartHour.wrappedValue
        components.minute = autoStartMinute.wrappedValue
        _selectedTime = State(initialValue: Calendar.current.date(from: components) ?? .now)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Widget Title") {
                    TextField("Title", text: $editableTitle)
                }

                Section("Auto-Start Time") {
                    DatePicker(
                        "Timer starts at",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                }

                Section {
                    Text("The sleep timer will automatically start a Live Activity on your lock screen at the configured time each evening.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        let components = Calendar.current.dateComponents(
                            [.hour, .minute],
                            from: selectedTime
                        )
                        autoStartHour = components.hour ?? 21
                        autoStartMinute = components.minute ?? 30
                        SharedDefaults.autoStartHour = autoStartHour
                        SharedDefaults.autoStartMinute = autoStartMinute
                        widgetTitle = editableTitle
                        SharedDefaults.widgetTitle = editableTitle

                        // Reschedule with new time
                        BackgroundTaskManager.scheduleAutoStart()
                        NotificationManager.scheduleDailyReminder()

                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
