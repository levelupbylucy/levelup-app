import AppIntents
import ActivityKit
import AudioToolbox
import SwiftUI
import WidgetKit

private let appGroupId = "group.com.lucienadvornik.levelup"

struct FocusSessionActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var isPaused: Bool
        var title: String
    }

    var title: String
}

struct LevelUpTask: Codable, Hashable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    var completed: Bool

    init(id: String, title: String, subtitle: String = "2 km progression", category: String = "Health", completed: Bool) {
        self.id = id.isEmpty ? LevelUpTask.fallbackId(for: title) : id
        self.title = title.isEmpty ? "Daily task" : title
        self.subtitle = subtitle.isEmpty ? "2 km progression" : subtitle
        self.category = category.isEmpty ? "Health" : category
        self.completed = completed
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Daily task"
        let id = try container.decodeIfPresent(String.self, forKey: .id) ?? LevelUpTask.fallbackId(for: title)
        let subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle) ?? "2 km progression"
        let category = try container.decodeIfPresent(String.self, forKey: .category) ?? "Health"
        let completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
        self.init(id: id, title: title, subtitle: subtitle, category: category, completed: completed)
    }

    private enum CodingKeys: String, CodingKey { case id, title, subtitle, category, completed }

    private static func fallbackId(for title: String) -> String {
        title.lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}

struct LevelUpHabit: Codable, Hashable, Identifiable {
    let id: String
    let title: String
    let iconName: String
    var completed: Bool

    init(id: String, title: String, iconName: String, completed: Bool) {
        self.id = id.isEmpty ? LevelUpHabit.fallbackId(for: title) : id
        self.title = title.isEmpty ? "Habit" : title
        self.iconName = iconName.isEmpty ? "checkmark" : iconName
        self.completed = completed
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Habit"
        let id = try container.decodeIfPresent(String.self, forKey: .id) ?? LevelUpHabit.fallbackId(for: title)
        let iconName = try container.decodeIfPresent(String.self, forKey: .iconName) ?? "checkmark"
        let completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
        self.init(id: id, title: title, iconName: iconName, completed: completed)
    }

    private enum CodingKeys: String, CodingKey { case id, title, iconName, completed }

    private static func fallbackId(for title: String) -> String {
        title.lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}

struct LevelUpEntry: TimelineEntry {
    let date: Date
    let quoteOfTheDay: String
    let tasks: [LevelUpTask]
    let habits: [LevelUpHabit]
    let quoteBackgroundHex: Int
    let quoteTextHex: Int
    let quoteOverlayOpacity: Double
}

enum LevelUpWidgetStore {
    static let quotes = [
        "Small actions repeated daily create extraordinary lives.",
        "Consistency is self trust made visible.",
        "The next right action is enough for today.",
        "Your habits are votes for the person you are becoming.",
        "A calm plan beats a dramatic restart.",
        "Progress likes repetition more than intensity.",
        "Today can be a quiet turning point."
    ]

    static var defaults: UserDefaults? { UserDefaults(suiteName: appGroupId) }

    static func readEntry() -> LevelUpEntry {
        let quote = defaults?.string(forKey: "widget_quote")
            ?? defaults?.string(forKey: "quoteOfTheDay")
            ?? quoteForToday()
        return LevelUpEntry(
            date: Date(),
            quoteOfTheDay: quote,
            tasks: readTasks(),
            habits: readHabits(),
            quoteBackgroundHex: defaults?.integer(forKey: "widget_quote_background_hex") ?? 0x000000,
            quoteTextHex: defaults?.integer(forKey: "widget_quote_text_hex") ?? 0xFFFFFF,
            quoteOverlayOpacity: defaults?.double(forKey: "widget_quote_overlay_opacity") ?? 0.92
        )
    }

    static func toggleTask(id: String) {
        var tasks = readTasks()
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].completed.toggle()
        save(tasks: tasks)
    }

