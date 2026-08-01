import Foundation

enum LevelUpAppConfig {
    static let appGroupId = "group.com.lucienadvornik.levelup"
    static let mainBundleId = "com.lucienadvornik.levelup"
    static let widgetBundleId = "com.lucienadvornik.levelup.widget"
    static let aiBaseUrl = Bundle.main.object(forInfoDictionaryKey: "LEVELUP_AI_BASE_URL") as? String ?? ""
}

