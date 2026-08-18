import Foundation

struct GoalTaskScheduler {
    func starterTasks(for goal: Goal, now: Date = Date()) -> [DailyTask] {
        if goal.milestones.isEmpty {
            return [
                DailyTask(
                    id: "task_\(goal.id)_first_step",
                    title: "Take the first step",
                    subtitle: "Your first visible proof toward \(goal.title)",
                    category: goal.category,
                    completed: false,
                    goalId: goal.id,
                    plannedFor: now,
                    dueDate: nil,
                    repeatGroupId: nil,
                    repeatIndex: 1,
                    repeatTotal: 1,
                    repeatWeekdays: [],
                    completedAt: nil
                )
            ]
        }

        return generateTasks(for: goal, now: now, limitPerMilestone: 30)
    }

    func generateTasks(
        for goal: Goal,
        now: Date = Date(),
        limitPerMilestone: Int = 90
    ) -> [DailyTask] {
        goal.milestones.flatMap { milestone in
            tasks(for: milestone, goal: goal, now: now, limit: limitPerMilestone)
        }
    }

    func tasks(
        for milestone: Milestone,
        goal: Goal,
        now: Date = Date(),
        limit: Int = 90
    ) -> [DailyTask] {
        let start = Calendar.current.startOfDay(for: now)
        let groupId = "repeat_\(goal.id)_\(milestone.id)"

        if milestone.repeatsDaily {
            return repeatedTasks(
                milestone: milestone,
                goal: goal,
                groupId: groupId,
                start: start,
                end: milestone.dueDate ?? defaultEndDate(for: goal, now: now),
                allowedWeekdays: Array(1...7),
                limit: limit
            )
        }

        if milestone.repeatWeekdays.isEmpty == false {
            return repeatedTasks(
                milestone: milestone,
                goal: goal,
                groupId: groupId,
                start: start,
                end: milestone.dueDate ?? defaultEndDate(for: goal, now: now),
                allowedWeekdays: milestone.repeatWeekdays,
                limit: limit
            )
        }

        return [
            DailyTask(
                id: "task_\(goal.id)_\(milestone.id)",
                title: milestone.title,
                subtitle: milestoneTaskSubtitle(milestone, goalTitle: goal.title),
                category: goal.category,
                completed: milestone.completed,
                goalId: goal.id,
                plannedFor: milestone.dueDate ?? now,
                dueDate: milestone.dueDate,
                repeatGroupId: nil,
                repeatIndex: 1,
                repeatTotal: 1,
                repeatWeekdays: [],
                completedAt: milestone.completed ? now : nil
            )
        ]
    }

    func updatedGoalProgress(_ goal: Goal, tasks: [DailyTask], now: Date = Date()) -> Goal {
        let goalTasks = tasks.filter { $0.goalId == goal.id }
        guard goalTasks.isEmpty == false else {
            return updatedMilestoneProgress(goal, now: now)
        }

        var updated = goal
        let progress = Double(goalTasks.filter(\.completed).count) / Double(goalTasks.count)
        updated.progress = progress
        updated.completed = progress >= 1
        updated.completedAt = progress >= 1 ? now : nil
        return updated
    }

    private func updatedMilestoneProgress(_ goal: Goal, now: Date) -> Goal {
        guard goal.milestones.isEmpty == false else { return goal }
        var updated = goal
        let progress = Double(goal.milestones.filter(\.completed).count) / Double(goal.milestones.count)
        updated.progress = progress
        updated.completed = progress >= 1
        updated.completedAt = progress >= 1 ? now : nil
        return updated
    }

    private func repeatedTasks(
        milestone: Milestone,
        goal: Goal,
        groupId: String,
        start: Date,
        end: Date,
        allowedWeekdays: [Int],
        limit: Int
    ) -> [DailyTask] {
        var tasks: [DailyTask] = []
        var cursor = start
        let weekdays = Set(allowedWeekdays)
        let calendar = Calendar.current

        while cursor <= end && tasks.count < limit {
            let weekday = calendar.component(.weekday, from: cursor).levelUpWeekday
            if weekdays.contains(weekday) {
                let plannedFor = dateByApplyingMilestoneTime(from: milestone.dueDate, to: cursor)
                tasks.append(
                    DailyTask(
                        id: "task_\(goal.id)_\(milestone.id)_\(dayKey(cursor))",
                        title: milestone.title,
                        subtitle: milestoneTaskSubtitle(milestone, goalTitle: goal.title),
                        category: goal.category,
                        completed: false,
                        goalId: goal.id,
                        plannedFor: plannedFor,
                        dueDate: milestone.dueDate,
                        repeatGroupId: groupId,
                        repeatIndex: tasks.count + 1,
                        repeatTotal: 1,
                        repeatWeekdays: allowedWeekdays,
                        completedAt: nil
                    )
                )
            }
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor.addingTimeInterval(24 * 60 * 60)
        }

        let total = max(tasks.count, 1)
        return tasks.map { task in
            var copy = task
            copy.repeatTotal = total
            return copy
        }
    }

    private func defaultEndDate(for goal: Goal, now: Date) -> Date {
        if let latest = goal.milestones.compactMap(\.dueDate).max() {
            return latest
        }
        return Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
    }

    private func milestoneTaskSubtitle(_ milestone: Milestone, goalTitle: String) -> String {
        if milestone.repeatsDaily { return "Daily action toward \(goalTitle)" }
        if milestone.repeatWeekdays.isEmpty == false {
            return "Repeats \(weekdayLabel(milestone.repeatWeekdays)) toward \(goalTitle)"
        }
        if let dueDate = milestone.dueDate {
            return "Planned for \(formattedDate(dueDate))"
        }
        if milestone.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return milestone.subtitle
        }
        return "Your next visible proof toward \(goalTitle)"
    }

    private func dateByApplyingMilestoneTime(from timeSource: Date?, to day: Date) -> Date {
        guard let timeSource else { return day }
        let calendar = Calendar.current
        let time = calendar.dateComponents([.hour, .minute], from: timeSource)
        guard (time.hour ?? 0) != 0 || (time.minute ?? 0) != 0 else { return day }
        var dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
        dayComponents.hour = time.hour
        dayComponents.minute = time.minute
        return calendar.date(from: dayComponents) ?? day
    }

    private func weekdayLabel(_ days: [Int]) -> String {
        let labels = [1: "Mon", 2: "Tue", 3: "Wed", 4: "Thu", 5: "Fri", 6: "Sat", 7: "Sun"]
        return days.sorted().compactMap { labels[$0] }.joined(separator: ", ")
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

private extension Int {
    var levelUpWeekday: Int {
        self == 1 ? 7 : self - 1
    }
}
