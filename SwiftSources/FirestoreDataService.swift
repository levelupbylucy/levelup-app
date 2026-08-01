import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

final class FirestoreDataService {
    func prepareUserDocument(userId: String, session: AuthSession) async throws {
        #if canImport(FirebaseFirestore)
        let data = try Firestore.Encoder().encode(session)
        try await Firestore.firestore().collection("users").document(userId).setData([
            "auth": data,
            "updatedAt": FieldValue.serverTimestamp()
        ], merge: true)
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
}

