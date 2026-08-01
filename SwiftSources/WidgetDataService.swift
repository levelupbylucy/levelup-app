import Foundation

struct WidgetTaskPayload: Codable {
    var id: String
    var title: String
    var subtitle: String?
    var category: String?
    var completed: Bool
}

final class WidgetDataService {
    private let defaults: UserDefaults?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(appGroupId: String = LevelUpAppConfig.appGroupId) {
        self.defaults = UserDefaults(suiteName: appGroupId)
    }

    func update(
        todayCompletedTasks: Int,
        todayTotalTasks: Int,
        currentStreak: Int,
        todayFocusTask: String,
        todayFocusGoal: String,
        futureVision: String,
        visionClarity: Int,
        identityTags: [String],
        currentGoalTitle: String,
        currentGoalProgress: Int,
        currentGoalTask: String,
        currentGoalTargetDate: String,
        quoteOfTheDay: String,
        todayTasks: [DailyTask]
    ) {
        defaults?.set(todayCompletedTasks, forKey: "todayCompletedTasks")
        defaults?.set(todayTotalTasks, forKey: "todayTotalTasks")
        defaults?.set(currentStreak, forKey: "currentStreak")
        defaults?.set(todayFocusTask, forKey: "todayFocusTask")
        defaults?.set(todayFocusGoal, forKey: "todayFocusGoal")
        defaults?.set(futureVision, forKey: "futureVision")
        defaults?.set(visionClarity, forKey: "visionClarity")
        defaults?.set(identityTags, forKey: "identityTags")
        defaults?.set(currentGoalTitle, forKey: "currentGoalTitle")
        defaults?.set(currentGoalProgress, forKey: "currentGoalProgress")
        defaults?.set(currentGoalTask, forKey: "currentGoalTask")
        defaults?.set(currentGoalTargetDate, forKey: "currentGoalTargetDate")
        defaults?.set(quoteOfTheDay, forKey: "quoteOfTheDay")
        defaults?.set(currentStreak, forKey: "widget_streak")
        defaults?.set(todayCompletedTasks, forKey: "widget_completed_tasks")
        defaults?.set(todayTotalTasks, forKey: "widget_total_tasks")
        defaults?.set(quoteOfTheDay, forKey: "widget_quote")
        defaults?.set(Date().iso8601String, forKey: "widget_last_updated")

        let taskPayloads = todayTasks.prefix(3).map {
            WidgetTaskPayload(
                id: $0.id,
                title: $0.title,
                subtitle: $0.subtitle,
                category: $0.category,
                completed: $0.completed
            )
        }
        if let data = try? encoder.encode(taskPayloads),
           let raw = String(data: data, encoding: .utf8) {
            defaults?.set(raw, forKey: "widget_tasks_json")
        }

        defaults?.synchronize()

        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    func readTaskStates() -> [String: Bool] {
        guard let raw = defaults?.string(forKey: "widget_tasks_json"),
              let data = raw.data(using: .utf8),
              let tasks = try? decoder.decode([WidgetTaskPayload].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, $0.completed) })
    }
}

#if canImport(WidgetKit)
import WidgetKit
#endif

private extension Date {
    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }
}

