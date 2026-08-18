import Foundation

final class LevelUpStorage {
    private enum Key {
        static let authSession = "level_up_auth_session"
        static let user = "level_up_user"
        static let goals = "level_up_goals"
        static let tasks = "level_up_tasks"
        static let taskHistory = "level_up_task_history"
        static let morningHabits = "level_up_morning_habits"
        static let eveningHabits = "level_up_evening_habits"
        static let customRoutineHabits = "level_up_custom_routine_habits"
        static let standaloneHabits = "level_up_standalone_habits"
        static let morningRoutineVisible = "level_up_morning_routine_visible"
        static let eveningRoutineVisible = "level_up_evening_routine_visible"
        static let customRoutineVisible = "level_up_custom_routine_visible"
        static let morningRoutineTitle = "level_up_morning_routine_title"
        static let eveningRoutineTitle = "level_up_evening_routine_title"
        static let morningRoutineTime = "level_up_morning_routine_time"
        static let eveningRoutineTime = "level_up_evening_routine_time"
        static let customRoutineTitle = "level_up_custom_routine_title"
        static let customRoutineTime = "level_up_custom_routine_time"
        static let morningRoutineTint = "level_up_morning_routine_tint"
        static let eveningRoutineTint = "level_up_evening_routine_tint"
        static let customRoutineTint = "level_up_custom_routine_tint"
        static let reminderSettings = "level_up_reminder_settings"
        static let legacyMissions = "level_up_missions"
        static let accountWasReset = "level_up_account_was_reset"
    }

    private static let cloudSyncedPrefix = "level_up_"

