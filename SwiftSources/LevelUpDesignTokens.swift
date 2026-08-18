import SwiftUI

enum LevelUpColor {
    static let darkTextModeKey = "level_up_dark_text_mode_enabled"

    // APP-WIDE COLORS
    // Onboarding and most app screens read their colors from this palette.
    // Edit these values when you want to change the global look of the app.
    // If you need a one-off onboarding color, prefer changing the local
    // `onboardingCard` / `cardHeader` styling in LevelUpRootView.swift.
    static let background = Color(hex: 0xF2EEE8)
    static let ink = Color(hex: 0x11100E)
    static let muted = Color(hex: 0x66615C)
    static let clay = Color(hex: 0xB76752)
    static let sage = Color(hex: 0x75896B)
    static let taupe = Color(hex: 0xBDB8B2)
    static let cream = Color(hex: 0xECE7E0)
    static let hairline = Color(hex: 0xE7E2DC)
    static let gold = Color(hex: 0xD69B32)
    static let green = Color(hex: 0x46782E)
    static let destructive = Color(hex: 0xE7302A)

    static var glassText: Color {
        let defaultDarkFont = UserDefaults.standard.object(forKey: darkTextModeKey) as? Bool ?? true
        return defaultDarkFont ? ink : .white
    }
}

enum LevelUpFont {
    private static func sf(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo textStyle: Font.TextStyle) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func logo() -> Font { sf(25, weight: .bold, relativeTo: .title3).italic() }
    static func heading1() -> Font { sf(34, weight: .regular, relativeTo: .largeTitle) }
    static func heading1Emphasized() -> Font { sf(34, weight: .bold, relativeTo: .largeTitle) }
    static func heading2() -> Font { sf(30, weight: .regular, relativeTo: .title) }
    static func heading2Emphasized() -> Font { sf(30, weight: .bold, relativeTo: .title) }
    static func heading3() -> Font { sf(26, weight: .regular, relativeTo: .title2) }
    static func heading3Emphasized() -> Font { sf(26, weight: .bold, relativeTo: .title2) }
    static func heading4() -> Font { sf(20, weight: .regular, relativeTo: .title3) }
    static func heading4Emphasized() -> Font { sf(20, weight: .bold, relativeTo: .title3) }
    static func heading5() -> Font { sf(18, weight: .regular, relativeTo: .headline) }
    static func heading5Emphasized() -> Font { sf(18, weight: .bold, relativeTo: .headline) }
    static func body1() -> Font { sf(16, weight: .regular, relativeTo: .body) }
    static func body1Emphasized() -> Font { sf(16, weight: .semibold, relativeTo: .body) }
    static func body2() -> Font { sf(14, weight: .regular, relativeTo: .subheadline) }
    static func body2Emphasized() -> Font { sf(14, weight: .semibold, relativeTo: .subheadline) }
    static func body3() -> Font { sf(12, weight: .regular, relativeTo: .caption) }
    static func body3Emphasized() -> Font { sf(12, weight: .semibold, relativeTo: .caption) }
    static func caption() -> Font { sf(12, weight: .regular, relativeTo: .caption) }
    static func captionEmphasized() -> Font { sf(12, weight: .semibold, relativeTo: .caption) }
    static func tabbar() -> Font { sf(12, weight: .regular, relativeTo: .caption) }
    static func tabbarEmphasized() -> Font { sf(12, weight: .semibold, relativeTo: .caption) }

    static func hero() -> Font { heading3() }
    static func titleLarge() -> Font { sf(32, weight: .bold, relativeTo: .title) }
    static func title() -> Font { heading3Emphasized() }
    static func section() -> Font { heading5Emphasized() }
    static func identity() -> Font { heading4Emphasized().italic() }
    static func metric() -> Font { heading3() }
    static func ring() -> Font { sf(28, weight: .regular, relativeTo: .title2) }
    static func taskDone() -> Font { .system(size: 16, weight: .regular) }
    static func cardTitle() -> Font { .system(size: 16, weight: .light) }
    static func goalTitle() -> Font { sf(22, weight: .bold, relativeTo: .title3) }
    static func body() -> Font { body2() }
    static func bodyStrong() -> Font { body2Emphasized() }
    static func eyebrow() -> Font { body3Emphasized() }
    static func pill() -> Font { caption() }
    static func tiny() -> Font { captionEmphasized() }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex >> 16) & 0xff) / 255
        let green = Double((hex >> 8) & 0xff) / 255
        let blue = Double(hex & 0xff) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}
