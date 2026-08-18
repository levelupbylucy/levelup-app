import Foundation
import UserNotifications

extension Notification.Name {
    static let levelUpFutureLetterRequested = Notification.Name("levelUpFutureLetterRequested")
}

enum LucyNotificationCopy {
    static let morningTitle = "Message from Lucy"
    static let morningBody = "Good morning. Today, one small step is enough to begin."
    static let afternoonTitle = "Lucy checking in"
    static let afternoonBody = "Have you completed one thing today?"
    static let streakRiskTitle = "Your streak is still alive"
    static let streakRiskBody = "Finish today's steps and keep your momentum going."
    static let eveningTitle = "A quick check-in from Lucy"
    static let eveningBody = "Are you done for today? Open your tasks and check off one small step."
    static let completedTitle = "Lucy is proud of you"
    static let completedBody = "That was a strong day. You are done for today."
    static let inactivityTitle = "Message from Lucy"
    static let inactivityBody = "I am here. Let's make one small return."
    static let returnTitle = "Lucy welcomes you back"
    static let returnBody = "No need to overthink the pause. Today, we simply continue."
    static let weeklyVideoTitle = "New video from Lucy"
    static let weeklyVideoBody = "Lucy sent you a new Monday focus. Take a look in Motivate."

    static let streakMilestones = [
        3: "Three days in a row. You are starting to build momentum.",
        7: "One week of consistency. This is no accident.",
        14: "Two weeks. Your next version already has rhythm.",
        30: "Thirty days. This is real change."
    ]
}

struct LucyNotificationSnapshot {
    var settings: ReminderSettings
    var todayTaskCount: Int
    var todayCompletedTaskCount: Int
    var currentStreak: Int
    var now: Date

    var hasTasksToday: Bool { todayTaskCount > 0 }
    var hasCompletedAnyTaskToday: Bool { todayCompletedTaskCount > 0 }
    var hasCompletedAllTasksToday: Bool {
        todayTaskCount > 0 && todayCompletedTaskCount >= todayTaskCount
    }
    var hasIncompleteTasksToday: Bool {
        todayTaskCount > 0 && todayCompletedTaskCount < todayTaskCount
    }
}