    private let defaults: UserDefaults
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
    }

    func loadAuthSession() -> AuthSession? {
        load(AuthSession.self, key: Key.authSession)
    }

    func saveAuthSession(_ session: AuthSession) {
        save(session, key: Key.authSession)
    }

    func clearAuthSession() {
        defaults.removeObject(forKey: Key.authSession)
    }

    func loadAccountCloudBackup(userId: String) -> CloudAppData? {
        load(CloudAppData.self, key: accountCloudBackupKey(userId))
    }

    func saveAccountCloudBackup(userId: String, data: CloudAppData) {
        save(data, key: accountCloudBackupKey(userId))
    }

    func loadUser() -> UserProfile {
        load(UserProfile.self, key: Key.user) ?? .empty
    }

    func saveUser(_ user: UserProfile) {
        save(user, key: Key.user)
    }

    func loadGoals() -> [Goal] {
        load([Goal].self, key: Key.goals) ?? []
    }

    func saveGoals(_ goals: [Goal]) {
        save(goals, key: Key.goals)
    }

    func loadTasks() -> [DailyTask] {
        load([DailyTask].self, key: Key.tasks)
            ?? load([DailyTask].self, key: Key.legacyMissions)
            ?? []
    }

    func saveTasks(_ tasks: [DailyTask]) {
        save(tasks, key: Key.tasks)
        defaults.removeObject(forKey: Key.legacyMissions)
    }

    func loadTaskHistory() -> [DailyTaskHistory] {
        load([DailyTaskHistory].self, key: Key.taskHistory) ?? []
    }

    func saveTaskHistory(_ history: [DailyTaskHistory]) {
        save(history, key: Key.taskHistory)
    }

    func loadMorningHabits() -> [MorningHabit] {
        load([MorningHabit].self, key: Key.morningHabits) ?? []
    }

    func saveMorningHabits(_ habits: [MorningHabit]) {
        save(habits, key: Key.morningHabits)
    }

    func loadEveningHabits() -> [MorningHabit] {
        load([MorningHabit].self, key: Key.eveningHabits) ?? []
    }

    func saveEveningHabits(_ habits: [MorningHabit]) {
        save(habits, key: Key.eveningHabits)
    }

    func loadCustomRoutineHabits() -> [MorningHabit] {
        load([MorningHabit].self, key: Key.customRoutineHabits) ?? []
    }

    func saveCustomRoutineHabits(_ habits: [MorningHabit]) {
        save(habits, key: Key.customRoutineHabits)
    }

    func loadStandaloneHabits() -> [MorningHabit] {
        load([MorningHabit].self, key: Key.standaloneHabits) ?? []
    }

    func saveStandaloneHabits(_ habits: [MorningHabit]) {
        save(habits, key: Key.standaloneHabits)
    }

    func loadMorningRoutineVisible() -> Bool {
        defaults.object(forKey: Key.morningRoutineVisible) as? Bool ?? true
    }

    func saveMorningRoutineVisible(_ isVisible: Bool) {
        defaults.set(isVisible, forKey: Key.morningRoutineVisible)
    }

    func loadEveningRoutineVisible() -> Bool {
        defaults.object(forKey: Key.eveningRoutineVisible) as? Bool ?? true
    }

    func saveEveningRoutineVisible(_ isVisible: Bool) {
        defaults.set(isVisible, forKey: Key.eveningRoutineVisible)
    }

    func loadCustomRoutineVisible() -> Bool {
        defaults.object(forKey: Key.customRoutineVisible) as? Bool ?? false
    }

    func saveCustomRoutineVisible(_ isVisible: Bool) {
        defaults.set(isVisible, forKey: Key.customRoutineVisible)
    }

    func loadMorningRoutineTitle() -> String {
        defaults.string(forKey: Key.morningRoutineTitle) ?? "MORNING ROUTINE"
    }

    func saveMorningRoutineTitle(_ title: String) {
        defaults.set(title, forKey: Key.morningRoutineTitle)
    }

    func loadEveningRoutineTitle() -> String {
        defaults.string(forKey: Key.eveningRoutineTitle) ?? "EVENING ROUTINE"
    }

    func saveEveningRoutineTitle(_ title: String) {
        defaults.set(title, forKey: Key.eveningRoutineTitle)
    }

    func loadMorningRoutineTimeMinutes() -> Int {
        let stored = defaults.integer(forKey: Key.morningRoutineTime)
        return stored > 0 ? stored : 7 * 60
    }

    func saveMorningRoutineTimeMinutes(_ minutes: Int) {
        defaults.set(minutes, forKey: Key.morningRoutineTime)
    }

    func loadEveningRoutineTimeMinutes() -> Int {
        let stored = defaults.integer(forKey: Key.eveningRoutineTime)
        return stored > 0 ? stored : 22 * 60
    }

    func saveEveningRoutineTimeMinutes(_ minutes: Int) {
        defaults.set(minutes, forKey: Key.eveningRoutineTime)
    }

    func loadCustomRoutineTitle() -> String {
        defaults.string(forKey: Key.customRoutineTitle) ?? "ROUTINE"
    }

    func saveCustomRoutineTitle(_ title: String) {
        defaults.set(title, forKey: Key.customRoutineTitle)
    }

    func loadCustomRoutineTimeMinutes() -> Int {
        let stored = defaults.integer(forKey: Key.customRoutineTime)
        return stored > 0 ? stored : 14 * 60
    }

    func saveCustomRoutineTimeMinutes(_ minutes: Int) {
        defaults.set(minutes, forKey: Key.customRoutineTime)
    }

    func loadMorningRoutineTintHex() -> Int? {
        defaults.object(forKey: Key.morningRoutineTint) as? Int
    }

    func saveMorningRoutineTintHex(_ tintHex: Int?) {
        saveOptionalInt(tintHex, key: Key.morningRoutineTint)
    }

    func loadEveningRoutineTintHex() -> Int? {
        defaults.object(forKey: Key.eveningRoutineTint) as? Int
    }

    func saveEveningRoutineTintHex(_ tintHex: Int?) {
        saveOptionalInt(tintHex, key: Key.eveningRoutineTint)
    }

    func loadCustomRoutineTintHex() -> Int? {
        defaults.object(forKey: Key.customRoutineTint) as? Int
    }

    func saveCustomRoutineTintHex(_ tintHex: Int?) {
        saveOptionalInt(tintHex, key: Key.customRoutineTint)
    }

    func loadReminderSettings() -> ReminderSettings {
        load(ReminderSettings.self, key: Key.reminderSettings) ?? ReminderSettings()
    }

    func saveReminderSettings(_ settings: ReminderSettings) {
        save(settings, key: Key.reminderSettings)
    }

    func loadCloudSyncedAppStorage() -> [String: CloudUserDefaultValue] {
        defaults.dictionaryRepresentation().reduce(into: [:]) { result, entry in
            guard shouldSyncAppStorageKey(entry.key),
                  let value = CloudUserDefaultValue(propertyListValue: entry.value) else {
                return
            }
            result[entry.key] = value
        }
    }

    func applyCloudSyncedAppStorage(_ values: [String: CloudUserDefaultValue]) {
        removeCloudSyncedAppStorage()
        for (key, value) in values where shouldSyncAppStorageKey(key) {
            defaults.set(value.propertyListValue, forKey: key)
        }
    }

    func clearAll() {
        [
            Key.authSession,
            Key.user,
            Key.goals,
            Key.tasks,
            Key.taskHistory,
            Key.morningHabits,
            Key.eveningHabits,
            Key.customRoutineHabits,
            Key.standaloneHabits,
            Key.morningRoutineVisible,
            Key.eveningRoutineVisible,
            Key.customRoutineVisible,
            Key.morningRoutineTitle,
            Key.eveningRoutineTitle,
            Key.morningRoutineTime,
            Key.eveningRoutineTime,
            Key.customRoutineTitle,
            Key.customRoutineTime,
            Key.morningRoutineTint,
            Key.eveningRoutineTint,
            Key.customRoutineTint,
            Key.reminderSettings,
            Key.legacyMissions,
            "level_up_show_first_goal_lucy_message",
            "level_up_first_goal_guidance_step",
            "level_up_lucy_message_unread",
            "level_up_daily_reflection_text",
            "level_up_haptics_enabled",
            "level_up_dark_text_mode",
            "level_up_is_pro"
        ].forEach(defaults.removeObject)

        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("level_up_daily_reflection_") {
            defaults.removeObject(forKey: key)
        }
        removeCloudSyncedAppStorage()
    }

    func markAccountReset() {
        defaults.set(true, forKey: Key.accountWasReset)
    }

    func accountWasReset() -> Bool {
        defaults.bool(forKey: Key.accountWasReset)
    }

    func clearAccountResetFlag() {
        defaults.removeObject(forKey: Key.accountWasReset)
    }

    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let raw = defaults.string(forKey: key),
              let data = raw.data(using: .utf8) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func saveOptionalInt(_ value: Int?, key: String) {
        if let value {
            defaults.set(value, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? encoder.encode(value),
              let raw = String(data: data, encoding: .utf8) else { return }
        defaults.set(raw, forKey: key)
    }

    private func removeCloudSyncedAppStorage() {
        for key in defaults.dictionaryRepresentation().keys where shouldSyncAppStorageKey(key) {
            defaults.removeObject(forKey: key)
        }
    }

    private func shouldSyncAppStorageKey(_ key: String) -> Bool {
        guard key.hasPrefix(Self.cloudSyncedPrefix) else { return false }
        let excludedKeys: Set<String> = [
            Key.authSession,
            Key.user,
            Key.goals,
            Key.tasks,
            Key.taskHistory,
            Key.morningHabits,
            Key.eveningHabits,
            Key.customRoutineHabits,
            Key.standaloneHabits,
            Key.morningRoutineVisible,
            Key.eveningRoutineVisible,
            Key.customRoutineVisible,
            Key.morningRoutineTitle,
            Key.eveningRoutineTitle,
            Key.morningRoutineTime,
            Key.eveningRoutineTime,
            Key.customRoutineTitle,
            Key.customRoutineTime,
            Key.morningRoutineTint,
            Key.eveningRoutineTint,
            Key.customRoutineTint,
            Key.reminderSettings,
            Key.legacyMissions,
            Key.accountWasReset,
            "level_up_pending_future_letter_open"
        ]
        guard excludedKeys.contains(key) == false else { return false }
        guard key.hasPrefix("level_up_account_cloud_backup_") == false else { return false }
        return true
    }

    private func accountCloudBackupKey(_ userId: String) -> String {
        "level_up_account_cloud_backup_\(userId)"
    }
}
