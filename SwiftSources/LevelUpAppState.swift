import Foundation
import SwiftUI

private let levelUpMorningRoutineTintUserSetKey = "level_up_morning_routine_tint_user_set"
private let levelUpEveningRoutineTintUserSetKey = "level_up_evening_routine_tint_user_set"
private let levelUpCustomRoutineTintUserSetKey = "level_up_custom_routine_tint_user_set"
private let levelUpAnalyticsActiveDaysKey = "level_up_analytics_active_days"
private let levelUpAnalyticsLastActiveDayKey = "level_up_analytics_last_active_day"
private let levelUpAnalyticsActiveDayStreakKey = "level_up_analytics_active_day_streak"
private let levelUpSignedInAppOpenCountKeyPrefix = "level_up_signed_in_app_open_count_"
private let levelUpCommunityFeedbackShownKeyPrefix = "level_up_community_feedback_shown_"

@MainActor
final class LevelUpAppState: ObservableObject {
    private enum AccountDataLoadResult: Equatable {
        case loaded
        case missing
        case failed
    }

    @Published var hasFinishedInitialLoad = false
    @Published var accountDataRestoreBlocked = false
    @Published var signedInAccountCanStartOnboarding = false
    @Published var didRecentlySignOut = false
    @Published var didRecentlyDeleteAccount = false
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
    @Published private(set) var signedInAppOpenCount = 0
    @Published var shouldShowCommunityFeedbackPrompt = false
    @Published private(set) var lucyVideos: [LucyVideo] = FirebaseVideoService.defaultVideos
    @Published private(set) var quoteOfTheDay: String = QuoteCatalog.quote()

    private let storage: LevelUpStorage
    private let authService: AuthService
    private let firestoreDataService: FirestoreDataService
    private let notificationService: LucyNotificationService
    private let widgetDataService: WidgetDataService
    private let aiService: AiService
    private let videoService: FirebaseVideoService
    private let quoteService: FirebaseQuoteService
    private let taskScheduler: GoalTaskScheduler
    private var queuedCloudSave: Task<Void, Never>?
    private var appStorageObserver: NSObjectProtocol?
    private var appStorageCloudSaveDebounce: Task<Void, Never>?
    private var lastObservedCloudSyncedAppStorage: [String: CloudUserDefaultValue] = [:]
    private var isApplyingCloudAppData = false
    private var isRestoringAccountData = false

    init(
        storage: LevelUpStorage = LevelUpStorage(),
        authService: AuthService? = nil,
        firestoreDataService: FirestoreDataService = FirestoreDataService(),
        notificationService: LucyNotificationService = .shared,
        widgetDataService: WidgetDataService = WidgetDataService(),
        aiService: AiService = AiService(),
        videoService: FirebaseVideoService = FirebaseVideoService(),
        quoteService: FirebaseQuoteService = FirebaseQuoteService(),
        taskScheduler: GoalTaskScheduler = GoalTaskScheduler()
    ) {
        self.storage = storage
        self.authService = authService ?? .shared
        self.firestoreDataService = firestoreDataService
        self.notificationService = notificationService
        self.widgetDataService = widgetDataService
        self.aiService = aiService
        self.videoService = videoService
        self.quoteService = quoteService
        self.taskScheduler = taskScheduler
        self.authService.configureFirebaseIfNeeded()
        self.authSession = self.authService.currentSession()
    }

