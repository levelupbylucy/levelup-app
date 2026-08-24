import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

func levelUpCloudLog(_ message: String) {
    NSLog("%@", message)
    print(message)
}

enum CloudUserDefaultValue: Codable, Equatable {
    case string(String)
    case bool(Bool)
    case int(Int)
    case double(Double)
    case data(Data)

    private enum CodingKeys: String, CodingKey {
        case type
        case value
    }

    private enum ValueType: String, Codable {
        case string
        case bool
        case int
        case double
        case data
    }

    init?(propertyListValue: Any) {
        switch propertyListValue {
        case let value as String:
            self = .string(value)
        case let value as Bool:
            self = .bool(value)
        case let value as Int:
            self = .int(value)
        case let value as Double:
            self = .double(value)
        case let value as Float:
            self = .double(Double(value))
        case let value as Data:
            self = .data(value)
        default:
            return nil
        }
    }

    var propertyListValue: Any {
        switch self {
        case .string(let value):
            return value
        case .bool(let value):
            return value
        case .int(let value):
            return value
        case .double(let value):
            return value
        case .data(let value):
            return value
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(ValueType.self, forKey: .type)
        switch type {
        case .string:
            self = .string(try container.decode(String.self, forKey: .value))
        case .bool:
            self = .bool(try container.decode(Bool.self, forKey: .value))
        case .int:
            self = .int(try container.decode(Int.self, forKey: .value))
        case .double:
            self = .double(try container.decode(Double.self, forKey: .value))
        case .data:
            self = .data(try container.decode(Data.self, forKey: .value))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .string(let value):
            try container.encode(ValueType.string, forKey: .type)
            try container.encode(value, forKey: .value)
        case .bool(let value):
            try container.encode(ValueType.bool, forKey: .type)
            try container.encode(value, forKey: .value)
        case .int(let value):
            try container.encode(ValueType.int, forKey: .type)
            try container.encode(value, forKey: .value)
        case .double(let value):
            try container.encode(ValueType.double, forKey: .type)
            try container.encode(value, forKey: .value)
        case .data(let value):
            try container.encode(ValueType.data, forKey: .type)
            try container.encode(value, forKey: .value)
        }
    }
}

struct CloudAppData: Codable, Equatable {
    var user: UserProfile
    var goals: [Goal]
    var tasks: [DailyTask]
    var taskHistory: [DailyTaskHistory]
    var morningHabits: [MorningHabit]
    var eveningHabits: [MorningHabit]
    var customRoutineHabits: [MorningHabit]? = nil
    var standaloneHabits: [MorningHabit]? = nil
    var isMorningRoutineVisible: Bool
    var isEveningRoutineVisible: Bool
    var isCustomRoutineVisible: Bool? = nil
    var morningRoutineTitle: String
    var eveningRoutineTitle: String
    var morningRoutineTimeMinutes: Int? = nil
    var eveningRoutineTimeMinutes: Int? = nil
    var customRoutineTitle: String? = nil
    var customRoutineTimeMinutes: Int? = nil
    var morningRoutineTintHex: Int? = nil
    var eveningRoutineTintHex: Int? = nil
    var customRoutineTintHex: Int? = nil
    var reminderSettings: ReminderSettings
    var appStorage: [String: CloudUserDefaultValue]? = nil

