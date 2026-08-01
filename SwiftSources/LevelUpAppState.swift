import Foundation
import SwiftUI

@MainActor
final class LevelUpAppState: ObservableObject {
    @Published var authSession: AuthSession?
    @Published var user: UserProfile = .empty
    @Published var goals: [Goal] = []
    @Published var tasks: [DailyTask] = []
    @Published var taskHistory: [DailyTaskHistory] = []
    @Published var reminderSettings = ReminderSettings()
    @Published var selectedTab: MainTab = .home

    private let storage: LevelUpStorage
    private let authService: AuthService
    private let firestoreDataService: FirestoreDataService
    private let notificationService: LucyNotificationService
    private let widgetDataService: WidgetDataService
    private let aiService: AiService
    private let videoService: FirebaseVideoService
    private let taskScheduler: GoalTaskScheduler

    init(
        storage: LevelUpStorage = LevelUpStorage(),
        authService: AuthService? = nil,
        firestoreDataService: FirestoreDataService = FirestoreDataService(),
        notificationService: LucyNotificationService = .shared,
        widgetDataService: WidgetDataService = WidgetDataService(),
        aiService: AiService = AiService(),
        videoService: FirebaseVideoService = FirebaseVideoService(),
        taskScheduler: GoalTaskScheduler = GoalTaskScheduler()
    ) {
        self.storage = storage
        self.authService = authService ?? .shared
        self.firestoreDataService = firestoreDataService
        self.notificationService = notificationService
        self.widgetDataService = widgetDataService
        self.aiService = aiService
        self.videoService = videoService
        self.taskScheduler = taskScheduler
    }

    func load() async {
        authService.configureFirebaseIfNeeded()
        authSession = authService.currentSession() ?? storage.loadAuthSession()
        user = storage.loadUser()
        goals = storage.loadGoals()
        tasks = storage.loadTasks()
        taskHistory = storage.loadTaskHistory()
        reminderSettings = storage.loadReminderSettings()
        seedTestDataIfNeeded()
        clearFutureTaskCompletions()
        applyWidgetTaskStateChanges()
        await notificationService.markAppOpenedAndScheduleInactivity(reminderSettings)
        await evaluateLucyNotifications()
        syncWidgetData()
        applyDebugLaunchArguments()
    }

    func continueAsGuest() {
        let session = AuthSession.guest()
        authSession = session
        storage.saveAuthSession(session)
        syncWidgetData()
    }

    func signInWithGoogle() async throws {
        let session = try await authService.signInWithGoogle()
        authSession = session
        storage.saveAuthSession(session)

        try? await firestoreDataService.prepareUserDocument(
            userId: session.userId,
            session: session
        )
        try? await firestoreDataService.mergeLocalDataAfterSignIn(
            userId: session.userId,
            user: user,
            goals: goals,
            tasks: tasks,
            taskHistory: taskHistory
        )
        syncWidgetData()
    }

    func signOut() {
        try? authService.signOut()
        authSession = nil
        storage.clearAuthSession()
        syncWidgetData()
    }

    func resetLocalAccount() async {
        try? authService.signOut()
        await notificationService.cancelLevelUpNotifications()
        storage.clearAll()
        storage.markAccountReset()
        authSession = nil
        user = .empty
        goals = []
        tasks = []
        taskHistory = []
        reminderSettings = ReminderSettings()
        syncWidgetData()
    }

    func syncFromWidgetIfNeeded() async {
        applyWidgetTaskStateChanges()
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveUser(_ updatedUser: UserProfile) {
        user = updatedUser
        storage.saveUser(updatedUser)
        if let userId = authSession?.userId, authSession?.isSignedIn == true {
            Task {
                try? await firestoreDataService.saveUserProfile(userId: userId, user: updatedUser)
            }
        }
        syncWidgetData()
    }

    func toggleTask(_ task: DailyTask) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let wasAllComplete = todaysTasksHaveAllCompleted
        var updated = tasks[index]
        updated.completed.toggle()
        updated.completedAt = updated.completed ? Date() : nil
        tasks[index] = updated
        if let goalId = updated.goalId {
            updateGoalProgressFromTasks(goalId: goalId)
            storage.saveGoals(goals)
        }
        storage.saveTasks(tasks)
        updateTaskHistory(for: updated.plannedFor ?? Date())
        await evaluateLucyNotifications()
        syncWidgetData()

        if todaysTasksHaveAllCompleted && !wasAllComplete {
            await notificationService.showAllGoalsCompletedNotification()
        }
    }

