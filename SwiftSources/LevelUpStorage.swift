import Foundation

final class LevelUpStorage {
    private enum Key {
        static let authSession = "level_up_auth_session"
        static let user = "level_up_user"
        static let goals = "level_up_goals"
        static let tasks = "level_up_tasks"
        static let taskHistory = "level_up_task_history"
        static let reminderSettings = "level_up_reminder_settings"
        static let legacyMissions = "level_up_missions"
        static let accountWasReset = "level_up_account_was_reset"
    }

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

    func loadReminderSettings() -> ReminderSettings {
        load(ReminderSettings.self, key: Key.reminderSettings) ?? ReminderSettings()
    }

    func saveReminderSettings(_ settings: ReminderSettings) {
        save(settings, key: Key.reminderSettings)
    }

    func clearAll() {
        [
            Key.authSession,
            Key.user,
            Key.goals,
            Key.tasks,
            Key.taskHistory,
            Key.reminderSettings,
            Key.legacyMissions,
            "level_up_show_first_goal_lucy_message",
            "level_up_first_goal_guidance_step",
            "level_up_lucy_message_unread",
            "level_up_daily_reflection_text",
            "level_up_haptics_enabled",
            "level_up_dark_text_mode"
        ].forEach(defaults.removeObject)

        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("level_up_daily_reflection_") {
            defaults.removeObject(forKey: key)
        }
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

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? encoder.encode(value),
              let raw = String(data: data, encoding: .utf8) else { return }
        defaults.set(raw, forKey: key)
    }
}