    @discardableResult
    static func toggleHabit(id: String) -> Bool {
        var habits = readHabits()
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return false }
        habits[index].completed.toggle()
        let isCompleted = habits[index].completed
        save(habits: habits)
        return isCompleted
    }

    private static func readTasks() -> [LevelUpTask] {
        let tasksJson = defaults?.string(forKey: "widget_tasks_json") ?? "[]"
        let decoded = try? JSONDecoder().decode([LevelUpTask].self, from: Data(tasksJson.utf8))
        let tasks = decoded ?? []
        return Array(tasks.prefix(2))
    }

    private static func readHabits() -> [LevelUpHabit] {
        let habitsJson = defaults?.string(forKey: "widget_habits_json") ?? "[]"
        let decoded = try? JSONDecoder().decode([LevelUpHabit].self, from: Data(habitsJson.utf8))
        return decoded ?? []
    }

    private static func save(tasks: [LevelUpTask]) {
        let encoded = (try? JSONEncoder().encode(tasks)).flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
        defaults?.set(encoded, forKey: "widget_tasks_json")
        defaults?.set(tasks.filter(\.completed).count, forKey: "widget_completed_tasks")
        defaults?.set(tasks.count, forKey: "widget_total_tasks")
        defaults?.set(tasks.filter(\.completed).count, forKey: "todayCompletedTasks")
        defaults?.set(tasks.count, forKey: "todayTotalTasks")
        defaults?.set(Date().ISO8601Format(), forKey: "widget_last_updated")
        defaults?.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func save(habits: [LevelUpHabit]) {
        let encoded = (try? JSONEncoder().encode(habits)).flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
        defaults?.set(encoded, forKey: "widget_habits_json")
        defaults?.set(Date().ISO8601Format(), forKey: "widget_last_updated")
        defaults?.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func quoteForToday() -> String {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return quotes[abs(day) % quotes.count]
    }
}

struct ToggleTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle level up. Task"
    static var description = IntentDescription("Marks a level up. task complete or incomplete directly from the widget.")

    @Parameter(title: "Task ID") var taskId: String

    init() { taskId = "" }
    init(taskId: String) { self.taskId = taskId }

    func perform() async throws -> some IntentResult {
        LevelUpWidgetStore.toggleTask(id: taskId)
        return .result()
    }
}

struct ToggleHabitIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle level up. Habit"
    static var description = IntentDescription("Marks a level up. habit complete or incomplete directly from the widget.")

    @Parameter(title: "Habit ID") var habitId: String

    init() { habitId = "" }
    init(habitId: String) { self.habitId = habitId }

    func perform() async throws -> some IntentResult {
        if LevelUpWidgetStore.toggleHabit(id: habitId) {
            AudioServicesPlaySystemSound(1520)
        }
        return .result()
    }
}

struct LevelUpProvider: TimelineProvider {
    func placeholder(in context: Context) -> LevelUpEntry { .sample }
    func getSnapshot(in context: Context, completion: @escaping (LevelUpEntry) -> Void) { completion(LevelUpWidgetStore.readEntry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<LevelUpEntry>) -> Void) {
        let entry = LevelUpWidgetStore.readEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

extension LevelUpEntry {
    static let sample = LevelUpEntry(
        date: Date(),
        quoteOfTheDay: "This is your motivational daily quote!",
        tasks: [
            LevelUpTask(id: "sample-run-intervals", title: "Run intervals", subtitle: "2 km progression", category: "Health", completed: false),
            LevelUpTask(id: "sample-pass-exam", title: "Pass Exam", subtitle: "2 km progression", category: "Health", completed: false)
        ],
        habits: [
            LevelUpHabit(id: "sample-water", title: "Water", iconName: "drop", completed: false),
            LevelUpHabit(id: "sample-run", title: "Run", iconName: "figure.run", completed: true),
            LevelUpHabit(id: "sample-read", title: "Read", iconName: "text.book.closed", completed: false),
            LevelUpHabit(id: "sample-mind", title: "Mindful", iconName: "brain.head.profile", completed: false)
        ],
        quoteBackgroundHex: 0x000000,
        quoteTextHex: 0xFFFFFF,
        quoteOverlayOpacity: 0.92
    )
}

private enum WidgetPalette {
    static let white = Color.white
    static let smoke = Color.white.opacity(0.18)
    static let card = Color.white.opacity(0.26)
    static let darkStart = Color(red: 0.19, green: 0.16, blue: 0.14)
    static let darkEnd = Color(red: 0.08, green: 0.07, blue: 0.06)
    static let quoteStart = Color(red: 0.66, green: 0.63, blue: 0.59)
    static let quoteEnd = Color(red: 0.55, green: 0.51, blue: 0.47)
}

struct QuoteGlassWidgetView: View {
    let entry: LevelUpEntry

    var body: some View {
        ZStack(alignment: .leading) {
            Color(hex: entry.quoteBackgroundHex)
                .opacity(entry.quoteOverlayOpacity)
                .overlay(.ultraThinMaterial.opacity(0.10))

            Text("“")
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(Color(hex: entry.quoteTextHex).opacity(0.18))
                .offset(x: 12, y: -50)

            HighlightedQuoteText(quote: entry.quoteOfTheDay)
                .font(.system(size: 23, weight: .regular, design: .rounded))
                .foregroundStyle(Color(hex: entry.quoteTextHex))
                .lineSpacing(6)
                .minimumScaleFactor(0.72)
                .padding(16)
        }
        .containerBackground(Color(hex: entry.quoteBackgroundHex), for: .widget)
    }
}

struct HighlightedQuoteText: View {
    let quote: String

    private var parts: (prefix: String, highlighted: String, suffix: String) {
        let display = quote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "This is your motivational daily quote!"
            : quote
        let words = display.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        let preferredIndex = words.firstIndex { word in
            word.lowercased().trimmingCharacters(in: .punctuationCharacters) == "daily"
        } ?? words.firstIndex { word in
            word.trimmingCharacters(in: .punctuationCharacters).count >= 6
        } ?? 0

        let prefix = preferredIndex == 0 ? "" : words[..<preferredIndex].joined(separator: " ") + " "
        let highlighted = words.indices.contains(preferredIndex) ? words[preferredIndex] : "daily"
        let suffix = preferredIndex + 1 < words.count ? " " + words[(preferredIndex + 1)...].joined(separator: " ") : ""
        return (prefix, highlighted, suffix)
    }

    var body: some View {
        let quoteParts = parts
        (Text(quoteParts.prefix)
            + Text(quoteParts.highlighted).fontWeight(.bold)
            + Text(quoteParts.suffix))
    }
}

struct TodayTasksWidgetView: View {
    let entry: LevelUpEntry

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black
            .overlay(.thinMaterial.opacity(0.10))

            VStack(alignment: .leading, spacing: 6) {
                Text("TODAY'S TASKS")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .tracking(0.55)
                    .lineLimit(1)

                VStack(spacing: 7) {
                    if entry.tasks.isEmpty {
                        Text("No tasks for today")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.82))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 18)
                    } else {
                        ForEach(Array(entry.tasks.prefix(2))) { task in
                            WidgetTaskCard(task: task)
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 10)
        }
        .containerBackground(Color.black, for: .widget)
    }
}