    func deleteTask(_ task: DailyTask) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let removed = tasks.remove(at: index)
        storage.saveTasks(tasks)
        updateTaskHistory(for: removed.plannedFor ?? Date())

        if let goalId = removed.goalId {
            updateGoalProgressFromTasks(goalId: goalId)
            storage.saveGoals(goals)
        }

        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveGoals(_ updatedGoals: [Goal]) {
        goals = updatedGoals
        storage.saveGoals(updatedGoals)
        syncWidgetData()
    }

    func addGoal(_ goal: Goal, generateTasks: Bool = true) async {
        goals = [goal] + goals.filter { $0.id != goal.id }
        if generateTasks {
            let existingIds = Set(tasks.map(\.id))
            let generated = taskScheduler
                .starterTasks(for: goal)
                .filter { existingIds.contains($0.id) == false }
            tasks = generated + tasks
            storage.saveTasks(tasks)
            updateTaskHistory(for: Date())
        }
        storage.saveGoals(goals)
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func addTask(_ task: DailyTask) async {
        await addTasks([task])
    }

    func addTasks(_ newTasks: [DailyTask]) async {
        guard newTasks.isEmpty == false else { return }

        let incomingIds = Set(newTasks.map(\.id))
        tasks = newTasks + tasks.filter { incomingIds.contains($0.id) == false }
        storage.saveTasks(tasks)

        let calendar = Calendar.current
        let affectedDates = Set(newTasks.map { calendar.startOfDay(for: $0.plannedFor ?? Date()) })
        affectedDates.forEach(updateTaskHistory)

        let affectedGoalIds = Set(newTasks.compactMap(\.goalId))
        affectedGoalIds.forEach(updateGoalProgressFromTasks)
        if affectedGoalIds.isEmpty == false {
            storage.saveGoals(goals)
        }

        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func updateGoal(_ goal: Goal, regenerateMissingTasks: Bool = false) async {
        goals = goals.map { $0.id == goal.id ? goal : $0 }
        if regenerateMissingTasks {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let removedDates = tasks.compactMap { task -> Date? in
                guard task.goalId == goal.id,
                      task.completed == false,
                      let plannedFor = task.plannedFor,
                      plannedFor >= today else { return nil }
                return calendar.startOfDay(for: plannedFor)
            }
            tasks = tasks.filter { task in
                guard task.goalId == goal.id,
                      task.completed == false,
                      let plannedFor = task.plannedFor else { return true }
                return plannedFor < today
            }
            let existingIds = Set(tasks.map(\.id))
            let generated = taskScheduler
                .generateTasks(for: goal)
                .filter { existingIds.contains($0.id) == false }
            tasks = generated + tasks
            storage.saveTasks(tasks)
            let affectedDates = Set(removedDates + generated.compactMap { $0.plannedFor.map { calendar.startOfDay(for: $0) } })
            affectedDates.forEach(updateTaskHistory)
        }
        storage.saveGoals(goals)
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func deleteGoal(_ goalId: String) async {
        goals = goals.filter { $0.id != goalId }
        tasks = tasks.filter { $0.goalId != goalId }
        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        updateTaskHistory(for: Date())
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func restoreGoal(_ goalId: String) async {
        goals = goals.map { goal in
            guard goal.id == goalId else { return goal }
            var updated = goal
            updated.completed = false
            updated.completedAt = nil
            updated.startedAt = updated.startedAt ?? Date()
            updated.progress = min(updated.progress, 0.95)
            updated.paused = false
            return updated
        }
        storage.saveGoals(goals)
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func toggleMilestone(goalId: String, milestoneId: String) async {
        goals = goals.map { goal in
            guard goal.id == goalId else { return goal }
            var updated = goal
            updated.milestones = updated.milestones.map { milestone in
                guard milestone.id == milestoneId else { return milestone }
                var copy = milestone
                copy.completed.toggle()
                return copy
            }
            updated = taskScheduler.updatedGoalProgress(updated, tasks: tasks)
            return updated
        }
        storage.saveGoals(goals)
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func completeGoal(_ goalId: String) async {
        goals = goals.map { goal in
            guard goal.id == goalId else { return goal }
            var updated = goal
            updated.completed = true
            updated.progress = 1
            updated.completedAt = Date()
            updated.milestones = updated.milestones.map { milestone in
                var copy = milestone
                copy.completed = true
                return copy
            }
            return updated
        }
        storage.saveGoals(goals)
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveTasks(_ updatedTasks: [DailyTask]) async {
        tasks = updatedTasks
        storage.saveTasks(updatedTasks)
        updateTaskHistory(for: Date())
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveReminderSettings(_ settings: ReminderSettings) async {
        reminderSettings = settings
        storage.saveReminderSettings(settings)
        await evaluateLucyNotifications()
    }

    var activeGoals: [Goal] {
        goals.filter { !$0.completed && !$0.paused }
    }

    var completedGoals: [Goal] {
        goals.filter(\.completed)
    }

    var todaysTasks: [DailyTask] {
        let today = Calendar.current.startOfDay(for: Date())
        return tasks.filter { task in
            guard let plannedFor = task.plannedFor else { return true }
            return Calendar.current.isDate(plannedFor, inSameDayAs: today)
        }
    }

    var todaysCompletedCount: Int {
        todaysTasks.filter(\.completed).count
    }

    var todaysTasksHaveAllCompleted: Bool {
        !todaysTasks.isEmpty && todaysCompletedCount >= todaysTasks.count
    }

    var quoteOfTheDay: String {
        QuoteCatalog.quote()
    }

    var lucyVideos: [LucyVideo] {
        FirebaseVideoService.defaultVideos
    }

    func videoURL(for video: LucyVideo) async -> URL? {
        try? await videoService.downloadURL(for: video.storagePath)
    }

    func thumbnailURL(for video: LucyVideo) async -> URL? {
        try? await videoService.downloadURL(for: video.thumbnailPath)
    }

    private func applyDebugLaunchArguments() {
        guard ProcessInfo.processInfo.arguments.contains("--open-motivate") else { return }
        selectedTab = .motivate
    }

    private func seedTestDataIfNeeded() {
        guard storage.accountWasReset() == false else { return }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today

        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: monday) ?? today
        }

        let runGoalId = "test_goal_run_5k"
        let appGoalId = "test_goal_build_app_mvp"
        let seededGoalIds: Set<String> = [runGoalId, appGoalId]
        let runDeadline = calendar.date(byAdding: .day, value: 30, to: today) ?? today
        let appDeadline = calendar.date(byAdding: .day, value: 60, to: today) ?? today

        let seededGoals = [
            Goal(
                id: runGoalId,
                category: "Health",
                title: "Run 5 km",
                detail: "Build an easy running rhythm",
                progress: 0,
                vision: "Become healthy and consistent.",
                timeline: runDeadline.formatted(date: .abbreviated, time: .omitted),
                completed: false,
                milestones: [
                    Milestone(
                        id: "\(runGoalId)_task_template",
                        title: "Easy run",
                        subtitle: "3 runs per week",
                        completed: false,
                        dueDate: runDeadline,
                        repeatsDaily: false,
                        repeatWeekdays: [2, 4, 6]
                    )
                ],
                startedAt: today,
                completedAt: nil,
                paused: false
            ),
            Goal(
                id: appGoalId,
                category: "Career",
                title: "Build app MVP",
                detail: "Ship one clear product flow",
                progress: 0,
                vision: "Create my own mobile app.",
                timeline: appDeadline.formatted(date: .abbreviated, time: .omitted),
                completed: false,
                milestones: [
                    Milestone(
                        id: "\(appGoalId)_task_template",
                        title: "Work on MVP",
                        subtitle: "30 minutes",
                        completed: false,
                        dueDate: appDeadline,
                        repeatsDaily: false,
                        repeatWeekdays: [2, 3, 4, 5]
                    )
                ],
                startedAt: today,
                completedAt: nil,
                paused: false
            )
        ]

        let seededTasks = [
            DailyTask(
                id: "test_task_run_monday",
                title: "Easy run",
                subtitle: "20 minutes",
                category: "Health",
                completed: true,
                goalId: runGoalId,
                plannedFor: day(0),
                dueDate: day(0),
                repeatGroupId: "test_repeat_run",
                repeatIndex: 1,
                repeatTotal: 3,
                repeatWeekdays: [2, 4, 6],
                completedAt: day(0)
            ),
            DailyTask(
                id: "test_task_app_monday",
                title: "Design one MVP screen",
                subtitle: "30 minutes",
                category: "Career",
                completed: false,
                goalId: appGoalId,
                plannedFor: day(0),
                dueDate: day(0),
                repeatGroupId: "test_repeat_app",
                repeatIndex: 1,
                repeatTotal: 4,
                repeatWeekdays: [2, 3, 4, 5],
                completedAt: nil
            ),
            DailyTask(
                id: "test_task_app_tuesday",
                title: "Write MVP task flow",
                subtitle: "30 minutes",
                category: "Career",
                completed: false,
                goalId: appGoalId,
                plannedFor: day(1),
                dueDate: day(1),
                repeatGroupId: "test_repeat_app",
                repeatIndex: 2,
                repeatTotal: 4,
                repeatWeekdays: [2, 3, 4, 5],
                completedAt: nil
            ),
            DailyTask(
                id: "test_task_run_wednesday",
                title: "Run intervals",
                subtitle: "2 km progression",
                category: "Health",
                completed: false,
                goalId: runGoalId,
                plannedFor: day(2),
                dueDate: day(2),
                repeatGroupId: "test_repeat_run",
                repeatIndex: 2,
                repeatTotal: 3,
                repeatWeekdays: [2, 4, 6],
                completedAt: nil
            ),
            DailyTask(
                id: "test_task_run_friday",
                title: "Long easy run",
                subtitle: "3 km",
                category: "Health",
                completed: false,
                goalId: runGoalId,
                plannedFor: day(4),
                dueDate: day(4),
                repeatGroupId: "test_repeat_run",
                repeatIndex: 3,
                repeatTotal: 3,
                repeatWeekdays: [2, 4, 6],
                completedAt: nil
            )
        ]

        let existingGoalIds = Set(goals.map(\.id))
        let newGoals = seededGoals.filter { existingGoalIds.contains($0.id) == false }
        let existingTaskIds = Set(tasks.map(\.id))
        let newTasks = seededTasks.filter { existingTaskIds.contains($0.id) == false }

        guard newGoals.isEmpty == false || newTasks.isEmpty == false else { return }

        goals = newGoals + goals
        tasks = newTasks + tasks

        for goalId in seededGoalIds {
            updateGoalProgressFromTasks(goalId: goalId)
        }

        storage.saveGoals(goals)
        storage.saveTasks(tasks)

        let affectedDays = Set(newTasks.map { calendar.startOfDay(for: $0.plannedFor ?? today) })
        affectedDays.forEach { updateTaskHistory(for: $0) }
    }

    func generateTaskPlan(
        goalTitle: String,
        category: String,
        deadline: Date,
        daysPerWeek: Int,
        minutesPerSession: Int,
        preferredWeekdays: [Int]
    ) async -> AiTaskPlanResult {
        await aiService.generateTaskPlan(
            AiTaskPlanRequest(
                goalTitle: goalTitle,
                category: category,
                deadline: deadline,
                daysPerWeek: daysPerWeek,
                minutesPerSession: minutesPerSession,
                preferredWeekdays: preferredWeekdays
            )
        )
    }

    func generateFutureImage(sourceImageData: Data, mimeType: String) async -> URL? {
        guard let result = try? await aiService.generateFutureImage(
            sourceImageData: sourceImageData,
            mimeType: mimeType,
            vision: user.vision,
            areaVisions: user.areaVisions
        ) else {
            return nil
        }
        return URL(string: result.imageUrl)
    }

    private func clearFutureTaskCompletions() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var changedTaskDates: Set<Date> = []
        var changedGoalIds: Set<String> = []

        tasks = tasks.map { task in
            guard let plannedFor = task.plannedFor, calendar.startOfDay(for: plannedFor) > today, task.completed else {
                return task
            }
            var updated = task
            updated.completed = false
            updated.completedAt = nil
            changedTaskDates.insert(calendar.startOfDay(for: plannedFor))
            if let goalId = task.goalId { changedGoalIds.insert(goalId) }
            return updated
        }

        guard changedTaskDates.isEmpty == false else { return }
        storage.saveTasks(tasks)
        changedGoalIds.forEach(updateGoalProgressFromTasks)
        storage.saveGoals(goals)
        changedTaskDates.forEach(updateTaskHistory)
    }

    private func updateTaskHistory(for date: Date) {
        let normalized = Calendar.current.startOfDay(for: date)
        let dayTasks = tasks.filter { task in
            guard let plannedFor = task.plannedFor else { return Calendar.current.isDateInToday(normalized) }
            return Calendar.current.isDate(plannedFor, inSameDayAs: normalized)
        }
        let history = DailyTaskHistory(
            date: normalized,
            plannedCount: dayTasks.count,
            completedCount: dayTasks.filter(\.completed).count
        )
        if let index = taskHistory.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: normalized) }) {
            taskHistory[index] = history
        } else {
            taskHistory.append(history)
        }
        storage.saveTaskHistory(taskHistory)
        recalculatePlannedDayStreak()
    }

    private func updateGoalProgressFromTasks(goalId: String) {
        guard let goal = goals.first(where: { $0.id == goalId }) else { return }
        let updated = taskScheduler.updatedGoalProgress(goal, tasks: tasks)
        goals = goals.map { $0.id == goalId ? updated : $0 }
    }

    private func recalculatePlannedDayStreak() {
        let calendar = Calendar.current
        var cursor = calendar.startOfDay(for: Date())
        var streak = 0

        for _ in 0..<365 {
            if let history = taskHistory.first(where: { calendar.isDate($0.date, inSameDayAs: cursor) }) {
                if history.plannedCount == 0 {
                    cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
                    continue
                }
                if history.isComplete {
                    streak += 1
                    cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
                    continue
                }
                break
            }
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }

        if user.streakDays != streak {
            var updated = user
            updated.streakDays = streak
            updated.lastStreakCompletedDay = streak > 0 ? Date() : nil
            user = updated
            storage.saveUser(updated)
        }
    }

    private func applyWidgetTaskStateChanges() {
        let widgetTaskStates = widgetDataService.readTaskStates()
        guard widgetTaskStates.isEmpty == false else { return }

        var changedDates = Set<String>()
        var changedGoalIds = Set<String>()
        var changed = false

        tasks = tasks.map { task in
            guard let completed = widgetTaskStates[task.id], completed != task.completed else {
                return task
            }

            var updated = task
            updated.completed = completed
            updated.completedAt = completed ? Date() : nil
            changedDates.insert(dayKey(updated.plannedFor ?? Date()))
            if let goalId = updated.goalId { changedGoalIds.insert(goalId) }
            changed = true
            return updated
        }

        guard changed else { return }

        changedGoalIds.forEach { updateGoalProgressFromTasks(goalId: $0) }
        changedDates.forEach { key in
            if let date = Date.fromDayKey(key) {
                updateTaskHistory(for: date)
            }
        }
        storage.saveTasks(tasks)
        storage.saveGoals(goals)
    }

    private func evaluateLucyNotifications() async {
        await notificationService.evaluateLucyNotificationRules(
            LucyNotificationSnapshot(
                settings: reminderSettings,
                todayTaskCount: todaysTasks.count,
                todayCompletedTaskCount: todaysCompletedCount,
                currentStreak: user.streakDays,
                now: Date()
            )
        )
    }

    private func syncWidgetData() {
        let currentGoal = activeGoals.first
        let currentTask = todaysTasks.first
        widgetDataService.update(
            todayCompletedTasks: todaysCompletedCount,
            todayTotalTasks: todaysTasks.count,
            currentStreak: user.streakDays,
            todayFocusTask: currentTask?.title ?? "No task planned",
            todayFocusGoal: currentGoal?.title ?? "",
            futureVision: user.vision,
            visionClarity: user.vision.isEmpty ? 0 : 78,
            identityTags: Array(user.areaVisions.keys.prefix(4)),
            currentGoalTitle: currentGoal?.title ?? "",
            currentGoalProgress: Int((currentGoal?.progress ?? 0) * 100),
            currentGoalTask: currentTask?.title ?? "",
            currentGoalTargetDate: currentGoal?.timeline ?? "",
            quoteOfTheDay: quoteOfTheDay,
            todayTasks: todaysTasks
        )
    }
}

enum MainTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case goals = "Goals"
    case futureMe = "Future Me"
    case motivate = "Motivate"
    case lucy = "Lucy"

    var id: String { rawValue }
}

private extension Date {
    static func fromDayKey(_ key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: key)
    }
}