final class LucyNotificationService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = LucyNotificationService()

    static let lucyMorningId = "levelup_lucy_800"
    static let lucyAfternoonCheckId = "levelup_lucy_1600"
    static let lucyStreakRiskId = "levelup_lucy_1800"
    static let lucyEveningCheckId = "levelup_lucy_2030"
    static let lucyCompletedDayId = "levelup_lucy_2401"
    static let lucyInactivity24hId = "levelup_lucy_2400"
    static let lucyReturnAfterPauseId = "levelup_lucy_3000"
    static let lucyWeeklyVideoId = "levelup_lucy_weekly_video"
    static let futureLetterReminderId = "levelup_future_letter_reminder"
    static let lucyStreakMilestonePrefix = "levelup_lucy_streak_"
    static let lucyCheckInCategoryId = "levelup_lucy_checkin_category"
    static let lucyOpenTasksActionId = "levelup_lucy_open_tasks"
    static let lucyNotYetActionId = "levelup_lucy_not_yet"

    private let center = UNUserNotificationCenter.current()
    private let defaults = UserDefaults.standard
    private let completedDayNotificationKey = "levelup_last_completed_day_notification"
    private let lastOpenedAtKey = "levelup_last_opened_at"

    private override init() {
        super.init()
        center.delegate = self
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .badge]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let request = response.notification.request
        let route = request.content.userInfo["route"] as? String

        if request.identifier == Self.futureLetterReminderId || route == "future_letter" {
            UserDefaults.standard.set(true, forKey: "level_up_pending_future_letter_open")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                NotificationCenter.default.post(name: .levelUpFutureLetterRequested, object: nil)
            }
        }

        completionHandler()
    }

    func requestPermission() async -> Bool {
        registerLucyCategories()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            break
        @unknown default:
            return false
        }
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleDailyLucyNotifications(_ settings: ReminderSettings) async {
        guard settings.lucyMessagesEnabled else {
            await cancelLevelUpNotifications()
            return
        }

        registerLucyCategories()
        center.removePendingNotificationRequests(withIdentifiers: [
            Self.lucyMorningId,
            Self.lucyAfternoonCheckId,
            Self.lucyStreakRiskId,
            Self.lucyEveningCheckId,
            Self.lucyInactivity24hId,
            Self.lucyReturnAfterPauseId,
            Self.lucyWeeklyVideoId
        ])

        if settings.morningEnabled {
            await scheduleDaily(
                id: Self.lucyMorningId,
                minutesAfterMidnight: 8 * 60,
                title: LucyNotificationCopy.morningTitle,
                body: LucyNotificationCopy.morningBody,
                payload: "levelup://home/tasks"
            )
        }

        await scheduleWeekly(
            id: Self.lucyWeeklyVideoId,
            weekday: 2,
            minutesAfterMidnight: 8 * 60 + 45,
            title: LucyNotificationCopy.weeklyVideoTitle,
            body: LucyNotificationCopy.weeklyVideoBody,
            payload: "levelup://motivate/latest-video"
        )
    }

    func evaluateLucyNotificationRules(_ snapshot: LucyNotificationSnapshot) async {
        guard snapshot.settings.lucyMessagesEnabled else {
            await cancelLevelUpNotifications()
            return
        }

        registerLucyCategories()
        await scheduleDailyLucyNotifications(snapshot.settings)

        center.removePendingNotificationRequests(withIdentifiers: [
            Self.lucyAfternoonCheckId,
            Self.lucyStreakRiskId,
            Self.lucyInactivity24hId,
            Self.lucyReturnAfterPauseId
        ])

        if snapshot.settings.eveningEnabled && snapshot.hasIncompleteTasksToday {
            await scheduleOneShotTodayOrTomorrow(
                id: Self.lucyEveningCheckId,
                minutesAfterMidnight: snapshot.settings.eveningMinutesAfterMidnight,
                title: LucyNotificationCopy.eveningTitle,
                body: LucyNotificationCopy.eveningBody,
                payload: "levelup://home/tasks",
                now: snapshot.now,
                categoryIdentifier: Self.lucyCheckInCategoryId
            )
        } else {
            center.removePendingNotificationRequests(withIdentifiers: [Self.lucyEveningCheckId])
        }

        if snapshot.hasTasksToday && !snapshot.hasCompletedAnyTaskToday {
            await scheduleOneShotTodayOrTomorrow(
                id: Self.lucyAfternoonCheckId,
                minutesAfterMidnight: 16 * 60,
                title: LucyNotificationCopy.afternoonTitle,
                body: LucyNotificationCopy.afternoonBody,
                payload: "levelup://home/tasks",
                now: snapshot.now,
                categoryIdentifier: Self.lucyCheckInCategoryId
            )
        } else {
            center.removePendingNotificationRequests(withIdentifiers: [Self.lucyAfternoonCheckId])
        }

        if snapshot.hasCompletedAllTasksToday {
            cancelCompletedDayReminders()
        }

        center.removePendingNotificationRequests(withIdentifiers: [
            Self.lucyInactivity24hId,
            Self.lucyReturnAfterPauseId
        ])
        await scheduleStreakMilestoneNotification(snapshot.currentStreak, settings: snapshot.settings)
    }

    func markAppOpenedAndScheduleInactivity(_ settings: ReminderSettings) async {
        defaults.set(Date().iso8601String, forKey: lastOpenedAtKey)
        await scheduleDailyLucyNotifications(settings)
    }

    func scheduleInactivityNotification(_ settings: ReminderSettings, now: Date = Date()) async {
        guard settings.lucyMessagesEnabled else { return }

        await scheduleOneShotAt(
            id: Self.lucyInactivity24hId,
            scheduledDate: now.addingTimeInterval(24 * 60 * 60),
            title: LucyNotificationCopy.inactivityTitle,
            body: LucyNotificationCopy.inactivityBody,
            payload: "levelup://home"
        )

        await scheduleOneShotAt(
            id: Self.lucyReturnAfterPauseId,
            scheduledDate: now.addingTimeInterval(3 * 24 * 60 * 60),
            title: LucyNotificationCopy.returnTitle,
            body: LucyNotificationCopy.returnBody,
            payload: "levelup://home"
        )
    }

    func cancelCompletedDayReminders() {
        center.removePendingNotificationRequests(withIdentifiers: [
            Self.lucyAfternoonCheckId,
            Self.lucyStreakRiskId,
            Self.lucyEveningCheckId
        ])
    }

    func showAllGoalsCompletedNotification(now: Date = Date()) async {
        let key = dayKey(now)
        guard defaults.string(forKey: completedDayNotificationKey) != key else { return }
        guard await hasNotificationPermission() else { return }
        await showNow(
            id: Self.lucyCompletedDayId,
            title: LucyNotificationCopy.completedTitle,
            body: LucyNotificationCopy.completedBody,
            payload: "levelup://home/progress"
        )
        defaults.set(key, forKey: completedDayNotificationKey)
    }

    func scheduleStreakMilestoneNotification(
        _ streakDays: Int,
        settings: ReminderSettings = ReminderSettings()
    ) async {
        guard settings.lucyMessagesEnabled,
              let body = LucyNotificationCopy.streakMilestones[streakDays] else {
            return
        }

        let storageKey = "\(Self.lucyStreakMilestonePrefix)\(streakDays)"
        guard defaults.bool(forKey: storageKey) == false else { return }
        guard await hasNotificationPermission() else { return }

        await showNow(
            id: storageKey,
            title: "Message from Lucy",
            body: body,
            payload: "levelup://home/progress"
        )
        defaults.set(true, forKey: storageKey)
    }

    func cancelLevelUpNotifications() async {
        center.removePendingNotificationRequests(withIdentifiers: allNotificationIds)
    }

    private var allNotificationIds: [String] {
        [
            Self.lucyMorningId,
            Self.lucyAfternoonCheckId,
            Self.lucyStreakRiskId,
            Self.lucyEveningCheckId,
            Self.lucyCompletedDayId,
            Self.lucyInactivity24hId,
            Self.lucyReturnAfterPauseId,
            Self.lucyWeeklyVideoId,
            "\(Self.lucyStreakMilestonePrefix)3",
            "\(Self.lucyStreakMilestonePrefix)7",
            "\(Self.lucyStreakMilestonePrefix)14",
            "\(Self.lucyStreakMilestonePrefix)30"
        ]
    }

    private func scheduleDaily(
        id: String,
        minutesAfterMidnight: Int,
        title: String,
        body: String,
        payload: String,
        categoryIdentifier: String = ""
    ) async {
        let content = content(title: title, body: body, payload: payload)
        var date = DateComponents()
        date.hour = minutesAfterMidnight / 60
        date.minute = minutesAfterMidnight % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    private func scheduleWeekly(
        id: String,
        weekday: Int,
        minutesAfterMidnight: Int,
        title: String,
        body: String,
        payload: String
    ) async {
        let content = content(title: title, body: body, payload: payload)
        var date = DateComponents()
        date.weekday = weekday
        date.hour = minutesAfterMidnight / 60
        date.minute = minutesAfterMidnight % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    private func scheduleOneShotTodayOrTomorrow(
        id: String,
        minutesAfterMidnight: Int,
        title: String,
        body: String,
        payload: String,
        now: Date,
        categoryIdentifier: String = ""
    ) async {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var scheduled = calendar.date(
            byAdding: .minute,
            value: minutesAfterMidnight,
            to: today
        ) ?? now
        if scheduled <= now {
            scheduled = calendar.date(byAdding: .day, value: 1, to: scheduled) ?? scheduled
        }
        await scheduleOneShotAt(id: id, scheduledDate: scheduled, title: title, body: body, payload: payload, categoryIdentifier: categoryIdentifier)
    }

    private func scheduleOneShotAt(
        id: String,
        scheduledDate: Date,
        title: String,
        body: String,
        payload: String,
        categoryIdentifier: String = ""
    ) async {
        let triggerDate = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: scheduledDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        try? await center.add(UNNotificationRequest(identifier: id, content: content(title: title, body: body, payload: payload, categoryIdentifier: categoryIdentifier), trigger: trigger))
    }

    private func showNow(id: String, title: String, body: String, payload: String) async {
        try? await center.add(UNNotificationRequest(identifier: id, content: content(title: title, body: body, payload: payload), trigger: nil))
    }

    private func registerLucyCategories() {
        let openTasks = UNNotificationAction(
            identifier: Self.lucyOpenTasksActionId,
            title: "Yes, check it off",
            options: [.foreground]
        )
        let notYet = UNNotificationAction(
            identifier: Self.lucyNotYetActionId,
            title: "Not yet",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.lucyCheckInCategoryId,
            actions: [notYet, openTasks],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    private func hasNotificationPermission() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    private func content(
        title: String,
        body: String,
        payload: String,
        categoryIdentifier: String = ""
    ) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = ["payload": payload]
        if categoryIdentifier.isEmpty == false {
            content.categoryIdentifier = categoryIdentifier
        }
        return content
    }
}

private extension Date {
    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }
}