private extension Color {
    init(hex: Int) {
        let red = Double((hex >> 16) & 0xff) / 255
        let green = Double((hex >> 8) & 0xff) / 255
        let blue = Double(hex & 0xff) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

struct HabitIconsWidgetView: View {
    let entry: LevelUpEntry
    let maxHabitCount: Int
    let columns: [GridItem]
    let isLight: Bool

    var body: some View {
        ZStack {
            backgroundColor
                .overlay(.thinMaterial.opacity(isLight ? 0.04 : 0.08))

            if entry.habits.isEmpty {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(iconColor.opacity(0.72))
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Array(entry.habits.prefix(maxHabitCount))) { habit in
                        Button(intent: ToggleHabitIntent(habitId: habit.id)) {
                            habitIcon(habit)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(habit.title)
                        .accessibilityValue(habit.completed ? "Done" : "Open")
                    }
                }
                .padding(maxHabitCount > 4 ? 18 : 16)
            }
        }
        .containerBackground(backgroundColor, for: .widget)
    }

    private var backgroundColor: Color {
        isLight ? Color(hex: 0xF2EEE8) : .black
    }

    private var iconColor: Color {
        isLight ? Color(hex: 0x11100E) : .white
    }

    private var completedBackgroundColor: Color {
        isLight ? Color(hex: 0x11100E) : .white
    }

    private var completedIconColor: Color {
        isLight ? Color(hex: 0xF2EEE8) : .black
    }

    private func habitIcon(_ habit: LevelUpHabit) -> some View {
        let size: CGFloat = maxHabitCount > 4 ? 40 : 48
        let ringSize = size + 8
        return ZStack {
            Circle()
                .stroke(iconColor.opacity(0.18), lineWidth: 3)
                .frame(width: ringSize, height: ringSize)

            Circle()
                .trim(from: 0, to: habit.completed ? 1 : 0)
                .stroke(
                    isLight ? Color(hex: 0x46782E) : .white,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: ringSize, height: ringSize)

            Image(systemName: habit.iconName)
                .font(.system(size: maxHabitCount > 4 ? 19 : 23, weight: .semibold))
                .foregroundStyle(habit.completed ? completedIconColor : iconColor)
                .frame(width: size, height: size)
                .background(habit.completed ? completedBackgroundColor : iconColor.opacity(isLight ? 0.10 : 0.16), in: Circle())
                .overlay(Circle().stroke(iconColor.opacity(habit.completed ? 0.70 : 0.30), lineWidth: 1))
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: ringSize, height: ringSize)
    }
}

struct WidgetTaskCard: View {
    let task: LevelUpTask

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: iconName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(WidgetPalette.smoke, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(task.category.uppercased())
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.64))
                    .lineLimit(1)

