import Foundation

struct UserProfile: Codable, Equatable {
    var name: String
    var vision: String
    var identities: [String]
    var streakDays: Int
    var onboardingCompleted: Bool
    var areaVisions: [String: String]
    var futureImagePath: String
    var lastStreakCompletedDay: Date?

    static let empty = UserProfile(
        name: "",
        vision: "",
        identities: [],
        streakDays: 0,
        onboardingCompleted: false,
        areaVisions: [:],
        futureImagePath: "",
        lastStreakCompletedDay: nil
    )
}

enum AuthProvider: String, Codable {
    case guest
    case google
}

struct AuthSession: Codable, Equatable {
    var userId: String
    var provider: AuthProvider
    var email: String
    var displayName: String
    var photoUrl: String
    var lastSyncedAt: Date?

    var isGuest: Bool { provider == .guest }
    var isSignedIn: Bool { provider != .guest }

    static func guest() -> AuthSession {
        AuthSession(
            userId: "guest_\(Int(Date().timeIntervalSince1970 * 1000))",
            provider: .guest,
            email: "",
            displayName: "Guest",
            photoUrl: "",
            lastSyncedAt: nil
        )
    }
}

enum GoalStatus: String, Codable {
    case notStarted
    case currentTask
    case completed
}

enum DailyTaskStatus: String, Codable {
    case done
    case missed
    case partial
    case today
    case future
}

struct DailyTaskHistory: Codable, Equatable, Identifiable {
    var id: String { dayKey(date) }
    var date: Date
    var plannedCount: Int
    var completedCount: Int

    var isComplete: Bool { plannedCount > 0 && completedCount >= plannedCount }
    var hasAnyProgress: Bool { completedCount > 0 }
    var progress: Double { plannedCount == 0 ? 0 : Double(completedCount) / Double(plannedCount) }
}

struct ReminderSettings: Codable, Equatable {
    var morningEnabled: Bool = true
    var eveningEnabled: Bool = true
    var lucyMessagesEnabled: Bool = true
    var morningMinutesAfterMidnight: Int = 9 * 60
    var eveningMinutesAfterMidnight: Int = 20 * 60 + 30
}

struct Milestone: Codable, Equatable, Identifiable {
    var id: String
    var title: String
    var subtitle: String
    var completed: Bool
    var dueDate: Date?
    var repeatsDaily: Bool
    var repeatWeekdays: [Int]
}

struct Goal: Codable, Equatable, Identifiable {
    var id: String
    var category: String
    var title: String
    var detail: String
    var progress: Double
    var vision: String
    var timeline: String
    var completed: Bool
    var milestones: [Milestone]
    var startedAt: Date?
    var completedAt: Date?
    var paused: Bool

    var status: GoalStatus {
        if completed { return .completed }
        if startedAt == nil && progress <= 0 { return .notStarted }
        return .currentTask
    }
}

struct DailyTask: Codable, Equatable, Identifiable {
    var id: String
    var title: String
    var subtitle: String
    var category: String
    var completed: Bool
    var goalId: String?
    var plannedFor: Date?
    var dueDate: Date?
    var repeatGroupId: String?
    var repeatIndex: Int
    var repeatTotal: Int
    var repeatWeekdays: [Int]
    var completedAt: Date?
}

func dayKey(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
}