    init(
        user: UserProfile,
        goals: [Goal],
        tasks: [DailyTask],
        taskHistory: [DailyTaskHistory],
        morningHabits: [MorningHabit],
        eveningHabits: [MorningHabit],
        customRoutineHabits: [MorningHabit]? = nil,
        standaloneHabits: [MorningHabit]? = nil,
        isMorningRoutineVisible: Bool,
        isEveningRoutineVisible: Bool,
        isCustomRoutineVisible: Bool? = nil,
        morningRoutineTitle: String,
        eveningRoutineTitle: String,
        morningRoutineTimeMinutes: Int? = nil,
        eveningRoutineTimeMinutes: Int? = nil,
        customRoutineTitle: String? = nil,
        customRoutineTimeMinutes: Int? = nil,
        morningRoutineTintHex: Int? = nil,
        eveningRoutineTintHex: Int? = nil,
        customRoutineTintHex: Int? = nil,
        reminderSettings: ReminderSettings,
        appStorage: [String: CloudUserDefaultValue]? = nil
    ) {
        self.user = user
        self.goals = goals
        self.tasks = tasks
        self.taskHistory = taskHistory
        self.morningHabits = morningHabits
        self.eveningHabits = eveningHabits
        self.customRoutineHabits = customRoutineHabits
        self.standaloneHabits = standaloneHabits
        self.isMorningRoutineVisible = isMorningRoutineVisible
        self.isEveningRoutineVisible = isEveningRoutineVisible
        self.isCustomRoutineVisible = isCustomRoutineVisible
        self.morningRoutineTitle = morningRoutineTitle
        self.eveningRoutineTitle = eveningRoutineTitle
        self.morningRoutineTimeMinutes = morningRoutineTimeMinutes
        self.eveningRoutineTimeMinutes = eveningRoutineTimeMinutes
        self.customRoutineTitle = customRoutineTitle
        self.customRoutineTimeMinutes = customRoutineTimeMinutes
        self.morningRoutineTintHex = morningRoutineTintHex
        self.eveningRoutineTintHex = eveningRoutineTintHex
        self.customRoutineTintHex = customRoutineTintHex
        self.reminderSettings = reminderSettings
        self.appStorage = appStorage
    }

