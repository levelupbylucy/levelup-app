import Foundation
import SwiftUI

private let levelUpMorningRoutineTintUserSetKey = "level_up_morning_routine_tint_user_set"
private let levelUpEveningRoutineTintUserSetKey = "level_up_evening_routine_tint_user_set"
private let levelUpCustomRoutineTintUserSetKey = "level_up_custom_routine_tint_user_set"

@MainActor
final class LevelUpAppState: ObservableObject {
    @Published var authSession: AuthSession?
    @Published var user: UserProfile = .empty
    @Published var goals: [Goal] = []
    @Published var tasks: [DailyTask] = []
    @Published var taskHistory: [DailyTaskHistory] = []
    @Published var morningHabits: [MorningHabit] = []
    @Published var eveningHabits: [MorningHabit] = []
    @Published var customRoutineHabits: [MorningHabit] = []
    @Published var standaloneHabits: [MorningHabit] = []
    @Published var isMorningRoutineVisible = true
    @Published var isEveningRoutineVisible = true
    @Published var isCustomRoutineVisible = false
    @Published var morningRoutineTitle = "MORNING ROUTINE"
    @Published var eveningRoutineTitle = "EVENING ROUTINE"
    @Published var morningRoutineTimeMinutes = 7 * 60
    @Published var eveningRoutineTimeMinutes = 22 * 60
    @Published var customRoutineTitle = "ROUTINE"
    @Published var customRoutineTimeMinutes = 14 * 60
    @Published var morningRoutineTintHex: Int?
    @Published var eveningRoutineTintHex: Int?
    @Published var customRoutineTintHex: Int?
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
    private var queuedCloudSave: Task<Void, Never>?
    private var appStorageObserver: NSObjectProtocol?
    private var appStorageCloudSaveDebounce: Task<Void, Never>?
    private var lastObservedCloudSyncedAppStorage: [String: CloudUserDefaultValue] = [:]
    private var isApplyingCloudAppData = false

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
        startObservingCloudSyncedAppStorage()
        authService.configureFirebaseIfNeeded()
        authSession = authService.currentSession() ?? storage.loadAuthSession()
        user = storage.loadUser()
        goals = storage.loadGoals()
        tasks = storage.loadTasks()
        taskHistory = storage.loadTaskHistory()
        morningHabits = storage.loadMorningHabits()
        eveningHabits = storage.loadEveningHabits()
        customRoutineHabits = storage.loadCustomRoutineHabits()
        standaloneHabits = storage.loadStandaloneHabits()
        isMorningRoutineVisible = storage.loadMorningRoutineVisible()
        isEveningRoutineVisible = storage.loadEveningRoutineVisible()
        isCustomRoutineVisible = storage.loadCustomRoutineVisible()
        morningRoutineTitle = storage.loadMorningRoutineTitle()
        eveningRoutineTitle = storage.loadEveningRoutineTitle()
        morningRoutineTimeMinutes = storage.loadMorningRoutineTimeMinutes()
        eveningRoutineTimeMinutes = storage.loadEveningRoutineTimeMinutes()
        customRoutineTitle = storage.loadCustomRoutineTitle()
        customRoutineTimeMinutes = storage.loadCustomRoutineTimeMinutes()
        morningRoutineTintHex = storage.loadMorningRoutineTintHex()
        eveningRoutineTintHex = storage.loadEveningRoutineTintHex()
        customRoutineTintHex = storage.loadCustomRoutineTintHex()
        clearRoutineTintsWithoutUserSetFlags()
        reminderSettings = storage.loadReminderSettings()
        if let session = authSession, session.isSignedIn {
            let existingCloudUserId = await resolveExistingCloudUserId(for: session, context: "launch")
            do {
                try await firestoreDataService.prepareUserDocument(
                    userId: session.userId,
                    session: session
                )
            } catch {
                print("LevelUp Firestore user document prepare failed on launch for user \(session.userId): \(error)")
            }
            let loadedRemoteData = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
            let filledProfileName = fillProfileNameFromAccountIfNeeded(session)
            if filledProfileName {
                persistSignedInSnapshot()
            }
            if loadedRemoteData, existingCloudUserId != nil, existingCloudUserId != session.userId {
                persistSignedInSnapshot()
            }
        } else if authSession?.isGuest == true {
            authSession = nil
            storage.clearAuthSession()
        }
        removeLegacySeedDataIfPresent()
        clearFutureTaskCompletions()
        applyWidgetStateChanges()
        await notificationService.markAppOpenedAndScheduleInactivity(reminderSettings)
        await evaluateLucyNotifications()
        syncWidgetData()
        applyDebugLaunchArguments()
    }

    func signInWithGoogle() async throws {
        let session = try await authService.signInWithGoogle()
        authSession = session
        storage.saveAuthSession(session)
        let existingCloudUserId = await resolveExistingCloudUserId(for: session, context: "Google")

        do {
            try await firestoreDataService.prepareUserDocument(
                userId: session.userId,
                session: session
            )
        } catch {
            print("LevelUp Firestore user document prepare failed for Google user \(session.userId): \(error)")
        }
        let loadedRemoteData = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
        let filledProfileName = fillProfileNameFromAccountIfNeeded(session)
        if filledProfileName {
            persistSignedInSnapshot()
        }
        if loadedRemoteData, existingCloudUserId != nil, existingCloudUserId != session.userId {
            persistSignedInSnapshot()
        }
        if loadedRemoteData == false, hasMeaningfulAccountData {
            persistSignedInSnapshot()
        }
        syncWidgetData()
    }

    func signInWithApple() async throws {
        let session = try await authService.signInWithApple()
        authSession = session
        storage.saveAuthSession(session)
        let existingCloudUserId = await resolveExistingCloudUserId(for: session, context: "Apple")

        do {
            try await firestoreDataService.prepareUserDocument(
                userId: session.userId,
                session: session
            )
        } catch {
            print("LevelUp Firestore user document prepare failed for Apple user \(session.userId): \(error)")
        }
        let loadedRemoteData = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
        let filledProfileName = fillProfileNameFromAccountIfNeeded(session)
        if filledProfileName {
            persistSignedInSnapshot()
        }
        if loadedRemoteData, existingCloudUserId != nil, existingCloudUserId != session.userId {
            persistSignedInSnapshot()
        }
        if loadedRemoteData == false, hasMeaningfulAccountData {
            persistSignedInSnapshot()
        }
        syncWidgetData()
    }

    func signOut() {
        appStorageCloudSaveDebounce?.cancel()
        let snapshot = currentCloudAppData
        let signedInUserId = authSession?.isSignedIn == true ? authSession?.userId : nil
        if let signedInUserId {
            storage.saveAccountCloudBackup(userId: signedInUserId, data: snapshot)
        }

        Task {
            if let userId = signedInUserId {
                await flushQueuedCloudSave()
                await saveCloudSnapshot(userId: userId, data: snapshot, context: "sign-out")
            }
            do {
                try authService.signOut()
            } catch {
                print("LevelUp auth sign-out failed: \(error)")
            }
            clearLocalSignedOutState()
        }
    }

    func saveCurrentAccountSnapshot() {
        appStorageCloudSaveDebounce?.cancel()
        persistSignedInSnapshot()
    }

    func resetLocalAccount() async {
        try? authService.signOut()
        await clearLocalAccountData()
    }

    func deleteAccount() async throws {
        let session = authSession
        if session?.isSignedIn == true, let userId = session?.userId {
            try? await firestoreDataService.deleteUserDocument(userId: userId)
            try await authService.deleteCurrentAccount()
        } else {
            try? authService.signOut()
        }

        await clearLocalAccountData()
    }

    private func clearLocalAccountData() async {
        await notificationService.cancelLevelUpNotifications()
        clearLocalSignedOutState()
        storage.markAccountReset()
    }

    private func clearLocalSignedOutState() {
        storage.clearAll()
        authSession = nil
        user = .empty
        goals = []
        tasks = []
        taskHistory = []
        morningHabits = []
        eveningHabits = []
        customRoutineHabits = []
        standaloneHabits = []
        isMorningRoutineVisible = true
        isEveningRoutineVisible = true
        isCustomRoutineVisible = false
        morningRoutineTitle = "MORNING ROUTINE"
        eveningRoutineTitle = "EVENING ROUTINE"
        morningRoutineTimeMinutes = 7 * 60
        eveningRoutineTimeMinutes = 22 * 60
        customRoutineTitle = "ROUTINE"
        customRoutineTimeMinutes = 14 * 60
        morningRoutineTintHex = nil
        eveningRoutineTintHex = nil
        customRoutineTintHex = nil
        reminderSettings = ReminderSettings()
        selectedTab = .home
        syncWidgetData()
    }

    func syncFromWidgetIfNeeded() async {
        applyWidgetStateChanges()
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveUser(_ updatedUser: UserProfile) {
        user = updatedUser
        storage.saveUser(updatedUser)
        if let userId = authSession?.userId, authSession?.isSignedIn == true {
            Task {
                do {
                    try await firestoreDataService.saveUserProfile(userId: userId, user: updatedUser)
                } catch {
                    print("LevelUp Firestore profile save failed for user \(userId): \(error)")
                }
            }
        }
        persistSignedInSnapshot()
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
        persistSignedInSnapshot()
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

        persistSignedInSnapshot()
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func updateTask(_ updatedTask: DailyTask) async {
        guard let index = tasks.firstIndex(where: { $0.id == updatedTask.id }) else { return }
        let previous = tasks[index]
        var normalizedUpdatedTask = updatedTask
        if hasSpecificTaskTime(normalizedUpdatedTask.plannedFor) {
            normalizedUpdatedTask.sortIndex = nil
        }
        let calendar = Calendar.current
        var affectedDates = Set<Date>()
        var affectedGoalIds = Set<String>()

        func track(_ task: DailyTask) {
            affectedDates.insert(calendar.startOfDay(for: task.plannedFor ?? Date()))
            if let goalId = task.goalId {
                affectedGoalIds.insert(goalId)
            }
        }

        if let repeatGroupId = previous.repeatGroupId ?? normalizedUpdatedTask.repeatGroupId {
            let templateStart = normalizedUpdatedTask.plannedFor
            let templateEnd = normalizedUpdatedTask.endTime
            tasks = tasks.map { task in
                guard task.id == normalizedUpdatedTask.id || task.repeatGroupId == repeatGroupId else { return task }
                track(task)
                var copy = task
                copy.title = normalizedUpdatedTask.title
                copy.subtitle = normalizedUpdatedTask.subtitle
                copy.category = normalizedUpdatedTask.category
                copy.goalId = normalizedUpdatedTask.goalId
                copy.dueDate = normalizedUpdatedTask.dueDate
                copy.repeatWeekdays = normalizedUpdatedTask.repeatWeekdays
                copy.tintHex = normalizedUpdatedTask.tintHex
                copy.sortIndex = normalizedUpdatedTask.sortIndex
                if let newGoalId = normalizedUpdatedTask.goalId {
                    affectedGoalIds.insert(newGoalId)
                }
                if let originalDate = task.plannedFor {
                    let originalDay = calendar.startOfDay(for: originalDate)
                    copy.plannedFor = dateByApplyingTaskTemplateTime(from: templateStart, to: originalDay) ?? originalDay
                    copy.dueDate = copy.plannedFor
                    copy.endTime = dateByApplyingTaskTemplateTime(from: templateEnd, to: originalDay)
                } else {
                    copy.plannedFor = normalizedUpdatedTask.plannedFor
                    copy.dueDate = normalizedUpdatedTask.dueDate
                    copy.endTime = normalizedUpdatedTask.endTime
                }
                if hasSpecificTaskTime(copy.plannedFor) {
                    copy.sortIndex = nil
                }
                track(copy)
                return copy
            }
        } else {
            tasks[index] = normalizedUpdatedTask
            track(previous)
            track(normalizedUpdatedTask)
        }
        storage.saveTasks(tasks)

        affectedDates.forEach(updateTaskHistory)
        affectedGoalIds.forEach(updateGoalProgressFromTasks)
        if affectedGoalIds.isEmpty == false {
            storage.saveGoals(goals)
        }

        persistSignedInSnapshot()
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    private var hasMeaningfulAccountData: Bool {
        let name = user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let vision = user.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasAreaVision = user.areaVisions.values.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
        return user.onboardingCompleted ||
            name.isEmpty == false ||
            vision.isEmpty == false ||
            hasAreaVision ||
            goals.isEmpty == false ||
            tasks.isEmpty == false ||
            taskHistory.isEmpty == false ||
            morningHabits.isEmpty == false ||
            eveningHabits.isEmpty == false ||
            customRoutineHabits.isEmpty == false ||
            standaloneHabits.isEmpty == false ||
            storage.loadCloudSyncedAppStorage().isEmpty == false
    }

    @discardableResult
    private func fillProfileNameFromAccountIfNeeded(_ session: AuthSession) -> Bool {
        guard user.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        guard let firstName = session.displayName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace })
            .first
            .map(String.init),
              firstName.isEmpty == false else {
            return false
        }

        user.name = firstName
        storage.saveUser(user)
        return true
    }

    private func dateByApplyingTaskTemplateTime(from timeSource: Date?, to day: Date) -> Date? {
        guard let timeSource else { return nil }
        let calendar = Calendar.current
        let time = calendar.dateComponents([.hour, .minute], from: timeSource)
        var dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
        dayComponents.hour = time.hour
        dayComponents.minute = time.minute
        return calendar.date(from: dayComponents)
    }

    private func hasSpecificTaskTime(_ date: Date?) -> Bool {
        guard let date else { return false }
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) != 0 || (components.minute ?? 0) != 0
    }

    func reorderTasks(_ orderedTasks: [DailyTask], for date: Date) {
        guard orderedTasks.isEmpty == false else { return }
        var updatedTasks = tasks
        for (position, task) in orderedTasks.enumerated() {
            if let index = updatedTasks.firstIndex(where: { $0.id == task.id }) {
                updatedTasks[index].sortIndex = position
            }
        }
        tasks = updatedTasks
        storage.saveTasks(updatedTasks)
        updateTaskHistory(for: date)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateTaskTimelineOrder(_ sortUpdates: [(taskId: String, sortIndex: Int)], for date: Date) {
        guard sortUpdates.isEmpty == false else { return }
        var updatedTasks = tasks
        for update in sortUpdates {
            let taskId = update.taskId
            if let index = updatedTasks.firstIndex(where: { $0.id == taskId }) {
                updatedTasks[index].sortIndex = update.sortIndex
            }
        }
        tasks = updatedTasks
        storage.saveTasks(updatedTasks)
        updateTaskHistory(for: date)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addMorningHabit(title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false, morningHabits.count < 5 else { return }
        let habit = MorningHabit(
            id: UUID().uuidString,
            title: trimmed,
            iconName: iconName,
            completedDayKeys: [],
            timeMinutesAfterMidnight: timeMinutesAfterMidnight,
            sortIndex: morningHabits.count
        )
        morningHabits.append(habit)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleMorningHabit(_ habit: MorningHabit, on date: Date) {
        toggleHabit(habit, on: date, in: &morningHabits)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateMorningHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &morningHabits)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteMorningHabit(_ habit: MorningHabit) {
        morningHabits.removeAll { $0.id == habit.id }
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showMorningRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        if let title {
            let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty == false {
                morningRoutineTitle = trimmed.uppercased()
                storage.saveMorningRoutineTitle(morningRoutineTitle)
            }
        }
        if let timeMinutesAfterMidnight {
            morningRoutineTimeMinutes = timeMinutesAfterMidnight
            storage.saveMorningRoutineTimeMinutes(timeMinutesAfterMidnight)
        }
        isMorningRoutineVisible = true
        storage.saveMorningRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideMorningRoutine() {
        isMorningRoutineVisible = false
        storage.saveMorningRoutineVisible(false)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateMorningRoutineTint(_ tintHex: Int?) {
        morningRoutineTintHex = tintHex
        storage.saveMorningRoutineTintHex(tintHex)
        UserDefaults.standard.set(tintHex != nil, forKey: levelUpMorningRoutineTintUserSetKey)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addEveningHabit(title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false, eveningHabits.count < 5 else { return }
        let habit = MorningHabit(
            id: UUID().uuidString,
            title: trimmed,
            iconName: iconName,
            completedDayKeys: [],
            timeMinutesAfterMidnight: timeMinutesAfterMidnight,
            sortIndex: eveningHabits.count
        )
        eveningHabits.append(habit)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleEveningHabit(_ habit: MorningHabit, on date: Date) {
        toggleHabit(habit, on: date, in: &eveningHabits)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateEveningHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &eveningHabits)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteEveningHabit(_ habit: MorningHabit) {
        eveningHabits.removeAll { $0.id == habit.id }
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showEveningRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        if let title {
            let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty == false {
                eveningRoutineTitle = trimmed.uppercased()
                storage.saveEveningRoutineTitle(eveningRoutineTitle)
            }
        }
        if let timeMinutesAfterMidnight {
            eveningRoutineTimeMinutes = timeMinutesAfterMidnight
            storage.saveEveningRoutineTimeMinutes(timeMinutesAfterMidnight)
        }
        isEveningRoutineVisible = true
        storage.saveEveningRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideEveningRoutine() {
        isEveningRoutineVisible = false
        storage.saveEveningRoutineVisible(false)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateEveningRoutineTint(_ tintHex: Int?) {
        eveningRoutineTintHex = tintHex
        storage.saveEveningRoutineTintHex(tintHex)
        UserDefaults.standard.set(tintHex != nil, forKey: levelUpEveningRoutineTintUserSetKey)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addCustomHabit(title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false, customRoutineHabits.count < 5 else { return }
        let habit = MorningHabit(
            id: UUID().uuidString,
            title: trimmed,
            iconName: iconName,
            completedDayKeys: [],
            timeMinutesAfterMidnight: timeMinutesAfterMidnight,
            sortIndex: customRoutineHabits.count
        )
        customRoutineHabits.append(habit)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleCustomHabit(_ habit: MorningHabit, on date: Date) {
        toggleHabit(habit, on: date, in: &customRoutineHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateCustomHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &customRoutineHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteCustomHabit(_ habit: MorningHabit) {
        customRoutineHabits.removeAll { $0.id == habit.id }
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addStandaloneHabit(title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        let habit = MorningHabit(
            id: UUID().uuidString,
            title: trimmed,
            iconName: iconName,
            completedDayKeys: [],
            timeMinutesAfterMidnight: timeMinutesAfterMidnight,
            sortIndex: standaloneHabits.count
        )
        standaloneHabits.append(habit)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleStandaloneHabit(_ habit: MorningHabit, on date: Date) {
        toggleHabit(habit, on: date, in: &standaloneHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateStandaloneHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &standaloneHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateHabitChallenge(
        _ habit: MorningHabit,
        from sourceId: String,
        to targetSourceId: String,
        title: String,
        iconName: String,
        tintHex: Int?
    ) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }

        var updated = habit
        updated.title = trimmed
        updated.iconName = iconName
        updated.tintHex = tintHex

        if sourceId == targetSourceId {
            switch targetSourceId {
            case "morning":
                replaceHabit(updated, in: &morningHabits)
                storage.saveMorningHabits(morningHabits)
            case "evening":
                replaceHabit(updated, in: &eveningHabits)
                storage.saveEveningHabits(eveningHabits)
            case "custom":
                replaceHabit(updated, in: &customRoutineHabits)
                storage.saveCustomRoutineHabits(customRoutineHabits)
            default:
                replaceHabit(updated, in: &standaloneHabits)
                storage.saveStandaloneHabits(standaloneHabits)
            }
        } else {
            removeHabitFromAllLists(habit)
            switch targetSourceId {
            case "morning":
                updated.sortIndex = morningHabits.count
                morningHabits.append(updated)
            case "evening":
                updated.sortIndex = eveningHabits.count
                eveningHabits.append(updated)
            case "custom":
                isCustomRoutineVisible = true
                storage.saveCustomRoutineVisible(true)
                updated.sortIndex = customRoutineHabits.count
                customRoutineHabits.append(updated)
            default:
                updated.sortIndex = standaloneHabits.count
                standaloneHabits.append(updated)
            }
            storage.saveMorningHabits(morningHabits)
            storage.saveEveningHabits(eveningHabits)
            storage.saveCustomRoutineHabits(customRoutineHabits)
            storage.saveStandaloneHabits(standaloneHabits)
        }

        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteStandaloneHabit(_ habit: MorningHabit) {
        standaloneHabits.removeAll { $0.id == habit.id }
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showCustomRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        if let title {
            let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty == false {
                customRoutineTitle = trimmed.uppercased()
                storage.saveCustomRoutineTitle(customRoutineTitle)
            }
        }
        if let timeMinutesAfterMidnight {
            customRoutineTimeMinutes = timeMinutesAfterMidnight
            storage.saveCustomRoutineTimeMinutes(timeMinutesAfterMidnight)
        }
        isCustomRoutineVisible = true
        storage.saveCustomRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideCustomRoutine() {
        isCustomRoutineVisible = false
        storage.saveCustomRoutineVisible(false)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateCustomRoutineTint(_ tintHex: Int?) {
        customRoutineTintHex = tintHex
        storage.saveCustomRoutineTintHex(tintHex)
        UserDefaults.standard.set(tintHex != nil, forKey: levelUpCustomRoutineTintUserSetKey)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    private func toggleHabit(_ habit: MorningHabit, on date: Date, in habits: inout [MorningHabit]) {
        let key = dayKey(date)
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        var updated = habits[index]
        if updated.completedDayKeys.contains(key) {
            updated.completedDayKeys.removeAll { $0 == key }
        } else {
            updated.completedDayKeys.append(key)
        }
        habits[index] = updated
    }

    private func updateHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil, in habits: inout [MorningHabit]) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        habits[index].title = trimmed
        habits[index].iconName = iconName
        habits[index].timeMinutesAfterMidnight = timeMinutesAfterMidnight
    }

    private func replaceHabit(_ habit: MorningHabit, in habits: inout [MorningHabit]) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index] = habit
    }

    private func removeHabitFromAllLists(_ habit: MorningHabit) {
        morningHabits.removeAll { $0.id == habit.id }
        eveningHabits.removeAll { $0.id == habit.id }
        customRoutineHabits.removeAll { $0.id == habit.id }
        standaloneHabits.removeAll { $0.id == habit.id }
    }

    func reorderMorningHabits(_ orderedHabits: [MorningHabit]) {
        morningHabits = reorderedHabits(orderedHabits, existing: morningHabits)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func reorderEveningHabits(_ orderedHabits: [MorningHabit]) {
        eveningHabits = reorderedHabits(orderedHabits, existing: eveningHabits)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func reorderCustomHabits(_ orderedHabits: [MorningHabit]) {
        customRoutineHabits = reorderedHabits(orderedHabits, existing: customRoutineHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func reorderStandaloneHabits(_ orderedHabits: [MorningHabit]) {
        standaloneHabits = reorderedHabits(orderedHabits, existing: standaloneHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateHabitChallengeOrder(_ sortUpdates: [(habitId: String, sortIndex: Int)]) {
        guard sortUpdates.isEmpty == false else { return }
        let lookup = Dictionary(uniqueKeysWithValues: sortUpdates.map { ($0.habitId, $0.sortIndex) })
        applyHabitSortLookup(lookup, to: &morningHabits)
        applyHabitSortLookup(lookup, to: &eveningHabits)
        applyHabitSortLookup(lookup, to: &customRoutineHabits)
        applyHabitSortLookup(lookup, to: &standaloneHabits)
        storage.saveMorningHabits(morningHabits)
        storage.saveEveningHabits(eveningHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    private func applyHabitSortLookup(_ lookup: [String: Int], to habits: inout [MorningHabit]) {
        for index in habits.indices {
            if let sortIndex = lookup[habits[index].id] {
                habits[index].sortIndex = sortIndex
            }
        }
    }

    private func reorderedHabits(_ orderedHabits: [MorningHabit], existing: [MorningHabit]) -> [MorningHabit] {
        guard orderedHabits.isEmpty == false else { return existing }
        var updated = existing
        for (position, habit) in orderedHabits.enumerated() {
            if let index = updated.firstIndex(where: { $0.id == habit.id }) {
                updated[index].sortIndex = position
            }
        }
        return updated.sorted { first, second in
            let firstSort = first.sortIndex ?? existing.firstIndex(where: { $0.id == first.id }) ?? 0
            let secondSort = second.sortIndex ?? existing.firstIndex(where: { $0.id == second.id }) ?? 0
            return firstSort < secondSort
        }
    }

    func saveGoals(_ updatedGoals: [Goal]) {
        goals = updatedGoals
        storage.saveGoals(updatedGoals)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func reorderGoals(_ orderedGoals: [Goal]) {
        guard orderedGoals.isEmpty == false else { return }

        let orderedIds = Set(orderedGoals.map(\.id))
        var updatedGoals = goals
        let visiblePositions = goals.indices.filter { orderedIds.contains(goals[$0].id) }

        for (position, goal) in zip(visiblePositions, orderedGoals) {
            updatedGoals[position] = goal
        }

        goals = updatedGoals
        storage.saveGoals(updatedGoals)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addGoal(_ goal: Goal, generateTasks: Bool = false) async {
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
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func addTask(_ task: DailyTask) async {
        await addTasks([task])
    }

    func addTasks(_ newTasks: [DailyTask]) async {
        guard newTasks.isEmpty == false else { return }

        let normalizedTasks = newTasks.map { task in
            var copy = task
            if hasSpecificTaskTime(copy.plannedFor) {
                copy.sortIndex = nil
            }
            return copy
        }

        let incomingIds = Set(normalizedTasks.map(\.id))
        tasks = normalizedTasks + tasks.filter { incomingIds.contains($0.id) == false }
        storage.saveTasks(tasks)

        let calendar = Calendar.current
        let affectedDates = Set(normalizedTasks.map { calendar.startOfDay(for: $0.plannedFor ?? Date()) })
        affectedDates.forEach(updateTaskHistory)

        let affectedGoalIds = Set(newTasks.compactMap(\.goalId))
        affectedGoalIds.forEach(updateGoalProgressFromTasks)
        if affectedGoalIds.isEmpty == false {
            storage.saveGoals(goals)
        }

        await evaluateLucyNotifications()
        persistSignedInSnapshot()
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
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteGoal(_ goalId: String) async {
        goals = goals.filter { $0.id != goalId }
        tasks = tasks.filter { $0.goalId != goalId }
        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        updateTaskHistory(for: Date())
        await evaluateLucyNotifications()
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func restoreGoal(_ goalId: String) async {
        let restoredGoal = goals.first { $0.id == goalId }
        if let completedAt = restoredGoal?.completedAt {
            tasks = tasks.map { task in
                guard task.goalId == goalId,
                      let taskCompletedAt = task.completedAt,
                      abs(taskCompletedAt.timeIntervalSince(completedAt)) < 1 else {
                    return task
                }
                var updated = task
                updated.completed = false
                updated.completedAt = nil
                return updated
            }
        }

        goals = goals.map { goal in
            guard goal.id == goalId else { return goal }
            var updated = goal
            updated.completed = false
            updated.completedAt = nil
            updated.startedAt = updated.startedAt ?? Date()
            updated.progress = 0
            updated.milestones = updated.milestones.map { milestone in
                var copy = milestone
                copy.completed = false
                return copy
            }
            updated = taskScheduler.updatedGoalProgress(updated, tasks: tasks)
            updated.paused = false
            return updated
        }
        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        await evaluateLucyNotifications()
        persistSignedInSnapshot()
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
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func completeGoal(_ goalId: String) async {
        let completionDate = Date()
        let affectedTaskDates = tasks
            .filter { $0.goalId == goalId }
            .compactMap { $0.plannedFor ?? $0.dueDate }

        goals = goals.map { goal in
            guard goal.id == goalId else { return goal }
            var updated = goal
            updated.completed = true
            updated.progress = 1
            updated.completedAt = completionDate
            updated.milestones = updated.milestones.map { milestone in
                var copy = milestone
                copy.completed = true
                return copy
            }
            return updated
        }
        tasks = tasks.map { task in
            guard task.goalId == goalId else { return task }
            var updated = task
            updated.completed = true
            updated.completedAt = completionDate
            return updated
        }
        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        affectedTaskDates.forEach(updateTaskHistory)
        await evaluateLucyNotifications()
        syncWidgetData()
        persistSignedInSnapshot()
    }

    func saveTasks(_ updatedTasks: [DailyTask]) async {
        tasks = updatedTasks
        storage.saveTasks(updatedTasks)
        updateTaskHistory(for: Date())
        await evaluateLucyNotifications()
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func saveReminderSettings(_ settings: ReminderSettings) async {
        reminderSettings = settings
        storage.saveReminderSettings(settings)
        await evaluateLucyNotifications()
        persistSignedInSnapshot()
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

    private func removeLegacySeedDataIfPresent() {
        let calendar = Calendar.current
        let originalGoals = goals
        let originalTasks = tasks

        goals.removeAll { goal in
            goal.id.hasPrefix("test_goal_") || goal.id.hasPrefix("sample_")
        }
        tasks.removeAll { task in
            task.id.hasPrefix("test_task_") || (task.repeatGroupId?.hasPrefix("test_repeat_") == true)
        }

        guard goals.count != originalGoals.count || tasks.count != originalTasks.count else { return }

        let plannedDates = Set(tasks.compactMap { task -> Date? in
            guard let plannedFor = task.plannedFor else { return nil }
            return calendar.startOfDay(for: plannedFor)
        })
        taskHistory = taskHistory.filter { plannedDates.contains(calendar.startOfDay(for: $0.date)) }

        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        storage.saveTaskHistory(taskHistory)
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

    private func applyWidgetStateChanges() {
        applyWidgetTaskStateChanges()
        applyWidgetHabitStateChanges()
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

    private func applyWidgetHabitStateChanges() {
        let widgetHabitStates = widgetDataService.readHabitStates()
        guard widgetHabitStates.isEmpty == false else { return }

        let todayKey = dayKey(Date())
        var changed = false

        func apply(to habits: inout [MorningHabit]) {
            for index in habits.indices {
                guard let completed = widgetHabitStates[habits[index].id] else { continue }
                let isCompleted = habits[index].completedDayKeys.contains(todayKey)
                guard completed != isCompleted else { continue }

                if completed {
                    habits[index].completedDayKeys.append(todayKey)
                } else {
                    habits[index].completedDayKeys.removeAll { $0 == todayKey }
                }
                changed = true
            }
        }

        apply(to: &morningHabits)
        apply(to: &eveningHabits)
        apply(to: &customRoutineHabits)
        apply(to: &standaloneHabits)

        guard changed else { return }
        storage.saveMorningHabits(morningHabits)
        storage.saveEveningHabits(eveningHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
    }

    private func resolveExistingCloudUserId(for session: AuthSession, context: String) async -> String? {
        do {
            return try await firestoreDataService.resolveExistingUserId(session: session)
        } catch {
            print("LevelUp Firestore \(context) account lookup failed for user \(session.userId): \(error)")
            return nil
        }
    }

    @discardableResult
    private func loadRemoteAccountData(for session: AuthSession, cloudUserId: String? = nil) async -> Bool {
        guard session.isSignedIn else { return false }
        let remoteUserId = cloudUserId ?? session.userId
        do {
            guard let cloudData = try await firestoreDataService.loadAppData(userId: remoteUserId) else {
                if applyLocalAccountBackupIfAvailable(for: session) {
                    persistSignedInSnapshot()
                    return true
                }
                return false
            }
            guard isMeaningfulCloudData(cloudData) else {
                if applyLocalAccountBackupIfAvailable(for: session) {
                    persistSignedInSnapshot()
                    return true
                }
                return false
            }
            applyCloudAppData(cloudData)
            cacheCloudAppDataLocally()
            storage.saveAccountCloudBackup(userId: session.userId, data: cloudData)
            return true
        } catch {
            print("LevelUp Firestore load failed for user \(remoteUserId): \(error)")
            if applyLocalAccountBackupIfAvailable(for: session) {
                persistSignedInSnapshot()
                return true
            }
            return false
        }
    }

    private func applyLocalAccountBackupIfAvailable(for session: AuthSession) -> Bool {
        guard let backup = storage.loadAccountCloudBackup(userId: session.userId),
              isMeaningfulCloudData(backup) else {
            return false
        }
        applyCloudAppData(backup)
        cacheCloudAppDataLocally()
        return true
    }

    private func isMeaningfulCloudData(_ data: CloudAppData) -> Bool {
        let name = data.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let vision = data.user.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasAreaVision = data.user.areaVisions.values.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
        return data.user.onboardingCompleted ||
            name.isEmpty == false ||
            vision.isEmpty == false ||
            hasAreaVision ||
            data.goals.isEmpty == false ||
            data.tasks.isEmpty == false ||
            data.taskHistory.isEmpty == false ||
            data.morningHabits.isEmpty == false ||
            data.eveningHabits.isEmpty == false ||
            (data.customRoutineHabits ?? []).isEmpty == false ||
            (data.standaloneHabits ?? []).isEmpty == false ||
            (data.appStorage ?? [:]).isEmpty == false
    }

    private func applyCloudAppData(_ data: CloudAppData) {
        isApplyingCloudAppData = true
        defer { isApplyingCloudAppData = false }

        user = data.user
        goals = data.goals
        tasks = data.tasks
        taskHistory = data.taskHistory
        morningHabits = data.morningHabits
        eveningHabits = data.eveningHabits
        customRoutineHabits = data.customRoutineHabits ?? []
        standaloneHabits = data.standaloneHabits ?? []
        isMorningRoutineVisible = data.isMorningRoutineVisible
        isEveningRoutineVisible = data.isEveningRoutineVisible
        isCustomRoutineVisible = data.isCustomRoutineVisible ?? false
        morningRoutineTitle = data.morningRoutineTitle
        eveningRoutineTitle = data.eveningRoutineTitle
        morningRoutineTimeMinutes = data.morningRoutineTimeMinutes ?? 7 * 60
        eveningRoutineTimeMinutes = data.eveningRoutineTimeMinutes ?? 22 * 60
        customRoutineTitle = data.customRoutineTitle ?? "ROUTINE"
        customRoutineTimeMinutes = data.customRoutineTimeMinutes ?? 14 * 60
        let cloudAppStorage = data.appStorage ?? [:]
        morningRoutineTintHex = routineTint(data.morningRoutineTintHex, userSetKey: levelUpMorningRoutineTintUserSetKey, cloudAppStorage: cloudAppStorage)
        eveningRoutineTintHex = routineTint(data.eveningRoutineTintHex, userSetKey: levelUpEveningRoutineTintUserSetKey, cloudAppStorage: cloudAppStorage)
        customRoutineTintHex = routineTint(data.customRoutineTintHex, userSetKey: levelUpCustomRoutineTintUserSetKey, cloudAppStorage: cloudAppStorage)
        reminderSettings = data.reminderSettings
        storage.applyCloudSyncedAppStorage(data.appStorage ?? [:])
        lastObservedCloudSyncedAppStorage = storage.loadCloudSyncedAppStorage()
    }

    private func clearRoutineTintsWithoutUserSetFlags() {
        if UserDefaults.standard.bool(forKey: levelUpMorningRoutineTintUserSetKey) == false {
            morningRoutineTintHex = nil
            storage.saveMorningRoutineTintHex(nil)
        }
        if UserDefaults.standard.bool(forKey: levelUpEveningRoutineTintUserSetKey) == false {
            eveningRoutineTintHex = nil
            storage.saveEveningRoutineTintHex(nil)
        }
        if UserDefaults.standard.bool(forKey: levelUpCustomRoutineTintUserSetKey) == false {
            customRoutineTintHex = nil
            storage.saveCustomRoutineTintHex(nil)
        }
    }

    private func routineTint(_ tintHex: Int?, userSetKey: String, cloudAppStorage: [String: CloudUserDefaultValue]) -> Int? {
        guard tintHex != nil else { return nil }
        if case .bool(true)? = cloudAppStorage[userSetKey] {
            return tintHex
        }
        if UserDefaults.standard.bool(forKey: userSetKey) {
            return tintHex
        }
        return nil
    }

    private func startObservingCloudSyncedAppStorage() {
        guard appStorageObserver == nil else { return }
        lastObservedCloudSyncedAppStorage = storage.loadCloudSyncedAppStorage()
        appStorageObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: UserDefaults.standard,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.scheduleAppStorageCloudSave()
            }
        }
    }

    private func scheduleAppStorageCloudSave() {
        guard authSession?.isSignedIn == true,
              isApplyingCloudAppData == false else {
            return
        }

        let appStorage = storage.loadCloudSyncedAppStorage()
        guard appStorage != lastObservedCloudSyncedAppStorage else { return }
        lastObservedCloudSyncedAppStorage = appStorage

        appStorageCloudSaveDebounce?.cancel()
        appStorageCloudSaveDebounce = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard Task.isCancelled == false else { return }
            self?.persistSignedInSnapshot()
        }
    }

    private var currentCloudAppData: CloudAppData {
        CloudAppData(
            user: user,
            goals: goals,
            tasks: tasks,
            taskHistory: taskHistory,
            morningHabits: morningHabits,
            eveningHabits: eveningHabits,
            customRoutineHabits: customRoutineHabits,
            standaloneHabits: standaloneHabits,
            isMorningRoutineVisible: isMorningRoutineVisible,
            isEveningRoutineVisible: isEveningRoutineVisible,
            isCustomRoutineVisible: isCustomRoutineVisible,
            morningRoutineTitle: morningRoutineTitle,
            eveningRoutineTitle: eveningRoutineTitle,
            morningRoutineTimeMinutes: morningRoutineTimeMinutes,
            eveningRoutineTimeMinutes: eveningRoutineTimeMinutes,
            customRoutineTitle: customRoutineTitle,
            customRoutineTimeMinutes: customRoutineTimeMinutes,
            morningRoutineTintHex: morningRoutineTintHex,
            eveningRoutineTintHex: eveningRoutineTintHex,
            customRoutineTintHex: customRoutineTintHex,
            reminderSettings: reminderSettings,
            appStorage: storage.loadCloudSyncedAppStorage()
        )
    }

    private func cacheCloudAppDataLocally() {
        storage.saveUser(user)
        storage.saveGoals(goals)
        storage.saveTasks(tasks)
        storage.saveTaskHistory(taskHistory)
        storage.saveMorningHabits(morningHabits)
        storage.saveEveningHabits(eveningHabits)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        storage.saveMorningRoutineVisible(isMorningRoutineVisible)
        storage.saveEveningRoutineVisible(isEveningRoutineVisible)
        storage.saveCustomRoutineVisible(isCustomRoutineVisible)
        storage.saveMorningRoutineTitle(morningRoutineTitle)
        storage.saveEveningRoutineTitle(eveningRoutineTitle)
        storage.saveMorningRoutineTimeMinutes(morningRoutineTimeMinutes)
        storage.saveEveningRoutineTimeMinutes(eveningRoutineTimeMinutes)
        storage.saveCustomRoutineTitle(customRoutineTitle)
        storage.saveCustomRoutineTimeMinutes(customRoutineTimeMinutes)
        storage.saveMorningRoutineTintHex(morningRoutineTintHex)
        storage.saveEveningRoutineTintHex(eveningRoutineTintHex)
        storage.saveCustomRoutineTintHex(customRoutineTintHex)
        storage.saveReminderSettings(reminderSettings)
        storage.applyCloudSyncedAppStorage(currentCloudAppData.appStorage ?? [:])
    }

    private func persistSignedInSnapshot() {
        guard let session = authSession, session.isSignedIn else { return }
        let snapshot = currentCloudAppData
        let userId = session.userId
        storage.saveAccountCloudBackup(userId: userId, data: snapshot)
        queueCloudSnapshotSave(userId: userId, data: snapshot, context: "autosave")
    }

    private func queueCloudSnapshotSave(userId: String, data: CloudAppData, context: String) {
        let previousSave = queuedCloudSave
        queuedCloudSave = Task {
            await previousSave?.value
            await saveCloudSnapshot(userId: userId, data: data, context: context)
        }
    }

    private func flushQueuedCloudSave() async {
        await queuedCloudSave?.value
    }

    @discardableResult
    private func saveCloudSnapshot(userId: String, data: CloudAppData, context: String) async -> Bool {
        do {
            try await firestoreDataService.saveAppData(userId: userId, data: data)
            return true
        } catch {
            print("LevelUp Firestore \(context) save failed for user \(userId): \(error)")
            return false
        }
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
            todayTasks: todaysTasks,
            habits: morningHabits + customRoutineHabits + eveningHabits + standaloneHabits
        )
        persistSignedInSnapshot()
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