                Text(task.title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
            }

            Spacer(minLength: 4)

            Button(intent: ToggleTaskIntent(taskId: task.id)) {
                Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(task.completed ? 0.96 : 0.78))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 50)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(WidgetPalette.card)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        )
    }

    private var iconName: String {
        switch task.category.lowercased() {
        case "health": return "dumbbell"
        case "career": return "briefcase"
        case "finance": return "dollarsign.circle"
        case "relationships": return "heart"
        case "personal": return "sparkles"
        default: return "checklist"
        }
    }
}

struct DailyQuoteWidget: Widget {
    let kind = "LevelUpDailyQuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            QuoteGlassWidgetView(entry: entry)
        }
        .configurationDisplayName("Daily Quote")
        .description("A quiet daily quote from level up.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct TodayTasksWidget: Widget {
    let kind = "LevelUpTodayTasksWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            TodayTasksWidgetView(entry: entry)
        }
        .configurationDisplayName("Today's Tasks")
        .description("Complete visible daily tasks directly from your Home Screen.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct HabitIconsSmallWidget: Widget {
    let kind = "LevelUpHabitIconsSmallWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            HabitIconsWidgetView(
                entry: entry,
                maxHabitCount: 4,
                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2),
                isLight: false
            )
        }
        .configurationDisplayName("level up. Habits")
        .description("Complete your habit icons directly from your Home Screen.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct HabitIconsMediumWidget: Widget {
    let kind = "LevelUpHabitIconsMediumWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            HabitIconsWidgetView(
                entry: entry,
                maxHabitCount: 10,
                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5),
                isLight: false
            )
        }
        .configurationDisplayName("level up. Habit Grid")
        .description("Complete up to ten habit icons from your Home Screen.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct HabitIconsSmallLightWidget: Widget {
    let kind = "LevelUpHabitIconsSmallLightWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            HabitIconsWidgetView(
                entry: entry,
                maxHabitCount: 4,
                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2),
                isLight: true
            )
        }
        .configurationDisplayName("level up. Habits Light")
        .description("Complete your habit icons directly from your Home Screen.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct HabitIconsMediumLightWidget: Widget {
    let kind = "LevelUpHabitIconsMediumLightWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LevelUpProvider()) { entry in
            HabitIconsWidgetView(
                entry: entry,
                maxHabitCount: 10,
                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5),
                isLight: true
            )
        }
        .configurationDisplayName("level up. Habit Grid Light")
        .description("Complete up to ten habit icons from your Home Screen.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

@available(iOS 16.2, *)
struct FocusSessionLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusSessionActivityAttributes.self) { context in
            FocusLiveActivityView(state: context.state)
                .activityBackgroundTint(Color(red: 0.18, green: 0.15, blue: 0.13).opacity(0.88))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Focus", systemImage: "timer")
                        .font(.system(size: 14, weight: .semibold))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    FocusLiveTimerText(state: context.state)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.isPaused ? "Paused" : context.state.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.82))
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(.white)
            } compactTrailing: {
                FocusLiveTimerText(state: context.state)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(.white)
            }
            .keylineTint(.white.opacity(0.55))
        }
    }
}

private struct FocusLiveActivityView: View {
    let state: FocusSessionActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "timer")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.16), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(state.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(state.isPaused ? "Paused" : "Keep your focus")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
            }

            Spacer()

            FocusLiveTimerText(state: state)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .padding(16)
    }
}

private struct FocusLiveTimerText: View {
    let state: FocusSessionActivityAttributes.ContentState

    var body: some View {
        if state.isPaused {
            Text("Paused")
        } else {
            Text(state.endDate, style: .timer)
                .multilineTextAlignment(.trailing)
        }
    }
}

@main
struct LevelUpWidgets: WidgetBundle {
    @WidgetBundleBuilder
    var body: some Widget {
        DailyQuoteWidget()
        TodayTasksWidget()
        HabitIconsSmallWidget()
        HabitIconsMediumWidget()
        HabitIconsSmallLightWidget()
        HabitIconsMediumLightWidget()
        if #available(iOS 16.2, *) {
            FocusSessionLiveActivityWidget()
        }
    }
}
