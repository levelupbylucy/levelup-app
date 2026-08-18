import AVKit
import AVFoundation
import ActivityKit
import SwiftUI
import StoreKit
import UIKit
import SafariServices
import UniformTypeIdentifiers
import UserNotifications
import CoreHaptics

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

private extension Notification.Name {
    static let levelUpLucyMessageRequested = Notification.Name("levelUpLucyMessageRequested")
}


private let levelUpStoreKitPaywallEnabled = true
private let levelUpTestPromoCode = "FREE"
private let levelUpAnnualProductId = "levelup.pro.annual"
private let levelUpMonthlyProductId = "levelup.pro.monthly"
private let homeRoutineTaskSpacing: CGFloat = 7
private let homeRoutineRoutineSpacing: CGFloat = 10
private let homeEveningRoutineTopSpacing: CGFloat = homeRoutineTaskSpacing
private let homeTaskSpacing: CGFloat = 22
private let homeRoutineRowHeight: CGFloat = 112
private let goalCardGridSpacing: CGFloat = 10
private let habitTitleCharacterLimit = 20

private struct LevelUpCardColorOption: Identifiable {
    let id: String
    let name: String
    let hex: Int?
    let color: Color
}

private let levelUpCardColorOptions: [LevelUpCardColorOption] = [
    LevelUpCardColorOption(id: "white", name: "White", hex: nil, color: .white),
    LevelUpCardColorOption(id: "beige", name: "Beige", hex: 0xECE7E0, color: Color(hex: 0xECE7E0)),
    LevelUpCardColorOption(id: "gray", name: "Gray", hex: 0xBDB8B2, color: Color(hex: 0xBDB8B2)),
    LevelUpCardColorOption(id: "charcoal", name: "Charcoal gray", hex: 0x373737, color: Color(hex: 0x373737)),
    LevelUpCardColorOption(id: "black", name: "Black", hex: 0x000000, color: .black),
    LevelUpCardColorOption(id: "deepSage", name: "Deep Sage", hex: 0x4F6A3F, color: Color(hex: 0x4F6A3F)),
    LevelUpCardColorOption(id: "forest", name: "Forest", hex: 0x2F5D50, color: Color(hex: 0x2F5D50)),
    LevelUpCardColorOption(id: "olive", name: "Olive", hex: 0x7A7F45, color: Color(hex: 0x7A7F45)),
    LevelUpCardColorOption(id: "deepClay", name: "Deep Clay", hex: 0x8F4938, color: Color(hex: 0x8F4938)),
    LevelUpCardColorOption(id: "terracotta", name: "Terracotta", hex: 0xC06F45, color: Color(hex: 0xC06F45)),
    LevelUpCardColorOption(id: "gold", name: "Gold", hex: 0xD69B32, color: Color(hex: 0xD69B32)),
    LevelUpCardColorOption(id: "insightBlue", name: "Insight Blue", hex: 0x5B7894, color: Color(hex: 0x5B7894)),
    LevelUpCardColorOption(id: "deepTeal", name: "Deep Teal", hex: 0x3F7771, color: Color(hex: 0x3F7771)),
    LevelUpCardColorOption(id: "futurePlum", name: "Future Plum", hex: 0x8E6F97, color: Color(hex: 0x8E6F97)),
    LevelUpCardColorOption(id: "dustyRose", name: "Dusty Rose", hex: 0xB47C79, color: Color(hex: 0xB47C79)),
    LevelUpCardColorOption(id: "lavenderGray", name: "Lavender Gray", hex: 0xA9A1B8, color: Color(hex: 0xA9A1B8))
]

private let levelUpCardColorSwatchSize: CGFloat = 30
private let levelUpCardColorGridSpacing: CGFloat = 8
private let levelUpCardColorGridColumns = Array(
    repeating: GridItem(.flexible(minimum: levelUpCardColorSwatchSize), spacing: levelUpCardColorGridSpacing, alignment: .center),
    count: 8
)

private func isTintSelected(_ optionHex: Int?, _ selectedHex: Int?) -> Bool {
    optionHex == selectedHex || (optionHex == nil && selectedHex == 0xFFFFFF)
}

private func isLightTint(_ hex: Int?) -> Bool {
    hex == nil || hex == 0xFFFFFF || hex == 0xECE7E0 || hex == 0xBDB8B2 || hex == 0xD69B32 || hex == 0xA9A1B8
}

private let levelUpLifeAreaIconOptions = [
    "sparkles", "pencil", "heart", "dumbbell", "briefcase", "chart.line.uptrend.xyaxis", "dollarsign.circle",
    "leaf", "brain.head.profile", "figure.walk", "book", "paintpalette",
    "globe", "lightbulb", "house", "star", "camera",
    "moon", "sun.max", "flame", "bolt", "mountain.2", "person.2",
    "graduationcap", "fork.knife", "airplane", "shower", "drop", "figure.run", "calendar"
]

private func defaultLifeAreaIcon(_ area: String, customIcons: [String: String] = [:]) -> String {
    if let customIcon = customIcons[area] { return customIcon }
    switch area {
    case "Relationships": return "heart"
    case "Health": return "dumbbell"
    case "Fitness": return "dumbbell"
    case "Mindset": return "brain.head.profile"
    case "Finance": return "dollarsign.circle"
    case "Personal": return "person"
    case "Personal growth": return "leaf"
    case "Adventure": return "mountain.2"
    case "Career": return "briefcase"
    default: return "sparkles"
    }
}

private func keyboardDoneButton(action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text("Done")
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(.black)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(width: 72, height: 38)
            .background(.white, in: Capsule(style: .continuous))
    }
    .buttonStyle(.plain)
}

private func levelUpFirstName(_ name: String, fallback: String = "there") -> String {
    name
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .split(whereSeparator: { $0.isWhitespace })
        .first
        .map(String.init) ?? fallback
}

private func levelUpResolvedFirstName(userName: String, accountName: String?, fallback: String = "") -> String {
    let trimmedUserName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedUserName.isEmpty == false {
        return levelUpFirstName(trimmedUserName, fallback: fallback)
    }

    let trimmedAccountName = accountName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if trimmedAccountName.isEmpty == false {
        return levelUpFirstName(trimmedAccountName, fallback: fallback)
    }

    return fallback
}

private func levelUpMoodColor(for mood: Int) -> Color {
    switch mood {
    case 0: return Color(red: 0.68, green: 0.86, blue: 0.64)
    case 1: return Color(red: 0.78, green: 0.84, blue: 0.62)
    case 2: return Color(red: 0.92, green: 0.80, blue: 0.42)
    case 3: return Color(red: 0.88, green: 0.56, blue: 0.42)
    default: return Color(red: 0.80, green: 0.34, blue: 0.32)
    }
}

struct FocusSessionActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var isPaused: Bool
        var title: String
    }

    var title: String
}

private extension String {
    func withTrailingSentencePeriod() -> String {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return trimmed }
        if let last = trimmed.last, ".!?".contains(last) {
            return trimmed
        }
        return trimmed + "."
    }
}

private enum LevelUpHaptics {
    static let enabledKey = "level_up_haptics_enabled"

    static func tapIfEnabled() {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    @MainActor
    static func launchVideoPatternIfEnabled() async {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else { return }

        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            return
        }

        do {
            let engine = try CHHapticEngine()
            try await engine.start()

            let firstPulse = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(
                        parameterID: .hapticIntensity,
                        value: 0.8
                    ),
                    CHHapticEventParameter(
                        parameterID: .hapticSharpness,
                        value: 0.5
                    )
                ],
                relativeTime: 0.0,
                duration: 0.3
            )

            let secondPulse = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(
                        parameterID: .hapticIntensity,
                        value: 1.0
                    ),
                    CHHapticEventParameter(
                        parameterID: .hapticSharpness,
                        value: 0.6
                    )
                ],
                relativeTime: 0.4,
                duration: 0.6
            )

            let pattern = try CHHapticPattern(
                events: [firstPulse, secondPulse],
                parameters: []
            )

            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)

            // Keep the engine alive for the full pattern.
            try? await Task.sleep(nanoseconds: 1_100_000_000)

            try? await engine.stop()
        } catch {
            print("Haptic pattern failed: \(error)")
        }
    }
}

// MARK: - App Shell

struct LevelUpRootView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = true
    @AppStorage("level_up_pending_future_letter_open") private var shouldOpenFutureLetter = false
    @State private var showLaunchVideo = true
    @State private var isShowingFutureLetterReadOnly = false

    private var launchVideoURL: URL? {
        bundledVideoURL(named: "launch_screen")
    }

    var body: some View {
        ZStack {
            Color(hex: 0x807974)
                .ignoresSafeArea()

            LevelUpAppBackground()
                .ignoresSafeArea()

            if state.user.onboardingCompleted && state.authSession?.isSignedIn == true {
                MainShellView()
                    .id(darkTextMode)
            } else {
                LevelUpOnboardingView()
            }

            if showLaunchVideo, shouldShowLaunchVideo, let launchVideoURL {
                LevelUpStartupVideoView(
                    url: launchVideoURL,
                    hapticDelay: 0,
                    showsSkipHint: false
                ) {
                    withAnimation(.easeOut(duration: 0.18)) {
                        showLaunchVideo = false
                    }
                }
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .simultaneousGesture(TapGesture().onEnded {
            LevelUpHaptics.tapIfEnabled()
        })
        .onAppear {
            handleFutureLetterRouteRequest()
        }
        .onChange(of: shouldOpenFutureLetter) { _, newValue in
            if newValue {
                handleFutureLetterRouteRequest()
            }
        }
        .onChange(of: showLaunchVideo) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onChange(of: state.user.onboardingCompleted) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onChange(of: state.authSession?.userId) { _, _ in
            handleFutureLetterRouteRequest()
        }
        .onReceive(NotificationCenter.default.publisher(for: .levelUpFutureLetterRequested)) { _ in
            shouldOpenFutureLetter = true
            handleFutureLetterRouteRequest()
        }
        .fullScreenCover(isPresented: $isShowingFutureLetterReadOnly) {
            FutureLetterReadOnlyScreen(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
        }
    }

    private var shouldShowLaunchVideo: Bool {
        state.user.onboardingCompleted && state.authSession?.isSignedIn == true
    }

    private func handleFutureLetterRouteRequest() {
        guard shouldOpenFutureLetter else { return }
        if showLaunchVideo {
            showLaunchVideo = false
        }
        guard state.user.onboardingCompleted,
              state.authSession?.isSignedIn == true,
              showLaunchVideo == false else { return }
        guard isShowingFutureLetterReadOnly == false else { return }
        shouldOpenFutureLetter = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            guard state.user.onboardingCompleted,
                  state.authSession?.isSignedIn == true,
                  isShowingFutureLetterReadOnly == false else { return }
            isShowingFutureLetterReadOnly = true
        }
    }
}

struct MainShellView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.scenePhase) private var scenePhase
    @State private var isShowingLucyMessage = false
    @State private var lucyMessage = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""
    @State private var tabResetToken = UUID()
    @State private var didEnterBackground = false
    @AppStorage("level_up_show_first_goal_lucy_message") private var shouldShowFirstGoalLucyMessage = false
    @AppStorage("level_up_first_goal_guidance_step") private var firstGoalGuidanceStep = 0
    @AppStorage("level_up_lucy_message_unread") private var hasUnreadLucyMessage = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color(hex: 0x807974)
                .ignoresSafeArea()

            LevelUpAppBackground()
                .ignoresSafeArea()

            tabs

            firstGoalGuidanceOverlay

            if isShowingLucyMessage {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.9)) {
                            isShowingLucyMessage = false
                        }
                    }

                LucyCoachMessage(message: lucyMessage)
                    .padding(.trailing, 18)
                    .padding(.top, 106)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(2)
            }
        }
        .background(LevelUpAppBackground().ignoresSafeArea())
        .onAppear {
            if shouldShowFirstGoalLucyMessage {
                shouldShowFirstGoalLucyMessage = false
                firstGoalGuidanceStep = max(firstGoalGuidanceStep, 1)
                lucyMessage = "\"Welcome to LevelUp. Your vision is saved. Now create your first goal, and I will help you turn it into daily steps.\""
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    openLucyMessage()
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .levelUpLucyMessageRequested)) { _ in
            openLucyMessage()
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                didEnterBackground = true
                state.saveCurrentAccountSnapshot()
            case .active:
                if didEnterBackground {
                    didEnterBackground = false
                    state.selectedTab = .home
                }
            case .inactive:
                state.saveCurrentAccountSnapshot()
            @unknown default:
                break
            }
        }
    }

    @ViewBuilder private var firstGoalGuidanceOverlay: some View {
        if firstGoalGuidanceStep == 1 && state.selectedTab != .goals {
            VStack {
                Spacer()

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        state.selectedTab = .goals
                        firstGoalGuidanceStep = 2
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 16, weight: .bold))
                        Text("Open Goals")
                            .font(LevelUpFont.captionEmphasized())
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.white, in: Capsule(style: .continuous))
                    .shadow(color: .white.opacity(0.42), radius: 18, y: 0)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 104)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(true)
            .zIndex(1)
        }
    }

    private var tabs: some View {
        TabView(selection: $state.selectedTab) {
            Tab(MainTab.home.rawValue, systemImage: iconName(for: .home), value: MainTab.home) {
                HomePlaceholderView()
                    .id(tabResetToken)
            }

            Tab(MainTab.goals.rawValue, systemImage: iconName(for: .goals), value: MainTab.goals) {
                GoalsPlaceholderView()
                    .id(tabResetToken)
            }

            Tab(MainTab.futureMe.rawValue, systemImage: iconName(for: .futureMe), value: MainTab.futureMe) {
                FutureMePlaceholderView()
                    .id(tabResetToken)
            }

            Tab(MainTab.motivate.rawValue, systemImage: iconName(for: .motivate), value: MainTab.motivate) {
                MotivatePlaceholderView()
                    .id(tabResetToken)
            }
        }
        .tint(LevelUpColor.ink)
        .toolbar(.visible, for: .tabBar)
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .background(LevelUpAppBackground().ignoresSafeArea(edges: .bottom))
        .padding(.bottom, 18)
        .onChange(of: state.selectedTab) { _ in
            tabResetToken = UUID()
        }
    }

    private func openLucyMessage() {
        if lucyMessage.isEmpty {
            lucyMessage = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""
        }
        hasUnreadLucyMessage = false
        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            isShowingLucyMessage = true
        }
    }

    private func iconName(for tab: MainTab) -> String {
        switch tab {
        case .home: return "house"
        case .goals: return "scope"
        case .futureMe: return "sparkles"
        case .motivate: return "safari"
        case .lucy: return "person.crop.circle"
        }
    }
}

private struct LevelUpBottomTabBar: View {
    @Binding var selectedTab: MainTab

    private let tabs: [(tab: MainTab, icon: String, title: String)] = [
        (.home, "house", "Home"),
        (.goals, "scope", "Goals"),
        (.futureMe, "sparkles", "Future Me"),
        (.motivate, "safari", "Motivate")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.tab) { item in
                Button {
                    selectedTab = item.tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.icon)
                            .font(.system(size: 23, weight: .regular))
                        Text(item.title)
                            .font(LevelUpFont.captionEmphasized())
                    }
                    .foregroundStyle(selectedTab == item.tab ? .white : LevelUpColor.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 62)
                    .background(
                        Group {
                            if selectedTab == item.tab {
                                Capsule(style: .continuous)
                                    .fill(.white.opacity(0.22))
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
        .background(.white.opacity(0.18), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.72), lineWidth: 1))
        .shadow(color: .black.opacity(0.14), radius: 22, x: 0, y: 10)
    }
}

private struct LucyFloatingButton: View {
    @AppStorage("level_up_lucy_message_unread") private var hasUnreadMessage = true
    var size: CGFloat = 54
    let action: () -> Void

    var body: some View {
        Button {
            hasUnreadMessage = false
            action()
        } label: {
            ZStack(alignment: .topTrailing) {
                BundledImage(name: "lucy_portrait", contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.70), lineWidth: 1))
                    .shadow(color: .black.opacity(0.16), radius: 16, y: 8)

                if hasUnreadMessage {
                    Circle()
                        .fill(LevelUpColor.clay)
                        .frame(width: size * 0.26, height: size * 0.26)
                        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Message from Lucy")
    }
}

private struct LucyCoachMessage: View {
    var message = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lucy, your coach")
                .font(LevelUpFont.heading5Emphasized())
                .foregroundStyle(LevelUpColor.ink)

            Text(message)
                .font(LevelUpFont.body1())
                .lineSpacing(5)
                .foregroundStyle(LevelUpColor.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("Just now")
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.muted)
                .padding(.top, 6)
            }
        .padding(20)
        .frame(width: min(UIScreen.main.bounds.width - 32, 372), alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .background(.white.opacity(0.56), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.76), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.10), radius: 22, y: 12)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct DashedVerticalLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return path
    }
}

struct OnboardingPlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    private let totalPages = 6
    private let lifeAreas = ["Health", "Finance", "Relationships", "Personal", "Career"]

    @AppStorage("level_up_onboarding_page") private var page = 0
    @State private var name = ""
    @State private var areaVisions = [
        "Health": "Run a half marathon",
        "Finance": "Build financial freedom",
        "Relationships": "Build deeper relationships",
        "Personal": "Become disciplined and calm",
        "Career": "Build my own mobile app"
    ]
    @State private var validationMessage = ""
    @State private var accountMessage = ""
    @State private var isSubmitting = false
    @FocusState private var focusedField: String?

    private var onboardingIntroVideoURL: URL? {
        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                onboardingProgress

                TabView(selection: $page) {
                    welcomeStep.tag(0)
                    nameStep.tag(1)
                    accountStep.tag(2)
                    lifeAreaStep.tag(3)
                    visionGoalTaskStep.tag(4)
                    readyStep.tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeOut(duration: 0.25), value: page)

                Button(action: next) {
                    HStack(spacing: 8) {
                        Image(systemName: page >= totalPages - 1 ? "checkmark.circle" : "arrow.right.circle")
                        Text(isSubmitting ? "Preparing..." : page >= totalPages - 1 ? "Create first goals" : "Continue")
                    }
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(LevelUpColor.clay, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .disabled(isSubmitting)
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .padding(.top, 8)
        }
        .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
    }

    private var onboardingProgress: some View {
        HStack(spacing: 12) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.48))
                    Capsule()
                        .fill(.white.opacity(0.92))
                        .frame(width: geometry.size.width * CGFloat(page + 1) / CGFloat(totalPages))
                }
            }
            .frame(height: 7)

            Text("\(page + 1)/\(totalPages)")
                .font(LevelUpFont.caption())
                .foregroundStyle(LevelUpColor.muted)

            Button(action: skipOnboarding) {
                Text("Skip")
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.28), in: Capsule(style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
        .padding(.bottom, 8)
    }

    private var welcomeStep: some View {
        OnboardingStepShell(
            eyebrow: "LEVEL UP",
            title: "Become the person you want to be.",
            subtitle: "Tiny actions. Visible progress. A future self you can actually move toward."
        ) {
            VStack(spacing: 18) {
                BundledImage(name: "onboarding_1", contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 290)
                    .saturation(0)
                    .contrast(1.06)

                ZStack(alignment: .bottomTrailing) {
                    GlassPanel {
                        Text("Hi, I'm Lucy. I'll help you turn your vision into daily action.")
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(LevelUpColor.glassText)
                            .padding(.trailing, 46)
                    }

                    BundledImage(name: "lucy_portrait", contentMode: .fill)
                        .frame(width: 58, height: 58)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white.opacity(0.84), lineWidth: 2))
                        .offset(x: -14, y: 24)
                }
                .padding(.bottom, 8)
            }
        }
    }

    private var nameStep: some View {
        OnboardingStepShell(
            eyebrow: "PERSONALIZE",
            title: "What should we call you?",
            subtitle: "Lucy will personalize your journey and make the app feel like it was built for you."
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 10) {
                    onboardingTextField("Your name", text: $name, placeholder: "Emma", fieldId: "name")
                    if validationMessage.isEmpty == false {
                        Text(validationMessage)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
            }
        }
    }

    private var accountStep: some View {
        OnboardingStepShell(
            eyebrow: "ACCOUNT",
            title: "Save your progress when you are ready.",
            subtitle: "Sign in with Google or Apple so your goals stay connected to your account."
        ) {
            VStack(spacing: 12) {
                LevelUpFrostedGlassCard(
                    cornerRadius: 26,
                    contentPadding: 18,
                    glassOverlayOpacity: 0.10
                ) {
                    HStack(spacing: 14) {
                        Image(systemName: state.authSession?.isSignedIn == true ? "checkmark.seal.fill" : "person.crop.circle")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.18), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(state.authSession?.isSignedIn == true ? "Signed in" : "Account required")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text((state.authSession?.displayName.isEmpty == false) ? levelUpFirstName(state.authSession?.displayName ?? "", fallback: state.authSession?.displayName ?? "") : "Choose Google or Apple to continue.")
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                    }
                }

                if state.authSession?.isSignedIn != true {
                    Button(action: signInWithGoogle) {
                        onboardingActionLabel(icon: "person.crop.circle.badge.checkmark", text: "Continue with Google", strong: true)
                    }
                    .buttonStyle(.plain)
                }

                if state.authSession?.isSignedIn != true {
                    Button(action: signInWithApple) {
                        onboardingActionLabel(icon: "apple.logo", text: "Continue with Apple", strong: true)
                    }
                    .buttonStyle(.plain)
                }

                Button(action: next) {
                    onboardingActionLabel(icon: "arrow.right.circle", text: "Continue", strong: false)
                }
                .buttonStyle(.plain)

                if accountMessage.isEmpty == false {
                    Text(accountMessage)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.muted)
                }
            }
        }
    }

    private var lifeAreaStep: some View {
        OnboardingStepShell(
            eyebrow: "FUTURE IDENTITY",
            title: "Who do you want to become?",
            subtitle: "Write a simple vision for each life area. You can edit these later in Future Me."
        ) {
            GlassPanel {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(lifeAreas, id: \.self) { area in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(area)
                                .font(.system(size: 16, weight: .heavy, design: .default))
                                .foregroundStyle(LevelUpColor.ink)

                            TextField(defaultVision(for: area), text: binding(for: area))
                                .font(LevelUpFont.bodyStrong())
                                .lineLimit(1)
                                .textInputAutocapitalization(.sentences)
                                .focused($focusedField, equals: area)
                                .onTapGesture {
                                    if areaVisions[area] == defaultVision(for: area) {
                                        areaVisions[area] = ""
                                    }
                                }
                                .padding(.horizontal, 13)
                                .padding(.vertical, 12)
                                .background(.white.opacity(0.48), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }

                    if validationMessage.isEmpty == false {
                        Text(validationMessage)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
            }
        }
    }

    private var visionGoalTaskStep: some View {
        OnboardingStepShell(
            eyebrow: "HOW LEVEL UP WORKS",
            title: "Your future becomes real through steps.",
            subtitle: "Before we build your journey, here is the simple relationship between vision, goals and daily tasks."
        ) {
            GlassPanel {
                BundledImage(name: "vision_goals_tasks_nested", contentMode: .fit)
                    .saturation(0)
                    .contrast(1.06)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }

    private var readyStep: some View {
        OnboardingStepShell(
            eyebrow: "READY",
            title: "Welcome, \(cleanName.isEmpty ? "there" : cleanName).",
            subtitle: "Your journey begins with one visible step today."
        ) {
            GlassPanel {
                VStack(spacing: 10) {
                    checklistItem("Vision created", done: true)
                    checklistItem("Goals created", done: false)
                    checklistItem("First task ready", done: false)
                }
            }
        }
    }

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func next() {
        dismissKeyboard()
        validationMessage = ""

        if page == 1 && cleanName.isEmpty {
            validationMessage = "Add your name first."
            return
        }

        if page == 2 && state.authSession?.isSignedIn != true {
            validationMessage = "Choose Google or Apple to continue."
            return
        }

        if page == 3 && cleanedAreaVisions.values.allSatisfy(\.isEmpty) {
            validationMessage = "Add at least one life area vision."
            return
        }

        if page >= totalPages - 1 {
            completeOnboarding()
            return
        }

        page += 1
    }

    private func skipOnboarding() {
        dismissKeyboard()
        completeOnboarding()
    }

    private func completeOnboarding() {
        guard isSubmitting == false else { return }
        guard state.authSession?.isSignedIn == true else {
            validationMessage = "Choose Google or Apple to continue."
            return
        }
        isSubmitting = true

        Task {
            var updated = state.user
            updated.name = cleanName.isEmpty ? "Emma" : cleanName
            updated.areaVisions = cleanedAreaVisions
            updated.vision = ""
            updated.onboardingCompleted = true
            state.saveUser(updated)

            await state.addGoal(firstGoal(), generateTasks: false)
            state.selectedTab = .goals
            isSubmitting = false
        }
    }

    private var cleanedAreaVisions: [String: String] {
        Dictionary(uniqueKeysWithValues: lifeAreas.map { area in
            (area, (areaVisions[area] ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
        })
    }

    private func firstGoal() -> Goal {
        let deadline = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        let healthVision = cleanedAreaVisions["Health"]?.isEmpty == false
            ? cleanedAreaVisions["Health"]!
            : defaultVision(for: "Health")

        return Goal(
            id: "goal_\(Int(Date().timeIntervalSince1970 * 1000))",
            category: "Health",
            title: "Run 5 km without stopping",
            detail: "Build the first running milestone",
            progress: 0.05,
            vision: healthVision,
            timeline: deadline.formatted(date: .abbreviated, time: .omitted),
            completed: false,
            milestones: [
                Milestone(
                    id: "milestone_first_run",
                    title: "Run 1 km",
                    subtitle: "Build an easy running rhythm",
                    completed: false,
                    dueDate: deadline,
                    repeatsDaily: false,
                    repeatWeekdays: [2, 4, 6]
                )
            ],
            startedAt: Date(),
            completedAt: nil,
            paused: false
        )
    }

    private func signInWithGoogle() {
        Task {
            do {
                try await state.signInWithGoogle()
                accountMessage = "Google account connected."
                next()
            } catch {
                accountMessage = "Google sign in is not available right now. Please try again."
            }
        }
    }

    private func signInWithApple() {
        Task {
            do {
                try await state.signInWithApple()
                accountMessage = "Apple account connected."
                next()
            } catch {
                accountMessage = "Apple sign in is not available right now. Please try again."
            }
        }
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        default: return "Run a half marathon"
        }
    }

    private func binding(for area: String) -> Binding<String> {
        Binding(
            get: { areaVisions[area] ?? "" },
            set: { areaVisions[area] = $0 }
        )
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func onboardingTextField(_ label: String, text: Binding<String>, placeholder: String, fieldId: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label)
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.muted)
            TextField(placeholder, text: text)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: fieldId)
                .padding(14)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func onboardingActionLabel(icon: String, text: String, strong: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
            Text(text)
        }
        .font(LevelUpFont.body1Emphasized())
        .foregroundStyle(strong ? .white : LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(strong ? LevelUpColor.clay : .white.opacity(0.34), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func checklistItem(_ text: String, done: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(done ? LevelUpColor.sage : LevelUpColor.muted)
            Text(text)
                .font(LevelUpFont.bodyStrong())
                .foregroundStyle(LevelUpColor.ink)
            Spacer()
        }
    }
}

private struct OnboardingStepShell<Content: View>: View {
    let eyebrow: String
    let title: String
    let subtitle: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(eyebrow)
                    .font(LevelUpFont.eyebrow())
                    .tracking(2)
                    .foregroundStyle(LevelUpColor.muted)
                    .padding(.top, 22)

                Text(title)
                    .font(LevelUpFont.heading2())
                    .tracking(-1.2)
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.top, 14)

                if let subtitle {
                    Text(subtitle)
                        .font(LevelUpFont.body())
                        .foregroundStyle(LevelUpColor.muted)
                        .padding(.top, 12)
                }

                content
                    .padding(.top, 28)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

// MARK: - Onboarding

private struct LevelUpOnboardingView: View {
    @EnvironmentObject private var state: LevelUpAppState

    // ONBOARDING MAP
    // - Change `totalPages` whenever you add/remove an onboarding screen.
    // - Change screen order in `currentOnboardingStep` below.
    // - Change each screen's copy/images inside its `...Step` view.
    // - Change shared layout, spacing, button style, and progress dots in
    //   `onboardingCard`, `cardHeader`, and `onboardingBottomButton`.
    private let totalPages = 7

    // Default life areas offered during onboarding. Add/remove/reorder these
    // when you want to change the default selectable areas.
    private let coreLifeAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]

    @AppStorage("level_up_onboarding_intro_video_seen") private var hasSeenIntroVideo = false
    @State private var showIntroVideo = true
    @State private var page = 0
    @State private var name = ""
    @State private var selectedAreas: Set<String> = ["Health", "Finance", "Personal", "Career", "Relationships"]
    @State private var customAreas: [String] = []
    @State private var newAreaName = ""
    @State private var selectedCustomAreaIcon = "sparkles"
    @State private var isChoosingCustomAreaIcon = false
    @State private var customAreaIcons: [String: String] = [:]
    @State private var areaVisions: [String: String] = [:]
    @State private var becomingVision = ""
    @State private var validationMessage = ""
    @State private var accountMessage = ""
    @State private var didChooseAccount = false
    @State private var isSubmitting = false
    @State private var isRequestingNotifications = false
    @FocusState private var focusedField: String?

    private var onboardingIntroVideoURL: URL? {
        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if showIntroVideo,
               hasSeenIntroVideo == false,
               let videoURL = onboardingIntroVideoURL {
                LevelUpStartupVideoView(
                    url: videoURL,
                    hapticDelay: 6.1,
                    showsSkipHint: true
                ) {
                    hasSeenIntroVideo = true
                    withAnimation(.easeOut(duration: 0.22)) {
                        showIntroVideo = false
                    }
                }
                .transition(.opacity)
            } else {
                currentOnboardingStep
                    .transition(.opacity)
                    .animation(.easeOut(duration: 0.18), value: page)
                    .ignoresSafeArea()
                    .ignoresSafeArea(.keyboard, edges: .bottom)
            }
        }
        .onAppear {
            page = min(max(page, 0), totalPages - 1)
            if state.authSession?.isSignedIn == true {
                didChooseAccount = true
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                keyboardDoneButton { dismissKeyboard() }
            }
        }
        .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
    }

    @ViewBuilder
    private var currentOnboardingStep: some View {
        // SCREEN ORDER
        // The `page` number decides which onboarding screen is shown.
        // To reorder onboarding, swap the step views below and keep each
        // step's `activeIndex` matching the page number used here.
        switch page {
        case 0:
            accountStep
        case 1:
            bigVisionsStep
        case 2:
            aiPlanStep
        case 3:
            focusAreasStep
        case 4:
            areaVisionStep
        case 5:
            meetLucyStep
        default:
            notificationsStep
        }
    }

    // SCREEN CONTENT
    // Each `...Step` below is one onboarding screen. Edit the title/subtitle in
    // `cardHeader`, replace images via `BundledImage(name:)`, and adjust only
    // local spacing here when a single screen needs different composition.
    private var bigVisionsStep: some View {
        onboardingCard(activeIndex: 1, background: {
            // Asset name for this screen's full-screen background image.
            BundledImage(name: "02", contentMode: .fill)
                .saturation(0)
                .contrast(1.06)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .clipped()
        }) {
            cardHeader(
                title: Text("Big visions to\n") + Text("small steps.").italic(),
                subtitle: "Turn any vision into actionable daily tasks."
            )

            Spacer()
            onboardingBottomButton(title: "Continue", activeIndex: 1)
        }
    }

    private var aiPlanStep: some View {
        onboardingCard(activeIndex: 2) {
            cardHeader(
                // Main headline for this screen. Use `Text("...") + Text("...").italic()`
                // when only part of the headline should be italic.
                title: Text("Turn vision into\n") + Text("a plan.").italic(),
                subtitle: "Tell us what you want to achieve, then shape it into goals and daily tasks."
            )

            onboardingPlanFlowDiagram
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 50)

            Spacer()
            onboardingBottomButton(title: "Continue", activeIndex: 2)
        }
    }

    private var focusAreasStep: some View {
        onboardingCard(activeIndex: 3) {
            cardHeader(
                title: Text("What you want\nto focus on?"),
                subtitle: "Choose up to 5 areas of life you want to grow."
            )

            ZStack(alignment: .topLeading) {
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                        ForEach(allAreas, id: \.self) { area in
                            focusAreaTile(area)
                        }
                        customAreaTile
                    }
                    .padding(.top, 18)

                    VStack(alignment: .leading, spacing: 10) {
                        validationText

                        Text("You can always adjust these later.")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.62))
                    }
                    .padding(.top, 16)
                }
                .scrollDismissesKeyboard(.interactively)

                if isChoosingCustomAreaIcon {
                    customAreaIconPickerPanel
                        .padding(.top, 18)
                        .zIndex(30)
                        .transition(.scale(scale: 0.98, anchor: .topLeading).combined(with: .opacity))
                }
            }
            .frame(maxHeight: 440)

            Spacer(minLength: 12)
            onboardingBottomButton(title: "Continue", activeIndex: 3)
        }
    }

    private var areaVisionStep: some View {
        onboardingCard(activeIndex: 4) {
            cardHeader(
                title: Text("Shape your\nvision."),
                subtitle: "Write who you are becoming and one vision for each area you chose."
            )

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("FUTURE IDENTITY")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(3)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.64))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Who am I becoming?")
                                .font(.system(size: 15, weight: .semibold))
                                .tracking(2)
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))

                            onboardingVisionTextField(
                                text: $becomingVision,
                                placeholder: "I am a happy person surrounded by meaningful relationships",
                                fieldId: "becomingVision"
                            )
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("LIFE AREA VISIONS")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(3)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.64))
                            .padding(.top, 2)

                        ForEach(selectedOnboardingAreas, id: \.self) { area in
                            VStack(alignment: .leading, spacing: 7) {
                                Text(storedAreaName(for: area))
                                    .font(.system(size: 15, weight: .semibold))
                                    .tracking(1.8)
                                    .foregroundStyle(LevelUpColor.ink.opacity(0.70))

                                onboardingVisionTextField(
                                    text: binding(for: area),
                                    placeholder: defaultVision(for: area),
                                    fieldId: area
                                )
                            }
                        }
                    }

                    validationText
                }
                .padding(.vertical, 2)
            }
            .scrollDismissesKeyboard(.interactively)
            .padding(.top, 26)

            Spacer(minLength: 12)
            onboardingBottomButton(title: "Continue", activeIndex: 4)
        }
    }

    private var meetLucyStep: some View {
        onboardingCard(activeIndex: 5) {
            cardHeader(
                title: Text("Meet\n") + Text("Lucy.").italic(),
                subtitle: "Your AI coach who keeps you motivated and focused on to your areas."
            )

            BundledImage(name: "lucy_onboarding", contentMode: .fit)
                .saturation(0)
                .contrast(1.06)
                .frame(maxWidth: .infinity)
                .frame(height: 214)
                .padding(.top, 30)

            Spacer()
            onboardingBottomButton(title: "Continue", activeIndex: 5)
        }
    }

    private var accountStep: some View {
        onboardingCard(activeIndex: 0) {
            cardHeader(
                // Create-account screen copy.
                title: Text("Create your account."),
                subtitle: "Continue with Google or Apple to save your progress."
            )

            VStack(spacing: 10) {
                VStack(spacing: 10) {
                    if state.authSession?.isSignedIn == true {
                        accountStatusPill(
                            icon: state.authSession?.provider == .apple ? "apple.logo" : "checkmark.seal.fill",
                            title: connectedAccountTitle
                        )
                    } else {
                        Button(action: signInWithGoogle) {
                            googleAccountStatusPill(title: "Continue with Google")
                        }
                        .buttonStyle(.plain)

                        Button(action: signInWithApple) {
                            accountStatusPill(icon: "apple.logo", title: "Continue with Apple")
                        }
                        .buttonStyle(.plain)

                    }
                }

                if accountMessage.isEmpty == false {
                    Text(accountMessage)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.68))
                }

                validationText
            }
            .padding(.top, 28)

            Spacer(minLength: 10)
            onboardingBottomButton(title: "Continue", activeIndex: 0)
        }
    }

    private var notificationsStep: some View {
        onboardingCard(activeIndex: 6) {
            cardHeader(
                title: Text("Don't break\n") + Text("the chain.").italic(),
                subtitle: "Daily reminders help you stay consistent."
            )

            VStack(spacing: 18) {
                BundledImage(name: "bell", contentMode: .fit)
                    .frame(width: 190, height: 190)
                    .shadow(color: .black.opacity(0.10), radius: 18, y: 12)
                    .offset(x: 10, y: 16)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 70)
            }

            Spacer()
            onboardingBottomButton(title: primaryButtonTitle, activeIndex: 6)
        }
    }

    private var primaryButtonTitle: String {
        if isSubmitting { return "Preparing..." }
        if isRequestingNotifications { return "Opening reminders..." }
        if page >= totalPages - 1 { return "Enable reminders" }
        return "Continue"
    }

    private var allAreas: [String] {
        coreLifeAreas + customAreas
    }

    private var selectedOnboardingAreas: [String] {
        allAreas.filter { selectedAreas.contains($0) }
    }

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedBecomingVision: String {
        becomingVision.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var connectedAccountTitle: String {
        switch state.authSession?.provider {
        case .apple:
            return "Apple connected"
        case .google:
            return "Google connected"
        default:
            return "Account connected"
        }
    }

    private func prefillNameFromAccountIfNeeded() {
        guard cleanName.isEmpty else { return }
        let storedName = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let accountName = state.authSession?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if storedName.isEmpty == false {
            name = storedName
        } else if accountName.isEmpty == false {
            name = accountName
        }
    }

    private var cleanedAreaVisions: [String: String] {
        Dictionary(uniqueKeysWithValues: selectedOnboardingAreas.map { area in
            (storedAreaName(for: area), (areaVisions[area] ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
        })
    }

    @ViewBuilder private var validationText: some View {
        if validationMessage.isEmpty == false {
            Text(validationMessage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(LevelUpColor.destructive)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func next() {
        dismissKeyboard()
        validationMessage = ""

        if page == 0 {
            if state.authSession?.isSignedIn != true {
                validationMessage = "Choose Google or Apple to continue."
                return
            }
        }

        if page == 3 {
            commitCustomAreaIfNeeded(selectIfPossible: true)
            if selectedAreas.isEmpty {
                validationMessage = "Choose at least one life area."
                return
            }
        }

        if page >= totalPages - 1 {
            requestNotificationsAndContinue()
            return
        }

        withAnimation(.easeOut(duration: 0.22)) {
            page = min(page + 1, totalPages - 1)
        }
    }

    private func skipCurrentPage() {
        dismissKeyboard()
        validationMessage = ""

        if page >= totalPages - 1 {
            completeOnboarding()
        } else {
            withAnimation(.easeOut(duration: 0.22)) {
                page += 1
            }
        }
    }

    private func completeOnboarding() {
        guard isSubmitting == false else { return }
        guard state.authSession?.isSignedIn == true else {
            validationMessage = "Choose Google or Apple to continue."
            return
        }
        isSubmitting = true

        Task {
            var updated = state.user
            updated.areaVisions = cleanedAreaVisions
            updated.areaIcons = Dictionary(uniqueKeysWithValues: selectedOnboardingAreas.map { area in
                let storedName = storedAreaName(for: area)
                return (storedName, defaultLifeAreaIcon(area, customIcons: customAreaIcons))
            })
            updated.vision = cleanedBecomingVision
            updated.onboardingCompleted = true
            state.saveUser(updated)

            UserDefaults.standard.set(true, forKey: "level_up_show_first_goal_lucy_message")
            await MainActor.run {
                UserDefaults.standard.set(0, forKey: "level_up_onboarding_page")
                state.selectedTab = .home
                isSubmitting = false
            }
        }
    }

    private func signInWithGoogle() {
        Task {
            do {
                try await state.signInWithGoogle()
                await MainActor.run {
                    didChooseAccount = true
                    accountMessage = "Google account connected."
                }
            } catch {
                await MainActor.run {
                    accountMessage = "Google sign in is not available right now. Please try again."
                }
            }
        }
    }

    private func signInWithApple() {
        Task {
            do {
                try await state.signInWithApple()
                await MainActor.run {
                    didChooseAccount = true
                    accountMessage = "Apple account connected."
                }
            } catch {
                await MainActor.run {
                    accountMessage = "Apple sign in is not available right now. Please try again."
                }
            }
        }
    }

    private func requestNotificationsAndContinue() {
        guard isRequestingNotifications == false else { return }
        isRequestingNotifications = true
        Task {
            _ = await LucyNotificationService.shared.requestPermission()
            var settings = state.reminderSettings
            settings.lucyMessagesEnabled = true
            settings.morningEnabled = true
            settings.eveningEnabled = true
            await state.saveReminderSettings(settings)
            await MainActor.run {
                isRequestingNotifications = false
                completeOnboarding()
            }
        }
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Fitness": return "Feel strong and energized"
        case "Mindset": return "Build confidence and calm"
        case "Adventure": return "Explore more of the world"
        case "Personal growth": return "Become disciplined and calm"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        case "Health": return "Run a half marathon"
        default: return "Define who I want to become"
        }
    }

    private func binding(for area: String) -> Binding<String> {
        Binding(
            get: { areaVisions[area] ?? "" },
            set: { areaVisions[area] = $0 }
        )
    }

    private func toggleArea(_ area: String) {
        if selectedAreas.contains(area) {
            selectedAreas.remove(area)
        } else {
            guard selectedAreas.count < 5 else {
                validationMessage = "Choose up to 5 areas."
                return
            }
            selectedAreas.insert(area)
        }
    }

    private func addCustomArea() {
        commitCustomAreaIfNeeded(selectIfPossible: true)
    }

    private func commitCustomAreaIfNeeded(selectIfPossible: Bool) {
        let area = newAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard area.isEmpty == false else { return }
        guard allAreas.contains(where: { $0.caseInsensitiveCompare(area) == .orderedSame }) == false else {
            newAreaName = ""
            selectedCustomAreaIcon = "sparkles"
            isChoosingCustomAreaIcon = false
            return
        }
        customAreas.append(area)
        customAreaIcons[area] = selectedCustomAreaIcon
        if selectIfPossible && selectedAreas.count < 5 {
            selectedAreas.insert(area)
        } else if selectIfPossible {
            validationMessage = "Unselect one area to add \(area)."
        }
        newAreaName = ""
        selectedCustomAreaIcon = "sparkles"
        isChoosingCustomAreaIcon = false
        dismissKeyboard()
    }

    private func storedAreaName(for area: String) -> String {
        area == "Personal growth" ? "Personal" : area
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func onboardingCard<Background: View, Content: View>(
        activeIndex: Int,
        @ViewBuilder background: @escaping () -> Background,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        // SHARED ONBOARDING LAYOUT
        // This wraps every onboarding screen. Change global onboarding
        // background treatment, top/bottom padding, and the Skip button here.
        GeometryReader { proxy in
            ZStack {
                LevelUpAppBackground()
                    .ignoresSafeArea()
                background()
                LinearGradient(
                    // Shared overlay tint for onboarding screens.
                    colors: [
                        .white.opacity(0.20),
                        .white.opacity(0.04),
                        .black.opacity(0.04)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 0) {
                    content()
                }
                // Shared content margins for every onboarding screen.
                .padding(.horizontal, 34)
                .padding(.top, 98)
                .padding(.bottom, 36)

                VStack {
                    HStack {
                        Spacer()
                        if activeIndex != 0 {
                            Button(action: skipCurrentPage) {
                                Text("Skip")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(.white.opacity(0.26), in: Capsule(style: .continuous))
                                    .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.46), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 58)
                    .padding(.horizontal, 28)

                    Spacer()
                }
            }
            .frame(width: proxy.size.width, height: max(proxy.size.height, UIScreen.main.bounds.height))
            .clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
        }
        .ignoresSafeArea()
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func onboardingCard<Content: View>(
        activeIndex: Int,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        onboardingCard(activeIndex: activeIndex, background: {
            EmptyView()
        }, content: content)
    }

    private func cardHeader(title: Text, subtitle: String) -> some View {
        // SHARED ONBOARDING HEADER
        // Change headline font, subtitle font, divider, and header spacing here.
        VStack(alignment: .leading, spacing: 24) {
            title
                .font(.system(size: 36, weight: .medium, design: .serif))
                .foregroundStyle(LevelUpColor.ink)
                .lineSpacing(-2)

            Rectangle()
                .fill(LevelUpColor.ink.opacity(0.22))
                .frame(width: 34, height: 2)

            Text(subtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                .lineSpacing(3)
                .frame(maxWidth: 230, alignment: .leading)
        }
    }

    private func onboardingBottomButton(title: String, activeIndex: Int) -> some View {
        // SHARED ONBOARDING CTA + PROGRESS DOTS
        // Change the bottom Continue button and page dots here. The visible dot
        // is controlled by `activeIndex`; total dot count comes from `totalPages`.
        VStack(spacing: 18) {
            Button(action: next) {
                HStack(spacing: 12) {
                    Spacer()
                    Text(title)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)
                .padding(.horizontal, 20)
                .frame(height: 58)
                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                .background(.white.opacity(0.30), in: Capsule(style: .continuous))
                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
            }
            .disabled(isSubmitting || isRequestingNotifications)
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                ForEach(0..<totalPages, id: \.self) { index in
                    Circle()
                        .fill(index == activeIndex ? .white.opacity(0.96) : .white.opacity(0.36))
                        .frame(width: index == activeIndex ? 10 : 8, height: index == activeIndex ? 10 : 8)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

private var onboardingPlanConnector: some View {
    VStack(spacing: 2) {
        DashedVerticalLine()
            .stroke(LevelUpColor.ink.opacity(0.30), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [4, 7]))
            .frame(width: 1.4, height: 17)
        Image(systemName: "arrow.down")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(LevelUpColor.ink.opacity(0.40))
    }
    .frame(height: 30)
    .padding(.vertical, 1)
}

private var onboardingPlanFlowDiagram: some View {
    VStack(alignment: .center, spacing: 12) {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                onboardingPlanIcon("eye")
                onboardingPlanConnector
                onboardingPlanIcon("scope")
                onboardingPlanConnector
                onboardingPlanIcon("checkmark.circle")
            }

            VStack(spacing: 9) {
                onboardingPlanDescription(
                    title: "VISION",
                    body: "The big picture that gives your life direction."
                )
                onboardingPlanDescription(
                    title: "GOAL",
                    body: "A clear milestone that moves you closer."
                )
                onboardingPlanDescription(
                    title: "TASK",
                    body: "A small action you can actually do today."
                )
            }
        }
        .frame(width: 318, alignment: .center)

        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.84))
                .frame(width: 34)

            Text("Small tasks, done consistently,\nlead to big changes.")
                .font(.system(size: 15, weight: .semibold))
                .lineSpacing(4)
                .foregroundStyle(LevelUpColor.ink.opacity(0.84))
        }
        .padding(.horizontal, 18)
        .frame(width: 318, height: 70, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.50), lineWidth: 1)
        )
    }
    .padding(.vertical, 2)
    .frame(width: 318, alignment: .center)
}

    private func onboardingPlanIcon(_ icon: String) -> some View {
        Circle()
            .fill(LevelUpColor.cream.opacity(0.66))
            .frame(width: 58, height: 58)
            .overlay(
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.86))
            )
    }

    private func onboardingPlanDescription(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.88))

            Text(body)
                .font(.system(size: 14, weight: .semibold))
                .lineSpacing(4)
                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
        }
        .padding(.horizontal, 16)
        .frame(width: 236, height: 82, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(LevelUpColor.ink.opacity(0.10), lineWidth: 1)
        )
    }

    private func onboardingVisionTextField(text: Binding<String>, placeholder: String, fieldId: String) -> some View {
        TextField(
            "",
            text: text,
            prompt: Text(placeholder).foregroundStyle(LevelUpColor.ink.opacity(0.38))
        )
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(LevelUpColor.ink)
        .textInputAutocapitalization(.sentences)
        .focused($focusedField, equals: fieldId)
        .submitLabel(.done)
        .onSubmit { dismissKeyboard() }
        .padding(.horizontal, 14)
        .frame(height: 50)
        .background(.white.opacity(0.36), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.50), lineWidth: 0.9))
    }

    private func focusAreaTile(_ area: String) -> some View {
        let selected = selectedAreas.contains(area)
        return Button {
            toggleArea(area)
        } label: {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 12) {
                    Image(systemName: areaIcon(area))
                        .font(.system(size: 25, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                        .frame(height: 30)

                    Text(area)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 92)
                .padding(.horizontal, 6)
                .background(.white.opacity(selected ? 0.40 : 0.24), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(selected ? LevelUpColor.ink.opacity(0.28) : .white.opacity(0.46), lineWidth: selected ? 1.4 : 1)
                )

                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(LevelUpColor.ink.opacity(0.92), in: Circle())
                        .padding(7)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var customAreaTile: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                if newAreaName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    focusedField = "customArea"
                } else {
                    addCustomArea()
                }
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: selectedCustomAreaIcon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.74))

                    TextField("Other", text: $newAreaName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: "customArea")
                        .submitLabel(.done)
                        .onSubmit(addCustomArea)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 92)
                .padding(.horizontal, 6)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(.white.opacity(0.46), lineWidth: 1))
            }
            .buttonStyle(.plain)

            Button {
                dismissKeyboard()
                withAnimation(.easeOut(duration: 0.18)) {
                    isChoosingCustomAreaIcon.toggle()
                }
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.70))
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.28), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.48), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(7)

        }
    }

    private var customAreaIconPickerPanel: some View {
        let columns = Array(repeating: GridItem(.fixed(34), spacing: 8), count: 5)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(customAreaIconOptions, id: \.self) { icon in
                Button {
                    selectedCustomAreaIcon = icon
                    withAnimation(.easeOut(duration: 0.18)) {
                        isChoosingCustomAreaIcon = false
                    }
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .frame(width: 34, height: 34)
                        .background(
                            selectedCustomAreaIcon == icon ? .white.opacity(0.58) : .white.opacity(0.22),
                            in: Circle()
                        )
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(width: 232, height: 286, alignment: .topLeading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.62), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
    }

    private func focusAreaRow(_ area: String) -> some View {
        let selected = selectedAreas.contains(area)
        return Button {
            toggleArea(area)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: areaIcon(area))
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 22)
                Text(area)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(LevelUpColor.ink.opacity(selected ? 0.92 : 0.66))
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(.white.opacity(selected ? 0.48 : 0.28), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(.white.opacity(0.42), lineWidth: 0.7))
        }
        .buttonStyle(.plain)
    }

    private var customAreaRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.64))
                .frame(width: 22)

            TextField("Other (your own)", text: $newAreaName)
                .font(.system(size: 13, weight: .medium))
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: "customArea")

            Button(action: addCustomArea) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.62))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 38)
        .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(.white.opacity(0.42), lineWidth: 0.7))
    }

    private func areaIcon(_ area: String) -> String {
        defaultLifeAreaIcon(area, customIcons: customAreaIcons)
    }

    private var customAreaIconOptions: [String] {
        levelUpLifeAreaIconOptions
    }

    private func accountStatusPill(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background(.white.opacity(0.36), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
    }

    private func googleAccountStatusPill(title: String) -> some View {
        HStack(spacing: 8) {
            GoogleLogoMark()
                .frame(width: 18, height: 18)
            Text(title)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(LevelUpColor.ink)
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background(.white.opacity(0.36), in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
    }
}

private struct GoogleLogoMark: View {
    var body: some View {
        Group {
            if let image = Self.googleLogoImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Text("G")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(hex: 0x4285F4))
            }
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }

    private static var googleLogoImage: UIImage? {
        #if canImport(GoogleSignIn)
        let bundleNames = ["GoogleSignIn_GoogleSignIn", "GoogleSignIn"]
        for bundleName in bundleNames {
            if let path = Bundle.main.path(forResource: bundleName, ofType: "bundle"),
               let bundle = Bundle(path: path),
               let image = image(named: "google", in: bundle) {
                return image
            }

            let classBundle = Bundle(for: GIDSignIn.self)
            if let path = classBundle.path(forResource: bundleName, ofType: "bundle"),
               let bundle = Bundle(path: path),
               let image = image(named: "google", in: bundle) {
                return image
            }
        }
        #endif

        return nil
    }

    private static func image(named name: String, in bundle: Bundle) -> UIImage? {
        guard let url = bundle.url(forResource: name, withExtension: "png") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}

private struct LevelUpStartupVideoView: View {
    let url: URL
    let hapticDelay: TimeInterval
    let showsSkipHint: Bool
    let onSkip: () -> Void
    @State private var player: AVPlayer?
    @State private var hapticTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                AVPlayerFillView(player: player)
                    .ignoresSafeArea()
                    .disabled(true)
            }

            if showsSkipHint {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: onSkip) {
                            Text("Skip")
                                .font(LevelUpFont.captionEmphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.45), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 64)

                    Spacer()

                    Text("Tap anywhere to skip")
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                        .padding(.bottom, 36)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSkip)
        .onAppear {
            let newPlayer = AVPlayer(url: url)
            player = newPlayer
            newPlayer.play()
            hapticTask = Task {
                if hapticDelay > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(hapticDelay * 1_000_000_000))
                }
                guard !Task.isCancelled else { return }
                await LevelUpHaptics.launchVideoPatternIfEnabled()
            }
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: newPlayer.currentItem,
                queue: .main
            ) { _ in
                onSkip()
            }
        }
        .onDisappear {
            hapticTask?.cancel()
            hapticTask = nil
            player?.pause()
            player = nil
        }
    }
}

private struct AVPlayerFillView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerLayerView {
        let view = PlayerLayerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PlayerLayerView, context: Context) {
        uiView.playerLayer.player = player
        uiView.playerLayer.videoGravity = .resizeAspectFill
    }
}

private final class PlayerLayerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

private struct OnboardingVisualStep: View {

    let title: Text
    let subtitle: String
    let imageName: String

    var body: some View {
        OnboardingContentStep(title: title, subtitle: subtitle) {
            BundledImage(name: imageName, contentMode: .fill)
                .saturation(0)
                .contrast(1.04)
                .opacity(0.76)
                .frame(maxWidth: .infinity)
                .frame(height: 408)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.22)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                )
        }
    }
}

private struct OnboardingContentStep<Content: View>: View {
    let title: Text
    let subtitle: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .foregroundStyle(LevelUpColor.ink)
                    .padding(.top, 42)

                if let subtitle {
                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.36))
                        .frame(width: 32, height: 1)
                        .padding(.top, 24)

                    Text(subtitle)
                        .font(LevelUpFont.body())
                        .foregroundStyle(LevelUpColor.muted)
                        .padding(.top, 18)
                }

                content
                    .padding(.top, 28)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct HomePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var selectedHomeSection: HomeSection = .tasks
    @State private var isShowingCalendar = false
    @State private var isShowingAddItemChoice = false
    @State private var isShowingAddHabitSheet = false
    @State private var isShowingAddTask = false
    @State private var isShowingCreateRoutine = false
    @State private var isShowingAddMorningHabit = false
    @State private var isShowingAddEveningHabit = false
    @State private var isShowingAddCustomHabit = false
    @State private var editingMorningHabit: MorningHabit?
    @State private var editingEveningHabit: MorningHabit?
    @State private var editingCustomHabit: MorningHabit?
    @State private var editingHabitChallenge: HabitChallengeEntry?
    @State private var editingRoutineKind: HomeRoutineKind?
    @State private var editingTask: DailyTask?
    @State private var draggedTimelineEntryId: String?
    @State private var draggedMorningHabitId: String?
    @State private var draggedEveningHabitId: String?
    @State private var draggedCustomHabitId: String?
    @State private var draggedHabitChallengeId: String?
    @State private var showFireworks = false
    @State private var blockDaySwipeUntil = Date.distantPast
    @State private var isShowingSixtySixChallengeComplete = false
    @AppStorage("level_up_66_challenge_completion_seen") private var didSeeSixtySixChallengeCompletion = false

    private enum HomeSection: String, CaseIterable, Identifiable {
        case tasks
        case habits

        var id: String { rawValue }

        var title: String {
            switch self {
            case .tasks: return "Tasks"
            case .habits: return "Habits"
            }
        }
    }

    enum HabitChallengeSource: String, CaseIterable, Identifiable {
        case morning
        case evening
        case custom
        case none

        var id: String { rawValue }

        var title: String {
            switch self {
            case .morning: return "Morning routine"
            case .evening: return "Evening routine"
            case .custom: return "Routine"
            case .none: return "No routine"
            }
        }
    }

    struct HabitChallengeEntry: Identifiable, Equatable {
        let routineName: String
        let source: HabitChallengeSource
        let habit: MorningHabit

        var id: String { habit.id }
    }

    private var selectedTasks: [DailyTask] {
        tasks(for: selectedDate).sorted { first, second in
            let firstSort = first.sortIndex ?? taskFallbackIndex(first)
            let secondSort = second.sortIndex ?? taskFallbackIndex(second)
            if firstSort != secondSort {
                return firstSort < secondSort
            }
            return first.title.localizedCaseInsensitiveCompare(second.title) == .orderedAscending
        }
    }

    private var selectedCompletedCount: Int {
        selectedTasks.filter(\.completed).count
    }

    private var todayTasks: [DailyTask] {
        tasks(for: Date())
    }

    private var actualTodayProgress: Double {
        guard todayTasks.isEmpty == false else { return 0 }
        return Double(todayTasks.filter(\.completed).count) / Double(todayTasks.count)
    }

    private var weeklyProgress: Double {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        let weekStart = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) ?? today
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? today
        let weekTasks = state.tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return calendar.isDateInToday(today)
            }
            return plannedFor >= weekStart && plannedFor < weekEnd
        }
        guard weekTasks.isEmpty == false else { return 0 }
        return Double(weekTasks.filter(\.completed).count) / Double(weekTasks.count)
    }

    private var habitChallengeCompletedDays: Int {
        let habits = state.morningHabits + state.eveningHabits + state.customRoutineHabits
        guard habits.isEmpty == false else { return 0 }
        let calendar = Calendar.current
        var cursor = calendar.startOfDay(for: Date())
        var completedDays = 0
        for _ in 0..<66 {
            let key = dayKey(cursor)
            guard habits.allSatisfy({ $0.completedDayKeys.contains(key) }) else { break }
            completedDays += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        return completedDays
    }

    private var sortedMorningHabits: [MorningHabit] {
        sortedHabits(state.morningHabits)
    }

    private var sortedEveningHabits: [MorningHabit] {
        sortedHabits(state.eveningHabits)
    }

    private var sortedCustomHabits: [MorningHabit] {
        sortedHabits(state.customRoutineHabits)
    }

    private var habitChallengeEntries: [HabitChallengeEntry] {
        var entries: [HabitChallengeEntry] = []
        entries.append(contentsOf: sortedMorningHabits.map { HabitChallengeEntry(routineName: state.morningRoutineTitle, source: .morning, habit: $0) })
        if state.isCustomRoutineVisible {
            entries.append(contentsOf: sortedCustomHabits.map { HabitChallengeEntry(routineName: state.customRoutineTitle, source: .custom, habit: $0) })
        }
        entries.append(contentsOf: sortedEveningHabits.map { HabitChallengeEntry(routineName: state.eveningRoutineTitle, source: .evening, habit: $0) })
        entries.append(contentsOf: sortedHabits(state.standaloneHabits).map { HabitChallengeEntry(routineName: "No routine", source: .none, habit: $0) })
        return entries.enumerated().sorted { first, second in
            let firstSort = first.element.habit.sortIndex ?? first.offset
            let secondSort = second.element.habit.sortIndex ?? second.offset
            if firstSort != secondSort { return firstSort < secondSort }
            return first.element.habit.title.localizedCaseInsensitiveCompare(second.element.habit.title) == .orderedAscending
        }.map(\.element)
    }

    private var completedHabitCountToday: Int {
        habitChallengeEntries.filter { $0.habit.completedDayKeys.contains(dayKey(selectedDate)) }.count
    }

    private enum HomeRoutineKind: String, Identifiable {
        case morning
        case custom
        case evening

        var id: String { rawValue }
    }

    private enum HomeTimelineEntry: Identifiable, Equatable {
        case routine(HomeRoutineKind)
        case task(DailyTask)
        case empty

        var id: String {
            switch self {
            case .routine(let kind): return "routine-\(kind.rawValue)"
            case .task(let task): return "task-\(task.id)"
            case .empty: return "empty-state"
            }
        }

        var task: DailyTask? {
            if case .task(let task) = self { return task }
            return nil
        }

        var isTask: Bool {
            if case .task = self { return true }
            return false
        }

        var isRoutine: Bool {
            if case .routine = self { return true }
            return false
        }

        var isEveningRoutine: Bool {
            if case .routine(.evening) = self { return true }
            return false
        }

        var hasDescription: Bool {
            guard case .task(let task) = self else { return false }
            return !task.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func sortedHabits(_ habits: [MorningHabit]) -> [MorningHabit] {
        habits.enumerated().sorted { first, second in
            let firstSort = first.element.sortIndex ?? first.offset
            let secondSort = second.element.sortIndex ?? second.offset
            if firstSort != secondSort { return firstSort < secondSort }
            return first.element.title.localizedCaseInsensitiveCompare(second.element.title) == .orderedAscending
        }.map(\.element)
    }

    private func routineTimeText(_ habits: [MorningHabit], fallbackMinutes: Int) -> String {
        let minutes = fallbackMinutes
        return String(format: "%d:%02d", (minutes / 60) % 24, minutes % 60)
    }

    private func routineTitle(for kind: HomeRoutineKind) -> String {
        switch kind {
        case .morning:
            return state.morningRoutineTitle
        case .custom:
            return state.customRoutineTitle
        case .evening:
            return state.eveningRoutineTitle
        }
    }

    private func routineTimeMinutes(for kind: HomeRoutineKind) -> Int {
        switch kind {
        case .morning:
            return state.morningRoutineTimeMinutes
        case .custom:
            return state.customRoutineTimeMinutes
        case .evening:
            return state.eveningRoutineTimeMinutes
        }
    }

    private func routineTintHex(for kind: HomeRoutineKind) -> Int? {
        switch kind {
        case .morning:
            return state.morningRoutineTintHex
        case .custom:
            return state.customRoutineTintHex
        case .evening:
            return state.eveningRoutineTintHex
        }
    }

    private var defaultNewRoutineTitle: String {
        if !state.isMorningRoutineVisible { return "MORNING ROUTINE" }
        if !state.isEveningRoutineVisible { return "EVENING ROUTINE" }
        return "AFTERNOON ROUTINE"
    }

    private var defaultNewRoutineTime: Int {
        if !state.isMorningRoutineVisible { return 7 * 60 }
        if !state.isEveningRoutineVisible { return 22 * 60 }
        return 14 * 60
    }

    private var timelineEntries: [HomeTimelineEntry] {
        var entries: [(sort: Int, entry: HomeTimelineEntry)] = []

        if state.isMorningRoutineVisible {
            entries.append((routineSort(.morning), .routine(.morning)))
        }
        if state.isCustomRoutineVisible {
            entries.append((routineSort(.custom), .routine(.custom)))
        }
        if selectedTasks.isEmpty {
            entries.append((untimedTaskSortBase, .empty))
        } else {
            entries.append(contentsOf: selectedTasks.map { task in
                (taskTimelineSort(task), .task(task))
            })
        }
        if state.isEveningRoutineVisible {
            entries.append((routineSort(.evening), .routine(.evening)))
        }

        return entries.sorted { first, second in
            if first.sort != second.sort { return first.sort < second.sort }
            return first.entry.id < second.entry.id
        }.map(\.entry)
    }

    private func routineSort(_ kind: HomeRoutineKind) -> Int {
        switch kind {
        case .morning: return state.morningRoutineTimeMinutes
        case .custom: return state.customRoutineTimeMinutes
        case .evening: return state.eveningRoutineTimeMinutes
        }
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        HomeGreetingHeader(displayName: displayName) {
                            isShowingCalendar = true
                        }

                        WeekStripView(
                            selectedDate: $selectedDate,
                            tasks: state.tasks,
                            history: state.taskHistory,
                            todayProgress: actualTodayProgress
                        )
                            .padding(.top, 0)

                        TodayProgressGlassCard(
                            completedCount: selectedCompletedCount,
                            totalCount: selectedTasks.count,
                            progress: dailyProgress,
                            weeklyProgress: weeklyProgress,
                            streakDays: state.user.streakDays,
                            message: todayMessage,
                            allDone: allDone,
                            ringColor: todayProgressRingColor
                        )
                        .padding(.top, -22)
                    }
                    .simultaneousGesture(daySwipeGesture)

                    Picker("Home section", selection: $selectedHomeSection) {
                        ForEach(HomeSection.allCases) { section in
                            Text(section.title)
                                .tag(section)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.white)
                    .accessibilityLabel("Home section")
                    .padding(.top, 6)

                    if selectedHomeSection == .tasks {
                        todaysTasksSection
                    } else {
                        habitsSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }

            if showFireworks {
                FireworksCelebrationView()
                    .transition(.opacity.combined(with: .scale))
                    .allowsHitTesting(false)
                    .zIndex(3)
            }
        }
        .background {
            LevelUpAppBackground(date: selectedDate)
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isShowingCalendar) {
            LevelUpCalendarScreen(
                initialDate: selectedDate,
                tasks: state.tasks,
                goals: state.goals,
                history: state.taskHistory
            ) {
                isShowingCalendar = false
            }
        }
        .fullScreenCover(isPresented: $isShowingSixtySixChallengeComplete) {
            SixtySixChallengeCompleteScreen {
                isShowingSixtySixChallengeComplete = false
            }
        }
        .fullScreenCover(isPresented: $isShowingAddTask) {
            AddTaskScreen(
                selectedDate: selectedDate,
                goals: state.activeGoals,
                lifeAreas: Array(state.user.areaVisions.keys)
            ) { creation in
                Task {
                    if let newGoal = creation.newGoal {
                        await state.addGoal(newGoal, generateTasks: false)
                    }
                    await state.addTasks(creation.tasks)
                    isShowingAddTask = false
                }
            } onCancel: {
                isShowingAddTask = false
            }
        }
        .onAppear(perform: showSixtySixChallengeCompletionIfNeeded)
        .onChange(of: habitChallengeCompletedDays) { _ in
            showSixtySixChallengeCompletionIfNeeded()
        }
        .confirmationDialog("What do you want to add?", isPresented: $isShowingAddItemChoice, titleVisibility: .visible) {
            Button("Daily task") {
                isShowingAddTask = true
            }
            Button("Routine") {
                isShowingCreateRoutine = true
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $isShowingAddHabitSheet) {
            AddHabitToRoutineSheet(customRoutineTitle: state.customRoutineTitle) { title, iconName, source in
                switch source {
                case .morning:
                    state.addMorningHabit(title: title, iconName: iconName)
                case .evening:
                    state.addEveningHabit(title: title, iconName: iconName)
                case .custom:
                    if state.isCustomRoutineVisible == false {
                        state.showCustomRoutine()
                    }
                    state.addCustomHabit(title: title, iconName: iconName)
                case .none:
                    state.addStandaloneHabit(title: title, iconName: iconName)
                }
                isShowingAddHabitSheet = false
            } onCancel: {
                isShowingAddHabitSheet = false
            }
            .presentationDetents([.height(660)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingHabitChallenge) { entry in
            EditHabitChallengeSheet(entry: entry, customRoutineTitle: state.customRoutineTitle) { title, iconName, source, tintHex in
                state.updateHabitChallenge(
                    entry.habit,
                    from: entry.source.rawValue,
                    to: source.rawValue,
                    title: title,
                    iconName: iconName,
                    tintHex: tintHex
                )
                editingHabitChallenge = nil
            } onCancel: {
                editingHabitChallenge = nil
            }
            .presentationDetents([.height(760)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingTask) { task in
            EditDailyTaskSheet(task: task, goals: state.goals, lifeAreas: Array(state.user.areaVisions.keys)) { updatedTask in
                Task {
                    await state.updateTask(updatedTask)
                    editingTask = nil
                }
            } onCancel: {
                editingTask = nil
            }
            .presentationDetents([.height(620)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingCreateRoutine) {
            CreateRoutineSheet(
                sheetTitle: "Add routine",
                defaultRoutineTitle: defaultNewRoutineTitle,
                defaultTimeMinutes: defaultNewRoutineTime
            ) { routineTitle, habitTitle, iconName, timeMinutes in
                let normalizedTitle = routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                if normalizedTitle.contains("morning") {
                    state.showMorningRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addMorningHabit(title: habitTitle, iconName: iconName)
                    }
                } else if normalizedTitle.contains("evening") {
                    state.showEveningRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addEveningHabit(title: habitTitle, iconName: iconName)
                    }
                } else {
                    state.showCustomRoutine(title: routineTitle, timeMinutesAfterMidnight: timeMinutes)
                    if habitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        state.addCustomHabit(title: habitTitle, iconName: iconName)
                    }
                }
                isShowingCreateRoutine = false
            } onCancel: {
                isShowingCreateRoutine = false
            }
            .presentationDetents([.height(640)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingRoutineKind) { kind in
            EditRoutineSheet(
                sheetTitle: "Edit routine",
                routineTitle: routineTitle(for: kind),
                timeMinutes: routineTimeMinutes(for: kind),
                tintHex: routineTintHex(for: kind)
            ) { title, timeMinutes, tintHex in
                switch kind {
                case .morning:
                    state.showMorningRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateMorningRoutineTint(tintHex)
                case .custom:
                    state.showCustomRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateCustomRoutineTint(tintHex)
                case .evening:
                    state.showEveningRoutine(title: title, timeMinutesAfterMidnight: timeMinutes)
                    state.updateEveningRoutineTint(tintHex)
                }
                editingRoutineKind = nil
            } onCancel: {
                editingRoutineKind = nil
            }
            .presentationDetents([.height(620)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddMorningHabit) {
            AddMorningHabitSheet(sheetTitle: "Add morning habit", defaultTimeMinutes: 7 * 60) { title, iconName, _ in
                state.addMorningHabit(title: title, iconName: iconName)
                isShowingAddMorningHabit = false
            } onCancel: {
                isShowingAddMorningHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddEveningHabit) {
            AddMorningHabitSheet(sheetTitle: "Add evening habit", defaultTimeMinutes: 22 * 60) { title, iconName, _ in
                state.addEveningHabit(title: title, iconName: iconName)
                isShowingAddEveningHabit = false
            } onCancel: {
                isShowingAddEveningHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isShowingAddCustomHabit) {
            AddMorningHabitSheet(sheetTitle: "Add routine habit", defaultTimeMinutes: state.customRoutineTimeMinutes) { title, iconName, _ in
                state.addCustomHabit(title: title, iconName: iconName)
                isShowingAddCustomHabit = false
            } onCancel: {
                isShowingAddCustomHabit = false
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingMorningHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: 7 * 60) { title, iconName, _ in
                state.updateMorningHabit(habit, title: title, iconName: iconName)
                editingMorningHabit = nil
            } onCancel: {
                editingMorningHabit = nil
            } onDelete: {
                state.deleteMorningHabit(habit)
                editingMorningHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingEveningHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: 22 * 60) { title, iconName, _ in
                state.updateEveningHabit(habit, title: title, iconName: iconName)
                editingEveningHabit = nil
            } onCancel: {
                editingEveningHabit = nil
            } onDelete: {
                state.deleteEveningHabit(habit)
                editingEveningHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingCustomHabit) { habit in
            AddMorningHabitSheet(habit: habit, sheetTitle: "Edit habit", defaultTimeMinutes: state.customRoutineTimeMinutes) { title, iconName, _ in
                state.updateCustomHabit(habit, title: title, iconName: iconName)
                editingCustomHabit = nil
            } onCancel: {
                editingCustomHabit = nil
            } onDelete: {
                state.deleteCustomHabit(habit)
                editingCustomHabit = nil
            }
            .presentationDetents([.height(540)])
            .presentationDragIndicator(.visible)
        }
    }

    private var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(taskSectionTitle.uppercased())
                        .font(LevelUpFont.body1())
                        .tracking(0.6)
                        .foregroundStyle(LevelUpColor.glassText)
                    Text("\(selectedCompletedCount) of \(selectedTasks.count) done")
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }
                .offset(y: 1)
                Spacer()
                Button {
                    isShowingAddItemChoice = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add task or routine")
            }

            let entries = timelineEntries
            ZStack(alignment: .topLeading) {
                if entries.count > 1 {
                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.92))
                        .frame(width: 2, height: timelineConnectorHeight(for: entries))
                        .offset(x: 22, y: timelineConnectorTopOffset(for: entries))
                }

                VStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        HStack(alignment: .center, spacing: 8) {
                            timelineMarker(for: entry)
                                .frame(width: 46, height: timelineRowHeight(for: entry))

                            timelineContent(for: entry)
                        }
                        .onDrop(
                            of: [UTType.text],
                            delegate: HomeTimelineDropDelegate(
                                targetEntryId: entry.id,
                                draggedEntryId: $draggedTimelineEntryId,
                                onMove: persistTaskTimelineOrder
                            )
                        )
                        .padding(.bottom, timelineSpacing(after: index, in: entries))
                    }
                }
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.86), value: timelineEntries.map(\.id).joined(separator: "|"))
            .padding(.top, -2)
        }
        .offset(y: 2)
    }

    private var habitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text("66 DAY CHALLENGE")
                            .font(LevelUpFont.body1())
                            .tracking(0.6)
                            .foregroundStyle(LevelUpColor.glassText)
                        ScienceBasedTag(
                            title: "66 Day Challenge",
                            evidence: .habitFormation
                        )
                    }

                    Text("\(completedHabitCountToday) of \(habitChallengeEntries.count) habit done today")
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }
                Spacer()
                Button {
                    isShowingAddHabitSheet = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add habit")
            }

            if habitChallengeEntries.isEmpty {
                EmptyGlassState(
                    icon: "checklist",
                    title: "No habits yet",
                    subtitle: "Create a habit in a routine to start tracking a 66-day chain.",
                    colorScheme: .lightOnGlass
                )
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ],
                    spacing: 12
                ) {
                    ForEach(habitChallengeEntries) { entry in
                        HabitSixtySixDayChallengeCard(
                            habit: entry.habit,
                            routineName: entry.routineName,
                            isCompletedToday: entry.habit.completedDayKeys.contains(dayKey(selectedDate)),
                            onToggle: { toggleHabitChallenge(entry) },
                            onEdit: { editingHabitChallenge = entry },
                            onDelete: { deleteHabitChallenge(entry) }
                        )
                        .onDrag {
                            LevelUpHaptics.tapIfEnabled()
                            draggedHabitChallengeId = entry.id
                            return NSItemProvider(object: entry.id as NSString)
                        }
                        .onDrop(
                            of: [UTType.text],
                            delegate: HabitChallengeDropDelegate(
                                targetEntry: entry,
                                visibleEntries: habitChallengeEntries,
                                draggedEntryId: $draggedHabitChallengeId,
                                onMove: persistHabitChallengeOrder
                            )
                        )
                    }
                }
            }
        }
        .padding(.top, 16)
    }

    private func toggleHabitChallenge(_ entry: HabitChallengeEntry) {
        switch entry.source {
        case .morning:
            state.toggleMorningHabit(entry.habit, on: selectedDate)
        case .evening:
            state.toggleEveningHabit(entry.habit, on: selectedDate)
        case .custom:
            state.toggleCustomHabit(entry.habit, on: selectedDate)
        case .none:
            state.toggleStandaloneHabit(entry.habit, on: selectedDate)
        }
    }

    private func deleteHabitChallenge(_ entry: HabitChallengeEntry) {
        switch entry.source {
        case .morning:
            state.deleteMorningHabit(entry.habit)
        case .evening:
            state.deleteEveningHabit(entry.habit)
        case .custom:
            state.deleteCustomHabit(entry.habit)
        case .none:
            state.deleteStandaloneHabit(entry.habit)
        }
    }

    private func persistHabitChallengeOrder(_ orderedEntries: [HabitChallengeEntry]) {
        let updates = orderedEntries.enumerated().map { offset, entry in
            (habitId: entry.habit.id, sortIndex: offset)
        }
        state.updateHabitChallengeOrder(updates)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func toggleTaskWithCelebration(_ task: DailyTask) {
        let wasAllDone = allDone
        Task {
            await state.toggleTask(task)
            if !wasAllDone && allDone {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    showFireworks = true
                }
                try? await Task.sleep(nanoseconds: 1_650_000_000)
                withAnimation(.easeOut(duration: 0.28)) {
                    showFireworks = false
                }
            }
        }
    }

    private var daySwipeGesture: some Gesture {
        DragGesture(minimumDistance: 44)
            .onEnded { value in
                let horizontal = value.translation.width
                let vertical = value.translation.height
                guard Date() >= blockDaySwipeUntil else { return }
                guard abs(horizontal) > abs(vertical), abs(horizontal) > 54 else { return }
                shiftSelectedDate(by: horizontal < 0 ? 1 : -1)
            }
    }

    private func shiftSelectedDate(by days: Int) {
        let calendar = Calendar.current
        if let nextDate = calendar.date(byAdding: .day, value: days, to: selectedDate) {
            selectedDate = calendar.startOfDay(for: nextDate)
        }
    }

    private var todayProgressRingColor: Color {
        if dailyProgress >= 1 { return LevelUpColor.sage }
        if dailyProgress > 0 { return LevelUpColor.gold }
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 18 { return LevelUpColor.destructive }
        return LevelUpColor.gold
    }

    private func moveTaskToTomorrow(_ task: DailyTask) {
        let calendar = Calendar.current
        let baseDate = task.plannedFor ?? selectedDate
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: baseDate)) else { return }
        var updated = task
        updated.plannedFor = hasSpecificTaskTime(baseDate) ? dateByApplyingTaskTime(from: baseDate, to: tomorrow) : tomorrow
        updated.completed = false
        updated.completedAt = nil
        Task {
            await state.updateTask(updated)
        }
    }

    private func taskFallbackIndex(_ task: DailyTask) -> Int {
        state.tasks.firstIndex(where: { $0.id == task.id }) ?? Int.max
    }

    private func taskTimelineSort(_ task: DailyTask) -> Int {
        if let sortIndex = task.sortIndex {
            if hasSpecificTaskTime(task.plannedFor) == false, sortIndex < untimedTaskSortBase {
                return untimedTaskSortBase + taskFallbackIndex(task)
            }
            return sortIndex
        }
        if let plannedFor = task.plannedFor, hasSpecificTaskTime(plannedFor) {
            return minutesSinceMidnight(from: plannedFor)
        }
        return untimedTaskSortBase + taskFallbackIndex(task)
    }

    private var untimedTaskSortBase: Int {
        state.morningRoutineTimeMinutes + 1
    }

    private func canManuallyMove(_ task: DailyTask) -> Bool {
        true
    }

    private func persistTaskOrder(_ orderedTasks: [DailyTask]) {
        state.reorderTasks(orderedTasks, for: selectedDate)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func timelineRowHeight(for entry: HomeTimelineEntry) -> CGFloat {
        switch entry {
        case .routine:
            return homeRoutineRowHeight
        case .task:
            return 60
        case .empty:
            return 88
        }
    }

    private func timelineSpacing(after index: Int, in entries: [HomeTimelineEntry]) -> CGFloat {
        guard index < entries.count - 1 else { return 0 }

        if entries[index].isTask && entries[index + 1].isTask {
            return homeTaskSpacing
        }

        if entries[index + 1].isEveningRoutine {
            return homeEveningRoutineTopSpacing
        }

        if entries[index].isRoutine && entries[index + 1].isRoutine {
            return homeRoutineRoutineSpacing
        }

        return homeRoutineTaskSpacing
    }

    private func timelineConnectorTopOffset(for entries: [HomeTimelineEntry]) -> CGFloat {
        guard let first = entries.first else { return 0 }
        return timelineRowHeight(for: first) / 2
    }

    private func timelineConnectorHeight(for entries: [HomeTimelineEntry]) -> CGFloat {
        guard entries.count > 1,
              let first = entries.first,
              let last = entries.last else { return 0 }

        let rowHeights = entries.map(timelineRowHeight(for:))
        let spacingTotal = entries.indices.dropLast().reduce(CGFloat(0)) { total, index in
            total + timelineSpacing(after: index, in: entries)
        }
        let totalHeight = rowHeights.reduce(CGFloat(0), +) + spacingTotal
        return max(0, totalHeight - (timelineRowHeight(for: first) / 2) - (timelineRowHeight(for: last) / 2))
    }

    @ViewBuilder
    private func timelineMarker(for entry: HomeTimelineEntry) -> some View {
        switch entry {
        case .routine(let kind):
            if let timeText = fallbackTimelineTime(for: .routine(kind)) {
                TimelineTimeBadge(text: timeText)
            } else {
                Circle()
                    .fill(LevelUpColor.glassText.opacity(0.95))
                    .frame(width: 14, height: 14)
            }
        case .task(let task):
            if let timeText = taskTimeRangeText(start: task.plannedFor, end: task.endTime) {
                TimelineTimeBadge(text: timeText)
            } else {
                Circle()
                    .fill(LevelUpColor.glassText.opacity(0.95))
                    .frame(width: 14, height: 14)
            }
        case .empty:
            Color.clear.frame(width: 14, height: 14)
        }
    }

    private func fallbackTimelineTime(for entry: HomeTimelineEntry) -> String? {
        switch entry {
        case .routine(.morning):
            return routineTimeText(sortedMorningHabits, fallbackMinutes: state.morningRoutineTimeMinutes)
        case .routine(.custom):
            return routineTimeText(sortedCustomHabits, fallbackMinutes: state.customRoutineTimeMinutes)
        case .routine(.evening):
            return routineTimeText(sortedEveningHabits, fallbackMinutes: state.eveningRoutineTimeMinutes)
        case .task(let task):
            return taskTimeRangeText(start: task.plannedFor, end: task.endTime)
        case .empty:
            return nil
        }
    }

    @ViewBuilder
    private func timelineContent(for entry: HomeTimelineEntry) -> some View {
        switch entry {
        case .routine(.morning):
            MorningRoutineSection(
                title: state.morningRoutineTitle,
                tintHex: state.morningRoutineTintHex == 0xD69B32 ? nil : state.morningRoutineTintHex,
                emptyTitle: "Create morning routine",
                emptySubtitle: "Choose a few habits to repeat daily.",
                emptyIcon: "sun.max",
                addAccessibilityLabel: "Add morning habit",
                habits: sortedMorningHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleMorningHabit($0, on: selectedDate) },
                onEdit: { editingMorningHabit = $0 },
                onDelete: { state.deleteMorningHabit($0) },
                onEditRoutine: { editingRoutineKind = .morning },
                onDeleteRoutine: { state.hideMorningRoutine() },
                onAdd: { isShowingAddMorningHabit = true },
                draggedHabitId: $draggedMorningHabitId,
                onReorder: state.reorderMorningHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.morning).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .routine(.custom):
            MorningRoutineSection(
                title: state.customRoutineTitle,
                tintHex: state.customRoutineTintHex,
                emptyTitle: "Create routine",
                emptySubtitle: "Choose habits to repeat.",
                emptyIcon: "sparkles",
                addAccessibilityLabel: "Add routine habit",
                habits: sortedCustomHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleCustomHabit($0, on: selectedDate) },
                onEdit: { editingCustomHabit = $0 },
                onDelete: { state.deleteCustomHabit($0) },
                onEditRoutine: { editingRoutineKind = .custom },
                onDeleteRoutine: { state.hideCustomRoutine() },
                onAdd: { isShowingAddCustomHabit = true },
                draggedHabitId: $draggedCustomHabitId,
                onReorder: state.reorderCustomHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.custom).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .routine(.evening):
            MorningRoutineSection(
                title: state.eveningRoutineTitle,
                tintHex: state.eveningRoutineTintHex,
                emptyTitle: "Create evening routine",
                emptySubtitle: "Choose habits to close the day well.",
                emptyIcon: "moon.stars",
                addAccessibilityLabel: "Add evening habit",
                habits: sortedEveningHabits,
                selectedDate: selectedDate,
                onToggle: { state.toggleEveningHabit($0, on: selectedDate) },
                onEdit: { editingEveningHabit = $0 },
                onDelete: { state.deleteEveningHabit($0) },
                onEditRoutine: { editingRoutineKind = .evening },
                onDeleteRoutine: { state.hideEveningRoutine() },
                onAdd: { isShowingAddEveningHabit = true },
                draggedHabitId: $draggedEveningHabitId,
                onReorder: state.reorderEveningHabits
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.routine(.evening).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .task(let task):
            TaskGlassCard(
                task: task,
                onComplete: { toggleTaskWithCelebration(task) },
                onUncomplete: { toggleTaskWithCelebration(task) },
                onToggle: { toggleTaskWithCelebration(task) },
                onEdit: {
                    editingTask = task
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onDelete: {
                    Task { await state.deleteTask(task) }
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onMoveToTomorrow: {
                    moveTaskToTomorrow(task)
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                },
                onSwipeActivity: {
                    blockDaySwipeUntil = Date().addingTimeInterval(0.6)
                }
            )
            .onDrag {
                LevelUpHaptics.tapIfEnabled()
                let entryId = HomeTimelineEntry.task(task).id
                draggedTimelineEntryId = entryId
                blockDaySwipeUntil = Date().addingTimeInterval(0.75)
                return NSItemProvider(object: entryId as NSString)
            }
        case .empty:
            EmptyGlassState(
                icon: "flag",
                title: "No tasks yet",
                subtitle: "Create your first goal and Lucy will prepare your first step.",
                colorScheme: .lightOnGlass
            )
        }
    }

    private func persistTaskTimelineOrder(draggedEntryId: String, targetEntryId: String) {
        guard targetEntryId != draggedEntryId else { return }
        var entries = timelineEntries.filter { $0.id != HomeTimelineEntry.empty.id }
        guard let sourceIndex = entries.firstIndex(where: { $0.id == draggedEntryId }),
              let targetIndex = entries.firstIndex(where: { $0.id == targetEntryId }) else { return }

        let moved = entries.remove(at: sourceIndex)
        entries.insert(moved, at: max(0, min(targetIndex, entries.count)))
        updateMovedRoutineIfNeeded(moved, in: entries)
        state.updateTaskTimelineOrder(taskSortUpdates(from: entries), for: selectedDate)
        blockDaySwipeUntil = Date().addingTimeInterval(0.75)
    }

    private func updateMovedRoutineIfNeeded(_ moved: HomeTimelineEntry, in entries: [HomeTimelineEntry]) {
        guard case .routine(let kind) = moved,
              let index = entries.firstIndex(of: moved) else { return }

        let previousSort = index > 0 ? timelineSortValue(for: entries[index - 1]) : nil
        let nextSort = index < entries.count - 1 ? timelineSortValue(for: entries[index + 1]) : nil
        let proposedSort: Int
        switch (previousSort, nextSort) {
        case let (previous?, next?):
            proposedSort = previous == next ? previous + 1 : (previous + next) / 2
        case let (previous?, nil):
            proposedSort = previous + 60
        case let (nil, next?):
            proposedSort = next - 60
        case (nil, nil):
            proposedSort = routineSort(kind)
        }

        updateRoutine(kind, timeMinutes: max(0, min(23 * 60 + 59, proposedSort)))
    }

    private func timelineSortValue(for entry: HomeTimelineEntry) -> Int {
        switch entry {
        case .routine(let kind):
            return routineSort(kind)
        case .task(let task):
            return taskTimelineSort(task)
        case .empty:
            return 0
        }
    }

    private func updateRoutine(_ kind: HomeRoutineKind, timeMinutes: Int) {
        switch kind {
        case .morning:
            state.showMorningRoutine(title: state.morningRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        case .custom:
            state.showCustomRoutine(title: state.customRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        case .evening:
            state.showEveningRoutine(title: state.eveningRoutineTitle, timeMinutesAfterMidnight: timeMinutes)
        }
    }

    private func taskSortUpdates(from entries: [HomeTimelineEntry]) -> [(taskId: String, sortIndex: Int)] {
        var updates: [(taskId: String, sortIndex: Int)] = []
        var index = 0
        while index < entries.count {
            guard let firstTask = entries[index].task, canManuallyMove(firstTask) else {
                index += 1
                continue
            }

            let start = index
            while index < entries.count, let task = entries[index].task, canManuallyMove(task) {
                index += 1
            }

            let taskEntries = Array(entries[start..<index])
            let lowerBound = previousRoutineSort(before: start, in: entries) ?? -20_000
            let upperBound = nextRoutineSort(after: index, in: entries) ?? 20_000
            let step = max(1, (upperBound - lowerBound) / (taskEntries.count + 1))

            for (offset, entry) in taskEntries.enumerated() {
                if let task = entry.task {
                    updates.append((task.id, lowerBound + step * (offset + 1)))
                }
            }
        }
        return updates
    }

    private func previousRoutineSort(before index: Int, in entries: [HomeTimelineEntry]) -> Int? {
        guard index > 0 else { return nil }
        return entries[..<index].reversed().compactMap(routineSort(for:)).first
    }

    private func nextRoutineSort(after index: Int, in entries: [HomeTimelineEntry]) -> Int? {
        guard index < entries.count else { return nil }
        return entries[index...].compactMap(routineSort(for:)).first
    }

    private func routineSort(for entry: HomeTimelineEntry) -> Int? {
        if case .routine(let kind) = entry {
            return routineSort(kind)
        }
        return nil
    }

    private var displayName: String {
        levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }

    private var dailyProgress: Double {
        guard !selectedTasks.isEmpty else { return 0 }
        return Double(selectedCompletedCount) / Double(selectedTasks.count)
    }

    private var allDone: Bool {
        !selectedTasks.isEmpty && selectedCompletedCount == selectedTasks.count
    }

    private var todayMessage: String {
        if selectedTasks.isEmpty { return "Create a goal to unlock daily tasks" }
        if selectedCompletedCount == 0 { return "You can do this.\nKeep going!" }
        if selectedCompletedCount >= selectedTasks.count { return "You're on fire 🔥 \nKeep going" }
        return "Nice work, \nkeep going! 🚀"
    }

    private var taskSectionTitle: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if calendar.isDate(selectedDate, inSameDayAs: today) { return "Today's Tasks" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
           calendar.isDate(selectedDate, inSameDayAs: yesterday) {
            return "Yesterday's Tasks"
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today),
           calendar.isDate(selectedDate, inSameDayAs: tomorrow) {
            return "Tomorrow's Tasks"
        }
        return "\(weekdayName(for: selectedDate))'s Tasks"
    }

    private func weekdayName(for date: Date) -> String {
        let index = Calendar.current.component(.weekday, from: date) - 1
        let names = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        return names[max(0, min(index, names.count - 1))]
    }

    private func showSixtySixChallengeCompletionIfNeeded() {
        guard habitChallengeCompletedDays >= 66, didSeeSixtySixChallengeCompletion == false else { return }
        didSeeSixtySixChallengeCompletion = true
        isShowingSixtySixChallengeComplete = true
    }

    private func tasks(for date: Date) -> [DailyTask] {
        let selected = Calendar.current.startOfDay(for: date)
        return state.tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return Calendar.current.isDateInToday(selected)
            }
            return Calendar.current.isDate(plannedFor, inSameDayAs: selected)
        }
    }
}


private func hasSpecificTaskTime(_ date: Date?) -> Bool {
    guard let date else { return false }
    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
    return (components.hour ?? 0) != 0 || (components.minute ?? 0) != 0
}

private func dateByApplyingTaskTime(from timeSource: Date, to day: Date) -> Date {
    let calendar = Calendar.current
    let time = calendar.dateComponents([.hour, .minute], from: timeSource)
    var dayComponents = calendar.dateComponents([.year, .month, .day], from: day)
    dayComponents.hour = time.hour
    dayComponents.minute = time.minute
    return calendar.date(from: dayComponents) ?? day
}

private func taskTimeText(_ date: Date?) -> String? {
    guard hasSpecificTaskTime(date), let date else { return nil }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "H:mm"
    return formatter.string(from: date)
}

private func taskTimeRangeText(start: Date?, end: Date?) -> String? {
    guard let startText = taskTimeText(start) else { return nil }
    guard let endText = taskTimeText(end) else { return startText }
    return "\(startText)-\(endText)"
}

private func minutesSinceMidnight(from date: Date) -> Int {
    let components = Calendar.current.dateComponents([.hour, .minute], from: date)
    return (components.hour ?? 0) * 60 + (components.minute ?? 0)
}


private struct EditDailyTaskSheet: View {
    private static let noGoalSelection = "__no_goal__"
    private let isTaskEndTimeUIVisible = false

    let task: DailyTask
    let goals: [Goal]
    let lifeAreas: [String]
    let onSave: (DailyTask) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var subtitle: String
    @State private var hasTaskTime: Bool
    @State private var taskTime: Date
    @State private var hasTaskEndTime: Bool
    @State private var taskEndTime: Date
    @State private var selectedCategory: String
    @State private var selectedTintHex: Int?
    @State private var selectedGoalId: String

    init(task: DailyTask, goals: [Goal], lifeAreas: [String], onSave: @escaping (DailyTask) -> Void, onCancel: @escaping () -> Void) {
        self.task = task
        self.goals = goals
        self.lifeAreas = lifeAreas
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: task.title)
        _subtitle = State(initialValue: task.subtitle)
        _hasTaskTime = State(initialValue: hasSpecificTaskTime(task.plannedFor))
        _taskTime = State(initialValue: task.plannedFor ?? Date())
        _hasTaskEndTime = State(initialValue: hasSpecificTaskTime(task.endTime))
        _taskEndTime = State(initialValue: task.endTime ?? task.plannedFor ?? Date())
        _selectedCategory = State(initialValue: task.category)
        _selectedTintHex = State(initialValue: task.tintHex)
        _selectedGoalId = State(initialValue: task.goalId ?? Self.noGoalSelection)
    }

    private var availableLifeAreas: [String] {
        uniqueLifeAreas(lifeAreas + ["Health", "Finance", "Personal", "Career", "Relationships"] + goals.map(\.category) + [task.category])
    }

    private func uniqueLifeAreas(_ values: [String]) -> [String] {
        var seen: [String] = []
        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.isEmpty == false else { continue }
            if seen.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) == false {
                seen.append(trimmed)
            }
        }
        return seen
    }

    private var goalsForSelectedCategory: [Goal] {
        goals.filter { $0.category.caseInsensitiveCompare(selectedCategory) == .orderedSame }
    }

    var body: some View {
        ZStack(alignment: .top) {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Edit task")
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .offset(y: -50)

                VStack(alignment: .leading, spacing: 12) {
                    TextField("Task title", text: $title)
                        .font(LevelUpFont.body1())
                        .textInputAutocapitalization(.sentences)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
/*
                    TextField("Description", text: $subtitle)
                        .font(LevelUpFont.body1())
                        .textInputAutocapitalization(.sentences)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
*/
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Life area")
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.3)
                            .foregroundStyle(LevelUpColor.muted)
                        Picker("Life area", selection: $selectedCategory) {
                            ForEach(availableLifeAreas, id: \.self) { area in
                                Text(area)
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tag(area)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(LevelUpColor.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Goal")
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.3)
                            .foregroundStyle(LevelUpColor.muted)
                        Picker("Goal", selection: $selectedGoalId) {
                            Text("No goal")
                                .foregroundStyle(LevelUpColor.ink)
                                .tag(Self.noGoalSelection)
                            ForEach(goalsForSelectedCategory) { goal in
                                Text(goal.title)
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tag(goal.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(LevelUpColor.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .onChange(of: selectedCategory) { _, _ in
                        if selectedGoalId != Self.noGoalSelection,
                           goalsForSelectedCategory.contains(where: { $0.id == selectedGoalId }) == false {
                            selectedGoalId = Self.noGoalSelection
                        }
                    }

                    Toggle("Set specific time", isOn: $hasTaskTime)
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .tint(LevelUpColor.ink)

                    if hasTaskTime {
                        DatePicker("Task start", selection: $taskTime, displayedComponents: .hourAndMinute)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)

                        if isTaskEndTimeUIVisible {
                            Toggle("Set end time", isOn: $hasTaskEndTime)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            if hasTaskEndTime {
                                DatePicker("Task end", selection: $taskEndTime, displayedComponents: .hourAndMinute)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)
                            }
                        }
                    }

                    Text("Task color")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                        ForEach(levelUpCardColorOptions) { option in
                            Button {
                                selectedTintHex = option.hex
                            } label: {
                                Circle()
                                    .fill(option.color.opacity(option.hex == nil ? 0.58 : 0.86))
                                    .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                    .overlay(
                                        Circle()
                                            .stroke(.white.opacity(isTintSelected(option.hex, selectedTintHex) ? 0.96 : 0.32), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 3 : 1)
                                    )
                                    .overlay {
                                        if isTintSelected(option.hex, selectedTintHex) {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(option.name)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                }
                .offset(y: -50)

                Button {
                    var updated = task
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let cleanSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
                    updated.title = cleanTitle.isEmpty ? task.title : cleanTitle
                    updated.subtitle = cleanSubtitle
                    updated.category = selectedCategory
                    if let plannedFor = updated.plannedFor {
                        let day = Calendar.current.startOfDay(for: plannedFor)
                        updated.plannedFor = hasTaskTime ? dateByApplyingTaskTime(from: taskTime, to: day) : day
                    }
                    if let dueDate = updated.dueDate {
                        let day = Calendar.current.startOfDay(for: dueDate)
                        updated.dueDate = hasTaskTime ? dateByApplyingTaskTime(from: taskTime, to: day) : day
                    }
                    if hasTaskTime && hasTaskEndTime && isTaskEndTimeUIVisible {
                        let sourceDay = updated.plannedFor ?? updated.dueDate ?? task.plannedFor ?? Date()
                        let day = Calendar.current.startOfDay(for: sourceDay)
                        updated.endTime = dateByApplyingTaskTime(from: taskEndTime, to: day)
                    } else {
                        updated.endTime = nil
                    }
                    if hasTaskTime {
                        updated.sortIndex = nil
                    }
                    updated.tintHex = selectedTintHex
                    if selectedGoalId == Self.noGoalSelection {
                        updated.goalId = nil
                    } else {
                        updated.goalId = selectedGoalId
                        if let goal = goals.first(where: { $0.id == selectedGoalId }) {
                            updated.category = goal.category
                        }
                    }
                    onSave(updated)
                } label: {
                    Text("Save task")
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                }
                .padding(22)
                .padding(.top, 185)
                .padding(.bottom, 20)
            }
        }
    }
}


private struct MorningHabitIconOption: Identifiable {
    let id: String
    let iconName: String
    let title: String
}

private let morningHabitIconOptions: [MorningHabitIconOption] = [
    MorningHabitIconOption(id: "water", iconName: "drop", title: "Hydrate"),
    MorningHabitIconOption(id: "sun", iconName: "sun.max", title: "Sunlight"),
    MorningHabitIconOption(id: "move", iconName: "figure.walk", title: "Move"),
    MorningHabitIconOption(id: "run", iconName: "figure.run", title: "Run"),
    MorningHabitIconOption(id: "strength", iconName: "dumbbell", title: "Strength"),
    MorningHabitIconOption(id: "mind", iconName: "brain.head.profile", title: "Mindful"),
    MorningHabitIconOption(id: "breathe", iconName: "wind", title: "Breathe"),
    MorningHabitIconOption(id: "journal", iconName: "book", title: "Journal"),
    MorningHabitIconOption(id: "plan", iconName: "checklist", title: "Plan"),
    MorningHabitIconOption(id: "stretch", iconName: "figure.flexibility", title: "Stretch"),
    MorningHabitIconOption(id: "tea", iconName: "person.2", title: "Social"),
    MorningHabitIconOption(id: "coffee", iconName: "cup.and.saucer", title: "Coffee"),
    MorningHabitIconOption(id: "meds", iconName: "pills", title: "Vitamins"),
    MorningHabitIconOption(id: "sleep", iconName: "bed.double", title: "Sleep"),
    MorningHabitIconOption(id: "moon", iconName: "moon.stars", title: "Rest"),
    MorningHabitIconOption(id: "read", iconName: "text.book.closed", title: "Read"),
    MorningHabitIconOption(id: "gratitude", iconName: "heart", title: "Gratitude"),
    MorningHabitIconOption(id: "prayer", iconName: "hands.sparkles", title: "Reflect"),
    MorningHabitIconOption(id: "clean", iconName: "sparkles", title: "Reset"),
    MorningHabitIconOption(id: "walk", iconName: "laptopcomputer", title: "Notebook"),
    MorningHabitIconOption(id: "food", iconName: "fork.knife", title: "Meal"),
    MorningHabitIconOption(id: "money", iconName: "dollarsign.circle", title: "Budget"),
    MorningHabitIconOption(id: "stocks", iconName: "chart.line.uptrend.xyaxis", title: "Stocks"),
    MorningHabitIconOption(id: "work", iconName: "briefcase", title: "Work"),
    MorningHabitIconOption(id: "phone", iconName: "iphone.slash", title: "No phone"),
    MorningHabitIconOption(id: "music", iconName: "music.note", title: "Music"),
    MorningHabitIconOption(id: "home", iconName: "house", title: "Home"),
    MorningHabitIconOption(id: "check", iconName: "checkmark", title: "Done"),
    MorningHabitIconOption(id: "flame", iconName: "flame", title: "Energy"),
    MorningHabitIconOption(id: "alarm", iconName: "alarm", title: "Wake up"),
    MorningHabitIconOption(id: "target", iconName: "scope", title: "Focus"),
    MorningHabitIconOption(id: "leaf", iconName: "leaf", title: "Nature"),
    MorningHabitIconOption(id: "shower", iconName: "shower", title: "Shower"),
    MorningHabitIconOption(id: "bike", iconName: "bicycle", title: "Cycle"),
    MorningHabitIconOption(id: "shopping", iconName: "cart", title: "Shopping"),
    MorningHabitIconOption(id: "creative", iconName: "globe.europe.africa", title: "World")
]

private struct RoutineTimelineColumn: View {
    private let routineHeight: CGFloat = 52
    private let taskHeight: CGFloat = 88
    private let emptyTaskHeight: CGFloat = 88
    private let rowSpacing: CGFloat = 2
    private let smallDotRadius: CGFloat = 7
    private let timeBadgeRadius: CGFloat = 20

    let morningTime: String?
    let customTime: String?
    let eveningTime: String?
    let tasks: [DailyTask]

    var body: some View {
        let entries = tasks.map { task in
            TimelineTaskEntry(id: task.id, timeText: taskTimeText(task.plannedFor))
        }

        VStack(spacing: 0) {
            let hasTopRoutine = morningTime != nil || customTime != nil

            if let morningTime {
                Spacer().frame(height: (routineHeight - timeBadgeRadius * 2) / 2)
                TimelineTimeBadge(text: morningTime)
            }

            if let customTime {
                if hasTopRoutine {
                    timelineLine(height: lineHeight(from: timeBadgeRadius, to: timeBadgeRadius, centerDistance: routineHeight + rowSpacing))
                } else {
                    Spacer().frame(height: (routineHeight - timeBadgeRadius * 2) / 2)
                }
                TimelineTimeBadge(text: customTime)
            }

            if entries.isEmpty {
                if hasTopRoutine && eveningTime != nil {
                    timelineLine(height: lineHeight(from: timeBadgeRadius, to: timeBadgeRadius, centerDistance: emptyStateToEveningCenterDistance))
                } else if morningTime == nil && eveningTime != nil {
                    Spacer().frame(height: emptyStateToEveningTopOffset)
                }
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    if index == 0 {
                        if hasTopRoutine {
                            timelineLine(height: lineHeight(from: timeBadgeRadius, to: entry.radius, centerDistance: firstTaskCenterDistance))
                        } else {
                            Spacer().frame(height: firstTaskTopOffset(for: entry.radius))
                        }
                    } else {
                        timelineLine(height: lineHeight(from: entries[index - 1].radius, to: entry.radius, centerDistance: taskCenterDistance))
                    }
                    TimelineTaskMarker(entry: entry)
                }
                if eveningTime != nil {
                    timelineLine(height: lineHeight(from: entries.last?.radius ?? smallDotRadius, to: timeBadgeRadius, centerDistance: lastTaskToEveningCenterDistance))
                }
            }

            if let eveningTime {
                TimelineTimeBadge(text: eveningTime)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var firstTaskCenterDistance: CGFloat {
        (routineHeight / 2) + rowSpacing + (taskHeight / 2)
    }

    private var taskCenterDistance: CGFloat {
        taskHeight + rowSpacing
    }

    private var lastTaskToEveningCenterDistance: CGFloat {
        (taskHeight / 2) + rowSpacing + (routineHeight / 2)
    }

    private var emptyStateToEveningCenterDistance: CGFloat {
        (routineHeight / 2) + rowSpacing + emptyTaskHeight + rowSpacing + (routineHeight / 2)
    }

    private var emptyStateToEveningTopOffset: CGFloat {
        emptyTaskHeight + rowSpacing + (routineHeight / 2) - timeBadgeRadius
    }

    private func firstTaskTopOffset(for radius: CGFloat) -> CGFloat {
        (taskHeight / 2) - radius
    }

    private func lineHeight(from previousRadius: CGFloat, to nextRadius: CGFloat, centerDistance: CGFloat) -> CGFloat {
        max(0, centerDistance - previousRadius - nextRadius)
    }

    private func timelineLine(height: CGFloat) -> some View {
        Rectangle()
            .fill(LevelUpColor.glassText.opacity(0.80))
            .frame(width: 2, height: height)
    }
}

private struct TimelineTaskEntry: Identifiable {
    let id: String
    let timeText: String?

    var radius: CGFloat {
        timeText == nil ? 7 : 20
    }
}

private struct TimelineTaskMarker: View {
    let entry: TimelineTaskEntry

    var body: some View {
        if let timeText = entry.timeText {
            TimelineTimeBadge(text: timeText)
        } else {
            Circle()
                .fill(LevelUpColor.glassText.opacity(0.95))
                .frame(width: 14, height: 14)
        }
    }
}

private struct TimelineTimeBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .minimumScaleFactor(0.78)
            .lineLimit(1)
            .frame(width: 40, height: 40)
            .background(LevelUpColor.ink, in: Circle())
    }
}

private struct RoutineCardHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct MorningRoutineSection: View {
    let title: String
    let tintHex: Int?
    let emptyTitle: String
    let emptySubtitle: String
    let emptyIcon: String
    let addAccessibilityLabel: String
    let habits: [MorningHabit]
    let selectedDate: Date
    let onToggle: (MorningHabit) -> Void
    let onEdit: (MorningHabit) -> Void
    let onDelete: (MorningHabit) -> Void
    let onEditRoutine: () -> Void
    let onDeleteRoutine: () -> Void
    let onAdd: () -> Void
    @Binding var draggedHabitId: String?
    let onReorder: ([MorningHabit]) -> Void
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false
    @State private var routineCardHeight: CGFloat = 0

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                routineActionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit routine") {
                    closeActions()
                    onEditRoutine()
                }

                routineActionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete routine") {
                    closeActions()
                    onDeleteRoutine()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)
            .frame(height: measuredRoutineHeight)

            routineCard
                .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onPreferenceChange(RoutineCardHeightPreferenceKey.self) { height in
            guard height > 0 else { return }
            routineCardHeight = height
        }
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
        .frame(height: measuredRoutineHeight)
    }

    private var routineCard: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 24,
            contentPadding: 9,
            glassOverlayColor: routineOverlayColor,
            glassOverlayOpacity: routineOverlayOpacity
        ) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(title)
                        .font(LevelUpFont.captionEmphasized())
                        .tracking(0.6)
                        .foregroundStyle(LevelUpColor.glassText)

                    Spacer()

                    if habits.count < 5 {
                        Button(action: onAdd) {
                            Image(systemName: "plus.circle")
                                .font(.system(size: 21, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(addAccessibilityLabel)
                    }
                }

                if habits.isEmpty {
                    Button(action: onAdd) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(.white.opacity(0.22))
                                .frame(width: 31, height: 31)
                                .overlay(
                                    Image(systemName: emptyIcon)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(LevelUpColor.glassText)
                                )

                            VStack(alignment: .leading, spacing: 1) {
                                Text(emptyTitle)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text(emptySubtitle)
                                    .font(LevelUpFont.tiny())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                    .lineLimit(1)
                            }

                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                } else {
                    GeometryReader { proxy in
                        let spacing: CGFloat = 2
                        let habitCount = max(1, min(habits.count, 5))
                        let slotWidth = max(28, (proxy.size.width - spacing * CGFloat(habitCount - 1)) / CGFloat(habitCount))

                        HStack(spacing: spacing) {
                            ForEach(habits) { habit in
                                RoutineHabitSwipeCard(
                                    habit: habit,
                                    isCompleted: habit.completedDayKeys.contains(dayKey(selectedDate)),
                                    onToggle: { onToggle(habit) },
                                    onEdit: { onEdit(habit) },
                                    onDelete: { onDelete(habit) }
                                )
                                .frame(width: slotWidth)
                                .onDrag {
                                    LevelUpHaptics.tapIfEnabled()
                                    draggedHabitId = habit.id
                                    return NSItemProvider(object: habit.id as NSString)
                                }
                                .onDrop(
                                    of: [UTType.text],
                                    delegate: HabitDropDelegate(
                                        targetHabit: habit,
                                        visibleHabits: habits,
                                        draggedHabitId: $draggedHabitId,
                                        onMove: onReorder
                                    )
                                )
                            }
                        }
                        .frame(width: proxy.size.width, alignment: .leading)
                    }
                    .frame(height: 47)
                    .clipped()
                    .animation(.spring(response: 0.22, dampingFraction: 0.86), value: habits.map(\.id).joined(separator: "|"))
                }
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear.preference(key: RoutineCardHeightPreferenceKey.self, value: proxy.size.height)
            }
        )
    }

    private var routineOverlayColor: Color {
        guard let tintHex, habits.isEmpty == false else { return .white }
        return Color(hex: UInt32(tintHex))
    }

    private var routineOverlayOpacity: CGFloat {
        guard tintHex != nil, habits.isEmpty == false else { return 0.18 }
        return 0.34
    }

    private var measuredRoutineHeight: CGFloat {
        routineCardHeight > 0 ? routineCardHeight : homeRoutineRowHeight
    }

    private func routineActionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44, height: measuredRoutineHeight)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        dragOffset = 0
        isShowingActions = false
    }
}

private struct HabitDropDelegate: DropDelegate {
    let targetHabit: MorningHabit
    let visibleHabits: [MorningHabit]
    @Binding var draggedHabitId: String?
    let onMove: ([MorningHabit]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedHabitId,
              draggedHabitId != targetHabit.id,
              let fromIndex = visibleHabits.firstIndex(where: { $0.id == draggedHabitId }),
              let toIndex = visibleHabits.firstIndex(where: { $0.id == targetHabit.id }) else { return }

        var reordered = visibleHabits
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedHabitId = nil
        return true
    }
}

private struct MorningHabitButton: View {
    let habit: MorningHabit
    let isCompleted: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onToggle) {
            VStack(spacing: 3) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(.white.opacity(0.24))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Image(systemName: habit.iconName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                        )
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.34), lineWidth: 1)
                        )

                    if isCompleted {
                        Circle()
                            .fill(Color(red: 101 / 255, green: 143 / 255, blue: 88 / 255))
                            .frame(width: 15, height: 15)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                            .offset(x: 2, y: 2)
                    }
                }

                Text(habit.title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(isCompleted ? 1 : 0.82))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Edit", systemImage: "pencil", action: onEdit)
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
        }
        .accessibilityLabel("Toggle \(habit.title)")
    }
}

private struct RoutineHabitSwipeCard: View {
    let habit: MorningHabit
    let isCompleted: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                actionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit habit") {
                    closeActions()
                    onEdit()
                }

                actionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete habit") {
                    closeActions()
                    onDelete()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)
            .frame(height: 0)

            MorningHabitButton(
                habit: habit,
                isCompleted: isCompleted,
                onToggle: onToggle,
                onEdit: onEdit,
                onDelete: onDelete
            )
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
    }

    private func actionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44, height: 52)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            dragOffset = 0
            isShowingActions = false
        }
    }
}

private struct CreateRoutineSheet: View {
    let sheetTitle: String
    let defaultRoutineTitle: String
    let defaultTimeMinutes: Int
    let onSave: (String, String, String, Int) -> Void
    let onCancel: () -> Void

    @State private var routineTitle: String
    @State private var firstHabitTitle = ""
    @State private var selectedIconName = morningHabitIconOptions[0].iconName
    @State private var selectedTime: Date

    init(
        sheetTitle: String,
        defaultRoutineTitle: String,
        defaultTimeMinutes: Int,
        onSave: @escaping (String, String, String, Int) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.sheetTitle = sheetTitle
        self.defaultRoutineTitle = defaultRoutineTitle
        self.defaultTimeMinutes = defaultTimeMinutes
        self.onSave = onSave
        self.onCancel = onCancel
        _routineTitle = State(initialValue: defaultRoutineTitle)
        _selectedTime = State(initialValue: Self.dateForMinutes(defaultTimeMinutes))
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField("Routine name", text: $routineTitle)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                TextField("First habit (optional)", text: $firstHabitTitle)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack {
                    Text("Time")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    DatePicker("Routine time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(LevelUpColor.ink)
                }
                .padding(.horizontal, 4)

                Text("Habit icon")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            if firstHabitTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                firstHabitTitle = option.title
                            }
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Button {
                    onSave(routineTitle, firstHabitTitle, selectedIconName, Self.minutes(from: selectedTime))
                } label: {
                    Text("Save routine")
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .padding(.top, 12)
                .buttonStyle(.plain)
                .disabled(routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(routineTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 148)
            .padding(.bottom, 142)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct EditRoutineSheet: View {
    let sheetTitle: String
    let routineTitle: String
    let timeMinutes: Int
    let tintHex: Int?
    let onSave: (String, Int, Int?) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var selectedTime: Date
    @State private var selectedTintHex: Int?

    init(
        sheetTitle: String,
        routineTitle: String,
        timeMinutes: Int,
        tintHex: Int?,
        onSave: @escaping (String, Int, Int?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.sheetTitle = sheetTitle
        self.routineTitle = routineTitle
        self.timeMinutes = timeMinutes
        self.tintHex = tintHex
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: routineTitle)
        _selectedTime = State(initialValue: Self.dateForMinutes(timeMinutes))
        _selectedTintHex = State(initialValue: tintHex)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField("Routine name", text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack {
                    Text("Time")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    DatePicker("Routine time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(LevelUpColor.ink)
                }
                .padding(.horizontal, 4)

                Text("Routine color")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                    ForEach(levelUpCardColorOptions) { option in
                        Button {
                            selectedTintHex = option.hex
                        } label: {
                            Circle()
                                .fill(option.color)
                                .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                .overlay(
                                    Circle()
                                        .stroke(isTintSelected(option.hex, selectedTintHex) ? LevelUpColor.ink : .white.opacity(0.72), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 2 : 1)
                                )
                                .overlay {
                                    if isTintSelected(option.hex, selectedTintHex) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Spacer(minLength: 0)

                Button {
                    onSave(title, Self.minutes(from: selectedTime), selectedTintHex)
                } label: {
                    Text("Save routine")
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 148)
            .padding(.bottom, 142)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct AddHabitToRoutineSheet: View {
    let customRoutineTitle: String
    let onSave: (String, String, HomePlaceholderView.HabitChallengeSource) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var selectedIconName = morningHabitIconOptions[0].iconName
    @State private var selectedSource: HomePlaceholderView.HabitChallengeSource = .morning

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Add habit")
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField("Habit name", text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Routine")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    Picker("Routine", selection: $selectedSource) {
                        ForEach(HomePlaceholderView.HabitChallengeSource.allCases) { source in
                            Text(source == .custom ? customRoutineTitle.capitalized : source.title)
                                .tag(source)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(LevelUpColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Text("Icon")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                title = option.title
                            }
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Spacer(minLength: 0)

                Button {
                    onSave(title, selectedIconName, selectedSource)
                } label: {
                    Text("Save habit")
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                .offset(y: -60)
            }
            .padding(.horizontal, 22)
            .padding(.top, 78)
            .padding(.bottom, 34)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct EditHabitChallengeSheet: View {
    let entry: HomePlaceholderView.HabitChallengeEntry
    let customRoutineTitle: String
    let onSave: (String, String, HomePlaceholderView.HabitChallengeSource, Int?) -> Void
    let onCancel: () -> Void

    @State private var title: String
    @State private var selectedIconName: String
    @State private var selectedSource: HomePlaceholderView.HabitChallengeSource
    @State private var selectedTintHex: Int?

    init(
        entry: HomePlaceholderView.HabitChallengeEntry,
        customRoutineTitle: String,
        onSave: @escaping (String, String, HomePlaceholderView.HabitChallengeSource, Int?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.entry = entry
        self.customRoutineTitle = customRoutineTitle
        self.onSave = onSave
        self.onCancel = onCancel
        _title = State(initialValue: entry.habit.title)
        _selectedIconName = State(initialValue: entry.habit.iconName)
        _selectedSource = State(initialValue: entry.source)
        _selectedTintHex = State(initialValue: entry.habit.tintHex)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Edit habit")
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField("Habit name", text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Routine")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.3)
                        .foregroundStyle(LevelUpColor.muted)

                    Picker("Routine", selection: $selectedSource) {
                        ForEach(HomePlaceholderView.HabitChallengeSource.allCases) { source in
                            Text(source == .custom ? customRoutineTitle.capitalized : source.title)
                                .tag(source)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(LevelUpColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Text("Icon")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                Text("Card color")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                    ForEach(levelUpCardColorOptions) { option in
                        Button {
                            selectedTintHex = option.hex
                        } label: {
                            Circle()
                                .fill(option.color.opacity(option.hex == nil ? 0.58 : 0.86))
                                .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                .overlay(
                                    Circle()
                                        .stroke(.white.opacity(isTintSelected(option.hex, selectedTintHex) ? 0.96 : 0.32), lineWidth: isTintSelected(option.hex, selectedTintHex) ? 3 : 1)
                                )
                                .overlay {
                                    if isTintSelected(option.hex, selectedTintHex) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Spacer(minLength: 0)

                Button {
                onSave(title, selectedIconName, selectedSource, selectedTintHex)
            } label: {
                Text("Save habit")
                    .font(LevelUpFont.bodyStrong())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(.black, in: Capsule(style: .continuous))
            }
            .offset(y: -10)
            .buttonStyle(.plain)
            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 100)
            .padding(.bottom, 74)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct AddMorningHabitSheet: View {
    let sheetTitle: String
    let onSave: (String, String, Int) -> Void
    let onCancel: () -> Void
    let onDelete: (() -> Void)?
    let isTaskEditor: Bool

    @State private var title: String
    @State private var selectedIconName: String
    @State private var selectedTime: Date

    init(
        habit: MorningHabit? = nil,
        sheetTitle: String = "Add habit",
        defaultTimeMinutes: Int = 7 * 60,
        isTaskEditor: Bool = false,
        onSave: @escaping (String, String, Int) -> Void,
        onCancel: @escaping () -> Void,
        onDelete: (() -> Void)? = nil
    ) {
        self.sheetTitle = sheetTitle
        self.isTaskEditor = isTaskEditor
        self.onSave = onSave
        self.onCancel = onCancel
        self.onDelete = onDelete
        _title = State(initialValue: habit?.title ?? "")
        _selectedIconName = State(initialValue: habit?.iconName ?? morningHabitIconOptions[0].iconName)
        _selectedTime = State(initialValue: Self.dateForMinutes(habit?.timeMinutesAfterMidnight ?? defaultTimeMinutes))
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(sheetTitle)
                        .font(LevelUpFont.heading4())
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                            .background(.white.opacity(0.28), in: Circle())
                    }
                    .buttonStyle(.plain)
                }

                TextField("Habit name", text: $title)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: title) { _, newValue in
                        if newValue.count > habitTitleCharacterLimit {
                            title = String(newValue.prefix(habitTitleCharacterLimit))
                        }
                    }
                    .padding(14)
                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Text("Icon")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.3)
                    .foregroundStyle(LevelUpColor.muted)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    ForEach(morningHabitIconOptions) { option in
                        Button {
                            selectedIconName = option.iconName
                            title = option.title
                        } label: {
                            Circle()
                                .fill(selectedIconName == option.iconName ? LevelUpColor.ink.opacity(0.84) : .white.opacity(0.28))
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Image(systemName: option.iconName)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(selectedIconName == option.iconName ? .white : LevelUpColor.ink.opacity(0.72))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                    }
                }

                if let onDelete {
                    Button(role: .destructive, action: onDelete) {
                        Label("Delete habit", systemImage: "trash")
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(LevelUpColor.destructive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.20), in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(LevelUpColor.destructive.opacity(0.34), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)

                Button {
                    onSave(title, selectedIconName, Self.minutes(from: selectedTime))
                } label: {
                    Text("Save habit")
                        .font(LevelUpFont.bodyStrong())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.black, in: Capsule(style: .continuous))
                        .background {
                            LevelUpColor.background
                                .padding(.horizontal, -8)
                                .padding(.vertical, -8)
                        }
                }
                .padding(.top, -130)
                .buttonStyle(.plain)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, isTaskEditor ? 220 : 180)
            .padding(.bottom, 80)
            
        }
    }

    private static func dateForMinutes(_ minutes: Int) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        return calendar.date(byAdding: .minute, value: minutes, to: start) ?? Date()
    }

    private static func minutes(from date: Date) -> Int {
        let calendar = Calendar.current
        return calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}

private struct HabitChallengeDropDelegate: DropDelegate {
    let targetEntry: HomePlaceholderView.HabitChallengeEntry
    let visibleEntries: [HomePlaceholderView.HabitChallengeEntry]
    @Binding var draggedEntryId: String?
    let onMove: ([HomePlaceholderView.HabitChallengeEntry]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedEntryId,
              draggedEntryId != targetEntry.id,
              let fromIndex = visibleEntries.firstIndex(where: { $0.id == draggedEntryId }),
              let toIndex = visibleEntries.firstIndex(where: { $0.id == targetEntry.id }) else { return }

        var reordered = visibleEntries
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedEntryId = nil
        return true
    }
}

private struct HomeTaskDropDelegate: DropDelegate {
    let targetTask: DailyTask
    let visibleTasks: [DailyTask]
    @Binding var draggedTaskId: String?
    let onMove: ([DailyTask]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedTaskId,
              draggedTaskId != targetTask.id,
              let fromIndex = visibleTasks.firstIndex(where: { $0.id == draggedTaskId }),
              let toIndex = visibleTasks.firstIndex(where: { $0.id == targetTask.id }) else { return }

        var reordered = visibleTasks
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedTaskId = nil
        return true
    }
}

private struct HomeTimelineDropDelegate: DropDelegate {
    let targetEntryId: String
    @Binding var draggedEntryId: String?
    let onMove: (String, String) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedEntryId,
              targetEntryId != draggedEntryId else { return }

        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(draggedEntryId, targetEntryId)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedEntryId = nil
        return true
    }
}

private struct TaskGlassCard: View {
    let task: DailyTask
    let onComplete: () -> Void
    let onUncomplete: () -> Void
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoveToTomorrow: () -> Void
    let onSwipeActivity: () -> Void
    var completionIconColor: Color? = nil
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                taskActionButton(systemName: "calendar.badge.clock", title: "Tomorrow", width: 78, background: .white.opacity(0.54), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Move task to tomorrow") {
                    closeActions()
                    onMoveToTomorrow()
                }

                taskActionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit task") {
                    closeActions()
                    onEdit()
                }

                taskActionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete task") {
                    closeActions()
                    onDelete()
                }
            }
            .opacity(isShowingActions || dragOffset < -10 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 26,
                contentPadding: 16,
                glassOverlayColor: task.tintHex == nil ? .white : taskTintColor,
                glassOverlayOpacity: task.tintHex == nil ? 0.18 : 0.36
            ) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.white.opacity(0.28))
                        .frame(width: 42, height: 42)
                        .overlay(Image(systemName: iconName).font(.system(size: 17, weight: .medium)).foregroundStyle(LevelUpColor.glassText))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(task.completed ? "DONE" : task.category.uppercased())
                            .font(LevelUpFont.tiny())
                            .foregroundStyle(LevelUpColor.glassText.opacity(task.completed ? 0.92 : 0.66))
                        Text(task.title)
                            .font(LevelUpFont.heading5Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                            .strikethrough(task.completed, color: LevelUpColor.glassText.opacity(0.82))
                        if task.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                            Text(task.subtitle)
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer()

                    Button(action: onToggle) {
                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 26, weight: .regular))
                            .foregroundStyle(completionIconColor ?? (task.completed ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.72)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    onSwipeActivity()
                    withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.86)) {
                        dragOffset = max(-166, min(34, value.translation.width * 0.46))
                    }
                }
                .onEnded { value in
                    defer {
                        onSwipeActivity()
                    }
                    guard abs(value.translation.width) > abs(value.translation.height),
                          abs(value.translation.width) > 54 else {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = isShowingActions ? -166 : 0
                        }
                        return
                    }

                    if value.translation.width > 0 {
                        isShowingActions = false
                        onComplete()
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = 0
                        }
                    } else {
                        isShowingActions = true
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = -166
                        }
                    }
                }
        )
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            isShowingActions = false
            dragOffset = 0
        }
    }

    private func taskActionButton(systemName: String, title: String? = nil, width: CGFloat = 44, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: title == nil ? 18 : 16, weight: .semibold))
                if let title {
                    Text(title)
                        .font(.system(size: 9, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }
            .foregroundStyle(foreground)
            .frame(width: width, height: max(82, cardHeight - 6))
            .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private var taskTintColor: Color {
        guard let tintHex = task.tintHex else {
            return Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255)
        }
        return Color(hex: UInt32(tintHex))
    }

    private var cardHeight: CGFloat {60
    }


    private var iconName: String {
        switch task.category.uppercased() {
        case "HEALTH": return "dumbbell"
        case "CAREER": return "briefcase"
        case "FINANCE": return "dollarsign.circle"
        case "PERSONAL", "RELATIONSHIPS", "FAMILY": return "heart"
        default: return "sparkles"
        }
    }
}

private struct HomeGreetingHeader: View {
    let displayName: String
    let openCalendar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LevelUpTopBar()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    greetingText
                    .foregroundStyle(LevelUpColor.ink)
                    .tracking(-1.04)

                    Text("Act like your best self today.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }

                Spacer()

                Button(action: openCalendar) {
                    Image(systemName: "calendar")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open calendar")
                .offset(y: 5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 2)
    }

    private var greetingText: Text {
        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanName.isEmpty {
            return Text("Hello!")
                .font(.system(size: 32, weight: .regular, design: .default))
        }

        return Text("Hello, ")
            .font(.system(size: 32, weight: .regular, design: .default))
            + Text(cleanName)
                .font(.system(size: 32, weight: .bold, design: .default))
            + Text("!")
                .font(.system(size: 32, weight: .regular, design: .default))
    }
}

// MARK: - Home Tab

private struct TodayProgressGlassCard: View {
    let completedCount: Int
    let totalCount: Int
    let progress: Double
    let weeklyProgress: Double
    let streakDays: Int
    let message: String
    let allDone: Bool
    let ringColor: Color

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 14, glassOverlayOpacity: 0.10) {
            VStack(alignment: .leading, spacing: 11) {
                Text("TODAY'S PROGRESS")
                    .font(LevelUpFont.body1())
                    .tracking(0.6)
                    .foregroundStyle(LevelUpColor.glassText)

                HStack(spacing: 32) {
                    RingProgressView(
                        progress: progress,
                        label: "\(Int((progress * 100).rounded()))%",
                        color: ringColor,
                        size: 74,
                        trackColor: LevelUpColor.glassText.opacity(0.20),
                        labelColor: LevelUpColor.glassText,
                        lineWidth: 7,
                        labelFont: .system(size: 20, weight: .light)
                    )
                    .padding(.leading, 12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(completedCount) of \(totalCount) tasks done")
                            .font(.system(size: 16.5, weight: .regular))
                            .tracking(-0.35)
                            .foregroundStyle(LevelUpColor.glassText)
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                        Text(message)
                            .font(.system(size: 14.5, weight: .regular))
                            .lineSpacing(1)
                            .foregroundStyle(LevelUpColor.glassText.opacity(completedCount > 0 ? 0.96 : 0.84))
                            .lineLimit(2)
                            .minimumScaleFactor(0.78)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 2)
                }

                Rectangle()
                    .fill(LevelUpColor.glassText.opacity(0.46))
                    .frame(height: 1)

                HStack(spacing: 0) {
                    StatPill(
                        icon: "flame",
                        value: "\(streakDays) Day",
                        label: "Streak",
                        color: LevelUpColor.glassText,
                        valueColor: LevelUpColor.glassText,
                        labelColor: LevelUpColor.glassText.opacity(0.70),
                        valueFont: .system(size: 14.5, weight: .regular),
                        labelFont: .system(size: 13.5, weight: .regular)
                    )
                    .frame(width: 120, alignment: .leading)

                    StatPill(
                        icon: "arrow.up.right",
                        value: "\(Int((weeklyProgress * 100).rounded()))%",
                        label: "Weekly",
                        color: LevelUpColor.glassText,
                        valueColor: LevelUpColor.glassText,
                        labelColor: LevelUpColor.glassText.opacity(0.70),
                        valueFont: .system(size: 14.5, weight: .regular),
                        labelFont: .system(size: 13.5, weight: .regular)
                    )
                } 
                .padding(.leading, 4)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RingProgressView: View {
    let progress: Double
    let label: String
    let color: Color
    let size: CGFloat
    var trackColor: Color = LevelUpColor.cream
    var labelColor: Color = LevelUpColor.ink
    var lineWidth: CGFloat = 12
    var labelFont: Font = LevelUpFont.ring()

    var body: some View {
        ZStack {
            Circle().stroke(trackColor, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(label)
                .font(labelFont)
                .foregroundStyle(labelColor)
        }
        .frame(width: size, height: size)
    }
}

private struct SixtySixDayChallengeCard: View {
    let completedDays: Int
    private let totalDays = 66
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 11)

    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 28,
            contentPadding: 18,
            glassOverlayColor: Color(hex: 0x575757),
            glassOverlayOpacity: 0.32
        ) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    BundledImage(name: "brain_icon", contentMode: .fit)
                        .frame(width: 36, height: 36)
                        .colorMultiply(LevelUpColor.glassText)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Complete all morning and evening habits to build your 66-day chain.")
                            .font(LevelUpFont.body2())
                            .lineSpacing(2)
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                    }
                }

                Text("\(completedDays) / \(totalDays) days completed")
                    .font(LevelUpFont.body2())
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(0..<totalDays, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(index < completedDays ? LevelUpColor.glassText.opacity(0.20) : Color.clear)
                            .frame(height: 18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1)
                            )
                            .overlay {
                                if index < completedDays {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(LevelUpColor.glassText)
                                }
                            }
                    }
                }
            }
        }
    }
}

private struct HabitSixtySixDayChallengeCard: View {
    let habit: MorningHabit
    let routineName: String
    let isCompletedToday: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    private let totalDays = 66
    private let columns = Array(repeating: GridItem(.fixed(14), spacing: 4), count: 8)
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingDelete = false

    private var completedDays: Int {
        min(totalDays, Set(habit.completedDayKeys).count)
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.86))
                        .frame(width: 44)
                        .frame(maxHeight: .infinity)
                        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 44)
                        .frame(maxHeight: .infinity)
                        .background(LevelUpColor.destructive.opacity(0.88), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .opacity(isShowingDelete || dragOffset < -12 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 28,
                contentPadding: 14,
                glassOverlayColor: habit.tintHex.map { Color(hex: UInt32($0)) } ?? Color(hex: 0x575757),
                glassOverlayOpacity: 0.32
            ) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 6) {
                        Circle()
                            .fill(.white.opacity(0.18))
                            .frame(width: 28, height: 28)
                            .overlay(
                                Image(systemName: habit.iconName)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(LevelUpColor.glassText)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(habit.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)
                                .frame(maxWidth: .infinity, minHeight: 38, maxHeight: 38, alignment: .topLeading)

                            Text(routineName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                                .lineLimit(1)
                                .minimumScaleFactor(0.70)
                                .frame(height: 14, alignment: .topLeading)
                        }
                        .frame(height: 54, alignment: .topLeading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer(minLength: 0)

                        Button(action: onToggle) {
                            Image(systemName: isCompletedToday ? "checkmark.circle.fill" : "checkmark.circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText.opacity(isCompletedToday ? 1 : 0.72))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isCompletedToday ? "Mark habit incomplete" : "Mark habit complete")
                    }

                    Text("\(completedDays) / \(totalDays) days completed")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                    LazyVGrid(columns: columns, spacing: 4) {
                        ForEach(0..<totalDays, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(index < completedDays ? LevelUpColor.glassText.opacity(0.20) : Color.clear)
                                .frame(width: 14, height: 14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1)
                                )
                                .overlay {
                                    if index < completedDays {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 7, weight: .bold))
                                            .foregroundStyle(LevelUpColor.glassText)
                                    }
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, minHeight: 274, alignment: .topLeading)
            }
            .offset(x: dragOffset)
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingDelete = true
                    } else if isShowingDelete {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingDelete = true
                        } else {
                            dragOffset = 0
                            isShowingDelete = false
                        }
                    }
                }
        )
    }
}

private struct SixtySixChallengeCompleteScreen: View {
    let onClose: () -> Void

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 26) {
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 56, height: 56)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 18) {
                    BundledImage(name: "brain_icon", contentMode: .fit)
                        .frame(width: 70, height: 70)
                        .colorMultiply(LevelUpColor.ink)

                    Text("66 days.\nYou did it.")
                        .font(.system(size: 52, weight: .regular, design: .serif))
                        .lineSpacing(2)
                        .foregroundStyle(LevelUpColor.ink)

                    Text("Your morning and evening habits have become a visible chain. Take a breath, celebrate the proof, and choose the next small identity you want to build.")
                        .font(LevelUpFont.body())
                        .lineSpacing(4)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.70))
                }

                LevelUpFrostedGlassCard(
                    cornerRadius: 28,
                    contentPadding: 22,
                    glassOverlayColor: Color(hex: 0x575757),
                    glassOverlayOpacity: 0.26
                ) {
                    HStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 30, weight: .regular))
                            .foregroundStyle(LevelUpColor.glassText)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Challenge complete")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                            Text("66 / 66 days completed")
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.74))
                        }
                    }
                }

                Button(action: onClose) {
                    Text("Continue")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(LevelUpColor.ink, in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 28)
        }
    }
}

private struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    var valueColor: Color = LevelUpColor.ink
    var labelColor: Color = LevelUpColor.muted
    var valueFont: Font = LevelUpFont.heading4Emphasized()
    var labelFont: Font = LevelUpFont.heading4()

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(valueFont).foregroundStyle(valueColor)
                Text(label).font(labelFont).foregroundStyle(labelColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct WeekStripView: View {
    @Binding var selectedDate: Date
    let tasks: [DailyTask]
    let history: [DailyTaskHistory]
    let todayProgress: Double

    private var days: [WeekDayDisplay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let currentWeekStart = startOfWeek(for: today)
        guard let start = calendar.date(byAdding: .day, value: -14, to: currentWeekStart) else { return [] }

        return (0..<42).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            let dayHistory = history.first { calendar.isDate($0.date, inSameDayAs: date) }
            let isToday = calendar.isDate(date, inSameDayAs: today)
            let progress = progressForDay(date, history: dayHistory, today: today)
            return WeekDayDisplay(
                date: date,
                label: weekdayLabel(for: date),
                dayNumber: calendar.component(.day, from: date),
                state: dayState(for: date, today: today, history: dayHistory),
                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                isToday: isToday,
                progress: progress
            )
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 6
            let horizontalInset: CGFloat = 6
            let dayWidth = max(36, (geometry.size.width - horizontalInset * 2 - spacing * 6) / 7)

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: spacing) {
                        ForEach(days) { day in
                            Button {
                                selectedDate = day.date
                            } label: {
                                WeekDayProgressCell(day: day)
                                    .frame(width: dayWidth)
                            }
                            .buttonStyle(.plain)
                            .id(day.id)
                        }
                    }
                    .padding(.horizontal, horizontalInset)
                    .padding(.vertical, 5)
                }
                .onAppear {
                    proxy.scrollTo(dayKey(startOfWeek(for: Date())), anchor: .leading)
                }
            }
        }
        .frame(height: 94)
    }

    private func weekdayLabel(for date: Date) -> String {
        let symbols = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        let weekday = Calendar.current.component(.weekday, from: date)
        let index = (weekday + 5) % 7
        return symbols[max(0, min(index, symbols.count - 1))]
    }

    private func startOfWeek(for date: Date) -> Date {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day)
        let daysFromMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysFromMonday, to: day) ?? day
    }

    private func dayState(for date: Date, today: Date, history: DailyTaskHistory?) -> WeekDayVisualState {
        if date > today { return .future }
        let currentTasks = tasksForDay(date, today: today)
        let plannedCount = history?.plannedCount ?? currentTasks.count
        let completedCount = history?.completedCount ?? currentTasks.filter(\.completed).count
        guard plannedCount > 0 else {
            if Calendar.current.isDate(date, inSameDayAs: today) { return .today }
            return .future
        }
        if plannedCount > 0 && completedCount >= plannedCount { return .done }
        if date < today { return completedCount > 0 ? .partial : .missed }
        return .today
    }

    private func progressForDay(_ date: Date, history: DailyTaskHistory?, today: Date) -> Double {
        let currentTasks = tasksForDay(date, today: today)
        let plannedCount = history?.plannedCount ?? currentTasks.count
        guard plannedCount > 0 else { return 0 }
        let completedCount = history?.completedCount ?? currentTasks.filter(\.completed).count
        return Double(completedCount) / Double(plannedCount)
    }

    private func tasksForDay(_ date: Date, today: Date) -> [DailyTask] {
        let calendar = Calendar.current
        return tasks.filter { task in
            guard let plannedFor = task.plannedFor else {
                return calendar.isDate(date, inSameDayAs: today)
            }
            return calendar.isDate(plannedFor, inSameDayAs: date)
        }
    }
}

private struct WeekDayDisplay: Identifiable {
    var id: String { dayKey(date) }
    let date: Date
    let label: String
    let dayNumber: Int
    let state: WeekDayVisualState
    let isSelected: Bool
    let isToday: Bool
    let progress: Double
}

private enum WeekDayVisualState {
    case done
    case missed
    case partial
    case today
    case future
}

private struct WeekDayProgressCell: View {
    let day: WeekDayDisplay

    var body: some View {
        VStack(spacing: 4) {
            Text(day.isToday ? "Today" : day.label)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(day.isToday ? LevelUpColor.ink : LevelUpColor.glassText.opacity(0.70))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, day.isToday ? 8 : 0)
                .padding(.vertical, day.isToday ? 3 : 0)
                .background(day.isToday ? .white.opacity(0.94) : .clear, in: Capsule(style: .continuous))
                .frame(height: 22)

            ZStack {
                Circle()
                    .fill(.white.opacity(day.isSelected ? 0.20 : 0.12))
                    .frame(width: 38, height: 38)

                Circle()
                    .stroke(.white.opacity(day.isSelected ? 0.38 : 0.14), lineWidth: 4)
                    .frame(width: 38, height: 38)

                if day.progress > 0 {
                    Circle()
                        .trim(from: 0, to: min(max(day.progress, 0), 1))
                        .stroke(progressColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 38, height: 38)
                }

                if day.isSelected {
                    Circle()
                        .stroke(.white.opacity(0.74), lineWidth: 1)
                        .frame(width: 44, height: 44)
                }

                Text("\(day.dayNumber)")
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .frame(width: 44, height: 44)
            
            Circle()
                .fill(.black)
                .frame(width: 4, height: 4)
                .opacity(day.isSelected ? 1 : 0)  
                
        }
        .frame(height: 78)
    }

    private var progressColor: Color {
        LevelUpColor.ink
    }
}

private struct WeekSummaryCard: View {
    let doneCount: Int
    let totalCount: Int

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("THIS WEEK").font(LevelUpFont.eyebrow()).tracking(1.8).foregroundStyle(LevelUpColor.muted)
                    Spacer()
                    Text("\(doneCount) of \(totalCount) days").font(LevelUpFont.caption()).foregroundStyle(LevelUpColor.muted)
                }

                HStack(spacing: 9) {
                    ForEach(0..<7, id: \.self) { index in
                        Circle()
                            .fill(index == 0 && doneCount > 0 ? LevelUpColor.sage : LevelUpColor.cream)
                            .frame(width: 28, height: 28)
                            .overlay(Text(["M", "T", "W", "T", "F", "S", "S"][index]).font(LevelUpFont.tiny()).foregroundStyle(index == 0 && doneCount > 0 ? .white : LevelUpColor.muted))
                    }
                }
            }
        }
    }
}

private struct EmptyGlassState: View {
    enum ColorScheme {
        case standard
        case lightOnGlass
    }

    let icon: String
    let title: String
    let subtitle: String
    var colorScheme: ColorScheme = .standard

    var body: some View {
        GlassPanel {
            HStack(spacing: 14) {
                Circle()
                    .fill(iconColor.opacity(colorScheme == .lightOnGlass ? 0.16 : 0.12))
                    .frame(width: 46, height: 46)
                    .overlay(Image(systemName: icon).foregroundStyle(iconColor))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(LevelUpFont.cardTitle()).foregroundStyle(titleColor)
                    Text(subtitle).font(LevelUpFont.caption()).foregroundStyle(subtitleColor)
                }
            }
        }
    }

    private var iconColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText : LevelUpColor.sage
    }

    private var titleColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText : LevelUpColor.ink
    }

    private var subtitleColor: Color {
        colorScheme == .lightOnGlass ? LevelUpColor.glassText.opacity(0.72) : LevelUpColor.muted
    }
}


// MARK: - Goals
struct GoalsPlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedStatus: GoalsStatusFilter = .active
    @State private var selectedArea = "All"
    @State private var isShowingCreateGoal = false
    @State private var isShowingPaywall = false
    @State private var selectedGoal: Goal?
    @State private var editingGoal: Goal?
    @State private var draggedGoalId: String?
    @AppStorage("level_up_is_pro") private var isPro = false
    @AppStorage("level_up_first_goal_guidance_step") private var firstGoalGuidanceStep = 0

    private var visibleGoals: [Goal] {
        let source: [Goal]
        switch selectedStatus {
        case .active:
            source = state.activeGoals
        case .completed:
            source = state.completedGoals
        }
        guard selectedArea != "All" else { return source }
        return source.filter { $0.category.caseInsensitiveCompare(selectedArea) == .orderedSame }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LevelUpTopBar()
                        .padding(.top, 8)

                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your Goals")
                                .font(LevelUpFont.titleLarge())
                                .foregroundStyle(LevelUpColor.ink)
                            Text("Level up. Day by day.")
                                .font(LevelUpFont.body())
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        }
                        Spacer()
                    }

                    Picker("Goal status", selection: $selectedStatus) {
                        ForEach(GoalsStatusFilter.allCases) { status in
                            Text(status.title(count: count(for: status)))
                                .tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(.white)
                    .accessibilityLabel("Goal status")

                    if selectedStatus == .completed && state.completedGoals.isEmpty == false {
                        CompletedGoalsHero(completedCount: state.completedGoals.count)
                    }

                    LifeAreaFilterRow(selectedArea: $selectedArea)

                    if visibleGoals.isEmpty {
                        EmptyGlassState(
                            icon: "flag",
                            title: selectedStatus == .active ? "No active goals yet" : "No completed goals yet",
                            subtitle: selectedStatus == .active ? "Create a goal to turn your future vision into clear steps." : "Completed goals will appear here.",
                            colorScheme: .lightOnGlass
                        )
                    } else {
                        LazyVGrid(columns: goalGridColumns, spacing: goalCardGridSpacing) {
                            ForEach(visibleGoals) { goal in
                                GoalSwipeCard(
                                    goal: goal,
                                    onOpen: { selectedGoal = goal },
                                    onEdit: { editingGoal = goal },
                                    onDelete: {
                                        Task { await state.deleteGoal(goal.id) }
                                    }
                                )
                                .onDrag {
                                    LevelUpHaptics.tapIfEnabled()
                                    draggedGoalId = goal.id
                                    return NSItemProvider(object: goal.id as NSString)
                                }
                                .onDrop(
                                    of: [UTType.text],
                                    delegate: GoalDropDelegate(
                                        targetGoal: goal,
                                        visibleGoals: visibleGoals,
                                        draggedGoalId: $draggedGoalId,
                                        onMove: state.reorderGoals
                                    )
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 170)
            }

            if selectedStatus == .active {
                FloatingAddGoalButton {
                    firstGoalGuidanceStep = 0
                    if levelUpStoreKitPaywallEnabled, !isPro, state.activeGoals.count >= 3 {
                        isShowingPaywall = true
                    } else {
                        isShowingCreateGoal = true
                    }
                }
                .overlay(alignment: .top) {
                    if firstGoalGuidanceStep == 2 {
                        VStack(spacing: 8) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(LevelUpColor.glassText)
                        }
                        .offset(y: -42)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .overlay {
                    if firstGoalGuidanceStep == 2 {
                        Capsule(style: .continuous)
                            .stroke(.white, lineWidth: 2)
                            .shadow(color: .white.opacity(0.52), radius: 14)
                            .padding(-8)
                            .allowsHitTesting(false)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            if firstGoalGuidanceStep == 1 {
                firstGoalGuidanceStep = 2
            }
        }
        .background {
            LevelUpAppBackground()
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isShowingCreateGoal) {
            CreateGoalScreen { goal in
                Task {
                    await state.addGoal(goal)
                    selectedStatus = .active
                    isShowingCreateGoal = false
                }
            } onCancel: {
                isShowingCreateGoal = false
            }
        }
        .fullScreenCover(item: $editingGoal) { goal in
            CreateGoalScreen(initialGoal: goal) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    editingGoal = nil
                }
            } onCancel: {
                editingGoal = nil
            }
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
        .fullScreenCover(item: $selectedGoal) { goal in
            GoalDetailScreen(
                goal: goal,
                tasks: state.tasks.filter { $0.goalId == goal.id }
            ) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    selectedGoal = nil
                }
            } onToggleTask: { task in
                Task {
                    await state.toggleTask(task)
                }
            } onComplete: {
                Task {
                    if goal.completed {
                        await state.restoreGoal(goal.id)
                    } else {
                        await state.completeGoal(goal.id)
                    }
                    selectedGoal = nil
                }
            } onDelete: {
                Task {
                    await state.deleteGoal(goal.id)
                    selectedGoal = nil
                }
            } onClose: {
                selectedGoal = nil
            }
        }
    }

    private func count(for status: GoalsStatusFilter) -> Int {
        switch status {
        case .active:
            return state.activeGoals.count
        case .completed:
            return state.completedGoals.count
        }
    }

    private var goalGridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: goalCardGridSpacing),
            GridItem(.flexible(), spacing: goalCardGridSpacing)
        ]
    }
}

private struct GoalDropDelegate: DropDelegate {
    let targetGoal: Goal
    let visibleGoals: [Goal]
    @Binding var draggedGoalId: String?
    let onMove: ([Goal]) -> Void

    func dropEntered(info: DropInfo) {
        guard let draggedGoalId,
              draggedGoalId != targetGoal.id,
              let fromIndex = visibleGoals.firstIndex(where: { $0.id == draggedGoalId }),
              let toIndex = visibleGoals.firstIndex(where: { $0.id == targetGoal.id }) else { return }

        var reordered = visibleGoals
        let moved = reordered.remove(at: fromIndex)
        reordered.insert(moved, at: toIndex)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            onMove(reordered)
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedGoalId = nil
        return true
    }
}

private struct GoalGlassCard: View {
    let goal: Goal

    var body: some View {
        ZStack(alignment: .bottom) {
            RingProgressView(
                progress: goal.progress,
                label: "\(Int((goal.progress * 100).rounded()))%",
                color: progressColor,
                size: 82,
                trackColor: progressColor.opacity(0.12),
                labelColor: progressColor,
                lineWidth: 4,
                labelFont: .system(size: 18, weight: .regular)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, 2)
            .padding(.bottom, 6)
            .zIndex(0)

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 8) {
                    GoalCardCategoryPill(label: goal.category, isDarkCard: isDarkCard)
                    Spacer(minLength: 4)
                    Text(deadlineText)
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundStyle(textColor.opacity(0.58))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }

                Text(goal.title)
                    .font(.system(size: 19, weight: .semibold))
                    .tracking(-0.45)
                    .foregroundStyle(textColor)
                    .lineLimit(3)
                    .minimumScaleFactor(0.66)

                Spacer(minLength: 0)
            }
            .zIndex(1)
        }
        .padding(12)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(goalCardBackground.opacity(0.72), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(goalBorderColor, lineWidth: goal.tintHex == 0xFFFFFF ? 1.4 : 0)
        )
        .shadow(color: .black.opacity(0.08), radius: 20, y: 10)
    }

    private var deadlineText: String {
        let trimmedTimeline = goal.timeline.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTimeline.isEmpty { return trimmedTimeline }
        if let dueDate = goal.milestones.compactMap({ $0.dueDate }).max() {
            return dueDate.formatted(date: .abbreviated, time: .omitted)
        }
        return "No deadline"
    }

    private var goalCardBackground: Color {
        if goal.tintHex == 0xFFFFFF { return .white }
        guard let tintHex = goal.tintHex else { return .white }
        return Color(hex: UInt32(tintHex))
    }

    private var isDarkCard: Bool {
        goal.tintHex == 0x000000 || goal.tintHex == 0x373737
    }

    private var textColor: Color {
        isDarkCard ? .white : LevelUpColor.ink
    }

    private var progressColor: Color {
        isDarkCard ? .white : .black
    }

    private var goalBorderColor: Color {
        goal.tintHex == 0xFFFFFF ? .black.opacity(0.75) : .clear
    }
}

private struct GoalSwipeCard: View {
    let goal: Goal
    let onOpen: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                actionButton(systemName: "pencil", background: .white.opacity(0.72), foreground: LevelUpColor.ink.opacity(0.86), accessibility: "Edit goal") {
                    closeActions()
                    onEdit()
                }

                actionButton(systemName: "trash", background: LevelUpColor.destructive.opacity(0.88), foreground: LevelUpColor.glassText, accessibility: "Delete goal") {
                    closeActions()
                    onDelete()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .opacity(isShowingActions || dragOffset < -12 ? 1 : 0)

            Button(action: onOpen) {
                GoalGlassCard(goal: goal)
            }
            .buttonStyle(.plain)
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -88)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 88, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -54 {
                            dragOffset = -88
                            isShowingActions = true
                        } else {
                            closeActions()
                        }
                    }
                }
        )
    }

    private func actionButton(systemName: String, background: Color, foreground: Color, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: 44)
                .frame(maxHeight: .infinity)
                .background(background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }

    private func closeActions() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
            dragOffset = 0
            isShowingActions = false
        }
    }
}

private struct GoalCardCategoryPill: View {
    let label: String
    var isDarkCard = false

    var body: some View {
        Text(label.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(0.8)
            .foregroundStyle(isDarkCard ? .white.opacity(0.84) : LevelUpColor.ink.opacity(0.72))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isDarkCard ? .white.opacity(0.12) : .white.opacity(0.48), in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .stroke(isDarkCard ? .white.opacity(0.24) : .black.opacity(0.08), lineWidth: 0.8)
            )
    }
}

private struct FloatingAddGoalButton: View {
    let action: () -> Void

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                Button(action: action) {
                    Text("Add new goal")
                        .font(LevelUpFont.body2Emphasized())
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.glassProminent)
                .tint(.white.opacity(0.36))
                .foregroundStyle(LevelUpColor.ink)
                .controlSize(.large)
            } else {
                Button(action: action) {
                    Text("Add new goal")
                        .font(LevelUpFont.body2Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                        .background(.white.opacity(0.24), in: Capsule(style: .continuous))
                        .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 10)
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityLabel("Add new goal")
    }
}

private struct LevelUpPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("level_up_is_pro") private var isPro = false
    @State private var selectedPlan = "annual"
    @State private var promoCode = ""
    @State private var promoMessage = ""
    @State private var isPurchasing = false
    @State private var storeProducts: [String: Product] = [:]

    private var paywallAccentGradient: LinearGradient {
        LinearGradient(
            colors: [
                LevelUpColor.sage,
                Color(red: 92 / 255, green: 128 / 255, blue: 82 / 255),
                Color(red: 140 / 255, green: 170 / 255, blue: 132 / 255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                paywallHeader
                    .padding(.horizontal, 26)

                Spacer(minLength: 6)

                paywallPlansVisual
                    .padding(.horizontal, 26)

                Spacer(minLength: 6)

                paywallBottomOptions
                    .padding(.horizontal, 26)
                    .padding(.bottom, 24)
            }
        }
        .task {
            await loadPaywallProducts()
        }
    }

    private var paywallHeader: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 62)

            VStack(alignment: .leading, spacing: 18) {
                (Text("Level up\n") + Text("your potential.").italic())
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .lineSpacing(-1)
                    .foregroundStyle(LevelUpColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }.padding(.top, 24)
        }
    }




    private var paywallPlansVisual: some View {
        VStack(spacing: 34) {
            HStack(spacing: 10) {
                BundledImage(name: "levelup_logo", contentMode: .fit)
                    .frame(width: 128, height: 42)

                Text("PRO")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(paywallAccentGradient, in: Capsule(style: .continuous))
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 17) {
                paywallFeature("Unlimited goals", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("AI Features", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("In-app notifications", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("AI Coach Lucy", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
                paywallFeature("Advanced Statistics", systemImage: "checkmark", color: LevelUpColor.ink.opacity(0.78), isIncluded: true)
            }
            .frame(maxWidth: 300, alignment: .leading)
            .padding(.leading, 34)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 285)
    }

    private var paywallBottomOptions: some View {
        VStack(spacing: 7) {
            Text("CHOOSE YOUR PLAN")
                .font(LevelUpFont.eyebrow())
                .tracking(2.4)
                .foregroundStyle(LevelUpColor.muted)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(spacing: 8) {
                planOption(
                    title: "Annual",
                    subtitle: "Billed yearly",
                    price: annualDisplayPrice,
                    detail: annualMonthlyEquivalentText,
                    badge: annualSavingsBadge,
                    id: "annual"
                )
                planOption(
                    title: "Monthly",
                    subtitle: "Billed monthly",
                    price: monthlyDisplayPrice,
                    detail: monthlyDetailText,
                    badge: nil,
                    id: "monthly"
                )
            }

            if promoMessage.isEmpty == false {
                Text(promoMessage)
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task { await purchaseSelectedPlan() }
            } label: {
                Text(isPurchasing ? "Opening Apple Pay..." : "Continue with Pro")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        .black,
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
            }
            .padding(.top, 20)
            .buttonStyle(.plain)
            .disabled(isPurchasing)

        }
    }

    private func applyPromoCode() {
        let normalized = promoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard normalized == levelUpTestPromoCode else {
            promoMessage = "Code not found."
            return
        }

        isPro = true
        promoMessage = "Code applied. Pro unlocked for testing."
        dismiss()
    }

    private var selectedStoreKitProductId: String {
        selectedPlan == "annual" ? levelUpAnnualProductId : levelUpMonthlyProductId
    }

    private var annualProduct: Product? {
        storeProducts[levelUpAnnualProductId]
    }

    private var monthlyProduct: Product? {
        storeProducts[levelUpMonthlyProductId]
    }

    private var annualDisplayPrice: String {
        annualProduct?.displayPrice ?? "$39.99"
    }

    private var monthlyDisplayPrice: String {
        monthlyProduct?.displayPrice ?? "$5.99"
    }

    private var monthlyDetailText: String {
        "/month"
    }

    private var annualMonthlyEquivalentText: String {
        let monthlyEquivalent = (annualProduct?.price ?? Decimal(999)) / Decimal(12)
        if let annualProduct {
            return "\(annualProduct.priceFormatStyle.format(monthlyEquivalent))/month"
        }
        return "\(localizedCurrency(monthlyEquivalent))/month"
    }

    private var annualSavingsBadge: String {
        let annual = annualProduct?.price ?? Decimal(999)
        let monthly = monthlyProduct?.price ?? Decimal(149)
        let yearlyMonthlyTotal = monthly * Decimal(12)
        guard yearlyMonthlyTotal > 0 else { return "Save 44%" }

        let savedFraction = max(Decimal(0), Decimal(1) - (annual / yearlyMonthlyTotal))
        let percent = NSDecimalNumber(decimal: savedFraction * Decimal(100)).rounding(accordingToBehavior: nil).intValue
        return "Save \(percent)%"
    }

    private func loadPaywallProducts() async {
        do {
            let products = try await Product.products(for: [levelUpAnnualProductId, levelUpMonthlyProductId])
            storeProducts = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
        } catch {
            storeProducts = [:]
        }
    }

    private func localizedCurrency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = .current
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0

        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "\(NSDecimalNumber(decimal: value))"
    }

    private func purchaseSelectedPlan() async {
        guard isPurchasing == false else { return }
        isPurchasing = true
        promoMessage = ""
        defer { isPurchasing = false }

        do {
            guard let product = try await Product.products(for: [selectedStoreKitProductId]).first else {
                promoMessage = "This subscription is not available yet. Check the product ID in App Store Connect."
                return
            }

            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    isPro = true
                    dismiss()
                case .unverified:
                    promoMessage = "Purchase could not be verified."
                }
            case .pending:
                promoMessage = "Purchase is pending approval."
            case .userCancelled:
                promoMessage = ""
            @unknown default:
                promoMessage = "Purchase could not be completed."
            }
        } catch {
            promoMessage = "Purchase is not available right now."
        }
    }

    private func planSummaryCard(title: String, headline: String, subtitle: String, included: [String], excluded: [String], isHighlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(title)
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.7)
                    .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                if isHighlighted {
                    Text("Most popular")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(LevelUpColor.sage.opacity(0.24), in: Capsule(style: .continuous))
                }
            }

            Circle()
                .fill(.white.opacity(0.36))
                .frame(width: 58, height: 58)
                .overlay {
                    Image(systemName: isHighlighted ? "star.fill" : "leaf")
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(headline)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(LevelUpColor.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(LevelUpColor.muted)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }

            VStack(alignment: .leading, spacing: 11) {
                ForEach(included, id: \.self) { item in
                    paywallFeature(item, systemImage: "checkmark.circle.fill", color: LevelUpColor.ink.opacity(0.76), isIncluded: true)
                }
                ForEach(excluded, id: \.self) { item in
                    paywallFeature(item, systemImage: "xmark.circle.fill", color: .gray.opacity(0.48), isIncluded: false)
                }
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(isHighlighted ? .white.opacity(0.24) : .white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.74), lineWidth: 1))
    }

    private func paywallFeature(_ text: String, systemImage: String, color: Color, isIncluded: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 18)
            Text(text)
                .font(.system(size: 18, weight: isIncluded ? .semibold : .regular))
                .foregroundStyle(isIncluded ? LevelUpColor.ink : LevelUpColor.muted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func planOption(title: String, subtitle: String, price: String, detail: String, badge: String?, id: String) -> some View {
        Button {
            selectedPlan = id
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                        if let badge {
                            Text(badge)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(paywallAccentGradient, in: Capsule(style: .continuous))
                                .offset(x: 4)
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(LevelUpColor.muted)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(price)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                    if detail.isEmpty == false {
                        Text(detail)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(LevelUpColor.muted)
                    }
                }

                Image(systemName: selectedPlan == id ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(selectedPlan == id ? LevelUpColor.ink.opacity(0.78) : LevelUpColor.muted.opacity(0.42))
                    .padding(.leading, 8)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(selectedPlan == id ? 0.22 : 0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selectedPlan == id ? LevelUpColor.sage : LevelUpColor.sage.opacity(0.35), lineWidth: selectedPlan == id ? 2 : 1)
                    .shadow(color: selectedPlan == id ? .white.opacity(0.62) : .clear, radius: 8)
            )
            .shadow(color: selectedPlan == id ? .white.opacity(0.24) : .clear, radius: 18, y: 0)
        }
        .buttonStyle(.plain)
    }
}

private struct CategoryPill: View {
    let label: String

    var body: some View {
        Text(label.uppercased())
            .font(LevelUpFont.pill())
            .tracking(1)
            .foregroundStyle(LevelUpColor.ink.opacity(0.74))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.white.opacity(0.16), in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .stroke(.white.opacity(0.68), lineWidth: 1)
            )
    }
}

private enum TaskScheduleMode: String, CaseIterable, Identifiable {
    case oneTime = "One time"
    case daily = "Every day"
    case weekdays = "Selected days"

    var id: String { rawValue }
}

private struct DailyTaskCreation {
    let newGoal: Goal?
    let tasks: [DailyTask]
}

private struct GoalTaskDraft: Identifiable {
    var id = UUID().uuidString
    var title = ""
    var subtitle = ""
    var scheduleMode: TaskScheduleMode = .oneTime
    var dueDate = Date()
    var hasSpecificTime = false
    var taskTime = Date()
    var repeatWeekdays: Set<Int> = []
    var completed = false
}

private struct LevelUpSwitchControl: View {
    let isOn: Bool

    var body: some View {
        Capsule(style: .continuous)
            .fill(isOn ? LevelUpColor.ink.opacity(0.92) : Color.black.opacity(0.26))
            .frame(width: 58, height: 32)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(.white)
                    .frame(width: 28, height: 28)
                    .padding(2)
                    .shadow(color: .black.opacity(0.12), radius: 2, x: 0, y: 1)
            }
            .overlay(
                Capsule(style: .continuous)
                    .stroke(.white.opacity(0.38), lineWidth: 1)
            )
            .animation(.spring(response: 0.22, dampingFraction: 0.88), value: isOn)
    }
}

private struct WeekdaySelectionRow: View {
    @Binding var selectedWeekdays: Set<Int>
    private let weekdays = [(1, "M"), (2, "T"), (3, "W"), (4, "T"), (5, "F"), (6, "S"), (7, "S")]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(weekdays, id: \.0) { weekday, label in
                Button {
                    if selectedWeekdays.contains(weekday) {
                        selectedWeekdays.remove(weekday)
                    } else {
                        selectedWeekdays.insert(weekday)
                    }
                } label: {
                    Text(label)
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(selectedWeekdays.contains(weekday) ? .white : LevelUpColor.ink)
                        .frame(width: 34, height: 34)
                        .background(
                            selectedWeekdays.contains(weekday) ? LevelUpColor.sage : LevelUpColor.cream,
                            in: Circle()
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct AddTaskScreen: View {
    let selectedDate: Date
    let goals: [Goal]
    let lifeAreas: [String]
    let onSave: (DailyTaskCreation) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var subtitle = ""
    @State private var selectedGoalId = ""
    @State private var newGoalTitle = ""
    @State private var category = "Health"
    @State private var plannedFor: Date
    @State private var hasTaskTime = false
    @State private var taskTime: Date
    @State private var hasTaskEndTime = false
    @State private var taskEndTime: Date
    @State private var repeatEndDate: Date
    @State private var scheduleMode: TaskScheduleMode = .oneTime
    @State private var repeatWeekdays: Set<Int> = []
    @State private var validationMessage = ""

    private let noGoalId = "__no_goal__"
    private let newGoalId = "__new_goal__"
    private let isTaskEndTimeUIVisible = false
    private var categories: [String] {
        uniqueLifeAreas(lifeAreas + ["Health", "Finance", "Personal", "Career", "Relationships"] + goals.map(\.category))
    }

    init(
        selectedDate: Date,
        goals: [Goal],
        lifeAreas: [String],
        onSave: @escaping (DailyTaskCreation) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.selectedDate = selectedDate
        self.goals = goals
        self.lifeAreas = lifeAreas
        self.onSave = onSave
        self.onCancel = onCancel
        _plannedFor = State(initialValue: selectedDate)
        _taskTime = State(initialValue: Date())
        _taskEndTime = State(initialValue: Date())
        _repeatEndDate = State(initialValue: Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate)
        _selectedGoalId = State(initialValue: "__no_goal__")
        _category = State(initialValue: lifeAreas.first ?? goals.first?.category ?? "Health")
    }

    private func uniqueLifeAreas(_ values: [String]) -> [String] {
        var seen: [String] = []
        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.isEmpty == false else { continue }
            if seen.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) == false {
                seen.append(trimmed)
            }
        }
        return seen
    }

    private var goalsForSelectedCategory: [Goal] {
        goals.filter { $0.category.caseInsensitiveCompare(category) == .orderedSame }
    }

    private func ensureGoalMatchesCategory() {
        guard selectedGoalId != noGoalId && selectedGoalId != newGoalId else { return }
        if goalsForSelectedCategory.contains(where: { $0.id == selectedGoalId }) == false {
            selectedGoalId = noGoalId
        }
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenCloseSaveHeader(title: "Add daily task", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Task title")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            TextField("Read a book", text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
/*
                            TextField("Description", text: $subtitle)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
*/
                            Text("Life area")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LifeAreaSelectionPills(categories: categories, selected: $category)
                                .onChange(of: category) { _, _ in
                                    ensureGoalMatchesCategory()
                                }

                            Picker("Goal", selection: $selectedGoalId) {
                                Text("No goal").tag(noGoalId)
                                if goalsForSelectedCategory.isEmpty == false {
                                    ForEach(goalsForSelectedCategory) { goal in
                                        Text(goal.title).tag(goal.id)
                                    }
                                }
                                Text("Create new goal").tag(newGoalId)
                            }
                            .pickerStyle(.menu)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .onChange(of: selectedGoalId) { _, newValue in
                                if let goal = goals.first(where: { $0.id == newValue }) {
                                    category = goal.category
                                }
                            }

                            if selectedGoalId == newGoalId {
                                TextField("New goal name", text: $newGoalTitle)
                                    .font(LevelUpFont.body1())
                                    .textInputAutocapitalization(.sentences)
                                    .padding(14)
                                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }

                            DatePicker("Date", selection: $plannedFor, displayedComponents: .date)
                                .font(LevelUpFont.body1())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            Toggle("Set specific time", isOn: $hasTaskTime)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)

                            if hasTaskTime {
                                DatePicker("Start time", selection: $taskTime, displayedComponents: .hourAndMinute)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)

                                if isTaskEndTimeUIVisible {
                                    Toggle("Set end time", isOn: $hasTaskEndTime)
                                        .font(LevelUpFont.body1Emphasized())
                                        .foregroundStyle(LevelUpColor.ink)
                                        .tint(LevelUpColor.ink)

                                    if hasTaskEndTime {
                                        DatePicker("End time", selection: $taskEndTime, displayedComponents: .hourAndMinute)
                                            .font(LevelUpFont.body1())
                                            .foregroundStyle(LevelUpColor.ink)
                                            .tint(LevelUpColor.ink)
                                    }
                                }
                            }

                            Picker("Schedule", selection: $scheduleMode) {
                                ForEach(TaskScheduleMode.allCases) { mode in
                                    Text(mode.rawValue).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)

                            if scheduleMode == .weekdays {
                                WeekdaySelectionRow(selectedWeekdays: $repeatWeekdays)
                            }

                            if scheduleMode != .oneTime {
                                DatePicker("Ends on", selection: $repeatEndDate, in: plannedFor..., displayedComponents: .date)
                                    .font(LevelUpFont.body1())
                                    .foregroundStyle(LevelUpColor.ink)
                                    .tint(LevelUpColor.ink)
                            }

                            if validationMessage.isEmpty == false {
                                Text(validationMessage)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.destructive)
                            }
                        }
                    }

                    PrimaryGlassSaveButton(title: "Create task", action: save)
                }
                .padding(22)
                .padding(.bottom, 40)
            }
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanTitle.isEmpty == false else {
            validationMessage = "Add a task title first."
            return
        }
        if scheduleMode == .weekdays && repeatWeekdays.isEmpty {
            validationMessage = "Choose at least one repeat day."
            return
        }
        let selectedGoal = goals.first(where: { $0.id == selectedGoalId })
        let cleanGoalTitle = newGoalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if selectedGoalId == newGoalId && cleanGoalTitle.isEmpty {
            validationMessage = "Add a new goal name or choose No goal."
            return
        }

        let createdGoalId = UUID().uuidString
        let goalId = selectedGoal?.id ?? (selectedGoalId == newGoalId ? createdGoalId : nil)
        let weekdays = scheduleMode == .daily ? Array(1...7) : repeatWeekdays.sorted()
        let baseDates = scheduleMode == .oneTime
            ? [Calendar.current.startOfDay(for: plannedFor)]
            : scheduledDates(start: plannedFor, end: repeatEndDate, weekdays: weekdays)
        let dates = hasTaskTime ? baseDates.map { dateByApplyingTaskTime(from: taskTime, to: $0) } : baseDates
        guard dates.isEmpty == false else {
            validationMessage = "Choose a repeat end date that includes at least one task day."
            return
        }
        let groupId = dates.count > 1 ? "manual_\(UUID().uuidString)" : nil
        let cleanSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let createdTasks = dates.enumerated().map { index, date in
            DailyTask(
                id: UUID().uuidString,
                title: cleanTitle,
                subtitle: cleanSubtitle,
                category: selectedGoal?.category ?? category,
                completed: false,
                goalId: goalId,
                plannedFor: date,
                dueDate: date,
                repeatGroupId: groupId,
                repeatIndex: index + 1,
                repeatTotal: dates.count,
                repeatWeekdays: weekdays,
                completedAt: nil,
                endTime: hasTaskTime && hasTaskEndTime ? dateByApplyingTaskTime(from: taskEndTime, to: Calendar.current.startOfDay(for: date)) : nil
            )
        }

        let newGoal: Goal?
        if selectedGoalId == newGoalId {
            let deadline = dates.last ?? plannedFor
            newGoal = Goal(
                id: createdGoalId,
                category: category,
                title: cleanGoalTitle,
                detail: cleanTitle,
                progress: 0,
                vision: "",
                timeline: deadline.formatted(date: .abbreviated, time: .omitted),
                completed: false,
                milestones: [
                    Milestone(
                        id: UUID().uuidString,
                        title: cleanTitle,
                        subtitle: cleanSubtitle,
                        completed: false,
                        dueDate: deadline,
                        repeatsDaily: scheduleMode == .daily,
                        repeatWeekdays: scheduleMode == .weekdays ? weekdays : []
                    )
                ],
                startedAt: Date(),
                completedAt: nil,
                paused: false
            )
        } else {
            newGoal = nil
        }
        onSave(DailyTaskCreation(newGoal: newGoal, tasks: createdTasks))
    }

    private func scheduledDates(start: Date, end: Date, weekdays: [Int]) -> [Date] {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: start)
        let normalizedEnd = calendar.startOfDay(for: end)
        guard weekdays.isEmpty == false else { return [normalized] }
        let selected = Set(weekdays)
        var dates: [Date] = []
        var cursor = normalized
        while cursor <= normalizedEnd {
            let systemWeekday = calendar.component(.weekday, from: cursor)
            let mondayBasedWeekday = systemWeekday == 1 ? 7 : systemWeekday - 1
            if selected.contains(mondayBasedWeekday) {
                dates.append(cursor)
            }
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor.addingTimeInterval(86_400)
        }
        return dates
    }
}

private struct ScreenCloseSaveHeader: View {
    let title: String
    let onClose: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .buttonStyle(.plain)

                Spacer()

                Button("Save", action: onSave)
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.ink)
            }

            Text(title)
                .font(LevelUpFont.titleLarge())
                .foregroundStyle(LevelUpColor.ink)
        }
        .padding(.top, 22)
    }
}

private struct PrimaryGlassSaveButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(.black, in: Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct CreateGoalScreen: View {
    @EnvironmentObject private var state: LevelUpAppState
    @AppStorage("level_up_is_pro") private var isPro = false
    let initialGoal: Goal?
    let onSave: (Goal) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var category = "Health"
    @State private var deadline = Calendar.current.startOfDay(for: Date())
    @State private var taskDrafts: [GoalTaskDraft] = []
    @State private var validationMessage = ""
    @State private var didHydrate = false
    @State private var isShowingAiOptions = false
    @State private var isShowingPaywall = false
    @State private var isGeneratingAiPlan = false
    @State private var selectedGoalTintHex: Int? = nil

    private let defaultCategories = ["Health", "Finance", "Personal", "Career", "Relationships"]

    private var availableCategories: [String] {
        let selectedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

        let source = selectedAreas.isEmpty ? defaultCategories : selectedAreas
        var ordered = defaultCategories.filter { source.contains($0) }
        ordered.append(contentsOf: source.filter { area in
            ordered.contains(where: { $0.caseInsensitiveCompare(area) == .orderedSame }) == false
        }.sorted())

        let currentCategory = initialGoal?.category ?? category
        if currentCategory.isEmpty == false,
           ordered.contains(where: { $0.caseInsensitiveCompare(currentCategory) == .orderedSame }) == false {
            ordered.append(currentCategory)
        }

        return ordered.isEmpty ? defaultCategories : ordered
    }

    private var goalDeadlineRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let selectedDeadline = calendar.startOfDay(for: deadline)
        let earliestTaskDate = taskDrafts
            .map { calendar.startOfDay(for: $0.dueDate) }
            .min() ?? selectedDeadline
        let latestAllowedDate = calendar.date(byAdding: .year, value: 10, to: today) ?? today
        let lowerBound = [today, selectedDeadline, earliestTaskDate].min() ?? today
        let upperBound = [latestAllowedDate, selectedDeadline].max() ?? latestAllowedDate
        return lowerBound...upperBound
    }

    private func taskDueDateRange(for index: Int) -> ClosedRange<Date> {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let selectedTaskDate = taskDrafts.indices.contains(index)
            ? calendar.startOfDay(for: taskDrafts[index].dueDate)
            : calendar.startOfDay(for: deadline)
        let deadlineDate = calendar.startOfDay(for: deadline)
        let lowerBound = [today, selectedTaskDate, deadlineDate].min() ?? today
        let upperBound = [today, selectedTaskDate, deadlineDate].max() ?? deadlineDate
        return lowerBound...upperBound
    }

    init(initialGoal: Goal? = nil, onSave: @escaping (Goal) -> Void, onCancel: @escaping () -> Void) {
        self.initialGoal = initialGoal
        self.onSave = onSave
        self.onCancel = onCancel
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Spacer()
                        Button {
                            onCancel()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 44)

                    Text(initialGoal == nil ? "Add new goal" : "Edit goal")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 18)

                    Text("Turn one intention into clear daily action.")
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, -14)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 10)

                    VStack(alignment: .leading, spacing: 16) {
                            Text("Goal name")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            TextField("Run 5 km", text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.50), lineWidth: 1))

                            Text("Life area")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LifeAreaSelectionPills(categories: availableCategories, selected: $category)
                            .onAppear(perform: ensureValidCategory)
                            .onChange(of: state.user.areaVisions) { _ in
                                ensureValidCategory()
                            }

                            DatePicker("Deadline", selection: $deadline, in: goalDeadlineRange, displayedComponents: .date)
                                .font(LevelUpFont.body1())
                                .tint(LevelUpColor.ink)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                            Divider()
                                .overlay(.white.opacity(0.42))
                                .padding(.vertical, 2)

                            Text("Card color")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            LazyVGrid(columns: levelUpCardColorGridColumns, spacing: levelUpCardColorGridSpacing) {
                                ForEach(levelUpCardColorOptions) { option in
                                    Button {
                                        selectedGoalTintHex = option.hex
                                    } label: {
                                        Circle()
                                            .fill(option.color)
                                            .frame(width: levelUpCardColorSwatchSize, height: levelUpCardColorSwatchSize)
                                            .overlay(
                                                Circle()
                                                    .stroke(isTintSelected(option.hex, selectedGoalTintHex) ? LevelUpColor.ink : .white.opacity(0.82), lineWidth: isTintSelected(option.hex, selectedGoalTintHex) ? 2 : 1)
                                            )
                                            .overlay {
                                                if isTintSelected(option.hex, selectedGoalTintHex) {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 10, weight: .bold))
                                                        .foregroundStyle(isLightTint(option.hex) ? LevelUpColor.ink : .white)
                                                }
                                            }
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(option.name)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .center)

                            taskPlanSection

                            if validationMessage.isEmpty == false {
                                Text(validationMessage)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.destructive)
                            }
                    }

                    PrimaryGlassSaveButton(title: initialGoal == nil ? "Create goal" : "Save changes", action: save)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
        }
        .onAppear(perform: hydrateIfNeeded)
        .sheet(isPresented: $isShowingAiOptions) {
            AiPlanOptionsSheet { selectedDate, hasSpecificTime, selectedTime, scheduleMode, weekdays in
                isShowingAiOptions = false
                generateAiPlan(
                    selectedDate: selectedDate,
                    hasSpecificTime: hasSpecificTime,
                    selectedTime: selectedTime,
                    scheduleMode: scheduleMode,
                    weekdays: weekdays
                )
            } onCancel: {
                isShowingAiOptions = false
            }
            .presentationDetents([.height(520)])
            .presentationBackground(.ultraThinMaterial)
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private var taskPlanSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Task plan")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.5)
                    .foregroundStyle(LevelUpColor.muted)
                Spacer()
                Button {
                    if isPro || !levelUpStoreKitPaywallEnabled {
                        isShowingAiOptions = true
                    } else {
                        isShowingPaywall = true
                    }
                } label: {
                    Label(isGeneratingAiPlan ? "Drafting..." : "Generate with AI", systemImage: "sparkles")
                        .font(LevelUpFont.captionEmphasized())
                        .foregroundStyle(LevelUpColor.ink)
                }
                .buttonStyle(.bordered)
                .disabled(isGeneratingAiPlan)
            }

            VStack(alignment: .leading, spacing: 14) {
                Button {
                    setTaskPlanEnabled(taskDrafts.isEmpty)
                } label: {
                    HStack(spacing: 12) {
                        Text("Add Task")
                            .font(LevelUpFont.body1Emphasized())
                            .foregroundStyle(LevelUpColor.ink)

                        Spacer()

                        LevelUpSwitchControl(isOn: taskDrafts.isEmpty == false)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add Task")
                .accessibilityValue(taskDrafts.isEmpty ? "Off" : "On")

                if taskDrafts.isEmpty == false {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(taskDrafts.indices), id: \.self) { index in
                            taskDraftEditor(index)
                        }

                        Button {
                            taskDrafts.append(GoalTaskDraft(dueDate: deadline))
                        } label: {
                            Label("Add another task", systemImage: "plus.circle")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(.white.opacity(0.34), in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.54), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func setTaskPlanEnabled(_ isEnabled: Bool) {
        withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
            if isEnabled {
                taskDrafts = taskDrafts.isEmpty ? [GoalTaskDraft(dueDate: deadline)] : taskDrafts
            } else {
                taskDrafts.removeAll()
            }
        }
    }

    private func taskDraftEditor(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Task \(index + 1)")
                    .font(LevelUpFont.captionEmphasized())
                    .foregroundStyle(LevelUpColor.muted)
                Spacer()
                Button {
                    taskDrafts.remove(at: index)
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(LevelUpColor.destructive)
                }
                .buttonStyle(.plain)
            }

            TextField("Task title", text: $taskDrafts[index].title)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.sentences)
                .padding(14)
                .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            TextField("Description", text: $taskDrafts[index].subtitle)
                .font(LevelUpFont.body1())
                .textInputAutocapitalization(.sentences)
                .padding(14)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Picker("Task schedule", selection: $taskDrafts[index].scheduleMode) {
                ForEach(TaskScheduleMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if taskDrafts[index].scheduleMode == .oneTime {
                DatePicker("Task date", selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            } else if taskDrafts[index].scheduleMode == .daily {
                DatePicker("Ends on", selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            } else if taskDrafts[index].scheduleMode == .weekdays {
                WeekdaySelectionRow(selectedWeekdays: $taskDrafts[index].repeatWeekdays)
                DatePicker("Ends on", selection: $taskDrafts[index].dueDate, in: taskDueDateRange(for: index), displayedComponents: .date)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
            }

            Button {
                withAnimation(.spring(response: 0.22, dampingFraction: 0.88)) {
                    taskDrafts[index].hasSpecificTime.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Text("Set specific time")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)

                    Spacer()

                    LevelUpSwitchControl(isOn: taskDrafts[index].hasSpecificTime)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Set specific time")
            .accessibilityValue(taskDrafts[index].hasSpecificTime ? "On" : "Off")

            if taskDrafts[index].hasSpecificTime {
                DatePicker("Task time", selection: $taskDrafts[index].taskTime, displayedComponents: .hourAndMinute)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.ink)
                    .tint(LevelUpColor.ink)
                    .padding(12)
                    .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            }
        }
        .padding(14)
        .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.white.opacity(0.40), lineWidth: 1))
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func ensureValidCategory() {
        guard availableCategories.contains(category) == false else { return }
        category = initialGoal?.category ?? availableCategories.first ?? "Health"
    }

    private func dueDate(for draft: GoalTaskDraft) -> Date {
        let calendar = Calendar.current
        let draftDay = calendar.startOfDay(for: draft.dueDate)
        let deadlineDay = calendar.startOfDay(for: deadline)
        let clampedDay = min(draftDay, deadlineDay)
        guard draft.hasSpecificTime else { return clampedDay }
        return dateByApplyingTaskTime(from: draft.taskTime, to: clampedDay)
    }

    private func save() {
        ensureValidCategory()
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanTitle.isEmpty == false else {
            validationMessage = "Add a goal name first."
            return
        }
        if taskDrafts.contains(where: { $0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            validationMessage = "Add a title for every task."
            return
        }
        if taskDrafts.contains(where: { $0.scheduleMode == .weekdays && $0.repeatWeekdays.isEmpty }) {
            validationMessage = "Choose at least one repeat day."
            return
        }

        let existingMilestones = Dictionary(uniqueKeysWithValues: (initialGoal?.milestones ?? []).map { ($0.id, $0) })
        let milestones = taskDrafts.map { draft in
            let existing = existingMilestones[draft.id]
            return Milestone(
                id: draft.id,
                title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
                subtitle: draft.subtitle.trimmingCharacters(in: .whitespacesAndNewlines),
                completed: existing?.completed ?? draft.completed,
                dueDate: dueDate(for: draft),
                repeatsDaily: draft.scheduleMode == .daily,
                repeatWeekdays: draft.scheduleMode == .weekdays ? draft.repeatWeekdays.sorted() : []
            )
        }
        let firstTaskTitle = milestones.first?.title ?? "Not started"
        let goal = Goal(
            id: initialGoal?.id ?? UUID().uuidString,
            category: category,
            title: cleanTitle,
            detail: firstTaskTitle,
            progress: initialGoal?.progress ?? 0,
            vision: initialGoal?.vision ?? "",
            timeline: deadline.formatted(date: .abbreviated, time: .omitted),
            completed: initialGoal?.completed ?? false,
            milestones: milestones,
            startedAt: initialGoal?.startedAt,
            completedAt: initialGoal?.completedAt,
            paused: initialGoal?.paused ?? false,
            tintHex: selectedGoalTintHex
        )
        onSave(goal)
    }

    private func hydrateIfNeeded() {
        guard didHydrate == false, let initialGoal else { return }
        didHydrate = true
        title = initialGoal.title
        category = initialGoal.category
        selectedGoalTintHex = initialGoal.tintHex
        if let dueDate = initialGoal.milestones.compactMap(\.dueDate).max() {
            deadline = dueDate
        }
        taskDrafts = initialGoal.milestones.map { milestone in
            GoalTaskDraft(
                id: milestone.id,
                title: milestone.title,
                subtitle: milestone.subtitle,
                scheduleMode: milestone.repeatsDaily ? .daily : (milestone.repeatWeekdays.isEmpty ? .oneTime : .weekdays),
                dueDate: milestone.dueDate ?? deadline,
                hasSpecificTime: hasSpecificTaskTime(milestone.dueDate),
                taskTime: milestone.dueDate ?? Date(),
                repeatWeekdays: Set(milestone.repeatWeekdays),
                completed: milestone.completed
            )
        }
        if taskDrafts.isEmpty {
            taskDrafts = []
        }
    }

    private func generateAiPlan(
        selectedDate: Date,
        hasSpecificTime: Bool,
        selectedTime: Date,
        scheduleMode: TaskScheduleMode,
        weekdays: [Int]
    ) {
        isGeneratingAiPlan = true
        validationMessage = ""
        let selectedWeekdays = scheduleMode == .weekdays ? weekdays : []
        let daysPerWeek = scheduleMode == .daily ? 7 : max(1, selectedWeekdays.count)
        Task {
            let result = await state.generateTaskPlan(
                goalTitle: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "My goal" : title,
                category: category,
                deadline: deadline,
                daysPerWeek: daysPerWeek,
                minutesPerSession: 30,
                preferredWeekdays: selectedWeekdays
            )
            taskDrafts = result.tasks.map { milestone in
                let draftDate = scheduleMode == .oneTime ? selectedDate : (milestone.dueDate ?? deadline)
                return GoalTaskDraft(
                    id: UUID().uuidString,
                    title: milestone.title,
                    subtitle: milestone.subtitle,
                    scheduleMode: scheduleMode,
                    dueDate: draftDate,
                    hasSpecificTime: hasSpecificTime,
                    taskTime: selectedTime,
                    repeatWeekdays: Set(selectedWeekdays),
                    completed: false
                )
            }
            validationMessage = result.note
            isGeneratingAiPlan = false
        }
    }
}

private struct AiPlanOptionsSheet: View {
    let onGenerate: (Date, Bool, Date, TaskScheduleMode, [Int]) -> Void
    let onCancel: () -> Void

    @State private var selectedDate = Date()
    @State private var hasSpecificTime = false
    @State private var selectedTime = Date()
    @State private var scheduleMode: TaskScheduleMode = .oneTime
    @State private var weekdays: Set<Int> = [1, 3, 5]

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("AI task plan")
                            .font(LevelUpFont.heading3())
                            .foregroundStyle(LevelUpColor.ink)
                        Spacer()
                        Button(action: onCancel) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 42, height: 42)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Lucy will create a draft. You can edit every task before saving.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.muted)

                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                        .font(LevelUpFont.body1())
                        .foregroundStyle(LevelUpColor.ink)
                        .tint(LevelUpColor.ink)
                        .padding(14)
                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    Button {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.88)) {
                            hasSpecificTime.toggle()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text("Set specific time")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Spacer()
                            LevelUpSwitchControl(isOn: hasSpecificTime)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if hasSpecificTime {
                        DatePicker("Task time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .padding(12)
                            .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }

                    Picker("Schedule", selection: $scheduleMode) {
                        ForEach(TaskScheduleMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if scheduleMode == .weekdays {
                        WeekdaySelectionRow(selectedWeekdays: $weekdays)
                    }

                    PrimaryGlassSaveButton(title: "Generate draft") {
                        onGenerate(selectedDate, hasSpecificTime, selectedTime, scheduleMode, weekdays.sorted())
                    }
                    .disabled(scheduleMode == .weekdays && weekdays.isEmpty)
                }
                .padding(.horizontal, 22)
                .padding(.top, 200)
                .padding(.bottom, 24)
            }
        }
    }
}

private struct GoalDetailScreen: View {
    @EnvironmentObject private var state: LevelUpAppState
    let goal: Goal
    let tasks: [DailyTask]
    let onSave: (Goal) -> Void
    let onToggleTask: (DailyTask) -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void
    let onClose: () -> Void

    @State private var isEditing = false
    @State private var editingTask: DailyTask?

    private var goalTasks: [DailyTask] {
        state.tasks.filter { $0.goalId == goal.id }
    }

    private var visibleGoalDetail: String? {
        let trimmed = goal.detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false,
              trimmed.caseInsensitiveCompare("Not started") != .orderedSame else {
            return nil
        }
        return trimmed
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()

                        Button(action: { isEditing = true }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)

                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        CategoryPill(label: goal.category)

                        Text(goal.title)
                            .font(LevelUpFont.heading2())
                            .foregroundStyle(LevelUpColor.ink)
                            .fixedSize(horizontal: false, vertical: true)

                        if let visibleGoalDetail {
                            Text(visibleGoalDetail)
                                .font(LevelUpFont.body())
                                .lineSpacing(4)
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        HStack(spacing: 8) {
                            Circle()
                                .fill(progressRingColor)
                                .frame(width: 8, height: 8)
                            Text(goal.completed ? "Completed" : "In progress")
                                .font(LevelUpFont.body2Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                        }
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, 2)

                    GlassPanel {
                        HStack(spacing: 20) {
                            RingProgressView(
                                progress: goal.progress,
                                label: "\(Int((goal.progress * 100).rounded()))%",
                                color: progressRingColor,
                                size: 104,
                                trackColor: progressRingColor.opacity(0.22),
                                labelColor: progressRingColor,
                                lineWidth: 9,
                                labelFont: .system(size: 24, weight: .semibold, design: .rounded)
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Deadline \(goal.timeline)")
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Text("\(goalTasks.filter(\.completed).count) of \(goalTasks.count) tasks done")
                                    .font(LevelUpFont.heading2())
                                    .foregroundStyle(LevelUpColor.glassText)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("TASKS")
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.8)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.72))

                        if goalTasks.isEmpty {
                            Text("No tasks generated yet.")
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        } else {
                            ForEach(goalTasks) { task in
                                TaskGlassCard(
                                    task: task,
                                    onComplete: { onToggleTask(task) },
                                    onUncomplete: { onToggleTask(task) },
                                    onToggle: { onToggleTask(task) },
                                    onEdit: { editingTask = task },
                                    onDelete: {
                                        Task { await state.deleteTask(task) }
                                    },
                                    onMoveToTomorrow: { moveTaskToTomorrow(task) },
                                    onSwipeActivity: {},
                                    completionIconColor: .black
                                )
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button(action: onComplete) {
                            Text(goal.completed ? "Restore goal" : "Mark complete")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(.white.opacity(0.72), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)

                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.destructive)
                                .frame(width: 56, height: 52)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(22)
                .padding(.top, 54)
                .padding(.bottom, 50)
            }
        }
        .fullScreenCover(isPresented: $isEditing) {
            CreateGoalScreen(initialGoal: goal) { updatedGoal in
                onSave(updatedGoal)
                isEditing = false
            } onCancel: {
                isEditing = false
            }
        }
        .sheet(item: $editingTask) { task in
            EditDailyTaskSheet(
                task: task,
                goals: state.goals,
                lifeAreas: Array(state.user.areaVisions.keys)
            ) { updatedTask in
                Task {
                    await state.updateTask(updatedTask)
                    editingTask = nil
                }
            } onCancel: {
                editingTask = nil
            }
            .presentationDetents([.height(520)])
            .presentationDragIndicator(.visible)
        }
    }

    private func moveTaskToTomorrow(_ task: DailyTask) {
        let calendar = Calendar.current
        let baseDate = task.plannedFor ?? Date()
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: baseDate)) else { return }

        var updated = task
        updated.plannedFor = hasSpecificTaskTime(baseDate) ? dateByApplyingTaskTime(from: baseDate, to: tomorrow) : tomorrow
        updated.completed = false
        updated.completedAt = nil

        Task {
            await state.updateTask(updated)
        }
    }

    private var progressRingColor: Color {
        goal.completed || goal.progress >= 1 ? LevelUpColor.sage : LevelUpColor.gold
    }
}

private struct DailyReflectionSnapshot {
    let moodIndex: Int?
    let win: String
    let learn: String
    let next: String

    init(date: Date, defaults: UserDefaults = .standard) {
        let keyPrefix = "level_up_daily_reflection_\(dayKey(date))"
        self.moodIndex = defaults.object(forKey: "\(keyPrefix)_mood") as? Int
        self.win = defaults.string(forKey: "\(keyPrefix)_win") ?? ""
        self.learn = defaults.string(forKey: "\(keyPrefix)_learn") ?? ""
        self.next = defaults.string(forKey: "\(keyPrefix)_next") ?? ""
    }

    var hasContent: Bool {
        moodIndex != nil || [win, learn, next].contains { value in
            value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
    }

    var moodText: String {
        guard let moodIndex else { return "Not added yet" }
        switch moodIndex {
        case 0: return "Great"
        case 1: return "Good"
        case 2: return "Neutral"
        case 3: return "Low"
        case 4: return "Very low"
        default: return "Not added yet"
        }
    }

    func textValue(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Not added yet" : trimmed
    }
}

private struct LevelUpCalendarScreen: View {
    @State private var selectedDate: Date
    @AppStorage("level_up_calendar_show_mood") private var showMood = false
    let tasks: [DailyTask]
    let goals: [Goal]
    let history: [DailyTaskHistory]
    let onClose: () -> Void

    private let service = CalendarService()
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    init(
        initialDate: Date,
        tasks: [DailyTask],
        goals: [Goal],
        history: [DailyTaskHistory],
        onClose: @escaping () -> Void
    ) {
        _selectedDate = State(initialValue: Calendar.current.startOfDay(for: initialDate))
        self.tasks = tasks
        self.goals = goals
        self.history = history
        self.onClose = onClose
    }

    private var monthDays: [Date] {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate)) ?? selectedDate
        let range = calendar.range(of: .day, in: .month, for: monthStart) ?? 1..<31
        let leading = (calendar.component(.weekday, from: monthStart) + 5) % 7
        let firstVisible = calendar.date(byAdding: .day, value: -leading, to: monthStart) ?? monthStart
        return (0..<(range.count + leading + 6)).compactMap {
            calendar.date(byAdding: .day, value: $0, to: firstVisible)
        }
    }

    private var selectedSummary: CalendarDaySummary {
        service.summary(for: selectedDate, tasks: tasks, goals: goals, history: history)
    }

    private var selectedReflection: DailyReflectionSnapshot {
        DailyReflectionSnapshot(date: selectedDate)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button {
                        shiftMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 34, height: 42)
                    }
                    .buttonStyle(.plain)

                    Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                        .font(LevelUpFont.heading4Emphasized())
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .foregroundStyle(LevelUpColor.ink)

                    Button {
                        shiftMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 34, height: 42)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(width: 42, height: 42)
                    }
                    .buttonStyle(.plain)
                }

                ScrollView(.vertical, showsIndicators: false) {
                    LevelUpFrostedGlassCard(cornerRadius: 28) {
                        VStack(alignment: .leading, spacing: 20) {
                        Button {
                            showMood.toggle()
                        } label: {
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(showMood ? LevelUpColor.ink : Color(hex: 0xAFAFAF))
                                    .frame(width: 48, height: 28)
                                    .overlay(alignment: showMood ? .trailing : .leading) {
                                        Circle()
                                            .fill(.white)
                                            .frame(width: 24, height: 24)
                                            .padding(.horizontal, 2)
                                    }

                                Text("Show mood")
                                    .font(LevelUpFont.body2Emphasized())
                                    .foregroundStyle(LevelUpColor.ink)

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)

                        VStack(spacing: 12) {
                            HStack {
                                ForEach(["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"], id: \.self) { label in
                                    Text(label)
                                        .font(LevelUpFont.captionEmphasized())
                                        .foregroundStyle(LevelUpColor.muted)
                                        .frame(maxWidth: .infinity)
                                }
                            }

                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(monthDays, id: \.self) { date in
                                    CalendarDayButton(
                                        date: date,
                                        selectedDate: selectedDate,
                                        currentMonthDate: selectedDate,
                                        summary: service.summary(for: date, tasks: tasks, goals: goals, history: history),
                                        moodIndex: DailyReflectionSnapshot(date: date).moodIndex,
                                        showMood: showMood
                                    ) {
                                        selectedDate = Calendar.current.startOfDay(for: date)
                                    }
                                }
                            }
                        }

                        Rectangle()
                            .fill(.white.opacity(0.34))
                            .frame(height: 1)

                        VStack(alignment: .leading, spacing: 12) {
                            Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                                .font(LevelUpFont.heading5Emphasized())
                                .foregroundStyle(LevelUpColor.ink)

                            if selectedSummary.tasks.isEmpty && selectedSummary.deadlines.isEmpty {
                                Text("No tasks or deadlines for this day.")
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.muted)
                            } else {
                                ForEach(selectedSummary.tasks) { task in
                                    Label(task.title, systemImage: task.completed ? "checkmark.circle.fill" : "circle")
                                        .font(LevelUpFont.body2())
                                        .foregroundStyle(LevelUpColor.ink)
                                        .strikethrough(task.completed, color: LevelUpColor.ink.opacity(0.70))
                                }

                                ForEach(selectedSummary.deadlines) { deadline in
                                    Label(deadline.title, systemImage: "flag.fill")
                                        .font(LevelUpFont.body2())
                                        .foregroundStyle(LevelUpColor.ink)
                                }
                            }

                            if selectedReflection.hasContent {
                                Rectangle()
                                    .fill(.white.opacity(0.24))
                                    .frame(height: 1)
                                    .padding(.vertical, 2)

                                VStack(alignment: .leading, spacing: 8) {
                                    calendarReflectionRow(title: "How did you feel:", value: selectedReflection.moodText)
                                    calendarReflectionRow(title: "What went well:", value: selectedReflection.textValue(selectedReflection.win))
                                    calendarReflectionRow(title: "What did you learn about yourself:", value: selectedReflection.textValue(selectedReflection.learn))
                                    calendarReflectionRow(title: "What was one small step for tomorrow:", value: selectedReflection.textValue(selectedReflection.next))
                                }
                            }
                        }
                            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.bottom, 24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .padding(22)
            .padding(.top, 54)
        }
    }

    private func shiftMonth(by value: Int) {
        let calendar = Calendar.current
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate)) ?? selectedDate
        if let nextMonth = calendar.date(byAdding: .month, value: value, to: monthStart) {
            selectedDate = calendar.startOfDay(for: nextMonth)
        }
    }

    private func calendarReflectionRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.ink)
            Text(value)
                .font(LevelUpFont.body2())
                .foregroundStyle(LevelUpColor.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct CalendarDayButton: View {
    let date: Date
    let selectedDate: Date
    let currentMonthDate: Date
    let summary: CalendarDaySummary
    let moodIndex: Int?
    let showMood: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(.white.opacity(isSelected ? 0.32 : 0.14))
                    .frame(width: 40, height: 40)

                if summary.plannedCount > 0 && summary.completedCount > 0 {
                    Circle()
                        .trim(from: 0, to: min(max(Double(summary.completedCount) / Double(summary.plannedCount), 0), 1))
                        .stroke(summary.isComplete ? LevelUpColor.sage : LevelUpColor.gold, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 40, height: 40)
                }

                if isSelected {
                    Circle()
                        .stroke(LevelUpColor.ink.opacity(0.58), lineWidth: 1.4)
                        .frame(width: 46, height: 46)
                }

                Text("\(Calendar.current.component(.day, from: date))")
                    .font(LevelUpFont.body2Emphasized())
                    .foregroundStyle(isInCurrentMonth ? LevelUpColor.ink : LevelUpColor.muted.opacity(0.45))

                if summary.deadlines.isEmpty == false {
                    Image(systemName: "flag.fill")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 15, height: 15)
                        .background(
                            Circle()
                                .fill(LevelUpColor.ink.opacity(0.86))
                        )
                        .offset(x: 14, y: -14)
                        .opacity(isInCurrentMonth ? 1 : 0.42)
                }

                if showMood, let moodIndex {
                    MoodFaceBadge(
                        mood: moodIndex,
                        isSelected: false,
                        size: 20,
                        faceScale: 0.774,
                        featureScale: 0.90
                    )
                        .offset(y: 14)
                        .opacity(isInCurrentMonth ? 1 : 0.42)
                }
            }
            .frame(height: 46)
        }
        .buttonStyle(.plain)
    }

    private var isSelected: Bool {
        Calendar.current.isDate(date, inSameDayAs: selectedDate)
    }

    private var isInCurrentMonth: Bool {
        Calendar.current.component(.month, from: date) == Calendar.current.component(.month, from: currentMonthDate)
    }
}

private struct ProgressLine: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(LevelUpColor.cream)
                Capsule()
                    .fill(color)
                    .frame(width: max(8, proxy.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: 4)
    }
}

private struct LifeAreaFilterRow: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Binding var selectedArea: String
    private let defaultFilters = ["Health", "Finance", "Personal", "Career", "Relationships"]

    private var filters: [String] {
        let selectedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        let source = selectedAreas.isEmpty ? defaultFilters : selectedAreas
        var ordered = defaultFilters.filter { defaultArea in
            source.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        }
        ordered.append(contentsOf: source.filter { area in
            ordered.contains { $0.caseInsensitiveCompare(area) == .orderedSame } == false
        }.sorted())
        return ["All"] + ordered
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        selectedArea = filter
                    } label: {
                        Text(filter)
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(filter == selectedArea ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.74))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background((filter == selectedArea ? Color.white.opacity(0.30) : Color.clear), in: Capsule(style: .continuous))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(filter == selectedArea ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onChange(of: filters) { _, updatedFilters in
            if updatedFilters.contains(where: { $0.caseInsensitiveCompare(selectedArea) == .orderedSame }) == false {
                selectedArea = "All"
            }
        }
    }
}

private struct LifeAreaSelectionPills: View {
    let categories: [String]
    @Binding var selected: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { area in
                    Button {
                        selected = area
                    } label: {
                        Text(area)
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                isSelected(area) ? Color.white.opacity(0.30) : Color.clear,
                                in: Capsule(style: .continuous)
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(isSelected(area) ? Color.white.opacity(0.86) : Color.white.opacity(0.70), lineWidth: isSelected(area) ? 1.2 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func isSelected(_ area: String) -> Bool {
        area.caseInsensitiveCompare(selected) == .orderedSame
    }
}

private struct CompletedGoalsHero: View {
    let completedCount: Int

    var body: some View {
        GlassPanel {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Amazing work!\nYou've completed \(completedCount) \(completedCount == 1 ? "goal" : "goals")")
                        .font(LevelUpFont.heading5Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Every goal completed is a step toward your best future self.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 2)

                BundledImage(name: "completed_goals_trophy", contentMode: .fit)
                    .frame(width: 126, height: 132)
            }
        }
    }
}

private struct GlassActionButton: View {
    let icon: String
    let label: String
    let strong: Bool

    var body: some View {
        Button {
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(label)
                    .font(LevelUpFont.bodyStrong())
            }
            .foregroundStyle(strong ? .white : LevelUpColor.clay)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background {
                if strong {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LevelUpColor.clay)
                } else {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(.white.opacity(0.14))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private enum GoalsStatusFilter: String, CaseIterable, Identifiable {
    case active
    case completed

    var id: String { rawValue }

    func title(count: Int) -> String {
        switch self {
        case .active:
            return "Active (\(count))"
        case .completed:
            return "Completed (\(count))"
        }
    }
}

// MARK: - Future Me Tab

struct FutureMePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isEditingVision = false
    @State private var isShowingCurrentImagePicker = false
    @State private var isShowingFutureVisualizationPicker = false
    @AppStorage("level_up_future_visualization_image_path") private var futureVisualizationImagePath = ""
    @State private var isShowingEditOptions = false
    @State private var isShowingFutureLetter = false
    @State private var selectedGoal: Goal?
    @State private var selectedLifeArea: LifeAreaGoalsSelection?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                LevelUpTopBar()
                    .padding(.top, 8)

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Future Me")
                            .font(LevelUpFont.titleLarge())
                            .foregroundStyle(LevelUpColor.ink)
                        Text("Design the life you want.")
                            .font(LevelUpFont.body())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                    }
                    Spacer()
                }

                FutureIdentitySnapshotPanel {
                    VStack(alignment: .leading, spacing: 18) {
                        ZStack {
                            VStack(spacing: 4) {
                                Text(levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
                                    .font(LevelUpFont.heading3Emphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text("Future identity snapshot")
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                            }
                            .frame(maxWidth: .infinity)

                            HStack {
                                Spacer()
                                Button {
                                    isEditingVision = true
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("Edit")
                                        Image(systemName: "chevron.right")
                                    }
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Edit Future Me")
                            }
                        }

                        FutureImagePair(
                            currentImagePath: state.user.futureImagePath,
                            futureImagePath: futureVisualizationImagePath,
                            onChooseCurrent: { isShowingCurrentImagePicker = true },
                            onChooseFuture: { isShowingFutureVisualizationPicker = true },
                            onRemoveCurrent: {
                                var updated = state.user
                                updated.futureImagePath = ""
                                state.saveUser(updated)
                            },
                            onRemoveFuture: { futureVisualizationImagePath = "" }
                        )

                        VStack(alignment: .leading, spacing: 10) {
                            Text("WHO AM I BECOMING?")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.8)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

                            Text(becomingStatement)
                                .font(LevelUpFont.body1())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.92))
                                .lineSpacing(5)
                        }
                        .padding(.top, 2)

                        Rectangle()
                            .fill(LevelUpColor.glassText.opacity(0.46))
                            .frame(height: 1)
                            .padding(.vertical, 2)

                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("MY IDENTITY PILLARS")
                                    .font(LevelUpFont.eyebrow())
                                    .tracking(1.8)
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Image(systemName: "info.circle")
                                    .font(.system(size: 16))
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Spacer()
                            }

                            VStack(spacing: 8) {
                                ForEach(Array(identityPillarRows.enumerated()), id: \.offset) { _, row in
                                    HStack(spacing: 8) {
                                        if row.count < 3 {
                                            Spacer(minLength: 0)
                                        }

                                        ForEach(row, id: \.area) { item in
                                            Button {
                                                selectedLifeArea = LifeAreaGoalsSelection(area: item.area, vision: item.vision, goals: item.goals)
                                            } label: {
                                                LifeAreaSummaryCard(area: item.area, vision: item.vision, iconName: item.iconName, goals: item.goals) { goal in
                                                    selectedGoal = goal
                                                }
                                            }
                                            .buttonStyle(.plain)
                                        }

                                        if row.count < 3 {
                                            Spacer(minLength: 0)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                }

                Button {
                    isShowingFutureLetter = true
                } label: {
                    FutureLetterCard(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 110)
        }
        .background {
            LevelUpAppBackground()
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $isEditingVision) {
            EditFutureVisionScreen(user: state.user) { updated in
                state.saveUser(updated)
                isEditingVision = false
            } onCancel: {
                isEditingVision = false
            }
        }
        .confirmationDialog("Edit Future Me", isPresented: $isShowingEditOptions, titleVisibility: .visible) {
            Button("Edit visions") {
                isEditingVision = true
            }
            Button("Choose current image") {
                isShowingCurrentImagePicker = true
            }
            Button("Choose future visualization") {
                isShowingFutureVisualizationPicker = true
            }
            if state.user.futureImagePath.isEmpty == false {
                Button("Remove current image", role: .destructive) {
                    var updated = state.user
                    updated.futureImagePath = ""
                    state.saveUser(updated)
                }
            }
            if futureVisualizationImagePath.isEmpty == false {
                Button("Remove future visualization", role: .destructive) {
                    futureVisualizationImagePath = ""
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        #if canImport(PhotosUI) && canImport(UIKit)
        .sheet(isPresented: $isShowingCurrentImagePicker) {
            FutureImagePicker { url in
                if let url {
                    var updated = state.user
                    updated.futureImagePath = url.path
                    state.saveUser(updated)
                }
                isShowingCurrentImagePicker = false
            }
        }
        .sheet(isPresented: $isShowingFutureVisualizationPicker) {
            FutureImagePicker { url in
                if let url {
                    futureVisualizationImagePath = url.path
                }
                isShowingFutureVisualizationPicker = false
            }
        }
        #endif
        .fullScreenCover(item: $selectedGoal) { goal in
            GoalDetailScreen(
                goal: goal,
                tasks: state.tasks.filter { $0.goalId == goal.id }
            ) { updatedGoal in
                Task {
                    await state.updateGoal(updatedGoal, regenerateMissingTasks: true)
                    selectedGoal = nil
                }
            } onToggleTask: { task in
                Task {
                    await state.toggleTask(task)
                }
            } onComplete: {
                Task {
                    if goal.completed {
                        await state.restoreGoal(goal.id)
                    } else {
                        await state.completeGoal(goal.id)
                    }
                    selectedGoal = nil
                }
            } onDelete: {
                Task {
                    await state.deleteGoal(goal.id)
                    selectedGoal = nil
                }
            } onClose: {
                selectedGoal = nil
            }
        }
        .fullScreenCover(isPresented: $isShowingFutureLetter) {
            FutureLetterScreen(userName: levelUpResolvedFirstName(userName: state.user.name, accountName: state.authSession?.displayName))
        }
        .fullScreenCover(item: $selectedLifeArea) { selection in
            LifeAreaGoalsScreen(selection: selection) { goal in
                selectedLifeArea = nil
                selectedGoal = goal
            } onClose: {
                selectedLifeArea = nil
            }
        }
    }

    private var visibleLifeAreas: [(area: String, vision: String, iconName: String, goals: [Goal])] {
        let defaultAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]
        let savedAreas = state.user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

        var areaNames = defaultAreas.filter { defaultArea in
            savedAreas.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        }
        areaNames.append(contentsOf: savedAreas.filter { savedArea in
            areaNames.contains { $0.caseInsensitiveCompare(savedArea) == .orderedSame } == false
        }.sorted())
        if areaNames.isEmpty {
            areaNames = defaultAreas
        }

        return areaNames.map { area in
            let realGoals = state.goals.filter { $0.category.caseInsensitiveCompare(area) == .orderedSame }
            let savedVision = state.user.areaVisions.first { $0.key.caseInsensitiveCompare(area) == .orderedSame }?.value ?? ""
            let vision = savedVision.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Add your vision for \(area.lowercased())" : savedVision
            return (area: area, vision: vision.withTrailingSentencePeriod(), iconName: defaultLifeAreaIcon(area, customIcons: state.user.areaIcons ?? [:]), goals: realGoals)
        }
    }

    private var identityPillarRows: [[(area: String, vision: String, iconName: String, goals: [Goal])]] {
        stride(from: 0, to: visibleLifeAreas.count, by: 3).map { start in
            Array(visibleLifeAreas[start..<min(start + 3, visibleLifeAreas.count)])
        }
    }

    private var timelineItems: [FutureTimelineItem] {
        visibleLifeAreas
            .flatMap { areaItem in
                areaItem.goals.map { goal in
                    FutureTimelineItem(
                        id: "\(areaItem.area)_\(goal.id)",
                        area: areaItem.area,
                        title: goal.title,
                        date: goalDate(goal) ?? sampleDeadline(for: areaItem.area, index: 0),
                        isComplete: goal.completed,
                        progress: goal.progress
                    )
                }
            }
            .sorted { $0.date < $1.date }
    }

    private var timelineScopeLabel: String {
        "All"
    }

    private var becomingStatement: String {
        let statement = state.user.vision.trimmingCharacters(in: .whitespacesAndNewlines)
        if statement.isEmpty {
            return "I am becoming the person I choose to be."
        }
        return statement
            .components(separatedBy: ".")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
            .map { $0.withTrailingSentencePeriod() }
            .joined(separator: " ")
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Health": return "Run a half marathon"
        case "Finance": return "Build financial freedom"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Create my own mobile app"
        case "Relationships": return "Build deeper relationships"
        default: return "Design the life you want"
        }
    }

    private func sampleDeadline(for area: String, index: Int) -> Date {
        let monthOffset: Int
        switch area {
        case "Health": monthOffset = 1 + index * 2
        case "Finance": monthOffset = 2 + index * 3
        case "Personal": monthOffset = 1 + index
        case "Career": monthOffset = 2 + index * 2
        default: monthOffset = 1 + index
        }
        return Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private func goalDate(_ goal: Goal) -> Date? {
        if let dueDate = goal.milestones.compactMap(\.dueDate).min() {
            return dueDate
        }
        if let completedAt = goal.completedAt {
            return completedAt
        }
        return nil
    }
}

private struct MultiLifeAreaFilterRow: View {
    @Binding var selectedAreas: Set<String>
    private let filters = ["All", "Health", "Finance", "Personal", "Career", "Relationships"]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        toggle(filter)
                    } label: {
                        Text(filter)
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(selectedAreas.contains(filter) ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.74))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background((selectedAreas.contains(filter) ? Color.white.opacity(0.30) : Color.clear), in: Capsule(style: .continuous))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(selectedAreas.contains(filter) ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func toggle(_ filter: String) {
        if filter == "All" {
            selectedAreas = ["All"]
            return
        }
        selectedAreas.remove("All")
        if selectedAreas.contains(filter) {
            selectedAreas.remove(filter)
        } else {
            selectedAreas.insert(filter)
        }
        if selectedAreas.isEmpty {
            selectedAreas = ["All"]
        }
    }
}

private struct EditableLifeAreaDraft: Identifiable, Equatable {
    let id: String
    var name: String
    var vision: String
    var iconName: String

    init(id: String = UUID().uuidString, name: String, vision: String, iconName: String) {
        self.id = id
        self.name = name
        self.vision = vision
        self.iconName = iconName
    }
}

private struct EditVisionIconAnchorPreferenceKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

private struct EditFutureVisionScreen: View {
    let onSave: (UserProfile) -> Void
    let onCancel: () -> Void

    @State private var becomingVision: String
    @State private var areaDrafts: [EditableLifeAreaDraft]
    @State private var newAreaName = ""
    @State private var newAreaIcon = "sparkles"
    @State private var isChoosingNewAreaIcon = false
    @State private var editingIconAreaID: String?
    @State private var iconPickerAnchors: [String: CGRect] = [:]
    @State private var isShowingPaywall = false
    @FocusState private var focusedField: String?
    @AppStorage("level_up_is_pro") private var isPro = false

    private let originalUser: UserProfile

    init(user: UserProfile, onSave: @escaping (UserProfile) -> Void, onCancel: @escaping () -> Void) {
        self.originalUser = user
        self.onSave = onSave
        self.onCancel = onCancel
        _becomingVision = State(initialValue: user.vision)
        let defaultAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]
        let savedAreas = user.areaVisions.keys
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        let orderedAreas = defaultAreas.filter { defaultArea in
            savedAreas.contains { $0.caseInsensitiveCompare(defaultArea) == .orderedSame }
        } + savedAreas.filter { savedArea in
            defaultAreas.contains { $0.caseInsensitiveCompare(savedArea) == .orderedSame } == false
        }.sorted()
        let fallbackAreas = orderedAreas.isEmpty ? defaultAreas : orderedAreas
        let icons = user.areaIcons ?? [:]
        _areaDrafts = State(initialValue: fallbackAreas.map { area in
            let storedVision = user.areaVisions.first { $0.key.caseInsensitiveCompare(area) == .orderedSame }?.value ?? ""
            return EditableLifeAreaDraft(
                name: area,
                vision: storedVision,
                iconName: defaultLifeAreaIcon(area, customIcons: icons)
            )
        })
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ScreenCloseSaveHeader(title: "Edit vision", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("FUTURE IDENTITY")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .padding(.top, 6)

                            labeledField("Who am I becoming?", text: $becomingVision, placeholder: "I am a happy person surrounded by meaningful relationships")

                            Text("LIFE AREA VISIONS")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .padding(.top, 10)

                            ForEach($areaDrafts) { $draft in
                                editableLifeAreaRow(draft: $draft)
                            }

                            addLifeAreaRow
                        }
                    }

                        PrimaryGlassSaveButton(title: "Save vision", action: save)
                    }
                    .padding(22)
                    .padding(.bottom, focusedField == nil ? 40 : 260)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: focusedField) { _, newValue in
                    guard newValue == "newAreaName" else { return }
                    withAnimation(.easeOut(duration: 0.22)) {
                        scrollProxy.scrollTo("add-life-area-field", anchor: .center)
                    }
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })

        }

        // Keep the picker above the scroll view and place it where it fully fits.
        .overlay {
            GeometryReader { proxy in
                if let activeID = activeIconPickerID,
                   let anchor = iconPickerAnchors[activeID] {
                    let panelWidth: CGFloat = 232
                    let panelHeight: CGFloat = 286
                    let margin: CGFloat = 8
                    let opensBelow = proxy.size.height - anchor.maxY >= panelHeight + margin
                    let proposedY = opensBelow
                        ? anchor.maxY + margin + panelHeight / 2
                        : anchor.minY - margin - panelHeight / 2
                    let y = min(
                        max(panelHeight / 2 + margin, proposedY),
                        proxy.size.height - panelHeight / 2 - margin
                    )
                    let x = min(
                        max(panelWidth / 2 + margin, anchor.midX),
                        proxy.size.width - panelWidth / 2 - margin
                    )

                    lifeAreaIconPickerPanel(selection: activeIconSelection) {
                        closeActiveIconPicker()
                    }
                    .position(x: x, y: y)
                    .zIndex(1000)
                }
            }
        }
        .coordinateSpace(name: "editVision")
        .onPreferenceChange(EditVisionIconAnchorPreferenceKey.self) { anchors in
            iconPickerAnchors = anchors
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private func labeledField(_ label: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

            TextField(placeholder, text: text, axis: .vertical)
                .font(LevelUpFont.body1())
                .foregroundStyle(LevelUpColor.glassText)
                .lineLimit(1...4)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit { dismissKeyboard() }
                .padding(14)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func editableLifeAreaRow(draft: Binding<EditableLifeAreaDraft>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            editingIconAreaID = editingIconAreaID == draft.wrappedValue.id ? nil : draft.wrappedValue.id
                        }
                    } label: {
                        Image(systemName: draft.wrappedValue.iconName)
                            .font(.system(size: 19, weight: .medium))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.22), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Choose icon")
                    .background(
                        GeometryReader { proxy in
                            Color.clear.preference(
                                key: EditVisionIconAnchorPreferenceKey.self,
                                value: [draft.wrappedValue.id: proxy.frame(in: .named("editVision"))]
                            )
                        }
                    )

                    TextField("Life area", text: draft.name)
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit { dismissKeyboard() }
                        .padding(12)
                        .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    Button {
                        areaDrafts.removeAll { $0.id == draft.wrappedValue.id }
                        editingIconAreaID = nil
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(LevelUpColor.destructive)
                            .frame(width: 40, height: 40)
                            .background(.white.opacity(0.22), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete life area")
                }

            labeledField("Vision", text: draft.vision, placeholder: defaultVision(for: draft.wrappedValue.name))

        }
        .padding(.vertical, 4)
    }

    private func lifeAreaIconPickerPanel(selection: Binding<String>, onSelect: @escaping () -> Void) -> some View {
        let columns = Array(repeating: GridItem(.fixed(34), spacing: 8, alignment: .leading), count: 5)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(levelUpLifeAreaIconOptions, id: \.self) { icon in
                Button {
                    selection.wrappedValue = icon
                    withAnimation(.easeOut(duration: 0.18)) {
                        onSelect()
                    }
                } label: {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .frame(width: 34, height: 34)
                        .background(
                            selection.wrappedValue == icon ? .white.opacity(0.58) : .white.opacity(0.22),
                            in: Circle()
                        )
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .frame(width: 232, height: 286, alignment: .topLeading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .background(.white.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.62), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
    }

    private var addLifeAreaRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ADD LIFE AREA")
                .font(LevelUpFont.eyebrow())
                .tracking(1.2)
                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

            HStack(spacing: 10) {
                Button {
                    guard requiresPaywallForAdditionalLifeArea == false else {
                        isShowingPaywall = true
                        return
                    }
                    dismissKeyboard()
                    withAnimation(.easeOut(duration: 0.18)) {
                        isChoosingNewAreaIcon.toggle()
                    }
                } label: {
                    Image(systemName: newAreaIcon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.22), in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.54), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Choose icon")
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: EditVisionIconAnchorPreferenceKey.self,
                            value: ["add-life-area": proxy.frame(in: .named("editVision"))]
                        )
                    }
                )

                TextField("Name", text: $newAreaName)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.glassText)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: "newAreaName")
                    .submitLabel(.done)
                    .onSubmit { dismissKeyboard() }
                    .padding(12)
                    .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .disabled(requiresPaywallForAdditionalLifeArea)

                Button(action: addLifeArea) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add life area")
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if requiresPaywallForAdditionalLifeArea {
                    isShowingPaywall = true
                }
            }
            .overlay {
                if requiresPaywallForAdditionalLifeArea {
                    Button {
                        isShowingPaywall = true
                    } label: {
                        Color.clear
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Unlock more life areas")
                }
            }
        }
        .padding(.top, 4)
        .id("add-life-area-field")
    }

    private var requiresPaywallForAdditionalLifeArea: Bool {
        levelUpStoreKitPaywallEnabled && !isPro && areaDrafts.count >= 5
    }

    private var activeIconPickerID: String? {
        if let editingIconAreaID {
            return editingIconAreaID
        }
        return isChoosingNewAreaIcon ? "add-life-area" : nil
    }

    private var activeIconSelection: Binding<String> {
        Binding(
            get: {
                if let editingIconAreaID,
                   let draft = areaDrafts.first(where: { $0.id == editingIconAreaID }) {
                    return draft.iconName
                }
                return newAreaIcon
            },
            set: { value in
                if let editingIconAreaID,
                   let index = areaDrafts.firstIndex(where: { $0.id == editingIconAreaID }) {
                    areaDrafts[index].iconName = value
                } else {
                    newAreaIcon = value
                }
            }
        )
    }

    private func closeActiveIconPicker() {
        withAnimation(.easeOut(duration: 0.18)) {
            editingIconAreaID = nil
            isChoosingNewAreaIcon = false
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func defaultVision(for area: String) -> String {
        switch area {
        case "Finance": return "Build financial freedom"
        case "Relationships": return "Build deeper relationships"
        case "Fitness": return "Feel strong and energized"
        case "Mindset": return "Build confidence and calm"
        case "Adventure": return "Explore more of the world"
        case "Personal growth": return "Become disciplined and calm"
        case "Personal": return "Become disciplined and calm"
        case "Career": return "Build my own mobile app"
        case "Health": return "Run a half marathon"
        default: return "Define who I want to become"
        }
    }

    private func save() {
        var updated = originalUser
        updated.vision = becomingVision.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedDrafts = areaDrafts.compactMap { draft -> EditableLifeAreaDraft? in
            let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.isEmpty == false else { return nil }
            return EditableLifeAreaDraft(id: draft.id, name: name, vision: draft.vision.trimmingCharacters(in: .whitespacesAndNewlines), iconName: draft.iconName)
        }
        var visions: [String: String] = [:]
        var icons: [String: String] = [:]
        for draft in cleanedDrafts {
            visions[draft.name] = draft.vision
            icons[draft.name] = draft.iconName
        }
        updated.areaVisions = visions
        updated.areaIcons = icons
        onSave(updated)
    }

    private func addLifeArea() {
        if requiresPaywallForAdditionalLifeArea {
            isShowingPaywall = true
            return
        }
        let name = newAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty == false else { return }
        guard areaDrafts.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) == false else {
            newAreaName = ""
            return
        }
        areaDrafts.append(EditableLifeAreaDraft(name: name, vision: "", iconName: newAreaIcon))
        newAreaName = ""
        newAreaIcon = "sparkles"
        isChoosingNewAreaIcon = false
        dismissKeyboard()
    }
}

private struct FutureImagePlaceholder: View {
    let imagePath: String
    let onChoose: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: onChoose) {
                ZStack {
                    if imagePath.isEmpty == false, let image = UIImage(contentsOfFile: imagePath) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 164, height: 164)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "photo")
                                .font(.system(size: 24, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(width: 54, height: 54)
                                .background(.white.opacity(0.34), in: Circle())
                                .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                            Text("Add image")
                                .font(LevelUpFont.bodyStrong())
                                .foregroundStyle(LevelUpColor.glassText)
                            Text("Tap to choose")
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                        }
                    }
                }
                .frame(width: 164, height: 164)
                .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(.white.opacity(0.7), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

        }
        .frame(maxWidth: .infinity)
    }
}

private struct FutureImagePair: View {
    let currentImagePath: String
    let futureImagePath: String
    let onChooseCurrent: () -> Void
    let onChooseFuture: () -> Void
    let onRemoveCurrent: () -> Void
    let onRemoveFuture: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            FutureImageSlot(
                title: "Current me",
                imagePath: currentImagePath,
                placeholderIcon: "person.crop.square",
                onChoose: onChooseCurrent,
                onRemove: onRemoveCurrent
            )
            FutureImageSlot(
                title: "Future visualization",
                imagePath: futureImagePath,
                placeholderIcon: "sparkles",
                onChoose: onChooseFuture,
                onRemove: onRemoveFuture
            )
        }
    }
}

private struct FutureImageSlot: View {
    let title: String
    let imagePath: String
    let placeholderIcon: String
    let onChoose: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(LevelUpColor.glassText.opacity(0.76))

            Button(action: onChoose) {
                GeometryReader { proxy in
                    let side = proxy.size.width
                    ZStack(alignment: .topTrailing) {
                        if imagePath.isEmpty == false, let image = UIImage(contentsOfFile: imagePath) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: side, height: side)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: placeholderIcon)
                                    .font(.system(size: 22, weight: .regular))
                                Text("Add image")
                                    .font(LevelUpFont.captionEmphasized())
                            }
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.84))
                            .frame(width: side, height: side)
                        }

                        if imagePath.isEmpty == false {
                            Button(action: onRemove) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(LevelUpColor.glassText)
                                    .frame(width: 24, height: 24)
                                    .background(.black.opacity(0.28), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .padding(8)
                        }
                    }
                    .frame(width: side, height: side)
                    .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.64), lineWidth: 1))
                }
                .aspectRatio(1, contentMode: .fit)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LifeAreaSummaryCard: View {
    let area: String
    let vision: String
    let iconName: String
    let goals: [Goal]
    let onSelectGoal: (Goal) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Circle()
                .fill(.white.opacity(0.20))
                .frame(width: 54, height: 54)
                .overlay(
                    Image(systemName: iconName)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                )

            Text(area)
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(LevelUpColor.glassText)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(vision)
                .font(LevelUpFont.body2())
                .foregroundStyle(LevelUpColor.glassText.opacity(0.76))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .lineLimit(3)
        }
        .frame(width: 106, height: 154, alignment: .top)
        .padding(.vertical, 6)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.white.opacity(0.24))
                .frame(width: 1)
                .padding(.vertical, 18)
        }
    }

}

private struct LifeAreaGoalsSelection: Identifiable {
    let area: String
    let vision: String
    let goals: [Goal]

    var id: String { area }
}

private struct LifeAreaGoalsScreen: View {
    let selection: LifeAreaGoalsSelection
    let onSelectGoal: (Goal) -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(selection.area)
                                .font(LevelUpFont.titleLarge())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(selection.vision)
                                .font(LevelUpFont.body())
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .lineLimit(3)
                        }
                        Spacer()
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 58)

                    if selection.goals.isEmpty == false {
                        LifeAreaGoalPathTimeline(goals: selection.goals)
                    }

                    if selection.goals.isEmpty {
                        EmptyGlassState(icon: "flag", title: "No goals yet", subtitle: "Create your first goal for this area.", colorScheme: .lightOnGlass)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(selection.goals) { goal in
                                Button {
                                    onSelectGoal(goal)
                                } label: {
                                    LifeAreaGoalRow(goal: goal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 40)
            }
        }
    }
}

private struct LifeAreaGoalPathTimeline: View {
    let goals: [Goal]
    private let calendar = Calendar.current

    private var sortedGoals: [Goal] {
        goals.sorted { goalDate($0) < goalDate($1) }
    }

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 16, glassOverlayOpacity: 0.12) {
            VStack(alignment: .leading, spacing: 14) {
                Text("GOAL PATH")
                    .font(LevelUpFont.eyebrow())
                    .tracking(1.6)
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.74))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 0) {
                        ForEach(Array(sortedGoals.enumerated()), id: \.element.id) { index, goal in
                            goalStep(goal, index: index)

                            if index < sortedGoals.count - 1 {
                                ascendingConnector(index: index)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 2)
                }
            }
        }
    }

    private func goalStep(_ goal: Goal, index: Int) -> some View {
        let isComplete = goal.completed
        return VStack(spacing: 8) {
            Circle()
                .fill(isComplete ? LevelUpColor.glassText.opacity(0.90) : .white.opacity(0.12))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: isComplete ? "checkmark" : "flag")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(isComplete ? LevelUpColor.ink : LevelUpColor.glassText)
                )
                .overlay(Circle().stroke(LevelUpColor.glassText.opacity(0.74), lineWidth: 1.1))

            Text(goal.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(LevelUpColor.glassText)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 86)

            Text(shortDate(goalDate(goal)))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
        }
        .offset(y: CGFloat(max(0, 3 - index)) * 8)
        .frame(width: 92)
    }

    private func ascendingConnector(index: Int) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 48))
            path.addLine(to: CGPoint(x: 42, y: 30))
        }
        .stroke(LevelUpColor.glassText.opacity(0.50), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [4, 5]))
        .frame(width: 42, height: 70)
        .offset(y: CGFloat(max(0, 2 - index)) * 8)
    }

    private func goalDate(_ goal: Goal) -> Date {
        if let dueDate = goal.milestones.compactMap(\.dueDate).min() { return dueDate }
        if let completedAt = goal.completedAt { return completedAt }
        return Date()
    }

    private func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().year())
    }
}

private struct LifeAreaGoalRow: View {
    let goal: Goal

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 16, glassOverlayOpacity: 0.12) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.22))
                    .frame(width: 46, height: 46)
                    .overlay(
                        Image(systemName: iconName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    Text(goal.title)
                        .font(LevelUpFont.heading5Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                    Text(goal.timeline)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                }

                Spacer()

                RingProgressView(
                    progress: goal.progress,
                    label: "\(Int((goal.progress * 100).rounded()))%",
                    color: LevelUpColor.glassText,
                    size: 52,
                    trackColor: LevelUpColor.glassText.opacity(0.18),
                    labelColor: LevelUpColor.glassText,
                    lineWidth: 5,
                    labelFont: .system(size: 12, weight: .regular)
                )
            }
        }
    }


    private var iconName: String {
        switch goal.category {
        case "Health": return "dumbbell"
        case "Finance": return "dollarsign.circle"
        case "Personal": return "heart"
        case "Career": return "briefcase"
        case "Relationships": return "person.2"
        default: return "sparkles"
        }
    }
}

private struct FutureLetterCard: View {
    let userName: String

    var body: some View {
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 18, glassOverlayOpacity: 0.10) {
            HStack(spacing: 16) {
                Circle()
                    .fill(.white.opacity(0.18))
                    .frame(width: 58, height: 58)
                    .overlay(
                        Image(systemName: "book")
                            .font(.system(size: 24, weight: .regular))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("FUTURE JOURNAL")
                            .font(LevelUpFont.eyebrow())
                            .tracking(1.4)
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.74))

                    Text("Write a letter to\nyour future self")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineSpacing(2)

                    Text("Capture your dreams and remind Future \(userName) who she is becoming.")
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.70))
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))
            }
        }
    }
}

// MARK: - Future Journal

private struct FutureLetterScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""
    @AppStorage("level_up_future_letter_reminder_timestamp") private var reminderTimestamp: Double = 0
    @AppStorage("level_up_future_letter_delivery") private var deliveryMode = "app"
    @AppStorage("level_up_future_letter_email") private var deliveryEmail = ""
    @AppStorage("level_up_future_letter_draft_saved_at") private var draftSavedAt: Double = 0
    @AppStorage("level_up_future_letter_saved_at") private var savedAt: Double = 0
    @AppStorage("level_up_is_pro") private var isPro = false
    @State private var reminderDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @State private var isShowingPaywall = false
    @State private var isEditingSavedLetter = false
    @FocusState private var isLetterEditorFocused: Bool

    var body: some View {
    ZStack {
        LevelUpAppBackground()
            .ignoresSafeArea()

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {

                // MARK: - Close button
                HStack {
                    Spacer()

                    Button {
                        saveDraft()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                            .frame(width: 48, height: 48)
                            .background(
                                .ultraThinMaterial,
                                in: RoundedRectangle(
                                    cornerRadius: 18,
                                    style: .continuous
                                )
                            )
                            .overlay(
                                RoundedRectangle(
                                    cornerRadius: 18,
                                    style: .continuous
                                )
                                .stroke(.white.opacity(0.70), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 62)

                // MARK: - Header
                Text("Letter to your future self")
                    .font(LevelUpFont.heading2())
                    .tracking(-1.1)
                    .foregroundStyle(LevelUpColor.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                    .padding(.top, 18)

                Text("Write to Future \(userName). Choose when she should read it.")
                    .font(LevelUpFont.body())
                    .italic()
                    .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                    .padding(.top, -8)

                Rectangle()
                    .fill(LevelUpColor.ink.opacity(0.30))
                    .frame(width: 44, height: 1.4)
                    .padding(.top, 10)

                Text(letterStatusText)
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.ink.opacity(0.58))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)

                if hasSavedLetter && !isEditingSavedLetter {

                    savedLetterPreview

                } else {

                    // MARK: - Letter editor
                    LevelUpFrostedGlassCard(
                        cornerRadius: 22,
                        contentPadding: 12,
                        glassOverlayOpacity: 0.12
                    ) {
                        TextEditor(text: $letterText)
                            .font(.system(size: 17, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink)
                            .tint(LevelUpColor.ink)
                            .frame(height: 300)
                            .focused($isLetterEditorFocused)
                            .scrollContentBackground(.hidden)
                            .overlay(alignment: .topLeading) {
                                if letterText
                                    .trimmingCharacters(in: .whitespacesAndNewlines)
                                    .isEmpty {

                                    Text("Dear future me...")
                                        .font(.system(size: 17, weight: .regular))
                                        .foregroundStyle(
                                            LevelUpColor.ink.opacity(0.38)
                                        )
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                        .allowsHitTesting(false)
                                }
                            }
                    }

                    // MARK: - Delivery
                    LevelUpFrostedGlassCard(
                        cornerRadius: 22,
                        contentPadding: 12,
                        glassOverlayOpacity: 0.10
                    ) {
                        VStack(alignment: .leading, spacing: 12) {

                            Text("DELIVERY")
                                .font(.system(size: 12, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(
                                    LevelUpColor.ink.opacity(0.64)
                                )

                            HStack(spacing: 10) {
                                deliveryButton(
                                    title: "In app",
                                    icon: "bell",
                                    mode: "app"
                                )
                            }

                            HStack(
                                alignment: .center,
                                spacing: 10
                            ) {
                                Text("Remind me on")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(LevelUpColor.ink)
                                    .frame(
                                        width: 110,
                                        alignment: .leading
                                    )

                                compactDatePicker
                                    .frame(maxWidth: .infinity)

                                compactTimePicker
                                    .frame(width: 94)
                            }
                            .tint(LevelUpColor.ink)
                        }
                    }

                    // MARK: - Actions
                    HStack(spacing: 10) {

                        letterActionButton(
                            title: "Save draft",
                            isPrimary: false
                        ) {
                            saveDraft()
                            dismiss()
                        }

                        letterActionButton(
                            title: "Save",
                            isPrimary: true
                        ) {
                            saveLetter()
                            isEditingSavedLetter = false
                        }
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 22)
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
            .frame(
                maxWidth: .infinity,
                alignment: .topLeading
            )
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            if isLetterEditorFocused {
                HStack {
                    Spacer()

                    keyboardDoneButton {
                        isLetterEditorFocused = false
                        dismissKeyboard()
                    }
                }
                .padding(.horizontal, 18)
                .frame(height: 44)
                .background(.ultraThinMaterial)
            }
        }
        .simultaneousGesture(
            TapGesture().onEnded {
                dismissKeyboard()
            }
        )
    }
    .onAppear {
        deliveryMode = "app"

        if reminderTimestamp > 0 {
            reminderDate = Date(
                timeIntervalSince1970: reminderTimestamp
            )
        }
    }
    .fullScreenCover(isPresented: $isShowingPaywall) {
        LevelUpPaywallView()
    }
}

    private var hasSavedLetter: Bool {
        savedAt > 0 && letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    private var savedLetterPreview: some View {
        VStack(alignment: .leading, spacing: 14) {
            LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 18, glassOverlayOpacity: 0.12) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Label("Saved letter", systemImage: "checkmark.circle")
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.76))
                        Spacer()
                        Text(formattedReminderDate)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.ink.opacity(0.56))
                    }

                    ScrollView(showsIndicators: false) {
                        Text(letterText)
                            .font(.system(size: 18, weight: .regular))
                            .lineSpacing(6)
                            .foregroundStyle(LevelUpColor.ink.opacity(0.88))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 270)
                }
            }

            HStack(spacing: 12) {
                letterActionButton(title: "Delete", isPrimary: false) {
                    deleteSavedLetter()
                }

                letterActionButton(title: "Edit", isPrimary: true) {
                    isEditingSavedLetter = true
                }
            }
        }
        .padding(.bottom, 22)
    }

    private var formattedReminderDate: String {
        guard reminderTimestamp > 0 else { return "No reminder" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: Date(timeIntervalSince1970: reminderTimestamp))
    }

    private var compactDatePicker: some View {
        DatePicker(
            "",
            selection: $reminderDate,
            in: Date()...,
            displayedComponents: [.date]
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .environment(\.locale, Locale(identifier: "en_US"))
        .font(LevelUpFont.body2Emphasized())
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .frame(height: 40)
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
    }

    private var compactTimePicker: some View {
        DatePicker(
            "",
            selection: $reminderDate,
            displayedComponents: [.hourAndMinute]
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .font(LevelUpFont.body2Emphasized())
        .padding(.horizontal, 8)
        .frame(height: 40)
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
    }

    private func letterActionButton(title: String, isPrimary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(isPrimary ? .white : LevelUpColor.ink.opacity(0.74))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    isPrimary ? LevelUpColor.ink.opacity(0.68) : .white.opacity(0.12),
                    in: Capsule(style: .continuous)
                )
                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func deliveryButton(title: String, icon: String, mode: String) -> some View {
        Button {
            if mode == "email", !levelUpStoreKitPaywallEnabled {
                return
            }
            if mode == "email", !isPro {
                isShowingPaywall = true
                return
            }
            deliveryMode = mode
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(deliveryMode == mode ? .white : LevelUpColor.ink.opacity(0.72))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(deliveryMode == mode ? LevelUpColor.ink.opacity(0.72) : .white.opacity(0.20), in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.56), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var letterStatusText: String {
        if savedAt > 0 {
            return "Saved. Lucy will remind you on the selected date."
        }
        if draftSavedAt > 0 || letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return "Draft saved. Come back here anytime to continue."
        }
        return ""
    }

    private func saveDraft() {
        guard letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else { return }
        draftSavedAt = Date().timeIntervalSince1970
    }

    private func saveLetter() {
        savedAt = Date().timeIntervalSince1970
        draftSavedAt = 0
        saveReminder()
    }

    private func deleteSavedLetter() {
        letterText = ""
        savedAt = 0
        draftSavedAt = 0
        reminderTimestamp = 0
        deliveryEmail = ""
        deliveryMode = "app"
        isEditingSavedLetter = true
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [LucyNotificationService.futureLetterReminderId])
    }

    private func saveReminder() {
        reminderTimestamp = reminderDate.timeIntervalSince1970
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [LucyNotificationService.futureLetterReminderId])

        guard deliveryMode == "app", reminderDate > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = "A letter from your past self"
        content.body = "Future \(userName), you left yourself something important."
        content.sound = .default
        content.userInfo = ["route": "future_letter"]

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: LucyNotificationService.futureLetterReminderId, content: content, trigger: trigger)

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct FutureLetterReadOnlyScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 72)

                    Text("A letter for\nFuture \(userName)")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .lineSpacing(-1)

                    LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 22, glassOverlayOpacity: 0.12) {
                        Text(letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "No letter saved yet." : letterText)
                            .font(.system(size: 19, weight: .regular))
                            .lineSpacing(6)
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer(minLength: 34)
                }
                .padding(.horizontal, 28)
            }
        }
    }
}

private struct FutureTimelineItem: Identifiable {
    let id: String
    let area: String
    let title: String
    let date: Date
    let isComplete: Bool
    let progress: Double
}

private struct LifeAreaTimelineCard: View {
    let items: [FutureTimelineItem]
    let scopeLabel: String

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("TIMELINE")
                        .font(LevelUpFont.eyebrow())
                        .tracking(1.8)
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    Image(systemName: "info.circle")
                        .font(.system(size: 16))
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    Spacer()
                    Text(scopeLabel)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.62))
                        .lineLimit(1)
                }

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(items.prefix(8).enumerated()), id: \.element.id) { index, item in
                        FutureTimelineRow(
                            item: item,
                            isLast: index == min(items.count, 8) - 1
                        )
                    }
                }
            }
        }
    }
}

private struct FutureTimelineRow: View {
    let item: FutureTimelineItem
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(item.isComplete ? .white.opacity(0.86) : .white.opacity(0.24))
                        .frame(width: 30, height: 30)
                    Circle()
                        .stroke(.white.opacity(0.86), lineWidth: 2)
                        .frame(width: 30, height: 30)
                    if item.isComplete {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(LevelUpColor.ink)
                    }
                }

                if isLast == false {
                    Rectangle()
                        .fill(.white.opacity(0.35))
                        .frame(width: 2, height: 58)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.date.formatted(date: .abbreviated, time: .omitted))
                    .font(LevelUpFont.body1Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
                Text(item.title)
                    .font(LevelUpFont.body1())
                    .foregroundStyle(LevelUpColor.glassText)
                    .lineLimit(2)
                Text(item.area)
                    .font(LevelUpFont.body2Emphasized())
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .padding(.bottom, isLast ? 0 : 14)

            Spacer()
        }
    }
}

struct MotivatePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedTopic: MotivateTopic = .all
    @State private var selectedVideo: PresentedLucyVideo?
    @State private var isShowingBoxBreathing = false
    @State private var isShowingDailyReflection = false
    @State private var isShowingGrounding = false
    @State private var isShowingIkigai = false
    @AppStorage("level_up_daily_reflection_text") private var dailyReflectionText = ""
    private let tiktokProfileURL = URL(string: "https://www.tiktok.com/@levelupbylucy")!

    private var videos: [LucyVideo] {
        let filtered = state.lucyVideos.filter { selectedTopic.matches($0) }
        guard selectedTopic == .all else { return filtered }
        let figmaOrder = ["video_02", "video_01", "video_03"]
        return filtered.sorted {
            (figmaOrder.firstIndex(of: $0.id) ?? filtered.count) < (figmaOrder.firstIndex(of: $1.id) ?? filtered.count)
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    MotivateHeader()
                        .padding(.horizontal, 16)

                    motivateTopicFilterBar(width: geometry.size.width)

                    activityContent(width: geometry.size.width)

                    if selectedTopic != .all {
                        fromLucyVideosBlock(width: geometry.size.width)
                    }
                }
                .frame(width: geometry.size.width, alignment: .leading)
                .padding(.bottom, 110)
            }
            .background {
                LevelUpAppBackground()
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(item: $selectedVideo) { video in
            LucyFullScreenVideoPlayer(url: video.url, tiktokURL: video.tiktokURL)
        }
        .fullScreenCover(isPresented: $isShowingBoxBreathing) {
            BoxBreathingSessionView()
        }
        .fullScreenCover(isPresented: $isShowingDailyReflection) {
            DailyReflectionScreen(text: $dailyReflectionText)
        }
        .fullScreenCover(isPresented: $isShowingGrounding) {
            Grounding54321Screen()
        }
        .fullScreenCover(isPresented: $isShowingIkigai) {
            IkigaiScreen()
        }
    }

    private func shows(_ topic: MotivateTopic) -> Bool {
        selectedTopic == .all || selectedTopic == topic
    }

    @ViewBuilder
    private func activityContent(width: CGFloat) -> some View {
        if selectedTopic == .all {
            HStack(spacing: 10) {
                DailyQuoteMotivateCard()
                    .frame(width: (width - 26) / 2)
                    .frame(height: 192)

                VStack(spacing: 10) {
                    Button {
                        isShowingBoxBreathing = true
                    } label: {
                        BoxBreathingBannerCard()
                    }
                    .buttonStyle(.plain)

                    Button {
                        isShowingDailyReflection = true
                    } label: {
                        DailyReflectionBannerCard()
                    }
                    .buttonStyle(.plain)
                }
                .frame(width: (width - 26) / 2)
                .frame(height: 192)
            }
            .padding(.horizontal, 8)

            fromLucyVideosBlock(width: width)
                .padding(.top, -16)

            FocusSessionCard()
                .padding(.horizontal, 8)
                .padding(.top, -10)

            Button {
                isShowingGrounding = true
            } label: {
                Grounding54321BannerCard()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.top, -10)

            Button {
                isShowingIkigai = true
            } label: {
                IkigaiBannerCard()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.top, -10)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if selectedTopic == .motivation {
                    DailyQuoteMotivateCard()
                        .frame(width: (width - 26) / 2)
                }

                if selectedTopic == .mindset {
                    Button {
                        isShowingBoxBreathing = true
                    } label: {
                        BoxBreathingBannerCard()
                            .frame(width: (width - 26) / 2)
                    }
                    .buttonStyle(.plain)

                    Button {
                        isShowingGrounding = true
                    } label: {
                        Grounding54321BannerCard()
                    }
                    .buttonStyle(.plain)
                }

                if selectedTopic == .growth {
                    Button {
                        isShowingDailyReflection = true
                    } label: {
                        DailyReflectionBannerCard()
                            .frame(width: (width - 26) / 2)
                    }
                    .buttonStyle(.plain)

                    Button {
                        isShowingIkigai = true
                    } label: {
                        IkigaiBannerCard()
                    }
                    .buttonStyle(.plain)
                }

                if selectedTopic == .discipline {
                    FocusSessionCard()
                }
            }
            .padding(.horizontal, 8)
        }
    }

    private func fromLucyVideosBlock(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            FromLucySectionHeader()
                .padding(.horizontal, 14)
                .padding(.top, 6)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(videos) { video in
                        LucyVideoCoverCard(video: video, width: width * 0.62, height: 238) {
                            if let url = await state.videoURL(for: video) {
                                await MainActor.run {
                                    selectedVideo = PresentedLucyVideo(url: url, tiktokURL: tiktokProfileURL)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(width: width, alignment: .leading)

            if videos.isEmpty {
                Text("More videos are coming soon.")
                    .font(LevelUpFont.bodyStrong())
                    .foregroundStyle(LevelUpColor.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.white.opacity(0))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(.white.opacity(0.72), lineWidth: 0)
        )
        
    }

    private func motivateTopicFilterBar(width: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MotivateTopic.displayOrder) { topic in
                    Button {
                        selectedTopic = topic
                    } label: {
                        Text(topic.title)
                            .font(LevelUpFont.body2Emphasized())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .foregroundStyle(LevelUpColor.glassText)
                            .background(
                                selectedTopic == topic ? Color.white.opacity(0.30) : Color.clear,
                                in: Capsule(style: .continuous)
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(selectedTopic == topic ? Color.white.opacity(0.86) : .white.opacity(0.7), lineWidth: selectedTopic == topic ? 1.2 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
            .padding(.horizontal, 16)
        }
        .frame(width: width, alignment: .leading)
    }
}

private struct FocusSessionCard: View {
    @State private var selectedMinutes = 5
    @State private var isRunning = false
    @State private var endDate = Date()
    @State private var remainingSeconds = 5 * 60
    @State private var isShowingFocusSession = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 26,
            contentPadding: 16,
            glassOverlayColor: Color(hex: 0x575757),
            glassOverlayOpacity: 0.22
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(selectedMinutes) MIN FOCUS SESSION")
                        .font(LevelUpFont.body1Emphasized())
                        .tracking(0.7)
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    ScienceBasedTag(
                        title: "Focus Session",
                        evidence: .focusSession
                    )
                }

                Text("Short focused sessions boost productivity\nand reduce stress.")
                    .font(.system(size: 14, weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 104, height: 104)
                            .overlay(Circle().stroke(.white.opacity(0.82), lineWidth: 2))
                            .shadow(color: .white.opacity(0.24), radius: 18)

                        Circle()
                            .stroke(.white.opacity(0.28), style: StrokeStyle(lineWidth: 1, dash: [1, 8]))
                            .frame(width: 90, height: 90)

                        VStack(spacing: 2) {
                            Text(timeLabel)
                                .font(.system(size: 27, weight: .light))
                                .foregroundStyle(LevelUpColor.glassText)
                            Text("Focus time")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Set focus time")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)

                        HStack(spacing: 8) {
                            ForEach([5, 10, 15, 25, 60], id: \.self) { minute in
                                Button {
                                    setMinutes(minute)
                                } label: {
                                    Text("\(minute)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(LevelUpColor.glassText)
                                        .frame(width: 38, height: 34)
                                        .background(
                                            selectedMinutes == minute ? .white.opacity(0.26) : .white.opacity(0.09),
                                            in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        HStack(spacing: 10) {
                            Button { adjustMinutes(by: -5) } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: 13, weight: .bold))
                                    .frame(width: 34, height: 30)
                            }
                            .disabled(selectedMinutes <= 1)

                            Spacer(minLength: 8)

                            Text("\(selectedMinutes) min")
                                .font(.system(size: 13, weight: .semibold))
                                .frame(minWidth: 68)

                            Spacer(minLength: 8)

                            Button { adjustMinutes(by: 5) } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .frame(width: 34, height: 30)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(LevelUpColor.glassText)
                        .padding(5)
                        .background(.white.opacity(0.10), in: Capsule(style: .continuous))

                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                Button {
                    toggleTimer()
                } label: {
                    HStack {
                        Spacer()
                        Text(isRunning ? "Pause Focus Session" : "Start Focus Session")
                            .font(.system(size: 16, weight: .semibold))
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                    .foregroundStyle(LevelUpColor.glassText)
                    .frame(height: 44)
                    .background(.white.opacity(0.20), in: Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            remainingSeconds = max(0, Int(endDate.timeIntervalSinceNow.rounded(.up)))
            if remainingSeconds <= 0 {
                isRunning = false
                remainingSeconds = selectedMinutes * 60
            }
        }
        .fullScreenCover(isPresented: $isShowingFocusSession) {
            FocusSessionFullScreenView(minutes: selectedMinutes)
        }
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func setMinutes(_ minute: Int) {
        selectedMinutes = min(120, max(1, minute))
        if !isRunning { remainingSeconds = selectedMinutes * 60 }
    }

    private func adjustMinutes(by value: Int) {
        setMinutes(selectedMinutes + value)
    }

    private func toggleTimer() {
        if isRunning {
            isRunning = false
            return
        }
        remainingSeconds = selectedMinutes * 60
        isShowingFocusSession = true
    }
}

private struct FocusSessionFullScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    let minutes: Int

    @State private var startedAt = Date()
    @State private var remainingSeconds = 0
    @State private var isPaused = false
    @State private var didFinish = false
    @State private var pauseStartedAt: Date?
    @State private var liveActivity: Activity<FocusSessionActivityAttributes>?

    private let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    private var totalSeconds: Int {
        max(1, minutes * 60)
    }

    private var progress: Double {
        1 - Double(max(0, remainingSeconds)) / Double(totalSeconds)
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            Color(hex: 0x575757)
                .opacity(0.18)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            GeometryReader { proxy in
                let isLandscape = verticalSizeClass == .compact || proxy.size.width > proxy.size.height
                let diameter = focusCircleDiameter(for: proxy.size)

                let ringWidth: CGFloat = isLandscape ? 4 : 8

                let timeFontSize: CGFloat = isLandscape
                    ? max(34, min(52, diameter * 0.20))
                    : 58

                let labelFontSize: CGFloat = isLandscape
                    ? max(14, min(18, diameter * 0.07))
                    : 18
                let landscapePauseX = min(
                    max(104, proxy.size.width * 0.88),
                    proxy.size.width - 104
                )
                let landscapePauseY = proxy.size.height * 0.50

                if isLandscape {

    // MARK: - LANDSCAPE

    ZStack {

        // Timer circle
        focusCircleView(
            diameter: diameter,
            ringWidth: ringWidth,
            timeFontSize: timeFontSize,
            labelFontSize: labelFontSize
        )
            .position(
                x: proxy.size.width * 0.50,
                y: proxy.size.height * 0.50
            )
            .zIndex(0)

        // Pause / Resume button
        if !didFinish {
            focusPauseButton(
                width: 176,
                height: 52
            )
            .position(
                x: landscapePauseX,
                y: landscapePauseY
            )
            .zIndex(2)
        }

        // Close button
        closeButton
            .position(
                x: landscapePauseX,
                y: landscapePauseY - 82
            )
            .zIndex(3)

        // Done button after focus completes
        if didFinish {
            Button {
                dismiss()
            } label: {
                Text(actionTitle)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 260)
                    .frame(height: 58)
                    .background(
                        .ultraThinMaterial,
                        in: Capsule(style: .continuous)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(
                                .white.opacity(0.70),
                                lineWidth: 1
                            )
                    )
            }
            .buttonStyle(.plain)
            .position(
                x: proxy.size.width * 0.78,
                y: proxy.size.height * 0.50
            )
        }
    }
    .frame(
        width: proxy.size.width,
        height: proxy.size.height
    )

} else {

                    // MARK: - PORTRAIT

                    VStack {
                        HStack {
                            Spacer()

                            closeButton
                        }
                        .padding(.top, 62)
                        .padding(.horizontal, 24)

                        Spacer()

                        focusCircleView(
                            diameter: diameter,
                            ringWidth: ringWidth,
                            timeFontSize: timeFontSize,
                            labelFontSize: labelFontSize
                        )

                        if !didFinish {
                            focusPauseButton(
                                width: 176,
                                height: 52
                            )
                            .padding(.top, 18)
                        }

                        Spacer()

                        if didFinish {
                            Button {
                                dismiss()
                            } label: {
                                Text(actionTitle)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 62)
                                    .background(
                                        .ultraThinMaterial,
                                        in: Capsule(style: .continuous)
                                    )
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .stroke(
                                                .white.opacity(0.70),
                                                lineWidth: 1
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 34)
                            .padding(.bottom, 34)
                        }
                    }
                }
            }
        }
        .onAppear {
            LevelUpOrientationLock.set(.allButUpsideDown)
            startedAt = Date()
            remainingSeconds = totalSeconds
            didFinish = false
            startLiveActivity()
        }
        .onDisappear {
            LevelUpOrientationLock.set(.portrait)
            endLiveActivity(afterCompletion: didFinish)
        }
        .onReceive(timer) { _ in
            guard !isPaused, !didFinish else { return }

            remainingSeconds = max(
                0,
                totalSeconds - Int(
                    Date()
                        .timeIntervalSince(startedAt)
                        .rounded(.down)
                )
            )

            if remainingSeconds <= 0 {
                remainingSeconds = 0
                didFinish = true
                updateLiveActivity(isPaused: false)
                endLiveActivity(afterCompletion: true)
            }
        }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                .frame(width: 48, height: 48)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: 18,
                        style: .continuous
                    )
                    .stroke(
                        .white.opacity(0.70),
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60

        return String(
            format: "%02d:%02d",
            minutes,
            seconds
        )
    }

    private func focusCircleView(
        diameter: CGFloat,
        ringWidth: CGFloat,
        timeFontSize: CGFloat,
        labelFontSize: CGFloat
    ) -> some View {
        ZStack {
            Circle()
                .stroke(
                    .white.opacity(0.18),
                    lineWidth: ringWidth
                )

            Circle()
                .trim(
                    from: 0,
                    to: progress
                )
                .stroke(
                    .white.opacity(0.92),
                    style: StrokeStyle(
                        lineWidth: ringWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))

            FocusGlowLight()
                .offset(
                    glowOffset(
                        size: diameter * 0.96
                    )
                )

            VStack(spacing: 8) {
                Text(timeLabel)
                    .font(
                        .system(
                            size: timeFontSize,
                            weight: .light
                        )
                    )
                    .foregroundStyle(LevelUpColor.ink)

                Text(
                    didFinish
                        ? "Focus complete"
                        : "\(minutes) min focus"
                )
                .font(
                    .system(
                        size: labelFontSize,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    LevelUpColor.ink.opacity(0.70)
                )

                if didFinish {
                    Text("Nice work. Take one breath before you return.")
                        .font(
                            .system(
                                size: 15,
                                weight: .regular
                            )
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(
                            LevelUpColor.ink.opacity(0.62)
                        )
                        .padding(.horizontal, 28)
                }
            }
        }
        .frame(
            width: diameter,
            height: diameter
        )
        .contentShape(Circle())
        .onTapGesture {
            guard didFinish == false else { return }
            togglePause()
        }
    }

    private func focusPauseButton(
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        Button {
            togglePause()
        } label: {
            HStack(spacing: 10) {
                Text(
                    isPaused
                        ? "Resume"
                        : "Pause"
                )

                Image(
                    systemName: isPaused
                        ? "play.fill"
                        : "pause.fill"
                )
            }
            .font(
                .system(
                    size: 18,
                    weight: .semibold
                )
            )
            .foregroundStyle(.white)
            .frame(
                width: width,
                height: height
            )
            .background(
                .ultraThinMaterial,
                in: Capsule(style: .continuous)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        .white.opacity(0.70),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func togglePause() {
        if isPaused {
            if let pauseStartedAt {
                startedAt = startedAt.addingTimeInterval(
                    Date()
                        .timeIntervalSince(pauseStartedAt)
                )
            }

            pauseStartedAt = nil
            isPaused = false
            updateLiveActivity(isPaused: false)

        } else {
            pauseStartedAt = Date()
            isPaused = true
            updateLiveActivity(isPaused: true)
        }
    }

    private var actionTitle: String {
        if didFinish {
            return "Done"
        }

        return isPaused
            ? "Resume"
            : "Pause"
    }

    private func glowOffset(
        size: CGFloat
    ) -> CGSize {
        let radius = size / 2
        let angle =
            progress * 2 * Double.pi
            - Double.pi / 2

        return CGSize(
            width: CGFloat(cos(angle)) * radius,
            height: CGFloat(sin(angle)) * radius
        )
    }

    private func focusCircleDiameter(
        for size: CGSize
    ) -> CGFloat {
        let isLandscape =
            size.width > size.height

        if isLandscape {
            return min(
                size.height * 0.72,
                570
            )
        } else {
            return min(
                size.width * 0.82,
                340
            )
        }
    }

    private func liveActivityState(
        isPaused: Bool
    ) -> FocusSessionActivityAttributes.ContentState {
        FocusSessionActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(
                TimeInterval(
                    max(
                        0,
                        remainingSeconds
                    )
                )
            ),
            isPaused: isPaused,
            title: "\(minutes) min focus"
        )
    }

    private func startLiveActivity() {
        guard liveActivity == nil else { return }
        guard #available(iOS 16.2, *) else { return }

        let attributes =
            FocusSessionActivityAttributes(
                title: "\(minutes) min focus"
            )

        let state =
            liveActivityState(
                isPaused: false
            )

        do {
            liveActivity =
                try Activity<
                    FocusSessionActivityAttributes
                >.request(
                    attributes: attributes,
                    content: ActivityContent(
                        state: state,
                        staleDate: state.endDate
                            .addingTimeInterval(30)
                    ),
                    pushType: nil
                )

        } catch {
            liveActivity = nil
        }
    }

    private func updateLiveActivity(
        isPaused: Bool
    ) {
        guard #available(iOS 16.2, *),
              let liveActivity
        else {
            return
        }

        let state =
            liveActivityState(
                isPaused: isPaused
            )

        Task {
            await liveActivity.update(
                ActivityContent(
                    state: state,
                    staleDate: state.endDate
                        .addingTimeInterval(30)
                )
            )
        }
    }

    private func endLiveActivity(
        afterCompletion: Bool
    ) {
        guard #available(iOS 16.2, *),
              let liveActivity
        else {
            return
        }

        let state =
            liveActivityState(
                isPaused: didFinish
            )

        self.liveActivity = nil

        Task {
            await liveActivity.end(
                ActivityContent(
                    state: state,
                    staleDate: nil
                ),
                dismissalPolicy:
                    afterCompletion
                    ? .after(
                        Date()
                            .addingTimeInterval(60)
                    )
                    : .immediate
            )
        }
    }
}

private struct FocusGlowLight: View {
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [.white.opacity(0.90), .white.opacity(0.36), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 28
                )
            )
            .frame(width: 56, height: 56)
            .blur(radius: 2)
            .blendMode(.screen)
            .allowsHitTesting(false)
    }
}

private struct Grounding54321BannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 14,
            glassOverlayColor: .white,
            glassOverlayOpacity: 0.08
        ) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.16))
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "hand.raised")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(LevelUpColor.glassText)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("5-4-3-2-1 RESET")
                            .font(LevelUpFont.body1Emphasized())
                            .tracking(0.8)
                            .foregroundStyle(LevelUpColor.glassText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)

                        ScienceBasedTag(
                            title: "5-4-3-2-1 Reset",
                            evidence: .sensoryGrounding
                        )
                    }

                    Text("Ground yourself through your senses.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                }

                Spacer(minLength: 10)

                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText)
            }
        }
    }
}

private struct SavedGrounding54321Card: View {
    let text: String
    let savedAt: Double
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingActions = false

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.86))
                        .frame(width: 58)
                        .frame(maxHeight: .infinity)
                        .background(.white.opacity(0.72))
                }
                .buttonStyle(.plain)

                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 58)
                        .frame(maxHeight: .infinity)
                        .background(LevelUpColor.destructive.opacity(0.88))
                }
                .buttonStyle(.plain)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .opacity(isShowingActions || dragOffset < -12 ? 1 : 0)

            LevelUpFrostedGlassCard(
                cornerRadius: 22,
                contentPadding: 14,
                glassOverlayColor: Color(hex: 0x575757),
                glassOverlayOpacity: 0.18
            ) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Saved reset", systemImage: "checkmark.circle")
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                        Spacer()
                        Text(savedDateText)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.68))
                    }

                    Text(text)
                        .font(LevelUpFont.caption())
                        .lineSpacing(3)
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.82))
                        .lineLimit(4)
                }
            }
            .offset(x: dragOffset)
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    guard abs(horizontal) > abs(vertical) else { return }
                    if horizontal < 0 {
                        dragOffset = max(horizontal, -116)
                        isShowingActions = true
                    } else if isShowingActions {
                        dragOffset = min(horizontal - 116, 0)
                    }
                }
                .onEnded { value in
                    let horizontal = value.translation.width
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        if horizontal < -70 {
                            dragOffset = -116
                            isShowingActions = true
                        } else {
                            dragOffset = 0
                            isShowingActions = false
                        }
                    }
                }
        )
    }

    private var savedDateText: String {
        guard savedAt > 0 else { return "Today" }
        return Date(timeIntervalSince1970: savedAt).formatted(date: .abbreviated, time: .shortened)
    }
}

private struct IkigaiBannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 14,
            glassOverlayColor: .black,
            glassOverlayOpacity: 0.92
        ) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.white.opacity(0.14))
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "sparkles")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    Text("IKIGAI")
                        .font(LevelUpFont.body1Emphasized())
                        .tracking(0.8)
                        .foregroundStyle(.white)

                    Text("Find what pulls you forward.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(.white.opacity(0.76))
                        .lineLimit(2)
                }

                Spacer(minLength: 10)

                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
    }
}

private struct FromLucySectionHeader: View {
    var body: some View {
        Text("FROM LUCY")
            .font(LevelUpFont.body1())
            .foregroundStyle(LevelUpColor.ink)
            .tracking(2.2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct IkigaiScreen: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.86))
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.32), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                Text("Ikigai")
                    .font(LevelUpFont.heading2())
                    .foregroundStyle(.white)

                Text("Explore Ikigai, a Japanese concept that means \"a reason for being.\" It is the intersection of what you love, what you are good at, what the world needs, and what you can be paid for.")
                    .font(LevelUpFont.body1())
                    .lineSpacing(6)
                    .foregroundStyle(.white.opacity(0.76))

                BundledImage(name: "ikigai", contentMode: .fit)
                    .padding(.top, 16)
                    .padding(.horizontal, -20)
                    .frame(maxWidth: .infinity)
                    .frame(height: 370)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.18), lineWidth: 0)
                    )

               /* VStack(spacing: 12) {
                    ikigaiPrompt("What do I love?")
                    ikigaiPrompt("What am I naturally good at?")
                    ikigaiPrompt("What does my world need from me?")
                    ikigaiPrompt("What can I build or offer sustainably?")
                }*/

                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.top, 32)
            .padding(.bottom, 34)
        }
    }

    private func ikigaiPrompt(_ title: String) -> some View {
        Text(title)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 1))
    }
}

private struct Grounding54321Screen: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("level_up_grounding_54321_saved_text") private var savedGroundingText = ""
    @AppStorage("level_up_grounding_54321_saved_at") private var savedGroundingAt: Double = 0
    @State private var answers = Array(repeating: "", count: 5)
    @FocusState private var focusedPrompt: Int?

    private let prompts: [(count: String, title: String, subtitle: String, icon: String)] = [
        ("5", "Things you can see", "Look around and name five visible details.", "eye"),
        ("4", "Things you can touch", "Notice textures, temperature, pressure or weight.", "hand.tap"),
        ("3", "Things you can hear", "Listen for three sounds near or far.", "ear"),
        ("2", "Things you can smell", "Find two scents, even very subtle ones.", "nose"),
        ("1", "Thing you can taste", "Notice one taste or sensation in your mouth.", "mouth")
    ]

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 62)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Text("5-4-3-2-1")
                                .font(LevelUpFont.heading2())
                                .tracking(-1.1)
                                .foregroundStyle(LevelUpColor.ink)
                            ScienceBasedTag(
                                title: "5-4-3-2-1 Reset",
                                evidence: .sensoryGrounding
                            )
                        }

                        Text("Reset through your senses.")
                            .font(LevelUpFont.heading2())
                            .tracking(-1.1)
                            .italic()
                            .foregroundStyle(LevelUpColor.ink)
                    }

                    Text("Let your attention land on the world around you.")
                        .font(LevelUpFont.body1())
                        .lineSpacing(5)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.76))

                    if savedGroundingText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                        SavedGrounding54321Card(
                            text: savedGroundingText,
                            savedAt: savedGroundingAt,
                            onEdit: loadSavedGroundingForEditing,
                            onDelete: deleteSavedGrounding
                        )
                    }

                    VStack(spacing: 12) {
                        ForEach(prompts.indices, id: \.self) { index in
                            groundingPrompt(index)
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            answers = Array(repeating: "", count: prompts.count)
                            dismissKeyboard()
                        } label: {
                            Text("Clear")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(.white.opacity(0.12), in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        Button {
                            dismissKeyboard()
                            saveGroundingReset()
                        } label: {
                            Text("Save")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }

    private func groundingPrompt(_ index: Int) -> some View {
        let prompt = prompts[index]
        return LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 16, glassOverlayOpacity: 0.10) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 50, height: 50)
                        .overlay(Text(prompt.count).font(.system(size: 22, weight: .bold)).foregroundStyle(LevelUpColor.glassText))

                    VStack(alignment: .leading, spacing: 4) {
                        Label(prompt.title, systemImage: prompt.icon)
                            .font(LevelUpFont.body1Emphasized())
                            .foregroundStyle(LevelUpColor.glassText)
                        Text(prompt.subtitle)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    }
                }

                TextField("Write here", text: $answers[index], axis: .vertical)
                    .font(LevelUpFont.body1())
                    .textInputAutocapitalization(.sentences)
                    .focused($focusedPrompt, equals: index)
                    .submitLabel(.done)
                    .foregroundStyle(LevelUpColor.glassText)
                    .padding(14)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private func dismissKeyboard() {
        focusedPrompt = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func saveGroundingReset() {
        let rows = prompts.indices.compactMap { index -> String? in
            let answer = answers[index].trimmingCharacters(in: .whitespacesAndNewlines)
            guard answer.isEmpty == false else { return nil }
            return "\(prompts[index].count). \(prompts[index].title): \(answer)"
        }
        savedGroundingText = rows.joined(separator: "\n")
        savedGroundingAt = Date().timeIntervalSince1970
    }

    private func loadSavedGroundingForEditing() {
        let lines = savedGroundingText.components(separatedBy: .newlines)
        answers = prompts.map { prompt in
            let prefix = "\(prompt.count). \(prompt.title): "
            guard let line = lines.first(where: { $0.hasPrefix(prefix) }) else { return "" }
            return String(line.dropFirst(prefix.count))
        }
    }

    private func deleteSavedGrounding() {
        savedGroundingText = ""
        savedGroundingAt = 0
        answers = Array(repeating: "", count: prompts.count)
    }
}

// MARK: - Daily Reflection

private struct DailyReflectionScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var text: String
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var displayedMonth = Calendar.current.startOfDay(for: Date())
    @State private var isShowingMonthCalendar = false
    @State private var moodIndex: Int? = nil
    @State private var win = ""
    @State private var learn = ""
    @State private var next = ""
    @FocusState private var focusedReflectionField: ReflectionField?

    private let defaults = UserDefaults.standard
    private let calendar = Calendar.current

    private enum ReflectionField: Hashable {
        case win
        case learn
        case next
    }

    var body: some View {
        ZStack {
            Color(hex: 0xaea8a4)
                .opacity(0.52)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        Spacer()
                        Button {
                            saveCurrentReflection()
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 28)

                    Text("Daily reflection")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, -8)

                    Text("Reflect. Learn. Grow.")
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, 6)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 30)

                    reflectionWeekOverview
                        .padding(.top, 24)

                    moodPrompt
                        .padding(.top, 10)
                    reflectionPrompt("What went well today?", text: $win, field: .win)
                        .padding(.top, 18)
                    reflectionPrompt("What did I learn about myself?", text: $learn, field: .learn)
                        .padding(.top, 16)
                    reflectionPrompt("What is one small step for tomorrow?", text: $next, field: .next)
                        .padding(.top, 16)

                    Button {
                        saveCurrentReflection()
                        dismiss()
                    } label: {
                        Text("Save reflection")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    keyboardDoneButton { dismissKeyboard() }
                }
            }
            .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
        }
        .onAppear {
            displayedMonth = calendar.startOfDay(for: selectedDate)
            loadReflection(for: selectedDate)
        }
        .onChange(of: selectedDate) { newValue in
            loadReflection(for: newValue)
        }
        .sheet(isPresented: $isShowingMonthCalendar) {
            ZStack {
                LevelUpAppBackground()
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button {
                            isShowingMonthCalendar = false
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Reflection calendar")
                        .font(LevelUpFont.heading3())
                        .foregroundStyle(LevelUpColor.ink)

                    reflectionCalendar
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 30)
            }
            .presentationDetents([.large])
        }
    }
private var reflectionWeekOverview: some View {
    GeometryReader { geometry in
        let spacing: CGFloat = 6
        let horizontalInset: CGFloat = 6
        let dayWidth = max(36, (geometry.size.width - horizontalInset * 2 - spacing * 6) / 7)

        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(reflectionTimelineDates, id: \.self) { day in
                        reflectionDayButton(for: day)
                            .frame(width: dayWidth)
                            .id(dayKey(day))
                    }
                }
                .padding(.horizontal, horizontalInset)
                .padding(.vertical, 5)
            }
            .onAppear {
                proxy.scrollTo(dayKey(startOfReflectionWeek(for: Date())), anchor: .leading)
            }
        }
    }
    .frame(height: 94)
    .contentShape(Rectangle())
    .animation(.easeOut(duration: 0.18), value: selectedDate)
    .highPriorityGesture(reflectionDaySwipeGesture)
}

private func reflectionDayButton(for day: Date) -> some View {
    let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
    let isToday = calendar.isDateInToday(day)
    let mood = moodForDay(day)

    return Button {
        saveCurrentReflection()
        selectedDate = calendar.startOfDay(for: day)
    } label: {
        VStack(spacing: 8) {
            Text(weekLabel(for: day))
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(isSelected ? LevelUpColor.ink : LevelUpColor.ink.opacity(0.58))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            ZStack {
                if let mood {
                    MoodFaceBadge(mood: mood, isSelected: isSelected, size: isSelected ? 44 : 38)
                } else {
                    Circle()
                        .fill(.white.opacity(isSelected ? 0.24 : 0.12))
                        .frame(width: 38, height: 38)

                    Circle()
                        .stroke(.white.opacity(isSelected ? 0.74 : 0.32), lineWidth: isSelected ? 1.4 : 1)
                        .frame(width: isSelected ? 44 : 38, height: isSelected ? 44 : 38)

                    Text("\(calendar.component(.day, from: day))")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.84))
                }
            }

            Circle()
                .fill((isToday || hasReflection(on: day)) ? LevelUpColor.ink.opacity(0.70) : .clear)
                .frame(width: 4, height: 4)
        }
    }
    .buttonStyle(.plain)
}

private var reflectionDaySwipeGesture: some Gesture {
    DragGesture(minimumDistance: 44)
        .onEnded { value in
            let horizontal = value.translation.width
            let vertical = value.translation.height
            guard abs(horizontal) > abs(vertical), abs(horizontal) > 54 else { return }
            shiftReflectionDate(by: horizontal < 0 ? 1 : -1)
        }
}

private var reflectionTimelineDates: [Date] {
    let currentWeekStart = startOfReflectionWeek(for: Date())
    guard let start = calendar.date(byAdding: .day, value: -14, to: currentWeekStart) else { return [] }
    return (0..<42).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
}

private func startOfReflectionWeek(for date: Date) -> Date {
    let day = calendar.startOfDay(for: date)
    let weekday = calendar.component(.weekday, from: day)
    let daysFromMonday = (weekday + 5) % 7
    return calendar.date(byAdding: .day, value: -daysFromMonday, to: day) ?? day
}

private func weekLabel(for date: Date) -> String {
    if calendar.isDateInToday(date) { return "Today" }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "E"
    return formatter.string(from: date)
}

private func shiftReflectionDate(by days: Int) {
    saveCurrentReflection()
    selectedDate = calendar.startOfDay(for: calendar.date(byAdding: .day, value: days, to: selectedDate) ?? selectedDate)
}

private func moodForDay(_ date: Date) -> Int? {
    defaults.object(forKey: reflectionKey("mood", date: date)) as? Int
}

    private func moodColor(for mood: Int) -> Color {
        levelUpMoodColor(for: mood)
}

private var reflectionCalendar: some View {

        LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 14, glassOverlayOpacity: 0.10) {
            VStack(spacing: 12) {
                HStack {
                    Button { changeMonth(by: -1) } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 15, weight: .semibold))

                    Spacer()

                    Button { changeMonth(by: 1) } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(LevelUpColor.ink)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                    ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { weekday in
                        Text(weekday)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.48))
                    }

                    ForEach(monthDays, id: \.self) { day in
                        Button {
                            saveCurrentReflection()
                            selectedDate = day
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(calendar.component(.day, from: day))")
                                    .font(.system(size: 13, weight: calendar.isDate(day, inSameDayAs: selectedDate) ? .bold : .semibold))
                                Circle()
                                    .fill(hasReflection(on: day) ? LevelUpColor.ink.opacity(0.68) : .clear)
                                    .frame(width: 4, height: 4)
                            }
                            .foregroundStyle(LevelUpColor.ink.opacity(calendar.isDate(day, equalTo: displayedMonth, toGranularity: .month) ? 1 : 0.26))
                            .frame(height: 40)
                            .frame(maxWidth: .infinity)
                            .background(
                                calendar.isDate(day, inSameDayAs: selectedDate) ? .white.opacity(0.28) : .clear,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var monthDays: [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: displayedMonth) else { return [] }
        let startWeekday = calendar.component(.weekday, from: interval.start)
        let mondayOffset = (startWeekday + 5) % 7
        let gridStart = calendar.date(byAdding: .day, value: -mondayOffset, to: interval.start) ?? interval.start
        return (0..<42).compactMap { calendar.date(byAdding: .day, value: $0, to: gridStart) }
    }

    private func changeMonth(by value: Int) {
        saveCurrentReflection()
        displayedMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) ?? displayedMonth
    }

    private func reflectionKey(_ suffix: String, date: Date) -> String {
        "level_up_daily_reflection_\(dayKey(date))_\(suffix)"
    }

    private func hasReflection(on date: Date) -> Bool {
        if defaults.object(forKey: reflectionKey("mood", date: date)) is Int {
            return true
        }
        return ["mood", "win", "learn", "next"].contains { suffix in
            let value = defaults.string(forKey: reflectionKey(suffix, date: date)) ?? ""
            return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
    }

    private func loadReflection(for date: Date) {
        moodIndex = defaults.object(forKey: reflectionKey("mood", date: date)) as? Int
        win = defaults.string(forKey: reflectionKey("win", date: date)) ?? ""
        learn = defaults.string(forKey: reflectionKey("learn", date: date)) ?? ""
        next = defaults.string(forKey: reflectionKey("next", date: date)) ?? ""
    }

    private func saveCurrentReflection() {
        if let moodIndex {
            defaults.set(moodIndex, forKey: reflectionKey("mood", date: selectedDate))
        } else {
            defaults.removeObject(forKey: reflectionKey("mood", date: selectedDate))
        }
        defaults.set(win, forKey: reflectionKey("win", date: selectedDate))
        defaults.set(learn, forKey: reflectionKey("learn", date: selectedDate))
        defaults.set(next, forKey: reflectionKey("next", date: selectedDate))
        text = [win, learn, next]
            .filter { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
            .joined(separator: "\n\n")
    }

    private var moodPrompt: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How did you feel today?")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)

            HStack(spacing: 14) {
                ForEach([4, 3, 2, 1, 0], id: \.self) { index in
                    Button {
                        moodIndex = index
                    } label: {
                        MoodFaceBadge(
                            mood: index,
                            isSelected: index == moodIndex,
                            size: 52,
                            usesMoodColorWhenUnselected: false
                        )
                            .scaleEffect(index == moodIndex ? 1.08 : 1)
                            .shadow(color: index == moodIndex ? LevelUpColor.ink.opacity(0.16) : .clear, radius: 10, y: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func reflectionPrompt(_ question: String, text: Binding<String>, field: ReflectionField) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)
            TextEditor(text: text)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(LevelUpColor.ink)
                .focused($focusedReflectionField, equals: field)
                .frame(height: 54)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.48), lineWidth: 1))
        }
    }

    private func dismissKeyboard() {
        focusedReflectionField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct MoodFaceIcon: View {
    let mood: Int
    let isSelected: Bool
    let featureScale: CGFloat

    init(mood: Int, isSelected: Bool, featureScale: CGFloat = 1) {
        self.mood = mood
        self.isSelected = isSelected
        self.featureScale = featureScale
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let faceColor = LevelUpColor.ink.opacity(isSelected ? 0.88 : 0.58)

            ZStack {
                // Eyes
                HStack(spacing: side * 0.22 * featureScale) {
                    Circle()
                        .fill(faceColor)
                        .frame(
                            width: side * 0.15 * featureScale,
                            height: side * 0.15 * featureScale
                        )

                    Circle()
                        .fill(faceColor)
                        .frame(
                            width: side * 0.15 * featureScale,
                            height: side * 0.15 * featureScale
                        )
                }
                .offset(y: -side * 0.14)

                // Mouth
                MoodMouth(mood: mood)
                    .stroke(
                        faceColor,
                        style: StrokeStyle(
                            lineWidth: max(0.65, side * 0.06 * featureScale),
                            lineCap: .round,
                            lineJoin: .round
                        )
                    )
                    .frame(
                        width: side * 0.76,
                        height: side * 0.46
                    )
                    .offset(y: side * 0.17)
            }
            .frame(
                width: proxy.size.width,
                height: proxy.size.height
            )
        }
        .accessibilityLabel(
            ["Very good", "Good", "Okay", "Low", "Very low"][mood]
        )
    }
}

private struct MoodFaceBadge: View {
    let mood: Int
    let isSelected: Bool
    let size: CGFloat
    let faceScale: CGFloat
    let featureScale: CGFloat
    let usesMoodColorWhenUnselected: Bool

    init(
        mood: Int,
        isSelected: Bool,
        size: CGFloat,
        faceScale: CGFloat = 0.63,
        featureScale: CGFloat = 1,
        usesMoodColorWhenUnselected: Bool = true
    ) {
        self.mood = mood
        self.isSelected = isSelected
        self.size = size
        self.faceScale = faceScale
        self.featureScale = featureScale
        self.usesMoodColorWhenUnselected = usesMoodColorWhenUnselected
    }

    var body: some View {
        MoodFaceIcon(mood: mood, isSelected: isSelected, featureScale: featureScale)
            .frame(width: size * faceScale, height: size * faceScale)
            .frame(width: size, height: size)
            .background(
                (isSelected || usesMoodColorWhenUnselected
                    ? levelUpMoodColor(for: mood).opacity(isSelected ? 0.42 : 0.24)
                    : Color.white.opacity(0.18)),
                in: Circle()
            )
            .overlay(
                Circle()
                    .stroke(.white.opacity(isSelected ? 0.74 : (usesMoodColorWhenUnselected ? 0.32 : 0.42)), lineWidth: isSelected ? 1.4 : 1)
            )
    }
}

private struct MoodMouth: Shape {
    let mood: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let horizontalInset = rect.width * 0.10
        let start = CGPoint(x: rect.minX + horizontalInset, y: rect.midY)
        let end = CGPoint(x: rect.maxX - horizontalInset, y: rect.midY)
        let curveY: CGFloat
        switch mood {
        case 0: curveY = rect.maxY + rect.height * 0.20
        case 1: curveY = rect.maxY - rect.height * 0.05
        case 2: curveY = rect.midY
        case 3: curveY = rect.minY + rect.height * 0.05
        default: curveY = rect.minY - rect.height * 0.20
        }
        path.move(to: start)
        if mood == 2 {
            path.addLine(to: end)
        } else {
            path.addQuadCurve(to: end, control: CGPoint(x: rect.midX, y: curveY))
        }
        return path
    }
}

private struct DailyQuoteMotivateCard: View {
    private let quote = QuoteCatalog.quote()

    var body: some View {
LevelUpFrostedGlassCard(
    cornerRadius: 24,
    contentPadding: 18,
    glassOverlayColor: .black,
    glassOverlayOpacity: 0.92
) {            ZStack(alignment: .topLeading) {
                Text("“")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundStyle(.white.opacity(0.18))
                    .offset(x: -2, y: -18)

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    quoteText
                        .font(.system(size: 23, weight: .regular))
                        .foregroundStyle(.white)
                        .lineSpacing(6)
                        .minimumScaleFactor(0.74)
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 156, alignment: .topLeading)
        }
    }

    private var quoteText: Text {
        let words = quote.split(separator: " ").map(String.init)
        guard words.count > 2 else {
            return Text(quote)
        }
        let highlightIndex = min(2, words.count - 1)
        var result = Text("")
        for index in words.indices {
            let token = words[index] + (index == words.indices.last ? "" : " ")
            if index == highlightIndex {
                result = result + Text(token).bold()
            } else {
                result = result + Text(token)
            }
        }
        return result
    }
}

private struct BoxBreathingBannerCard: View {
    var body: some View {
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 12,
            glassOverlayColor: Color(hex: 0x373737),
            glassOverlayOpacity: 0.22
        ) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Box breathing")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    ScienceBasedTag(
                        title: "Box Breathing",
                        evidence: .boxBreathing
                    )

                    Text("Reset. Focus. Breathe.")
                        .font(.system(size: 12, weight: .regular))
                        .italic()
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText)
            }
            .frame(maxWidth: .infinity, minHeight: 67, alignment: .leading)
        }
    }
}

private struct DailyReflectionBannerCard: View {
    var body: some View {
        // Daily reflection color
        LevelUpFrostedGlassCard(
            cornerRadius: 22,
            contentPadding: 12,
            glassOverlayColor: Color(hex: 0xaea8a4),
            glassOverlayOpacity: 0.52
        ) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily reflection")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text("Reflect. Learn. Grow.")
                        .font(.system(size: 12, weight: .regular))
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                        .textInputAutocapitalization(.sentences)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.82))
            }
            .frame(maxWidth: .infinity, minHeight: 67, alignment: .leading)
        }
    }
}

private struct ScienceBasedEvidence {
    let explanation: String
    let whyItHelps: String
    let source: String
    let sourceURL: URL?

    static let habitFormation = ScienceBasedEvidence(
        explanation: "The 66 Day Challenge is based on a real-world habit-formation study. Participants repeated a behavior in a consistent context; the time to reach near-asymptotic automaticity averaged 66 days, but varied widely from 18 to 254 days.",
        whyItHelps: "The app uses 66 days as a practical tracking horizon, not a deadline. Repeating a behavior in a stable context and returning after a missed day matters more than being perfect.",
        source: "Lally, van Jaarsveld, Potts & Wardle (2010), How are habits formed: Modelling habit formation in the real world, European Journal of Social Psychology, 40, 998-1009. DOI: 10.1002/ejsp.674",
        sourceURL: URL(string: "https://doi.org/10.1002/ejsp.674")
    )

    static let focusSession = ScienceBasedEvidence(
        explanation: "A focus session combines a clear task goal with a time-bounded work block and a deliberate finish line. Research on sustained attention found that brief, infrequent mental breaks can help maintain focus by reactivating task goals; it does not show that exactly five minutes is optimal for everyone.",
        whyItHelps: "Five minutes is a low-friction starting point. A short, defined commitment makes it easier to begin, protects one block of attention, and gives you a natural moment to decide whether to continue or pause.",
        source: "Ariga & Lleras (2011), Brief and rare mental breaks keep you focused: Deactivation and reactivation of task goals preempt vigilance decrements, Cognition, 118, 439-443. DOI: 10.1016/j.cognition.2010.12.007",
        sourceURL: URL(string: "https://doi.org/10.1016/j.cognition.2010.12.007")
    )

    static let boxBreathing = ScienceBasedEvidence(
        explanation: "Box breathing is a form of paced breathing with equal phases for inhale, hold, exhale, and hold. Research on slow-paced breathing suggests it can reduce perceived stress and influence physiological stress responses, while the exact four-count box protocol is less specifically studied.",
        whyItHelps: "The repeated count gives attention one simple anchor. Slowing and regularizing the breath can make it easier to step out of an escalating stress response and return to the present moment.",
        source: "Box breathing and prolonged exhalation reduces markers of physiological stress reactivity in response to a virtual Trier Social Stress Test (2026), Comprehensive Psychoneuroendocrinology. DOI: 10.1016/j.cpnec.2026.100360",
        sourceURL: URL(string: "https://doi.org/10.1016/j.cpnec.2026.100360")
    )

    static let sensoryGrounding = ScienceBasedEvidence(
        explanation: "The 5-4-3-2-1 Reset uses sensory grounding: deliberately naming sights, sounds, bodily sensations, smells, and taste brings attention back to present sensory information. Evidence for this exact sequence is still emerging, so it is presented as a grounding aid rather than a treatment.",
        whyItHelps: "Moving through the senses gives the mind a concrete sequence to follow when thoughts feel overwhelming. It can interrupt rumination and help you reconnect with what is happening around you right now.",
        source: "Ground yourself: Using five senses technique to cope with test anxiety among nursing students (2026), Teaching and Learning in Nursing. DOI: 10.1016/j.teln.2025.09.022",
        sourceURL: URL(string: "https://doi.org/10.1016/j.teln.2025.09.022")
    )
}

private struct ScienceBasedTag: View {
    let title: String
    let evidence: ScienceBasedEvidence
    @State private var isShowingInfo = false

    var body: some View {
        Text("SCIENCE BASED")
            .font(.system(size: 8, weight: .semibold))
            .tracking(0.25)
            .foregroundStyle(LevelUpColor.glassText.opacity(0.88))
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 5)
            .padding(.vertical, 2.5)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(LevelUpColor.glassText.opacity(0.64), lineWidth: 1)
            )
            .contentShape(Rectangle())
            .highPriorityGesture(TapGesture().onEnded { isShowingInfo = true })
            .sheet(isPresented: $isShowingInfo) {
                ScienceBasedInfoScreen(title: title, evidence: evidence)
            }
    }
}

private struct ScienceBasedInfoScreen: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let evidence: ScienceBasedEvidence
    @State private var isShowingSource = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    Text(title)
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)

                    Text(evidence.explanation)
                        .font(LevelUpFont.body1())
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))

                    Text("Why it helps")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 8)

                    Text(evidence.whyItHelps)
                        .font(LevelUpFont.body1())
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.78))

                    Divider()
                        .overlay(LevelUpColor.ink.opacity(0.18))
                        .padding(.top, 8)

                    Text("Source")
                        .font(LevelUpFont.body1Emphasized())
                        .foregroundStyle(LevelUpColor.ink)

                    Text(evidence.source)
                        .font(LevelUpFont.caption())
                        .lineSpacing(4)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.66))

                    if evidence.sourceURL != nil {
                        Button("Read the study") {
                            isShowingSource = true
                        }
                            .font(LevelUpFont.body2Emphasized())
                            .foregroundStyle(LevelUpColor.ink)
                            .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 28)
            .padding(.top, 62)
            .padding(.bottom, 28)
        }
        .fullScreenCover(isPresented: $isShowingSource) {
            if let sourceURL = evidence.sourceURL {
                SafariWebView(url: sourceURL)
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Motivate Activity Screens

private struct BoxBreathingSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true
    @State private var isPaused = false
    @State private var pausedDate = Date()
    @State private var sessionStart = Date()
    @State private var didFinish = false

    private let sideDuration: TimeInterval = 4
    private let rounds = 4
    private var totalSeconds: Int { Int(sideDuration * 4) * rounds }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                                .frame(width: 48, height: 48)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 62)

                    Text("Box breathing")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 18)

                    Text("Reset. Focus. Breathe.")
                        .font(LevelUpFont.body())
                        .italic()
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))
                        .padding(.top, 6)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.30))
                        .frame(width: 44, height: 1.4)
                        .padding(.top, 30)

                    Text("Breathe in sync.\nFollow the light around\nthe square.")
                        .font(.system(size: 17, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.82))
                        .padding(.top, 30)

                    BreathingSessionSquare(
                        sideDuration: sideDuration,
                        totalSeconds: totalSeconds,
                        rounds: rounds,
                        startDate: sessionStart,
                        frozenDate: isPaused ? pausedDate : nil
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 28)

                    HStack(spacing: 12) {
                        Button {
                            if didFinish {
                                sessionStart = Date()
                                didFinish = false
                                isPaused = false
                            } else if isPaused {
                                sessionStart = sessionStart.addingTimeInterval(Date().timeIntervalSince(pausedDate))
                                isPaused = false
                            } else {
                                pausedDate = Date()
                                isPaused = true
                            }
                        } label: {
                            HStack {
                                Spacer()
                                Text(primaryActionTitle)
                                    .font(.system(size: 20, weight: .semibold))
                                Image(systemName: primaryActionIcon)
                                    .font(.system(size: 19, weight: .semibold))
                                Spacer()
                            }
                            .foregroundStyle(.white)
                            .frame(height: 64)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        Button {
                            dismiss()
                        } label: {
                            Text("End session")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 64)
                                .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                                .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 22)
                    .padding(.bottom, 30)

                    if didFinish {
                        Text("Session complete. Your nervous system got a reset.")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.78))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 26)
                    }
                }
                .padding(.horizontal, 28)
            }
        }
        .onAppear {
            sessionStart = Date()
            didFinish = false
        }
        .task(id: sessionStart) {
            await runBreathingHaptics()
        }
    }

    private func runBreathingHaptics() async {
        while !Task.isCancelled {
            if isPaused {
                try? await Task.sleep(for: .milliseconds(250))
                continue
            }

            let elapsed = Date().timeIntervalSince(sessionStart)
            if elapsed >= TimeInterval(totalSeconds) {
                await MainActor.run {
                    didFinish = true
                }
                break
            }

            if !didFinish && hapticsEnabled {
                let shiftedElapsed = min(elapsed + 0.5, TimeInterval(totalSeconds))
                let cycleElapsed = shiftedElapsed.truncatingRemainder(dividingBy: sideDuration * 4)
                let phase = Int(cycleElapsed / sideDuration)
                if phase == 0 || phase == 2 {
                    let progress = CGFloat((cycleElapsed - Double(phase) * sideDuration) / sideDuration)
                    let intensity = phase == 0 ? progress : (1 - progress)
                    await MainActor.run {
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred(intensity: min(1, max(0.35, intensity)))
                    }
                }
            }
            try? await Task.sleep(for: .milliseconds(250))
        }
    }

    private var primaryActionTitle: String {
        if didFinish { return "Restart" }
        return isPaused ? "Resume" : "Pause"
    }

    private var primaryActionIcon: String {
        if didFinish { return "arrow.clockwise" }
        return isPaused ? "play.fill" : "pause.fill"
    }
}

private struct BreathingSessionSquare: View {
    let sideDuration: TimeInterval
    let totalSeconds: Int
    let rounds: Int
    let startDate: Date
    let frozenDate: Date?

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var squareSize: CGFloat { verticalSizeClass == .compact ? 168 : 228 }
    private var cornerRadius: CGFloat { verticalSizeClass == .compact ? 30 : 42 }

    var body: some View {
        TimelineView(.animation) { timeline in
            let currentDate = frozenDate ?? timeline.date
            let state = breathingState(at: currentDate)
            let elapsed = min(max(0, currentDate.timeIntervalSince(startDate)), TimeInterval(totalSeconds))
            let remaining = max(0, totalSeconds - Int(elapsed.rounded(.down)))
            let currentRound = min(rounds, Int(elapsed / (sideDuration * 4)) + 1)

            ZStack {
                VStack {
                    Text("Inhale\n4 sec")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Text("Exhale\n4 sec")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .frame(height: squareSize + 132)

                HStack {
                    Text("Hold\n4 sec")
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                    Spacer()
                    Text("Hold\n4 sec")
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LevelUpColor.ink)
                }
                .frame(width: squareSize + 112)

                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(.white.opacity(0.96), lineWidth: 3)
                        .frame(width: squareSize, height: squareSize)

                    Rectangle()
                        .fill(LevelUpColor.ink.opacity(0.16))
                        .frame(width: 52, height: 1.2)
                        .offset(x: -4, y: -squareSize * 0.30)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: 36, y: -squareSize * 0.30)

                    Image(systemName: "arrow.down")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: squareSize * 0.34, y: 4)

                    Image(systemName: "arrow.left")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: 0, y: squareSize * 0.36)

                    Image(systemName: "arrow.up")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(LevelUpColor.ink.opacity(0.28))
                        .offset(x: -squareSize * 0.42, y: 0)

                    VStack(spacing: 7) {
                        Text(timeLabel(remaining))
                            .font(.system(size: 37, weight: .light))
                            .foregroundStyle(LevelUpColor.ink)
                        Text(remaining == 0 ? "Complete" : "\(currentRound) of \(rounds) rounds")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.44))
                    }

                    BreathingGlowLight()
                        .offset(state.offset)
                }
            }
            .frame(height: squareSize + 148)
        }
    }

    private func breathingState(at date: Date) -> (label: String, offset: CGSize, phase: Int, progress: Double) {
        let cycle = sideDuration * 4
        let rawElapsed = min(max(0, date.timeIntervalSince(startDate)), TimeInterval(totalSeconds))
        let elapsed = rawElapsed >= TimeInterval(totalSeconds)
            ? cycle - 0.001
            : rawElapsed.truncatingRemainder(dividingBy: cycle)
        let phase = min(3, Int(elapsed / sideDuration))
        let progress = (elapsed - Double(phase) * sideDuration) / sideDuration
        let offset = roundedSquareOffset(phase: phase, progress: progress)

        switch phase {
        case 0:
            return ("Breathe in", offset, phase, progress)
        case 1:
            return ("Hold", offset, phase, progress)
        case 2:
            return ("Breathe out", offset, phase, progress)
        default:
            return ("Hold", offset, phase, progress)
        }
    }

    private func timeLabel(_ remaining: Int) -> String {
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func roundedSquareOffset(phase: Int, progress: Double) -> CGSize {
        let half = squareSize / 2
        let radius = min(cornerRadius, half)
        let straightLength = max(0, squareSize - radius * 2)
        let arcLength = Double.pi * radius / 2
        let phaseDistance = (straightLength + arcLength) * progress

        switch phase {
        case 0:
            if phaseDistance <= straightLength {
                return CGSize(width: -half + radius + phaseDistance, height: -half)
            }
            let angle = -Double.pi / 2 + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: half - radius, y: -half + radius), radius: radius, angle: angle)
        case 1:
            if phaseDistance <= straightLength {
                return CGSize(width: half, height: -half + radius + phaseDistance)
            }
            let angle = ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: half - radius, y: half - radius), radius: radius, angle: angle)
        case 2:
            if phaseDistance <= straightLength {
                return CGSize(width: half - radius - phaseDistance, height: half)
            }
            let angle = Double.pi / 2 + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: -half + radius, y: half - radius), radius: radius, angle: angle)
        default:
            if phaseDistance <= straightLength {
                return CGSize(width: -half, height: half - radius - phaseDistance)
            }
            let angle = Double.pi + ((phaseDistance - straightLength) / arcLength) * (Double.pi / 2)
            return arcOffset(center: CGPoint(x: -half + radius, y: -half + radius), radius: radius, angle: angle)
        }
    }

    private func arcOffset(center: CGPoint, radius: CGFloat, angle: Double) -> CGSize {
        CGSize(
            width: center.x + CGFloat(cos(angle)) * radius,
            height: center.y + CGFloat(sin(angle)) * radius
        )
    }
}

private struct BreathingGlowLight: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            .white.opacity(0.88),
                            .white.opacity(0.34),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 30
                    )
                )
                .frame(width: 60, height: 60)
                .blur(radius: 3)

            Circle()
                .fill(.white.opacity(0.92))
                .frame(width: 14, height: 14)
                .blur(radius: 2)

            Capsule(style: .continuous)
                .fill(.white.opacity(0.44))
                .frame(width: 34, height: 8)
                .blur(radius: 6)
        }
        .compositingGroup()
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

private struct BreathingSquare: View {
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true

    private let sideDuration: TimeInterval = 4
    private let squareSize: CGFloat = 82
    private let cornerRadius: CGFloat = 18

    var body: some View {
        TimelineView(.animation) { timeline in
            let state = breathingState(at: timeline.date)

            VStack(spacing: 7) {
                Text(state.label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.88))

                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(LevelUpColor.glassText.opacity(0.70), lineWidth: 2)
                        .frame(width: squareSize, height: squareSize)

                    Circle()
                        .fill(.white)
                        .frame(width: 10, height: 10)
                        .shadow(color: .white.opacity(0.95), radius: 9)
                        .offset(state.offset)

                    Text("4s")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(LevelUpColor.glassText)
                }
                .frame(width: squareSize + 18, height: squareSize + 18)
            }
        }
        .task {
            await runBreathingHaptics()
        }
    }

    private func breathingState(at date: Date) -> (label: String, offset: CGSize, phase: Int, progress: Double) {
        let cycle = sideDuration * 4
        let elapsed = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
        let phase = min(3, Int(elapsed / sideDuration))
        let progress = (elapsed - Double(phase) * sideDuration) / sideDuration
        let half = squareSize / 2

        switch phase {
        case 0:
            return ("Breathe in", CGSize(width: -half + squareSize * progress, height: -half), phase, progress)
        case 1:
            return ("Hold", CGSize(width: half, height: -half + squareSize * progress), phase, progress)
        case 2:
            return ("Breathe out", CGSize(width: half - squareSize * progress, height: half), phase, progress)
        default:
            return ("Hold", CGSize(width: -half, height: half - squareSize * progress), phase, progress)
        }
    }

    @MainActor
    private func triggerBreathingHaptic(phase: Int, step: Int) {
        guard hapticsEnabled else { return }
        guard phase == 0 || phase == 2 else { return }

        let normalized = CGFloat(step) / 4
        let intensity = phase == 0 ? normalized : (1 - normalized)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: max(0.18, intensity))
    }

    private func runBreathingHaptics() async {
        var step = 0
        while !Task.isCancelled {
            let phase = Int(Date().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: sideDuration * 4) / sideDuration)
            triggerBreathingHaptic(phase: phase, step: step % 4)
            step += 1
            try? await Task.sleep(for: .seconds(1))
        }
    }
}

private struct PresentedLucyVideo: Identifiable {
    let id = UUID()
    let url: URL
    let tiktokURL: URL
}

private struct LucyFullScreenVideoPlayer: View {
    let url: URL
    let tiktokURL: URL
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer
    @State private var didOpenTikTok = false

    init(url: URL, tiktokURL: URL) {
        self.url = url
        self.tiktokURL = tiktokURL
        _player = State(initialValue: AVPlayer(url: url))
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VideoPlayer(player: player)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 46, height: 46)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.50), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 62)
                    .padding(.trailing, 22)
                    .accessibilityLabel("Close video")
                }

                Spacer()

                SwipeUpTikTokPrompt()
                    .padding(.bottom, 42)
            }
        }
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    let isSwipeUp = value.translation.height < -80 || value.predictedEndTranslation.height < -140
                    guard isSwipeUp, !didOpenTikTok else { return }
                    didOpenTikTok = true
                    UIApplication.shared.open(tiktokURL)
                }
        )
        .onAppear {
            LevelUpAudioSession.configureForPlayback()
            player.isMuted = false
            player.volume = 1
            player.play()
        }
        .onDisappear {
            player.pause()
        }
    }
}

private struct SwipeUpTikTokPrompt: View {
    @State private var animate = false

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: -5) {
                Image(systemName: "chevron.up")
                Image(systemName: "chevron.up")
            }
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(.white)
            .opacity(animate ? 1 : 0.42)
            .offset(y: animate ? -8 : 4)

            Text("Swipe up for more from Lucy")
                .font(LevelUpFont.body2Emphasized())
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.black, in: Capsule(style: .continuous))
        .overlay(
            Capsule(style: .continuous)
                .stroke(.white.opacity(0.35), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

private struct MotivateHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LevelUpTopBar()

            VStack(alignment: .leading, spacing: 8) {
                Text("Stay motivated")
                    .font(LevelUpFont.titleLarge())
                    .tracking(-1.04)
                    .foregroundStyle(LevelUpColor.ink)
                Text("Your daily fuel to stay motivated.")
                    .font(LevelUpFont.body2())
                    .tracking(-0.56)
                    .foregroundStyle(LevelUpColor.ink.opacity(0.72))
            }
        }
        .padding(.top, 8)
    }
}

private enum MotivateTopic: String, CaseIterable, Identifiable {
    case all
    case mindset
    case discipline
    case growth
    case motivation

    var id: String { rawValue }

    static let displayOrder: [MotivateTopic] = [.all, .discipline, .growth, .mindset, .motivation]

    var title: String {
        switch self {
        case .all: return "All"
        case .mindset: return "Mindset"
        case .discipline: return "Discipline"
        case .growth: return "Growth"
        case .motivation: return "Motivation"
        }
    }

    func matches(_ video: LucyVideo) -> Bool {
        switch self {
        case .all:
            return true
        case .mindset:
            return video.id == "video_02"
        case .discipline:
            return false
        case .growth:
            return video.id == "video_03"
        case .motivation:
            return video.id == "video_01"
        }
    }
}

private struct LucyVideoCoverCard: View {
    let video: LucyVideo
    let width: CGFloat
    let height: CGFloat
    let openVideo: () async -> Void

    var body: some View {
        Button {
            Task {
                await openVideo()
            }
        } label: {
            ZStack(alignment: .bottomLeading) {
                VideoThumbnail(video: video)
                    .frame(width: width, height: height)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                LinearGradient(
                    colors: [.clear, .black.opacity(0.1), .black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(alignment: .leading, spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.86), lineWidth: 2)
                            .frame(width: 64, height: 64)
                        Circle()
                            .fill(.white.opacity(0.12))
                            .frame(width: 64, height: 64)
                        Image(systemName: "play.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .offset(x: 2)
                    }

                    Text(video.title)
                        .font(LevelUpFont.heading4Emphasized())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .frame(maxWidth: 300, alignment: .leading)
                        .shadow(color: .black.opacity(0.55), radius: 8, y: 2)

                    Text(topicLabel)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.black.opacity(0.28), in: Capsule(style: .continuous))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(.white.opacity(0.40), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.38), radius: 5, y: 1)
                }
                .padding(20)
                .padding(.bottom, 2)
            }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var topicLabel: String {
        switch video.id {
        case "video_01": return "Mindset"
        case "video_03": return "Discipline"
        default: return "Motivation"
        }
    }
}

private struct VideoThumbnail: View {
    @EnvironmentObject private var state: LevelUpAppState
    let video: LucyVideo
    @State private var thumbnailURL: URL?

    var body: some View {
        Group {
            if let thumbnailURL {
                AsyncImage(url: thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .task {
            thumbnailURL = await state.thumbnailURL(for: video)
        }
    }

    private var fallback: some View {
        ZStack {
            BundledImage(name: localFallbackImageName, contentMode: .fill)
            LinearGradient(
                colors: [.clear, .black.opacity(0.16)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var localFallbackImageName: String {
        switch video.id {
        case "video_01": return "video_02"
        case "video_02": return "video_01"
        case "video_03": return "video_03"
        default: return "video_01"
        }
    }
}

private struct BundledImage: View {
    enum ContentMode {
        case fit
        case fill
    }

    let name: String
    let contentMode: ContentMode

    var body: some View {
        Group {
            if let image = bundledUIImage(named: name) {
                Image(uiImage: image)
                    .resizable()
                    .modifier(BundledImageMode(contentMode: contentMode))
            } else {
                Color.clear
            }
        }
    }
}

private struct BundledImageMode: ViewModifier {
    let contentMode: BundledImage.ContentMode

    func body(content: Content) -> some View {
        switch contentMode {
        case .fit:
            content.scaledToFit()
        case .fill:
            content.scaledToFill()
        }
    }
}

private func bundledUIImage(named name: String) -> UIImage? {
    for subdirectory in ["NativeAssets/onboarding", "NativeAssets/images", "NativeAssets/images/video_tumbnails"] {
        for fileExtension in ["png", "jpg", "jpeg"] {
            if let url = Bundle.main.url(
                forResource: name,
                withExtension: fileExtension,
                subdirectory: subdirectory
            ),
               let image = UIImage(contentsOfFile: url.path) {
                return image
            }
        }
    }
    return UIImage(named: name)
}

private func bundledVideoURL(named name: String) -> URL? {
    for fileExtension in ["mp4", "mov", "m4v"] {
        if let url = Bundle.main.url(
            forResource: name,
            withExtension: fileExtension,
            subdirectory: "NativeAssets/videos"
        ) {
            return url
        }
    }
    return Bundle.main.url(forResource: name, withExtension: "mp4")
}

struct LevelUpHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            LevelUpTopBar()

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(LevelUpFont.hero())
                    .foregroundStyle(LevelUpColor.ink)
                Text(subtitle)
                    .font(LevelUpFont.body2())
                    .tracking(-0.56)
                    .foregroundStyle(LevelUpColor.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 2)
    }
}

struct LevelUpTopBar: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isShowingSettings = false

    var body: some View {
        HStack {
            BundledImage(name: "levelup_logo", contentMode: .fit)
                .frame(width: 130, height: 42)

            Spacer()

            LucyFloatingButton(size: 48) {
                NotificationCenter.default.post(name: .levelUpLucyMessageRequested, object: nil)
            }

            Button {
                isShowingSettings = true
            } label: {
                ProfileAvatar(size: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
        .frame(height: 48)
        .fullScreenCover(isPresented: $isShowingSettings) {
            AccountSettingsSheet()
                .environmentObject(state)
        }
    }
}

private struct ProfileAvatar: View {
    let size: CGFloat
    var session: AuthSession? = nil

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.55))

            if let url = photoURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        fallbackIcon
                    }
                }
            } else {
                fallbackIcon
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(.white.opacity(0.78), lineWidth: 1))
    }

    private var photoURL: URL? {
        guard let session, session.photoUrl.isEmpty == false else { return nil }
        return URL(string: session.photoUrl)
    }

    private var fallbackIcon: some View {
        Image(systemName: "person")
            .font(.system(size: size * 0.44, weight: .regular))
            .foregroundStyle(LevelUpColor.ink)
    }
}

private enum SettingsRoute: String, Identifiable {
    case account
    case notifications
    case about

    var id: String { rawValue }
}

private struct AccountSettingsSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = true
    @State private var activeRoute: SettingsRoute?

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ProfileAvatar(size: 64, session: state.authSession)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(accountTitle)
                                .font(LevelUpFont.heading5Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(accountSubtitle)
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(spacing: 12) {
                        Button {
                            activeRoute = .account
                        } label: {
                            settingsButtonLabel("Account", systemImage: "person.crop.circle")
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeRoute = .notifications
                        } label: {
                            settingsButtonLabel("Notifications", systemImage: "bell.badge")
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeRoute = .about
                        } label: {
                            settingsButtonLabel("About", systemImage: "info.circle")
                        }
                        .buttonStyle(.plain)
                    }

                    // Dark font setting stays available in code via darkTextMode, but is hidden from Settings UI for now.
                }
                .padding(22)
                .padding(.top, 54)
            }
        }
        .fullScreenCover(item: $activeRoute) { route in
            switch route {
            case .account:
                AccountManagementSheet()
                    .environmentObject(state)
            case .notifications:
                NotificationSettingsSheet()
                    .environmentObject(state)
            case .about:
                AboutSettingsSheet()
            }
        }
    }

    private var accountTitle: String {
        let sessionName = state.authSession?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if sessionName.isEmpty == false { return levelUpFirstName(sessionName, fallback: sessionName) }
        let userName = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return userName.isEmpty ? "LevelUp" : levelUpFirstName(userName, fallback: userName)
    }

    private var accountSubtitle: String {
        if state.authSession?.provider == .apple { return "Apple sync is ready" }
        if state.authSession?.provider == .google { return "Google sync is ready" }
        return "Sign in to sync your progress"
    }

    private func settingsButtonLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
            Text(text)
                .font(LevelUpFont.body1Emphasized())
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.42)
        }
        .foregroundStyle(LevelUpColor.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
    }

    private func settingsToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(LevelUpColor.ink)
            .tint(LevelUpColor.ink)
    }
}

private struct AccountManagementSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @State private var authError = ""
    @State private var isSigningIn = false
    @State private var isSigningInWithApple = false
    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var isShowingResetConfirmation = false
    @State private var isShowingDeleteConfirmation = false
    @State private var isDeletingAccount = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ProfileAvatar(size: 58, session: state.authSession)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Account")
                                .font(LevelUpFont.heading4())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(accountSubtitle)
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("SIGN IN METHOD")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.6)
                                .foregroundStyle(LevelUpColor.muted)

                            Label(accountProviderText, systemImage: accountProviderIcon)
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)

                            if let email = state.authSession?.email, email.isEmpty == false {
                                Text(email)
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.muted)
                            }
                        }
                    }

                    Button {
                        editedName = state.user.name
                        isEditingName = true
                    } label: {
                        settingsButtonLabel("Edit name", systemImage: "person.crop.circle")
                    }
                    .buttonStyle(.plain)

                    if state.authSession?.provider != .google {
                        Button {
                            signInWithGoogle()
                        } label: {
                            settingsButtonLabel(isSigningIn ? "Signing in..." : "Sign in with Google", systemImage: "g.circle")
                        }
                        .buttonStyle(.plain)
                        .disabled(isSigningIn)
                    }

                    if state.authSession?.provider != .apple {
                        Button {
                            signInWithApple()
                        } label: {
                            settingsButtonLabel(isSigningInWithApple ? "Signing in..." : "Sign in with Apple", systemImage: "apple.logo")
                        }
                        .buttonStyle(.plain)
                        .disabled(isSigningInWithApple)
                    }

                    if state.authSession?.isSignedIn == true {
                        Button(role: .destructive) {
                            state.signOut()
                            dismiss()
                        } label: {
                            settingsButtonLabel("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                        .buttonStyle(.plain)
                    }

                    Divider()
                        .overlay(LevelUpColor.ink.opacity(0.18))

                    Button(role: .destructive) {
                        isShowingResetConfirmation = true
                    } label: {
                        settingsButtonLabel("Reset account", systemImage: "arrow.counterclockwise.circle")
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        isShowingDeleteConfirmation = true
                    } label: {
                        settingsButtonLabel(isDeletingAccount ? "Deleting account..." : "Delete account", systemImage: "trash")
                    }
                    .buttonStyle(.plain)
                    .disabled(isDeletingAccount)

                    if authError.isEmpty == false {
                        Text(authError)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
        .alert("Edit name", isPresented: $isEditingName) {
            TextField("Your name", text: $editedName)
                .textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                let cleanName = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard cleanName.isEmpty == false else { return }
                var updated = state.user
                updated.name = cleanName
                state.saveUser(updated)
            }
        }
        .alert("Reset account?", isPresented: $isShowingResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                Task {
                    await state.resetLocalAccount()
                    dismiss()
                }
            }
        } message: {
            Text("This clears local test data on this device: goals, tasks, history, user name and login session.")
        }
        .alert("Delete account?", isPresented: $isShowingDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteAccount()
            }
        } message: {
            Text("This permanently deletes your signed-in account when possible and clears all LevelUp data on this device.")
        }
    }

    private var accountSubtitle: String {
        if state.authSession?.provider == .apple { return "Apple sync is ready" }
        if state.authSession?.provider == .google { return "Google sync is ready" }
        return "Choose Google or Apple to continue"
    }

    private var accountProviderText: String {
        switch state.authSession?.provider {
        case .apple:
            return "Signed in with Apple"
        case .google:
            return "Signed in with Google"
        case .guest:
            return "Not signed in"
        default:
            return "Not signed in"
        }
    }

    private var accountProviderIcon: String {
        switch state.authSession?.provider {
        case .apple:
            return "apple.logo"
        case .google:
            return "checkmark.circle.fill"
        case .guest:
            return "person.crop.circle"
        default:
            return "person.crop.circle"
        }
    }

    private func settingsButtonLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
            Text(text)
                .font(LevelUpFont.body1Emphasized())
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.42)
        }
        .foregroundStyle(LevelUpColor.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
    }

    private func signInWithGoogle() {
        authError = ""
        isSigningIn = true
        Swift.Task {
            do {
                try await state.signInWithGoogle()
                dismiss()
            } catch {
                authError = "Google sign in failed. Please try again."
            }
            isSigningIn = false
        }
    }

    private func signInWithApple() {
        authError = ""
        isSigningInWithApple = true
        Swift.Task {
            do {
                try await state.signInWithApple()
                dismiss()
            } catch {
                authError = "Apple sign in failed. Please try again."
            }
            isSigningInWithApple = false
        }
    }

    private func deleteAccount() {
        authError = ""
        isDeletingAccount = true
        Swift.Task {
            do {
                try await state.deleteAccount()
                dismiss()
            } catch {
                authError = "Account deletion failed. Please sign in again, then try deleting the account."
            }
            isDeletingAccount = false
        }
    }
}


private struct NotificationSettingsSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    sheetHeader(title: "Notifications", subtitle: "Choose how Lucy can nudge you.")

                    GlassPanel {
                        VStack(spacing: 14) {
                            settingsToggle(
                                "Messages from Lucy",
                                isOn: Binding(
                                    get: { state.reminderSettings.lucyMessagesEnabled },
                                    set: { updateReminderSettings(lucyMessagesEnabled: $0) }
                                )
                            )
                            settingsToggle(
                                "Morning Lucy message",
                                isOn: Binding(
                                    get: { state.reminderSettings.morningEnabled },
                                    set: { updateReminderSettings(morningEnabled: $0) }
                                )
                            )
                            settingsToggle(
                                "Daily reflection reminder",
                                isOn: Binding(
                                    get: { state.reminderSettings.eveningEnabled },
                                    set: { updateReminderSettings(eveningEnabled: $0) }
                                )
                            )
                            settingsToggle("Vibrations", isOn: $hapticsEnabled)
                        }
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
    }

    private func sheetHeader(title: String, subtitle: String) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(LevelUpFont.heading4())
                    .foregroundStyle(LevelUpColor.ink)
                Text(subtitle)
                    .font(LevelUpFont.body2())
                    .foregroundStyle(LevelUpColor.muted)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink)
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func settingsToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(LevelUpFont.body1Emphasized())
            .foregroundStyle(LevelUpColor.ink)
            .tint(LevelUpColor.ink)
    }

    private func updateReminderSettings(
        lucyMessagesEnabled: Bool? = nil,
        morningEnabled: Bool? = nil,
        eveningEnabled: Bool? = nil
    ) {
        var settings = state.reminderSettings
        if let lucyMessagesEnabled { settings.lucyMessagesEnabled = lucyMessagesEnabled }
        if let morningEnabled { settings.morningEnabled = morningEnabled }
        if let eveningEnabled { settings.eveningEnabled = eveningEnabled }
        Task { await state.saveReminderSettings(settings) }
    }
}

private struct AboutSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingPrivacyPolicy = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About")
                                .font(LevelUpFont.heading4())
                                .foregroundStyle(LevelUpColor.ink)
                            Text("levelup. turns visions into goals, daily tasks and calm momentum.")
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("LEVELUP")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.6)
                                .foregroundStyle(LevelUpColor.muted)
                            Text("Lucy helps you keep your future self visible through small daily actions, routines, reflections and progress tracking.")
                                .font(LevelUpFont.body2())
                                .foregroundStyle(LevelUpColor.ink)
                            Button {
                                isShowingPrivacyPolicy = true
                            } label: {
                                HStack(spacing: 8) {
                                    Text("Privacy Policy")
                                    Image(systemName: "arrow.up.right")
                                }
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(22)
                .padding(.top, 72)
            }
        }
        .fullScreenCover(isPresented: $isShowingPrivacyPolicy) {
            SafariWebView(url: URL(string: "https://levelupbylucy.com/privacy")!)
                .ignoresSafeArea()
        }
    }
}

private struct SafariWebView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.14), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.08), radius: 24, y: 12)
    }
}

struct FutureIdentitySnapshotPanel<Content: View>: View {
    @ViewBuilder var content: Content

    // Future identity snapshot color
    private let cardColor = Color(hex: 0xFFFFFF)

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .background(cardColor.opacity(0.72), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.18), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.08), radius: 24, y: 12)
    }
}

private struct FireworksCelebrationView: View {
    private let bursts: [(x: CGFloat, y: CGFloat, delay: Double)] = [
        (0.18, 0.22, 0.00),
        (0.78, 0.24, 0.10),
        (0.50, 0.16, 0.18),
        (0.30, 0.40, 0.24),
        (0.70, 0.42, 0.30)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(Array(bursts.enumerated()), id: \.offset) { _, burst in
                    FireworkBurst()
                        .frame(width: 150, height: 150)
                        .position(x: proxy.size.width * burst.x, y: proxy.size.height * burst.y)
                        .animation(.easeOut(duration: 0.75).delay(burst.delay), value: burst.delay)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct FireworkBurst: View {
    @State private var expanded = false
    private let colors: [Color] = [.white, LevelUpColor.gold, .white.opacity(0.78)]

    var body: some View {
        ZStack {
            ForEach(0..<14, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(colors[index % colors.count])
                    .frame(width: 5, height: 18)
                    .offset(y: expanded ? -58 : -6)
                    .rotationEffect(.degrees(Double(index) * (360.0 / 14.0)))
                    .opacity(expanded ? 0 : 1)
            }
            Circle()
                .stroke(.white.opacity(expanded ? 0 : 0.85), lineWidth: 2)
                .frame(width: expanded ? 118 : 16, height: expanded ? 118 : 16)
        }
        .scaleEffect(expanded ? 1 : 0.35)
        .onAppear {
            withAnimation(.easeOut(duration: 0.75)) {
                expanded = true
            }
        }
    }
}

private struct LevelUpAppBackground: View {
    @EnvironmentObject private var state: LevelUpAppState
    var date: Date? = nil

    var body: some View {
        ZStack {
            Color(hex: 0x807974)

            BundledImage(name: resolvedBackgroundName, contentMode: .fill)

            LinearGradient(
                colors: [
                    .white.opacity(0.05),
                    LevelUpColor.background.opacity(0.10),
                    LevelUpColor.cream.opacity(0.14)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var resolvedBackgroundName: String {
        return "app_background"
    }
}

struct LevelUpFrostedGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 28
    var contentPadding: CGFloat = 20
    var glassOverlayColor: Color = .white
    var glassOverlayOpacity: CGFloat = 0.04
    var backgroundTint: Color = .black
    var backgroundTintOpacity: CGFloat = 0
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(contentPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        .fill(.ultraThinMaterial)
        .overlay(backgroundTint.opacity(backgroundTintOpacity))
        .overlay(glassOverlayColor.opacity(glassOverlayOpacity))
}
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 0.6)
            )
            .shadow(color: .black.opacity(0.12), radius: 28, x: 0, y: 16)
    }
}

private extension UserProfile {
    func withOnboardingCompleted(_ completed: Bool) -> UserProfile {
        var copy = self
        copy.onboardingCompleted = completed
        return copy
    }
}
