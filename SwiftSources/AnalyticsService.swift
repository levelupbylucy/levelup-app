import Foundation

#if canImport(FirebaseAnalytics)
import FirebaseAnalytics
#endif

enum LevelUpAnalyticsEvent {
    static let appOpened = "app_opened_levelup"
    static let dailyActiveUser = "daily_active_user"
    static let onboardingStarted = "onboarding_started"
    static let onboardingStepViewed = "onboarding_step_viewed"
    static let onboardingStepCompleted = "onboarding_step_completed"
    static let onboardingCompleted = "onboarding_completed"
    static let onboardingSkipped = "onboarding_skipped"
    static let identityCreated = "identity_created"
    static let lifeAreaSelected = "life_area_selected"
    static let visionCreated = "vision_created"
    static let authStarted = "auth_started"
    static let authCompleted = "auth_completed"
    static let authFailed = "auth_failed"
    static let tabViewed = "tab_viewed"
    static let paywallViewed = "paywall_viewed"
    static let paywallPlanSelected = "paywall_plan_selected"
    static let purchaseStarted = "purchase_started"
    static let purchaseCompleted = "purchase_completed"
    static let purchaseFailed = "purchase_failed"
    static let purchaseRestored = "purchase_restored"
    static let goalCreated = "goal_created"
    static let goalUpdated = "goal_updated"
    static let goalCompleted = "goal_completed"
    static let goalDeleted = "goal_deleted"
    static let taskCreated = "task_created"
    static let taskCompleted = "task_completed"
    static let taskUncompleted = "task_uncompleted"
    static let taskUpdated = "task_updated"
    static let taskDeleted = "task_deleted"
    static let habitCreated = "habit_created"
    static let habitCompleted = "habit_completed"
    static let habitUpdated = "habit_updated"
    static let habitDeleted = "habit_deleted"
    static let routineShown = "routine_shown"
    static let routineHidden = "routine_hidden"
    static let routineCreated = "routine_created"
    static let routineCompleted = "routine_completed"
    static let visionSaved = "vision_saved"
    static let futureLetterSaved = "future_letter_saved"
    static let futureLetterReminderSet = "future_letter_reminder_set"
    static let motivateTopicViewed = "motivate_topic_viewed"
    static let lucyVideoOpened = "lucy_video_opened"
    static let lucyMessageOpened = "lucy_message_opened"
    static let focusSessionStarted = "focus_session_started"
    static let focusSessionCompleted = "focus_session_completed"
    static let focusStarted = "focus_started"
    static let focusCompleted = "focus_completed"
    static let reflectionSaved = "reflection_saved"
    static let groundingSaved = "grounding_saved"
    static let breathingSessionCompleted = "breathing_session_completed"
    static let reminderSettingsUpdated = "reminder_settings_updated"
    static let accountDeleted = "account_deleted"
    static let accountSignedOut = "account_signed_out"
    static let communityFeedbackViewed = "community_feedback_viewed"
    static let communityFeedbackDismissed = "community_feedback_dismissed"
    static let communityRatingSelected = "community_rating_selected"
    static let communityFeedbackSubmitted = "community_feedback_submitted"
    static let communityFeedbackSubmitFailed = "community_feedback_submit_failed"
    static let communityNativeReviewRequested = "community_native_review_requested"
    static let communityAppStoreOpenUnavailable = "community_app_store_open_unavailable"
}

enum LevelUpAnalytics {
    static func configureUser(_ session: AuthSession?) {
        #if canImport(FirebaseAnalytics)
        Analytics.setUserID(session?.isSignedIn == true ? session?.userId : nil)
        if let provider = session?.provider.rawValue {
            Analytics.setUserProperty(provider, forName: "auth_provider")
        }
        #endif
    }

    static func log(_ event: String, _ parameters: [String: Any] = [:]) {
        #if canImport(FirebaseAnalytics)
        Analytics.logEvent(event, parameters: sanitized(parameters))
        #else
        _ = event
        _ = parameters
        #endif
    }

    static func setUserProperty(_ value: String?, forName name: String) {
        #if canImport(FirebaseAnalytics)
        Analytics.setUserProperty(value, forName: name)
        #else
        _ = value
        _ = name
        #endif
    }

    static func screen(_ name: String, class screenClass: String? = nil, parameters: [String: Any] = [:]) {
        var payload = parameters
        payload["screen_name"] = name
        payload["screen_class"] = screenClass ?? name
        log("screen_view", payload)
    }

    private static func sanitized(_ parameters: [String: Any]) -> [String: Any] {
        parameters.reduce(into: [:]) { result, pair in
            let key = pair.key
                .lowercased()
                .replacingOccurrences(of: " ", with: "_")
                .filter { $0.isLetter || $0.isNumber || $0 == "_" }
            guard key.isEmpty == false else { return }

            switch pair.value {
            case let value as String:
                result[key] = String(value.prefix(100))
            case let value as Int:
                result[key] = value
            case let value as Double:
                result[key] = value
            case let value as Float:
                result[key] = value
            case let value as Bool:
                result[key] = value ? 1 : 0
            case let value as Date:
                result[key] = Int(value.timeIntervalSince1970)
            default:
                result[key] = String(describing: pair.value).prefix(100).description
            }
        }
    }
}