    init(profileOnly user: UserProfile) {
        self.init(
            user: user,
            goals: [],
            tasks: [],
            taskHistory: [],
            morningHabits: [],
            eveningHabits: [],
            customRoutineHabits: [],
            standaloneHabits: [],
            isMorningRoutineVisible: true,
            isEveningRoutineVisible: true,
            isCustomRoutineVisible: false,
            morningRoutineTitle: "MORNING ROUTINE",
            eveningRoutineTitle: "EVENING ROUTINE",
            morningRoutineTimeMinutes: 7 * 60,
            eveningRoutineTimeMinutes: 22 * 60,
            customRoutineTitle: "ROUTINE",
            customRoutineTimeMinutes: 14 * 60,
            morningRoutineTintHex: nil,
            eveningRoutineTintHex: nil,
            customRoutineTintHex: nil,
            reminderSettings: ReminderSettings(),
            appStorage: nil
        )
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        user = try container.decodeIfPresent(UserProfile.self, forKey: .user) ?? .empty
        goals = try container.decodeIfPresent([Goal].self, forKey: .goals) ?? []
        tasks = try container.decodeIfPresent([DailyTask].self, forKey: .tasks) ?? []
        taskHistory = try container.decodeIfPresent([DailyTaskHistory].self, forKey: .taskHistory) ?? []
        morningHabits = try container.decodeIfPresent([MorningHabit].self, forKey: .morningHabits) ?? []
        eveningHabits = try container.decodeIfPresent([MorningHabit].self, forKey: .eveningHabits) ?? []
        customRoutineHabits = try container.decodeIfPresent([MorningHabit].self, forKey: .customRoutineHabits)
        standaloneHabits = try container.decodeIfPresent([MorningHabit].self, forKey: .standaloneHabits)
        isMorningRoutineVisible = try container.decodeIfPresent(Bool.self, forKey: .isMorningRoutineVisible) ?? true
        isEveningRoutineVisible = try container.decodeIfPresent(Bool.self, forKey: .isEveningRoutineVisible) ?? true
        isCustomRoutineVisible = try container.decodeIfPresent(Bool.self, forKey: .isCustomRoutineVisible)
        morningRoutineTitle = try container.decodeIfPresent(String.self, forKey: .morningRoutineTitle) ?? "MORNING ROUTINE"
        eveningRoutineTitle = try container.decodeIfPresent(String.self, forKey: .eveningRoutineTitle) ?? "EVENING ROUTINE"
        morningRoutineTimeMinutes = try container.decodeIfPresent(Int.self, forKey: .morningRoutineTimeMinutes)
        eveningRoutineTimeMinutes = try container.decodeIfPresent(Int.self, forKey: .eveningRoutineTimeMinutes)
        customRoutineTitle = try container.decodeIfPresent(String.self, forKey: .customRoutineTitle)
        customRoutineTimeMinutes = try container.decodeIfPresent(Int.self, forKey: .customRoutineTimeMinutes)
        morningRoutineTintHex = try container.decodeIfPresent(Int.self, forKey: .morningRoutineTintHex)
        eveningRoutineTintHex = try container.decodeIfPresent(Int.self, forKey: .eveningRoutineTintHex)
        customRoutineTintHex = try container.decodeIfPresent(Int.self, forKey: .customRoutineTintHex)
        reminderSettings = try container.decodeIfPresent(ReminderSettings.self, forKey: .reminderSettings) ?? ReminderSettings()
        appStorage = try container.decodeIfPresent([String: CloudUserDefaultValue].self, forKey: .appStorage)
    }
}

final class FirestoreDataService {
    func resolveExistingUserId(session: AuthSession) async throws -> String? {
        #if canImport(FirebaseFirestore)
        let firestore = Firestore.firestore()
        if let aliasId = authAliasDocumentId(for: session) {
            do {
                if let aliasData = try await firestore.collection("authAliases").document(aliasId).getDocument().data(),
                   let userId = aliasData["userId"] as? String,
                   userId.isEmpty == false {
                    levelUpCloudLog("LevelUp Firestore alias resolved \(session.provider.rawValue) account to user \(userId)")
                    return userId
                }
            } catch {
                levelUpCloudLog("LevelUp Firestore alias lookup skipped for \(session.provider.rawValue) user \(session.userId): \(error)")
            }
        }

        if let providerUserId = session.providerUserId?.trimmingCharacters(in: .whitespacesAndNewlines),
           providerUserId.isEmpty == false {
            do {
                let snapshot = try await firestore.collection("users")
                    .whereField("auth.providerUserId", isEqualTo: providerUserId)
                    .limit(to: 5)
                    .getDocuments()
                if let userId = snapshot.documents.first(where: { document in
                    (document.data()["auth"] as? [String: Any])?["provider"] as? String == session.provider.rawValue
                })?.documentID ?? snapshot.documents.first?.documentID {
                    levelUpCloudLog("LevelUp Firestore provider id resolved \(session.provider.rawValue) account to user \(userId)")
                    return userId
                }
            } catch {
                levelUpCloudLog("LevelUp Firestore provider id lookup skipped for \(session.provider.rawValue) user \(session.userId): \(error)")
            }
        }

        let email = session.email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard email.isEmpty == false else { return nil }
        do {
            let snapshot = try await firestore.collection("users")
                .whereField("auth.provider", isEqualTo: session.provider.rawValue)
                .whereField("auth.email", isEqualTo: email)
                .limit(to: 1)
                .getDocuments()
            if let userId = snapshot.documents.first?.documentID {
                levelUpCloudLog("LevelUp Firestore email resolved \(session.provider.rawValue) account to user \(userId)")
                return userId
            }
        } catch {
            levelUpCloudLog("LevelUp Firestore email lookup skipped for \(session.provider.rawValue) user \(session.userId): \(error)")
        }
        return nil
        #else
        return nil
        #endif
    }