    func load() async {
        hasFinishedInitialLoad = false
        isRestoringAccountData = true
        accountDataRestoreBlocked = false
        signedInAccountCanStartOnboarding = false
        defer {
            isRestoringAccountData = false
            hasFinishedInitialLoad = true
        }

        startObservingCloudSyncedAppStorage()
        authService.configureFirebaseIfNeeded()
        let firebaseSession = authService.currentSession()
        let cachedSession = storage.loadAuthSession()
        authSession = firebaseSession ?? (cachedSession?.isGuest == true ? cachedSession : nil)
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
        await loadLucyVideos()
        await loadQuoteOfTheDay()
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
            let loadResult = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
            accountDataRestoreBlocked = shouldBlockOnboarding(for: session, loadResult: loadResult)
            signedInAccountCanStartOnboarding = canCreateNewCloudProfile(for: session, loadResult: loadResult)
            let loadedRemoteData = loadResult == .loaded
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
        LevelUpAnalytics.configureUser(authSession)
        trackSignedInAppOpenForCommunityFeedbackIfNeeded()
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.appOpened, analyticsSnapshot())
        trackDailyActiveUserIfNeeded()
    }

    func signInWithGoogle() async throws {
        didRecentlySignOut = false
        didRecentlyDeleteAccount = false
        accountDataRestoreBlocked = false
        signedInAccountCanStartOnboarding = false
        let session = try await authService.signInWithGoogle()
        isRestoringAccountData = true
        defer { isRestoringAccountData = false }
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
        let loadResult = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
        accountDataRestoreBlocked = shouldBlockOnboarding(for: session, loadResult: loadResult)
        signedInAccountCanStartOnboarding = canCreateNewCloudProfile(for: session, loadResult: loadResult)
        let loadedRemoteData = loadResult == .loaded
        let filledProfileName = fillProfileNameFromAccountIfNeeded(session)
        if filledProfileName {
            persistSignedInSnapshot()
        }
        if loadedRemoteData, existingCloudUserId != nil, existingCloudUserId != session.userId {
            persistSignedInSnapshot()
        }
        if canCreateNewCloudProfile(for: session, loadResult: loadResult), hasMeaningfulAccountData {
            persistSignedInSnapshot()
        }
        syncWidgetData()
        LevelUpAnalytics.configureUser(session)
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.authCompleted, analyticsSnapshot([
            "provider": session.provider.rawValue,
            "is_new_user": session.isNewUser ?? false
        ]))
    }

    func signInWithApple() async throws {
        didRecentlySignOut = false
        didRecentlyDeleteAccount = false
        accountDataRestoreBlocked = false
        signedInAccountCanStartOnboarding = false
        let session = try await authService.signInWithApple()
        isRestoringAccountData = true
        defer { isRestoringAccountData = false }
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
        let loadResult = await loadRemoteAccountData(for: session, cloudUserId: existingCloudUserId)
        accountDataRestoreBlocked = shouldBlockOnboarding(for: session, loadResult: loadResult)
        signedInAccountCanStartOnboarding = canCreateNewCloudProfile(for: session, loadResult: loadResult)
        let loadedRemoteData = loadResult == .loaded
        let filledProfileName = fillProfileNameFromAccountIfNeeded(session)
        if filledProfileName {
            persistSignedInSnapshot()
        }
        if loadedRemoteData, existingCloudUserId != nil, existingCloudUserId != session.userId {
            persistSignedInSnapshot()
        }
        if canCreateNewCloudProfile(for: session, loadResult: loadResult), hasMeaningfulAccountData {
            persistSignedInSnapshot()
        }
        syncWidgetData()
        LevelUpAnalytics.configureUser(session)
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.authCompleted, analyticsSnapshot([
            "provider": session.provider.rawValue,
            "is_new_user": session.isNewUser ?? false
        ]))
    }

    func signOut() {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.accountSignedOut, analyticsSnapshot())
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
            UserDefaults.standard.set(true, forKey: "level_up_onboarding_intro_video_seen")
            didRecentlySignOut = true
        }
    }

    func dismissSignOutMessage() {
        didRecentlySignOut = false
    }

    func dismissAccountDeletedMessage() {
        didRecentlyDeleteAccount = false
    }

    func saveCurrentAccountSnapshot() {
        appStorageCloudSaveDebounce?.cancel()
        persistSignedInSnapshot()
    }

    func saveCurrentAccountSnapshotAndFlush() async {
        appStorageCloudSaveDebounce?.cancel()
        await persistSignedInSnapshotImmediately(context: "background")
    }

    func resetLocalAccount() async {
        appStorageCloudSaveDebounce?.cancel()
        guard let session = authSession, session.isSignedIn else {
            await clearLocalAccountData()
            return
        }

        await notificationService.cancelLevelUpNotifications()
        storage.clearAll()
        storage.saveAuthSession(session)
        clearInMemoryAppData()
        var resetUser = UserProfile.empty
        resetUser.name = session.displayName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace })
            .first
            .map(String.init) ?? ""
        resetUser.onboardingCompleted = true
        user = resetUser
        storage.saveUser(resetUser)
        authSession = session
        accountDataRestoreBlocked = false
        signedInAccountCanStartOnboarding = true
        UserDefaults.standard.set(true, forKey: "level_up_onboarding_intro_video_seen")

        let resetSnapshot = currentCloudAppData
        do {
            try await firestoreDataService.saveAppData(userId: session.userId, data: resetSnapshot)
            try await firestoreDataService.prepareUserDocument(userId: session.userId, session: session)
        } catch {
            print("LevelUp Firestore reset save failed for user \(session.userId): \(error)")
        }
        syncWidgetData()
    }

    func deleteAccount() async throws {
        let session = authSession
        if session?.isSignedIn == true, let userId = session?.userId {
            try await authService.prepareForAccountDeletion(provider: session?.provider)
            try? await firestoreDataService.deleteUserDocument(userId: userId)
            try await authService.deleteCurrentAccount()
        } else {
            try? authService.signOut()
        }

        await clearLocalAccountData()
        didRecentlySignOut = false
        didRecentlyDeleteAccount = true
        LevelUpAnalytics.configureUser(nil)
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.accountDeleted)
    }

    private func clearLocalAccountData() async {
        await notificationService.cancelLevelUpNotifications()
        clearLocalSignedOutState()
        storage.markAccountReset()
    }

    private func clearLocalSignedOutState() {
        storage.clearAll()
        authSession = nil
        accountDataRestoreBlocked = false
        signedInAccountCanStartOnboarding = false
        clearInMemoryAppData()
        selectedTab = .home
        syncWidgetData()
    }

    private func clearInMemoryAppData() {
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
    }

    func syncFromWidgetIfNeeded() async {
        applyWidgetStateChanges()
        await evaluateLucyNotifications()
        syncWidgetData()
    }

    func saveUser(_ updatedUser: UserProfile) {
        let previousUser = user
        user = updatedUser
        storage.saveUser(updatedUser)
        logUserProfileAnalytics(previous: previousUser, updated: updatedUser)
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

    func saveUserAndFlush(_ updatedUser: UserProfile) async {
        let previousUser = user
        user = updatedUser
        storage.saveUser(updatedUser)
        logUserProfileAnalytics(previous: previousUser, updated: updatedUser)
        if let userId = authSession?.userId, authSession?.isSignedIn == true {
            do {
                try await firestoreDataService.saveUserProfile(userId: userId, user: updatedUser)
            } catch {
                print("LevelUp Firestore profile save failed for user \(userId): \(error)")
            }
        }
        await persistSignedInSnapshotImmediately(context: "profile-save")
        syncWidgetData()
    }

    func toggleTask(_ task: DailyTask) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let wasAllComplete = todaysTasksHaveAllCompleted
        var updated = tasks[index]
        updated.completed.toggle()
        updated.completedAt = updated.completed ? Date() : nil
        tasks[index] = updated
        LevelUpAnalytics.log(
            updated.completed ? LevelUpAnalyticsEvent.taskCompleted : LevelUpAnalyticsEvent.taskUncompleted,
            analyticsSnapshot([
                "completed": updated.completed,
                "has_goal": updated.goalId != nil,
                "category": updated.category,
                "planned_for_today": Calendar.current.isDate(updated.plannedFor ?? Date(), inSameDayAs: Date())
            ])
        )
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
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.taskDeleted, analyticsSnapshot([
            "has_goal": removed.goalId != nil,
            "category": removed.category
        ]))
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
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.taskUpdated, analyticsSnapshot([
            "has_goal": updatedTask.goalId != nil,
            "category_changed": previous.category != updatedTask.category,
            "date_changed": previous.plannedFor != updatedTask.plannedFor,
            "repeat_changed": previous.repeatWeekdays != updatedTask.repeatWeekdays
        ]))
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
        logHabitCreated(source: "morning", habit: habit)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleMorningHabit(_ habit: MorningHabit, on date: Date) {
        let wasRoutineCompleted = isRoutineCompleted(habits: morningHabits, on: date)
        toggleHabit(habit, on: date, in: &morningHabits)
        logHabitToggled(source: "morning", habit: habit, date: date, habits: morningHabits)
        logRoutineCompletedIfNeeded(source: "morning", wasCompleted: wasRoutineCompleted, habits: morningHabits, date: date)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateMorningHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &morningHabits)
        logHabitUpdated(source: "morning", hasTime: timeMinutesAfterMidnight != nil)
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteMorningHabit(_ habit: MorningHabit) {
        morningHabits.removeAll { $0.id == habit.id }
        logHabitDeleted(source: "morning")
        storage.saveMorningHabits(morningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showMorningRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        let wasVisible = isMorningRoutineVisible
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
        if wasVisible == false {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineCreated, analyticsSnapshot([
                "routine": "morning",
                "has_custom_title": title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                "has_time": timeMinutesAfterMidnight != nil
            ]))
        }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineShown, analyticsSnapshot(["routine": "morning"]))
        storage.saveMorningRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideMorningRoutine() {
        isMorningRoutineVisible = false
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineHidden, analyticsSnapshot(["routine": "morning"]))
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
        logHabitCreated(source: "evening", habit: habit)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleEveningHabit(_ habit: MorningHabit, on date: Date) {
        let wasRoutineCompleted = isRoutineCompleted(habits: eveningHabits, on: date)
        toggleHabit(habit, on: date, in: &eveningHabits)
        logHabitToggled(source: "evening", habit: habit, date: date, habits: eveningHabits)
        logRoutineCompletedIfNeeded(source: "evening", wasCompleted: wasRoutineCompleted, habits: eveningHabits, date: date)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateEveningHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &eveningHabits)
        logHabitUpdated(source: "evening", hasTime: timeMinutesAfterMidnight != nil)
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteEveningHabit(_ habit: MorningHabit) {
        eveningHabits.removeAll { $0.id == habit.id }
        logHabitDeleted(source: "evening")
        storage.saveEveningHabits(eveningHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showEveningRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        let wasVisible = isEveningRoutineVisible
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
        if wasVisible == false {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineCreated, analyticsSnapshot([
                "routine": "evening",
                "has_custom_title": title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                "has_time": timeMinutesAfterMidnight != nil
            ]))
        }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineShown, analyticsSnapshot(["routine": "evening"]))
        storage.saveEveningRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideEveningRoutine() {
        isEveningRoutineVisible = false
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineHidden, analyticsSnapshot(["routine": "evening"]))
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
        logHabitCreated(source: "custom", habit: habit)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleCustomHabit(_ habit: MorningHabit, on date: Date) {
        let wasRoutineCompleted = isRoutineCompleted(habits: customRoutineHabits, on: date)
        toggleHabit(habit, on: date, in: &customRoutineHabits)
        logHabitToggled(source: "custom", habit: habit, date: date, habits: customRoutineHabits)
        logRoutineCompletedIfNeeded(source: "custom", wasCompleted: wasRoutineCompleted, habits: customRoutineHabits, date: date)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateCustomHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &customRoutineHabits)
        logHabitUpdated(source: "custom", hasTime: timeMinutesAfterMidnight != nil)
        storage.saveCustomRoutineHabits(customRoutineHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteCustomHabit(_ habit: MorningHabit) {
        customRoutineHabits.removeAll { $0.id == habit.id }
        logHabitDeleted(source: "custom")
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
        logHabitCreated(source: "standalone", habit: habit)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func toggleStandaloneHabit(_ habit: MorningHabit, on date: Date) {
        toggleHabit(habit, on: date, in: &standaloneHabits)
        logHabitToggled(source: "standalone", habit: habit, date: date, habits: standaloneHabits)
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func updateStandaloneHabit(_ habit: MorningHabit, title: String, iconName: String, timeMinutesAfterMidnight: Int? = nil) {
        updateHabit(habit, title: title, iconName: iconName, timeMinutesAfterMidnight: timeMinutesAfterMidnight, in: &standaloneHabits)
        logHabitUpdated(source: "standalone", hasTime: timeMinutesAfterMidnight != nil)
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

        logHabitUpdated(source: targetSourceId, hasTime: updated.timeMinutesAfterMidnight != nil)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func deleteStandaloneHabit(_ habit: MorningHabit) {
        standaloneHabits.removeAll { $0.id == habit.id }
        logHabitDeleted(source: "standalone")
        storage.saveStandaloneHabits(standaloneHabits)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func showCustomRoutine(title: String? = nil, timeMinutesAfterMidnight: Int? = nil) {
        let wasVisible = isCustomRoutineVisible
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
        if wasVisible == false {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineCreated, analyticsSnapshot([
                "routine": "custom",
                "has_custom_title": title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                "has_time": timeMinutesAfterMidnight != nil
            ]))
        }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineShown, analyticsSnapshot(["routine": "custom"]))
        storage.saveCustomRoutineVisible(true)
        persistSignedInSnapshot()
        syncWidgetData()
    }

    func hideCustomRoutine() {
        isCustomRoutineVisible = false
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineHidden, analyticsSnapshot(["routine": "custom"]))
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
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.goalCreated, analyticsSnapshot([
            "category": goal.category,
            "has_detail": goal.detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
            "has_vision": goal.vision.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
            "milestone_count": goal.milestones.count,
            "generated_tasks": generateTasks
        ]))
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
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.taskCreated, analyticsSnapshot([
            "task_count": normalizedTasks.count,
            "goal_linked_count": normalizedTasks.filter { $0.goalId != nil }.count,
            "scheduled_count": normalizedTasks.filter { $0.plannedFor != nil }.count,
            "repeating_count": normalizedTasks.filter { $0.repeatWeekdays.isEmpty == false }.count
        ]))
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

    func ensureDefaultTaskForNewAccount() async {
        guard tasks.isEmpty else { return }
        let today = Calendar.current.startOfDay(for: Date())
        await addTasks([
            DailyTask(
                id: "default_my_task_\(UUID().uuidString)",
                title: "My task",
                subtitle: "",
                category: "Personal",
                completed: false,
                goalId: nil,
                plannedFor: today,
                dueDate: today,
                repeatGroupId: nil,
                repeatIndex: 1,
                repeatTotal: 1,
                repeatWeekdays: [],
                completedAt: nil
            )
        ])
    }

    func updateGoal(_ goal: Goal, regenerateMissingTasks: Bool = false) async {
        let previousGoal = goals.first { $0.id == goal.id }
        goals = goals.map { $0.id == goal.id ? goal : $0 }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.goalUpdated, analyticsSnapshot([
            "category": goal.category,
            "regenerate_missing_tasks": regenerateMissingTasks,
            "milestone_count": goal.milestones.count,
            "category_changed": previousGoal?.category != goal.category,
            "timeline_changed": previousGoal?.timeline != goal.timeline
        ]))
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
        let deletedGoal = goals.first { $0.id == goalId }
        let deletedGoalTaskCount = tasks.filter { $0.goalId == goalId }.count
        goals = goals.filter { $0.id != goalId }
        tasks = tasks.filter { $0.goalId != goalId }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.goalDeleted, analyticsSnapshot([
            "category": deletedGoal?.category ?? "unknown",
            "task_count": deletedGoalTaskCount
        ]))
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
        let completedGoal = goals.first { $0.id == goalId }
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
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.goalCompleted, analyticsSnapshot([
            "category": completedGoal?.category ?? "unknown",
            "task_count": affectedTaskDates.count
        ]))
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
        let previousSettings = reminderSettings
        reminderSettings = settings
        storage.saveReminderSettings(settings)
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.reminderSettingsUpdated, analyticsSnapshot([
            "morning_enabled": settings.morningEnabled,
            "evening_enabled": settings.eveningEnabled,
            "lucy_messages_enabled": settings.lucyMessagesEnabled,
            "changed_morning": previousSettings.morningEnabled != settings.morningEnabled || previousSettings.morningMinutesAfterMidnight != settings.morningMinutesAfterMidnight,
            "changed_evening": previousSettings.eveningEnabled != settings.eveningEnabled || previousSettings.eveningMinutesAfterMidnight != settings.eveningMinutesAfterMidnight
        ]))
        await evaluateLucyNotifications()
        persistSignedInSnapshot()
    }

    private func analyticsSnapshot(_ extra: [String: Any] = [:]) -> [String: Any] {
        let activeDayCount = UserDefaults.standard.stringArray(forKey: levelUpAnalyticsActiveDaysKey)?.count ?? 0
        var parameters: [String: Any] = [
            "is_signed_in": authSession?.isSignedIn == true,
            "auth_provider": authSession?.provider.rawValue ?? "none",
            "onboarding_completed": user.onboardingCompleted,
            "goal_count": goals.count,
            "active_goal_count": goals.filter { !$0.completed && !$0.paused }.count,
            "completed_goal_count": goals.filter(\.completed).count,
            "task_count": tasks.count,
            "today_task_count": todaysTasks.count,
            "today_completed_task_count": todaysTasks.filter(\.completed).count,
            "habit_count": morningHabits.count + eveningHabits.count + customRoutineHabits.count + standaloneHabits.count,
            "morning_habit_count": morningHabits.count,
            "evening_habit_count": eveningHabits.count,
            "custom_habit_count": customRoutineHabits.count,
            "standalone_habit_count": standaloneHabits.count,
            "signed_in_app_open_count": signedInAppOpenCount,
            "active_day_count": activeDayCount,
            "active_day_streak": UserDefaults.standard.integer(forKey: levelUpAnalyticsActiveDayStreakKey)
        ]
        extra.forEach { parameters[$0.key] = $0.value }
        return parameters
    }

    private func trackSignedInAppOpenForCommunityFeedbackIfNeeded() {
        guard let session = authSession, session.isSignedIn else {
            signedInAppOpenCount = 0
            shouldShowCommunityFeedbackPrompt = false
            return
        }

        let defaults = UserDefaults.standard
        let countKey = userScopedKey(prefix: levelUpSignedInAppOpenCountKeyPrefix, userId: session.userId)
        let shownKey = userScopedKey(prefix: levelUpCommunityFeedbackShownKeyPrefix, userId: session.userId)
        let nextCount = defaults.integer(forKey: countKey) + 1
        defaults.set(nextCount, forKey: countKey)
        signedInAppOpenCount = nextCount
        LevelUpAnalytics.setUserProperty(String(nextCount), forName: "signed_in_app_open_count")

        guard nextCount == 3, defaults.bool(forKey: shownKey) == false else { return }
        defaults.set(true, forKey: shownKey)
        shouldShowCommunityFeedbackPrompt = true
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityFeedbackViewed, analyticsSnapshot([
            "trigger": "third_signed_in_app_open"
        ]))
    }

    func recordCommunityFeedbackRating(_ rating: Int, appStoreURLAvailable: Bool, usesNativeReviewPrompt: Bool = false) {
        LevelUpAnalytics.setUserProperty(String(rating), forName: "last_community_rating")
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityRatingSelected, analyticsSnapshot([
            "rating": min(max(rating, 1), 5),
            "app_store_url_available": appStoreURLAvailable,
            "uses_native_review_prompt": usesNativeReviewPrompt,
            "trigger": "third_signed_in_app_open"
        ]))
        if usesNativeReviewPrompt {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityNativeReviewRequested, analyticsSnapshot([
                "rating": min(max(rating, 1), 5),
                "trigger": "third_signed_in_app_open"
            ]))
        }
        if rating >= 4 && usesNativeReviewPrompt == false && appStoreURLAvailable == false {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityAppStoreOpenUnavailable, analyticsSnapshot([
                "rating": min(max(rating, 1), 5),
                "reason": "missing_app_store_listing"
            ]))
        }
    }

    func submitCommunityFeedback(rating: Int, message: String) async -> Bool {
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let session = authSession, session.isSignedIn, trimmedMessage.isEmpty == false else {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityFeedbackSubmitFailed, analyticsSnapshot([
                "rating": min(max(rating, 1), 5),
                "reason": trimmedMessage.isEmpty ? "empty_message" : "missing_signed_in_session"
            ]))
            return false
        }

        do {
            try await firestoreDataService.saveCommunityFeedback(
                userId: session.userId,
                session: session,
                rating: rating,
                message: trimmedMessage,
                appOpenCount: signedInAppOpenCount
            )
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityFeedbackSubmitted, analyticsSnapshot([
                "rating": min(max(rating, 1), 5),
                "message_length": trimmedMessage.count,
                "source": "community_rating_prompt"
            ]))
            return true
        } catch {
            print("LevelUp community feedback save failed for user \(session.userId): \(error)")
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityFeedbackSubmitFailed, analyticsSnapshot([
                "rating": min(max(rating, 1), 5),
                "message_length": trimmedMessage.count,
                "reason": "firestore_save_failed"
            ]))
            return false
        }
    }

    func dismissCommunityFeedbackPrompt(source: String) {
        guard shouldShowCommunityFeedbackPrompt else { return }
        shouldShowCommunityFeedbackPrompt = false
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.communityFeedbackDismissed, analyticsSnapshot([
            "source": source,
            "trigger": "third_signed_in_app_open"
        ]))
    }

    private func userScopedKey(prefix: String, userId: String) -> String {
        prefix + userId
            .filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
            .prefix(80)
    }

    private func trackDailyActiveUserIfNeeded() {
        let defaults = UserDefaults.standard
        let todayKey = dayKey(Date())
        let lastActiveDay = defaults.string(forKey: levelUpAnalyticsLastActiveDayKey)
        var activeDays = Set(defaults.stringArray(forKey: levelUpAnalyticsActiveDaysKey) ?? [])

        let didAlreadyTrackToday = activeDays.contains(todayKey)
        if didAlreadyTrackToday == false {
            activeDays.insert(todayKey)
            defaults.set(Array(activeDays).sorted(), forKey: levelUpAnalyticsActiveDaysKey)
        }

        let streak = updatedActiveDayStreak(lastActiveDay: lastActiveDay, todayKey: todayKey, didAlreadyTrackToday: didAlreadyTrackToday)
        defaults.set(todayKey, forKey: levelUpAnalyticsLastActiveDayKey)
        defaults.set(streak, forKey: levelUpAnalyticsActiveDayStreakKey)

        LevelUpAnalytics.setUserProperty(String(activeDays.count), forName: "active_day_count")
        LevelUpAnalytics.setUserProperty(String(streak), forName: "active_day_streak")
        LevelUpAnalytics.setUserProperty(todayKey, forName: "last_active_day")

        guard didAlreadyTrackToday == false else { return }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.dailyActiveUser, analyticsSnapshot([
            "active_day_count": activeDays.count,
            "active_day_streak": streak,
            "active_day": todayKey
        ]))
    }

    private func updatedActiveDayStreak(lastActiveDay: String?, todayKey: String, didAlreadyTrackToday: Bool) -> Int {
        let defaults = UserDefaults.standard
        let currentStreak = max(0, defaults.integer(forKey: levelUpAnalyticsActiveDayStreakKey))
        guard didAlreadyTrackToday == false else { return max(1, currentStreak) }
        guard let lastActiveDay,
              let lastDate = Date.fromDayKey(lastActiveDay),
              let today = Date.fromDayKey(todayKey) else {
            return 1
        }

        if Calendar.current.isDateInYesterday(lastDate) {
            return max(1, currentStreak + 1)
        }
        if Calendar.current.isDate(lastDate, inSameDayAs: today) {
            return max(1, currentStreak)
        }
        return 1
    }

    private func logUserProfileAnalytics(previous: UserProfile, updated: UserProfile) {
        if previous.onboardingCompleted == false && updated.onboardingCompleted {
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.onboardingCompleted, analyticsSnapshot([
                "identity_count": updated.identities.count,
                "life_area_count": updated.areaVisions.count,
                "has_vision": updated.vision.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            ]))
        }

        let previousVision = previous.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        let updatedVision = updated.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        let previousAreaVisionCount = previous.areaVisions.values.filter { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }.count
        let updatedAreaVisionCount = updated.areaVisions.values.filter { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }.count
        if previousVision != updatedVision || previousAreaVisionCount != updatedAreaVisionCount {
            if previousVision.isEmpty && updatedVision.isEmpty == false {
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.identityCreated, analyticsSnapshot([
                    "source": "profile",
                    "identity_length_bucket": lengthBucket(updatedVision.count)
                ]))
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.visionCreated, analyticsSnapshot([
                    "source": "profile",
                    "has_future_vision": true,
                    "life_area_vision_count": updatedAreaVisionCount,
                    "identity_length_bucket": lengthBucket(updatedVision.count)
                ]))
            } else if previousAreaVisionCount == 0 && updatedAreaVisionCount > 0 {
                LevelUpAnalytics.log(LevelUpAnalyticsEvent.visionCreated, analyticsSnapshot([
                    "source": "life_areas",
                    "has_future_vision": updatedVision.isEmpty == false,
                    "life_area_vision_count": updatedAreaVisionCount
                ]))
            }
            LevelUpAnalytics.log(LevelUpAnalyticsEvent.visionSaved, analyticsSnapshot([
                "has_future_vision": updatedVision.isEmpty == false,
                "life_area_vision_count": updatedAreaVisionCount,
                "identity_count": updated.identities.count
            ]))
        }
    }

    private func logHabitCreated(source: String, habit: MorningHabit) {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.habitCreated, analyticsSnapshot([
            "source": source,
            "has_time": habit.timeMinutesAfterMidnight != nil
        ]))
    }

    private func logHabitToggled(source: String, habit: MorningHabit, date: Date, habits: [MorningHabit]) {
        let key = dayKey(date)
        let updatedHabit = habits.first { $0.id == habit.id } ?? habit
        guard updatedHabit.completedDayKeys.contains(key) else { return }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.habitCompleted, analyticsSnapshot([
            "source": source,
            "completed": true,
            "day_key": key,
            "has_time": updatedHabit.timeMinutesAfterMidnight != nil
        ]))
    }

    private func logHabitUpdated(source: String, hasTime: Bool) {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.habitUpdated, analyticsSnapshot([
            "source": source,
            "has_time": hasTime
        ]))
    }

    private func logHabitDeleted(source: String) {
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.habitDeleted, analyticsSnapshot([
            "source": source
        ]))
    }

    private func logRoutineCompletedIfNeeded(source: String, wasCompleted: Bool, habits: [MorningHabit], date: Date) {
        guard wasCompleted == false, isRoutineCompleted(habits: habits, on: date) else { return }
        LevelUpAnalytics.log(LevelUpAnalyticsEvent.routineCompleted, analyticsSnapshot([
            "routine": source,
            "habit_count": habits.count,
            "day_key": dayKey(date)
        ]))
    }

    private func isRoutineCompleted(habits: [MorningHabit], on date: Date) -> Bool {
        guard habits.isEmpty == false else { return false }
        let key = dayKey(date)
        return habits.allSatisfy { $0.completedDayKeys.contains(key) }
    }

    private func lengthBucket(_ count: Int) -> String {
        switch count {
        case 0: return "empty"
        case 1...40: return "short"
        case 41...120: return "medium"
        default: return "long"
        }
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

    func videoURL(for video: LucyVideo) async -> URL? {
        try? await videoService.downloadURL(for: video.storagePath)
    }

    func thumbnailURL(for video: LucyVideo) async -> URL? {
        try? await videoService.downloadURL(for: video.thumbnailPath)
    }

    private func loadLucyVideos() async {
        guard let videos = try? await videoService.latestVideos(limit: 6), videos.isEmpty == false else {
            lucyVideos = FirebaseVideoService.defaultVideos
            return
        }

        lucyVideos = videos
    }

    private func loadQuoteOfTheDay() async {
        let quote = await quoteService.quoteOfTheDay()
        guard quote.isEmpty == false else { return }
        quoteOfTheDay = quote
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

    private func shouldBlockOnboarding(for session: AuthSession, loadResult: AccountDataLoadResult) -> Bool {
        guard session.isSignedIn else { return false }
        if loadResult == .failed { return true }
        guard loadResult == .missing else { return false }
        if session.provider == .apple {
            return canCreateNewCloudProfile(for: session, loadResult: loadResult) == false
        }
        guard session.isNewUser == false else { return false }
        return hasMeaningfulAccountData == false
    }

    private func canCreateNewCloudProfile(for session: AuthSession, loadResult: AccountDataLoadResult) -> Bool {
        guard loadResult == .missing,
              session.isNewUser == true else {
            return false
        }
        if session.provider == .apple {
            return session.receivedProviderNameOnSignIn == true
        }
        return true
    }

    @discardableResult
    private func loadRemoteAccountData(for session: AuthSession, cloudUserId: String? = nil) async -> AccountDataLoadResult {
        guard session.isSignedIn else { return .missing }
        let candidateUserIds = [cloudUserId, session.userId]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
            .reduce(into: [String]()) { result, userId in
                if result.contains(userId) == false {
                    result.append(userId)
                }
            }
        var sawLoadFailure = false

        for remoteUserId in candidateUserIds {
            let result = await loadRemoteAccountDataCandidate(remoteUserId, session: session)
            switch result {
            case .loaded:
                return .loaded
            case .failed:
                sawLoadFailure = true
            case .missing:
                continue
            }
        }

        if applyLocalAccountBackupIfAvailable(for: session) {
            persistSignedInSnapshot()
            return .loaded
        }

        return sawLoadFailure ? .failed : .missing
    }

    private func loadRemoteAccountDataCandidate(_ remoteUserId: String, session: AuthSession) async -> AccountDataLoadResult {
        do {
            guard let cloudData = try await firestoreDataService.loadAppData(userId: remoteUserId) else {
                levelUpCloudLog("LevelUp Firestore restore candidate \(remoteUserId) is missing app data")
                return .missing
            }
            guard isMeaningfulCloudData(cloudData) else {
                levelUpCloudLog("LevelUp Firestore restore candidate \(remoteUserId) has no meaningful app data")
                return .missing
            }
            applyCloudAppData(cloudData)
            cacheCloudAppDataLocally()
            storage.saveAccountCloudBackup(userId: session.userId, data: cloudData)
            if remoteUserId != session.userId {
                storage.saveAccountCloudBackup(userId: remoteUserId, data: cloudData)
            }
            levelUpCloudLog("LevelUp Firestore restored app data from user \(remoteUserId) for signed-in user \(session.userId)")
            return .loaded
        } catch {
            levelUpCloudLog("LevelUp Firestore load failed for user \(remoteUserId): \(error)")
            return .failed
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
              hasFinishedInitialLoad,
              isRestoringAccountData == false,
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
        guard let session = authSession,
              session.isSignedIn,
              hasFinishedInitialLoad,
              isRestoringAccountData == false else { return }
        let snapshot = currentCloudAppData
        let userId = session.userId
        storage.saveAccountCloudBackup(userId: userId, data: snapshot)
        queueCloudSnapshotSave(userId: userId, data: snapshot, context: "autosave")
    }

    private func persistSignedInSnapshotImmediately(context: String) async {
        guard let session = authSession, session.isSignedIn else { return }
        let snapshot = currentCloudAppData
        let userId = session.userId
        storage.saveAccountCloudBackup(userId: userId, data: snapshot)
        await flushQueuedCloudSave()
        await saveCloudSnapshot(userId: userId, data: snapshot, context: context)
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
