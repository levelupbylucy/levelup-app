import Foundation

struct CalendarDeadline: Identifiable, Equatable {
    var id: String
    var title: String
    var category: String
    var date: Date
    var goalId: String
}

struct CalendarDaySummary: Equatable {
    var date: Date
    var tasks: [DailyTask]
    var history: DailyTaskHistory?
    var deadlines: [CalendarDeadline]

    var plannedCount: Int { history?.plannedCount ?? tasks.count }
    var completedCount: Int { history?.completedCount ?? tasks.filter(\.completed).count }
    var hasPlannedTasks: Bool { plannedCount > 0 }
    var isComplete: Bool { plannedCount > 0 && completedCount >= plannedCount }
    var isPartial: Bool { completedCount > 0 && completedCount < plannedCount }
}

struct CalendarService {
    func summary(
        for date: Date,
        tasks: [DailyTask],
        goals: [Goal],
        history: [DailyTaskHistory]
    ) -> CalendarDaySummary {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: date)
        let dayTasks = tasks.filter { task in
            guard let plannedFor = task.plannedFor else { return calendar.isDateInToday(normalized) }
            return calendar.isDate(plannedFor, inSameDayAs: normalized)
        }
        let dayHistory = history.first { calendar.isDate($0.date, inSameDayAs: normalized) }
        let deadlines = deadlines(on: normalized, goals: goals)

        return CalendarDaySummary(
            date: normalized,
            tasks: dayTasks,
            history: dayHistory,
            deadlines: deadlines
        )
    }

    func deadlines(on date: Date, goals: [Goal]) -> [CalendarDeadline] {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: date)
        return goals.flatMap { goal in
            let milestoneDeadlines: [CalendarDeadline] = goal.milestones.compactMap { milestone in
                guard let dueDate = milestone.dueDate,
                      calendar.isDate(dueDate, inSameDayAs: normalized) else {
                    return nil
                }
                return CalendarDeadline(
                    id: "\(goal.id)_\(milestone.id)",
                    title: milestone.title,
                    category: goal.category,
                    date: dueDate,
                    goalId: goal.id
                )
            }

            let goalDeadline = goalDeadlineDate(for: goal).flatMap { dueDate -> CalendarDeadline? in
                guard calendar.isDate(dueDate, inSameDayAs: normalized) else { return nil }
                return CalendarDeadline(
                    id: "\(goal.id)_goal_deadline",
                    title: goal.title,
                    category: goal.category,
                    date: dueDate,
                    goalId: goal.id
                )
            }

            return milestoneDeadlines + [goalDeadline].compactMap { $0 }
        }
    }

    private func goalDeadlineDate(for goal: Goal) -> Date? {
        if let dueDate = goal.milestones.compactMap(\.dueDate).max() {
            return dueDate
        }

        let trimmed = goal.timeline.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return nil }

        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        if let date = formatter.date(from: trimmed) {
            return date
        }

        formatter.locale = Locale(identifier: "en_US_POSIX")
        if let date = formatter.date(from: trimmed) {
            return date
        }

        return nil
    }

    func visibleMonths(from start: Date = Date(), through end: Date) -> [Date] {
        let calendar = Calendar.current
        var cursor = calendar.date(from: calendar.dateComponents([.year, .month], from: start)) ?? start
        let endMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: end)) ?? end
        var months: [Date] = []

        while cursor <= endMonth {
            months.append(cursor)
            cursor = calendar.date(byAdding: .month, value: 1, to: cursor) ?? cursor
        }

        return months
    }
}