    func prepareUserDocument(userId: String, session: AuthSession) async throws {
        #if canImport(FirebaseFirestore)
        let data = try Firestore.Encoder().encode(session)
        try await Firestore.firestore().collection("users").document(userId).setData([
            "auth": data,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
        do {
            try await saveAuthAlias(userId: userId, session: session)
        } catch {
            levelUpCloudLog("LevelUp Firestore auth alias save skipped for \(session.provider.rawValue) user \(userId): \(error)")
        }
        #endif
    }

    func saveUserProfile(userId: String, user: UserProfile) async throws {
        #if canImport(FirebaseFirestore)
        let data = try Firestore.Encoder().encode(user)
        try await Firestore.firestore().collection("users").document(userId).setData([
            "profile": data,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
        #endif
    }

    func loadAppData(userId: String) async throws -> CloudAppData? {
        #if canImport(FirebaseFirestore)
        let snapshot = try await Firestore.firestore().collection("users").document(userId).getDocument()
        guard let rawData = snapshot.data() else { return nil }
        levelUpCloudLog("LevelUp Firestore loaded user document \(userId) keys: \(rawData.keys.sorted())")
        if let appData = rawData["appData"] as? [String: Any] {
            levelUpCloudLog("LevelUp Firestore found appData for user \(userId)")
            return try Firestore.Decoder().decode(CloudAppData.self, from: appData)
        }
        if rawData["user"] != nil || rawData["goals"] != nil || rawData["tasks"] != nil {
            levelUpCloudLog("LevelUp Firestore found legacy root app data for user \(userId)")
            return try Firestore.Decoder().decode(CloudAppData.self, from: rawData)
        }
        if let profile = rawData["profile"] as? [String: Any] {
            levelUpCloudLog("LevelUp Firestore found profile-only document for user \(userId)")
            let user = try Firestore.Decoder().decode(UserProfile.self, from: profile)
            return CloudAppData(profileOnly: user)
        }
        levelUpCloudLog("LevelUp Firestore user document \(userId) has no appData/profile payload")
        return nil
        #else
        return nil
        #endif
    }

    func saveAppData(userId: String, data: CloudAppData) async throws {
        #if canImport(FirebaseFirestore)
        let encoded = try Firestore.Encoder().encode(data)
        let profile = try Firestore.Encoder().encode(data.user)
        try await Firestore.firestore().collection("users").document(userId).setData([
            "appData": encoded,
            "profile": profile,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
        levelUpCloudLog("LevelUp Firestore saved appData for user \(userId): goals=\(data.goals.count), tasks=\(data.tasks.count), morningHabits=\(data.morningHabits.count), eveningHabits=\(data.eveningHabits.count), standaloneHabits=\((data.standaloneHabits ?? []).count)")
        #endif
    }

    func deleteUserDocument(userId: String) async throws {
        #if canImport(FirebaseFirestore)
        try await Firestore.firestore().collection("users").document(userId).delete()
        #endif
    }

    func saveCommunityFeedback(userId: String, session: AuthSession, rating: Int, message: String, appOpenCount: Int) async throws {
        #if canImport(FirebaseFirestore)
        let trimmedMessage = String(message.trimmingCharacters(in: .whitespacesAndNewlines).prefix(4_000))
        try await Firestore.firestore()
            .collection("users")
            .document(userId)
            .collection("feedback")
            .addDocument(data: [
                "rating": min(max(rating, 1), 5),
                "message": trimmedMessage,
                "messageLength": trimmedMessage.count,
                "source": "community_rating_prompt",
                "appOpenCount": appOpenCount,
                "authProvider": session.provider.rawValue,
                "email": session.email,
                "displayName": session.displayName,
                "createdAt": FieldValue.serverTimestamp()
            ])
        try await Firestore.firestore().collection("users").document(userId).setData([
            "lastCommunityFeedbackAt": FieldValue.serverTimestamp(),
            "lastCommunityRating": min(max(rating, 1), 5)
        ], merge: true)
        #else
        _ = userId
        _ = session
        _ = rating
        _ = message
        _ = appOpenCount
        #endif
    }

    func mergeLocalDataAfterSignIn(
        userId: String,
        user: UserProfile,
        goals: [Goal],
        tasks: [DailyTask],
        taskHistory: [DailyTaskHistory]
    ) async throws {
        try await saveUserProfile(userId: userId, user: user)
        // TODO: Finalize remote conflict policy before writing goals, tasks,
        // and history to users/{userId}/goals, tasks, and history collections.
    }

    private func saveAuthAlias(userId: String, session: AuthSession) async throws {
        #if canImport(FirebaseFirestore)
        guard let aliasId = authAliasDocumentId(for: session) else { return }
        try await Firestore.firestore().collection("authAliases").document(aliasId).setData([
            "userId": userId,
            "provider": session.provider.rawValue,
            "providerUserId": session.providerUserId ?? "",
            "email": session.email,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
        #endif
    }

    private func authAliasDocumentId(for session: AuthSession) -> String? {
        guard let providerUserId = session.providerUserId?.trimmingCharacters(in: .whitespacesAndNewlines),
              providerUserId.isEmpty == false else {
            return nil
        }
        let encoded = Data(providerUserId.utf8)
            .base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "=", with: "")
        return "\(session.provider.rawValue)_\(encoded)"
    }
}
