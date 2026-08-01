import AVKit
import AVFoundation
import ActivityKit
import SwiftUI
import UIKit
import UserNotifications

private extension Notification.Name {
    static let levelUpLucyMessageRequested = Notification.Name("levelUpLucyMessageRequested")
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
}

struct LevelUpRootView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            if state.user.onboardingCompleted {
                MainShellView()
                    .id(darkTextMode)
            } else {
                LevelUpOnboardingView()
            }
        }
        .simultaneousGesture(TapGesture().onEnded {
            LevelUpHaptics.tapIfEnabled()
        })
    }
}

struct MainShellView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isShowingLucyMessage = false
    @State private var isShowingFutureLetterReadOnly = false
    @State private var lucyMessage = "\"Identity precedes behaviour. Every small step is not just building habits, you are becoming someone who does these things.\""
    @State private var tabResetToken = UUID()
    @AppStorage("level_up_show_first_goal_lucy_message") private var shouldShowFirstGoalLucyMessage = false
    @AppStorage("level_up_first_goal_guidance_step") private var firstGoalGuidanceStep = 0
    @AppStorage("level_up_lucy_message_unread") private var hasUnreadLucyMessage = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black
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
        .overlay(alignment: .bottom) {
            Color.black
                .frame(height: 34)
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
        }
        .onAppear {
            if state.selectedTab == .lucy {
                state.selectedTab = .home
            }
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
        .onReceive(NotificationCenter.default.publisher(for: .levelUpFutureLetterRequested)) { _ in
            isShowingFutureLetterReadOnly = true
        }
        .fullScreenCover(isPresented: $isShowingFutureLetterReadOnly) {
            FutureLetterReadOnlyScreen(userName: state.user.name.isEmpty ? "Emma" : state.user.name)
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
        .tint(.white)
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
        VStack(alignment: .trailing, spacing: 0) {
            Triangle()
                .fill(.ultraThinMaterial)
                .overlay(Triangle().stroke(.white.opacity(0.70), lineWidth: 1))
                .frame(width: 34, height: 18)
                .offset(x: -86, y: 1)

            HStack(alignment: .top, spacing: 14) {
                BundledImage(name: "lucy_portrait", contentMode: .fill)
                    .frame(width: 46, height: 46)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.66), lineWidth: 1))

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
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .frame(width: min(UIScreen.main.bounds.width - 32, 372), alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .background(.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(.white.opacity(0.72), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.10), radius: 22, y: 12)
        }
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

    @State private var page = 0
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
        let longestNativeSide = max(UIScreen.main.nativeBounds.width, UIScreen.main.nativeBounds.height)
        let longestPointSide = max(UIScreen.main.bounds.width, UIScreen.main.bounds.height)
        let isMaxLikeDisplay = longestNativeSide >= 2790 || longestPointSide >= 920
        let isProLikeDisplay = longestNativeSide >= 2550 || longestPointSide >= 840

        if isMaxLikeDisplay,
           let maxVideoURL = bundledVideoURL(named: "onboarding_video_max") ?? bundledVideoURL(named: "onboarding-video-max") {
            return maxVideoURL
        }

        if isProLikeDisplay,
           let proVideoURL = bundledVideoURL(named: "onboarding_video_pro") ?? bundledVideoURL(named: "onboarding-video-pro") {
            return proVideoURL
        }

        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
            ?? bundledVideoURL(named: "onboarding_video_pro")
            ?? bundledVideoURL(named: "onboarding-video-pro")
            ?? bundledVideoURL(named: "onboarding_video_max")
            ?? bundledVideoURL(named: "onboarding-video-max")
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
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
        .ignoresSafeArea(.keyboard, edges: .bottom)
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
                        Text("Hi 👋 I'm Lucy. I'll help you turn your vision into daily action.")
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
                .padding(.bottom, 20)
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
            subtitle: "Sign in later to sync your goals. For now, guest mode keeps testing fast and local."
        ) {
            VStack(spacing: 12) {
                GlassPanel {
                    HStack(spacing: 14) {
                        Image(systemName: state.authSession?.isSignedIn == true ? "checkmark.seal.fill" : "person.crop.circle")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(width: 48, height: 48)
                            .background(.white.opacity(0.18), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(state.authSession?.isSignedIn == true ? "Signed in" : "Guest mode available")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                            Text(state.authSession?.displayName.isEmpty == false ? state.authSession?.displayName ?? "" : "You can continue without account.")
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

                Button(action: {
                    if state.authSession == nil { state.continueAsGuest() }
                    accountMessage = "Guest mode is ready."
                    next()
                }) {
                    onboardingActionLabel(icon: "arrow.right.circle", text: "Skip for now", strong: false)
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
        isSubmitting = true

        Task {
            if state.authSession == nil {
                state.continueAsGuest()
            }

            var updated = state.user
            updated.name = cleanName.isEmpty ? "Emma" : cleanName
            updated.areaVisions = cleanedAreaVisions
            updated.vision = ""
            updated.onboardingCompleted = true
            state.saveUser(updated)

            await state.addGoal(firstGoal(), generateTasks: true)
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
                    subtitle: "Repeat until the first 5 km goal feels reachable",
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
                accountMessage = "Google sign in is not available right now. You can skip for now."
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
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

private struct LevelUpOnboardingView: View {
    @EnvironmentObject private var state: LevelUpAppState

    private let totalPages = 6
    private let coreLifeAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]

    @AppStorage("level_up_onboarding_intro_video_seen") private var hasSeenIntroVideo = false
    @State private var showIntroVideo = true
    @State private var page = 0
    @State private var name = ""
    @State private var selectedAreas: Set<String> = ["Health", "Finance", "Personal", "Career", "Relationships"]
    @State private var customAreas: [String] = []
    @State private var newAreaName = ""
    @State private var areaVisions: [String: String] = [:]
    @State private var validationMessage = ""
    @State private var accountMessage = ""
    @State private var didChooseAccount = false
    @State private var isSubmitting = false
    @State private var isRequestingNotifications = false
    @FocusState private var focusedField: String?

    private var onboardingIntroVideoURL: URL? {
        let longestNativeSide = max(UIScreen.main.nativeBounds.width, UIScreen.main.nativeBounds.height)
        let longestPointSide = max(UIScreen.main.bounds.width, UIScreen.main.bounds.height)
        let isMaxLikeDisplay = longestNativeSide >= 2790 || longestPointSide >= 920
        let isProLikeDisplay = longestNativeSide >= 2550 || longestPointSide >= 840

        if isMaxLikeDisplay,
           let maxVideoURL = bundledVideoURL(named: "onboarding_video_max") ?? bundledVideoURL(named: "onboarding-video-max") {
            return maxVideoURL
        }

        if isProLikeDisplay,
           let proVideoURL = bundledVideoURL(named: "onboarding_video_pro") ?? bundledVideoURL(named: "onboarding-video-pro") {
            return proVideoURL
        }

        return bundledVideoURL(named: "onboarding_video")
            ?? bundledVideoURL(named: "onboarding-video")
            ?? bundledVideoURL(named: "onboarding_video_pro")
            ?? bundledVideoURL(named: "onboarding-video-pro")
            ?? bundledVideoURL(named: "onboarding_video_max")
            ?? bundledVideoURL(named: "onboarding-video-max")
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if showIntroVideo,
               hasSeenIntroVideo == false,
               let videoURL = onboardingIntroVideoURL {
                OnboardingIntroVideoView(url: videoURL) {
                    hasSeenIntroVideo = true
                    withAnimation(.easeOut(duration: 0.22)) {
                        showIntroVideo = false
                    }
                }
                .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    TabView(selection: $page) {
                        bigVisionsStep.tag(0)
                        aiPlanStep.tag(1)
                        focusAreasStep.tag(2)
                        meetLucyStep.tag(3)
                        accountStep.tag(4)
                        notificationsStep.tag(5)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.easeOut(duration: 0.22), value: page)
                    .ignoresSafeArea()
                }
                .ignoresSafeArea()
            }
        }
        .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bigVisionsStep: some View {
        onboardingCard(activeIndex: 0, background: {
            BundledImage(name: "02", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
            cardHeader(
                title: Text("Big visions to\n") + Text("small steps.").italic(),
                subtitle: "Turn any vision into actionable daily tasks."
            )
            Spacer()
            onboardingBottomButton(title: "Continue", activeIndex: 0)
        }
    }

    private var aiPlanStep: some View {
        onboardingCard(activeIndex: 1, background: {
            BundledImage(name: "01", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
            cardHeader(
                title: Text("Turn vision into\n") + Text("a plan.").italic(),
                subtitle: "Tell us what you want to achieve, then shape it into goals and daily tasks."
            )

            onboardingPlanFlowDiagram
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 50)

            Spacer()
            onboardingBottomButton(title: "Continue", activeIndex: 1)
        }
    }

    private var focusAreasStep: some View {
        onboardingCard(activeIndex: 2, background: {
            BundledImage(name: "03", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
            cardHeader(
                title: Text("What you want\nto focus on?"),
                subtitle: "Choose up to 5 areas of life you want to grow."
            )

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
            .frame(maxHeight: 440)

            Spacer(minLength: 12)
            onboardingBottomButton(title: "Continue", activeIndex: 2)
        }
    }

    private var areaVisionStep: some View {
        onboardingCard(activeIndex: 3, background: {
            BundledImage(name: "03", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
            cardHeader(
                title: Text("Write your\nvision."),
                subtitle: "Add one clear vision for each selected area."
            )

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(selectedAreas.sorted(), id: \.self) { area in
                        VStack(alignment: .leading, spacing: 7) {
                            Text(area)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.74))

                            TextField(
                                "",
                                text: binding(for: area),
                                prompt: Text(defaultVision(for: area)).foregroundStyle(LevelUpColor.ink.opacity(0.42))
                            )
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(LevelUpColor.ink)
                            .textInputAutocapitalization(.sentences)
                            .focused($focusedField, equals: area)
                            .padding(.horizontal, 14)
                            .frame(height: 48)
                            .background(.white.opacity(0.38), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.52), lineWidth: 0.9))
                        }
                    }

                    validationText
                }
                .padding(.top, 18)
            }
            .frame(maxHeight: 402)

            Spacer(minLength: 12)
            onboardingBottomButton(title: "Continue", activeIndex: 3)
        }
    }

    private var meetLucyStep: some View {
        onboardingCard(activeIndex: 3, background: {
            BundledImage(name: "01", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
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
            onboardingBottomButton(title: "Continue", activeIndex: 3)
        }
    }

    private var accountStep: some View {
        onboardingCard(activeIndex: 4, background: {
            BundledImage(name: "01", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
            cardHeader(
                title: Text("Save your\nprogress."),
                subtitle: "Tell Lucy your name and choose how you want to continue."
            )

            VStack(spacing: 10) {
                TextField("", text: $name, prompt: Text("Your name").foregroundStyle(LevelUpColor.ink.opacity(0.46)))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(LevelUpColor.ink)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: "name")
            .submitLabel(.done)
            .onSubmit { dismissKeyboard() }
                    .padding(.horizontal, 16)
                    .frame(height: 50)
                    .background(.white.opacity(0.38), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.52), lineWidth: 1))

                HStack(spacing: 10) {
                    if state.authSession?.isSignedIn == true {
                        accountStatusPill(icon: "checkmark.seal.fill", title: "Google connected")
                    } else {
                        Button(action: signInWithGoogle) {
                            accountStatusPill(icon: "g.circle", title: "Google")
                        }
                        .buttonStyle(.plain)

                        Button(action: continueAsGuest) {
                            accountStatusPill(icon: "person.crop.circle", title: "Guest")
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
            onboardingBottomButton(title: "Continue", activeIndex: 4)
        }
    }

    private var notificationsStep: some View {
        onboardingCard(activeIndex: 5, background: {
            BundledImage(name: "01", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }) {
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
            onboardingBottomButton(title: primaryButtonTitle, activeIndex: 5)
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

    private var cleanName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanedAreaVisions: [String: String] {
        Dictionary(uniqueKeysWithValues: selectedAreas.sorted().map { area in
            (storedAreaName(for: area), "")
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

        if page == 2 {
            if selectedAreas.isEmpty {
                validationMessage = "Choose at least one life area."
                return
            }
        }

        if page == 4 {
            if cleanName.isEmpty {
                validationMessage = "Add your name first."
                return
            }
            if didChooseAccount == false && state.authSession?.isSignedIn != true {
                validationMessage = "Choose Google or guest mode."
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
        isSubmitting = true

        Task {
            if state.authSession == nil {
                state.continueAsGuest()
            }

            var updated = state.user
            updated.name = cleanName.isEmpty ? "Emma" : cleanName
            updated.areaVisions = cleanedAreaVisions
            updated.vision = ""
            updated.onboardingCompleted = true
            state.saveUser(updated)

            UserDefaults.standard.set(true, forKey: "level_up_show_first_goal_lucy_message")
            await MainActor.run {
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
                await MainActor.run {
                    if page < totalPages - 1 { page += 1 }
                }
            } catch {
                await MainActor.run {
                    accountMessage = "Google sign in is not available right now. You can continue as guest."
                }
            }
        }
    }

    private func continueAsGuest() {
        if state.authSession == nil { state.continueAsGuest() }
        didChooseAccount = true
        accountMessage = "Guest mode is ready."
        next()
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
        let area = newAreaName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard area.isEmpty == false,
              allAreas.contains(where: { $0.caseInsensitiveCompare(area) == .orderedSame }) == false else {
            return
        }
        guard selectedAreas.count < 5 else {
            validationMessage = "Choose up to 5 areas."
            return
        }
        customAreas.append(area)
        selectedAreas.insert(area)
        newAreaName = ""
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
        GeometryReader { proxy in
            ZStack {
                Color(red: 0.88, green: 0.84, blue: 0.79)
                background()
                LinearGradient(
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
                .padding(.horizontal, 34)
                .padding(.top, 98)
                .padding(.bottom, 36)

                VStack {
                    HStack {
                        Spacer()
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
                    .padding(.top, 58)
                    .padding(.horizontal, 28)

                    Spacer()
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
        }
        .ignoresSafeArea()
        .containerRelativeFrame([.horizontal, .vertical])
    }

    private func onboardingCard<Content: View>(
        activeIndex: Int,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        onboardingCard(activeIndex: activeIndex, background: {
            BundledImage(name: "01", contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        }, content: content)
    }

    private func cardHeader(title: Text, subtitle: String) -> some View {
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

    private var onboardingPlanFlowDiagram: some View {
        VStack(alignment: .center, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 0) {
                    onboardingPlanIcon("eye")
                    onboardingPlanConnector
                    onboardingPlanIcon("scope")
                    onboardingPlanConnector
                    onboardingPlanIcon("checkmark.circle")
                }

                VStack(spacing: 12) {
                    onboardingPlanDescription(
                        title: "VISION",
                        body: "Your long-term ideal life.\nThe big picture that\ngives you direction."
                    )
                    onboardingPlanDescription(
                        title: "GOAL",
                        body: "The milestones that\nmove you closer to\nyour vision."
                    )
                    onboardingPlanDescription(
                        title: "TASK",
                        body: "Small daily actions\nthat build momentum\nand create results."
                    )
                }
            }
            .frame(width: 330, alignment: .center)

            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.84))
                    .frame(width: 36)

                Text("Small tasks, done consistently,\nlead to big changes.")
                    .font(.system(size: 15, weight: .semibold))
                    .lineSpacing(4)
                    .foregroundStyle(LevelUpColor.ink.opacity(0.84))
            }
            .padding(.horizontal, 18)
            .frame(width: 330, height: 76, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .background(.white.opacity(0.26), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(0.50), lineWidth: 1)
            )
        }
        .frame(width: 330, alignment: .center)
    }

    private var onboardingPlanConnector: some View {
        DashedVerticalLine()
            .stroke(LevelUpColor.ink.opacity(0.36), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [5, 7]))
            .frame(width: 1.4, height: 24)
            .padding(.vertical, 7)
    }

    private func onboardingPlanIcon(_ icon: String) -> some View {
        Circle()
            .fill(LevelUpColor.cream.opacity(0.66))
            .frame(width: 70, height: 70)
            .overlay(
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .semibold))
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
        .padding(.horizontal, 18)
        .frame(width: 238, height: 102, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(LevelUpColor.ink.opacity(0.10), lineWidth: 1)
        )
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
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 24, height: 24)
                        .background(LevelUpColor.ink.opacity(0.92), in: Circle())
                        .padding(7)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var customAreaTile: some View {
        Button {
            if newAreaName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                focusedField = "customArea"
            } else {
                addCustomArea()
            }
        } label: {
            VStack(spacing: 9) {
                Image(systemName: "pencil")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(LevelUpColor.ink.opacity(0.74))

                TextField("Other", text: $newAreaName)
                    .font(.system(size: 13, weight: .semibold))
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
        switch area {
        case "Relationships": return "heart"
        case "Health": return "dumbbell"
        case "Fitness": return "dumbbell"
        case "Mindset": return "brain.head.profile"
        case "Finance": return "briefcase"
        case "Personal": return "person"
        case "Personal growth": return "leaf"
        case "Adventure": return "mountain.2"
        case "Career": return "case"
        default: return "pencil"
        }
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
}

private struct OnboardingIntroVideoView: View {
    let url: URL
    let onSkip: () -> Void
    @State private var player: AVPlayer?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                AVPlayerFillView(player: player)
                    .ignoresSafeArea()
                    .disabled(true)
            }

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
        .contentShape(Rectangle())
        .onTapGesture(perform: onSkip)
        .onAppear {
            let newPlayer = AVPlayer(url: url)
            player = newPlayer
            newPlayer.play()
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: newPlayer.currentItem,
                queue: .main
            ) { _ in
                onSkip()
            }
        }
        .onDisappear {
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
    @State private var isShowingCalendar = false
    @State private var isShowingAddTask = false
    @State private var showFireworks = false
    @State private var blockDaySwipeUntil = Date.distantPast

    private var selectedTasks: [DailyTask] {
        tasks(for: selectedDate).sorted { first, second in
            if first.completed != second.completed {
                return !first.completed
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
        min(state.user.streakDays, 66)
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
                            allDone: allDone
                        )
                        .padding(.top, -8)
                    }
                    .simultaneousGesture(daySwipeGesture)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(taskSectionTitle.uppercased())
                                    .font(LevelUpFont.body1())
                                    .tracking(0.6)
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text("\(selectedCompletedCount) of \(selectedTasks.count) done")
                                    .font(LevelUpFont.caption())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                            }
                            Spacer()
                            Button {
                                isShowingAddTask = true
                            } label: {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundStyle(LevelUpColor.glassText)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Add daily task")
                        }

                        if selectedTasks.isEmpty {
                            EmptyGlassState(icon: "flag", title: "No tasks yet", subtitle: "Create your first goal and Lucy will prepare your first step.", colorScheme: .lightOnGlass)
                        } else {
                            VStack(spacing: 10) {
                                ForEach(selectedTasks) { task in
                                    TaskGlassCard(
                                        task: task,
                                        onComplete: {
                                            guard !task.completed else { return }
                                            toggleTaskWithCelebration(task)
                                        },
                                        onUncomplete: {
                                            guard task.completed else { return }
                                            toggleTaskWithCelebration(task)
                                        },
                                        onToggle: {
                                            toggleTaskWithCelebration(task)
                                        },
                                        onDelete: {
                                            Task {
                                                await state.deleteTask(task)
                                            }
                                        },
                                        onSwipeActivity: {
                                            blockDaySwipeUntil = Date().addingTimeInterval(0.55)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text("66 DAY CHALLENGE")
                                .font(LevelUpFont.body1())
                                .tracking(0.6)
                                .foregroundStyle(LevelUpColor.glassText)
                            ScienceBasedTag()
                        }

                        SixtySixDayChallengeCard(completedDays: habitChallengeCompletedDays)
                    }
                    .padding(.top, 4)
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
        .fullScreenCover(isPresented: $isShowingAddTask) {
            AddTaskScreen(
                selectedDate: selectedDate,
                goals: state.activeGoals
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

    private var displayName: String {
        let trimmed = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Tom" : trimmed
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
        if selectedCompletedCount >= selectedTasks.count { return "You're on fire - \nKeep going" }
        return "Nice work, \nkeep going!"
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

private struct TaskGlassCard: View {
    let task: DailyTask
    let onComplete: () -> Void
    let onUncomplete: () -> Void
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onSwipeActivity: () -> Void
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingDelete = false

    var body: some View {
        ZStack(alignment: .trailing) {
            Button {
                withAnimation(.spring(response: 0.22, dampingFraction: 0.84)) {
                    isShowingDelete = false
                    dragOffset = 0
                }
                onDelete()
            } label: {
                Text("Delete")
                    .font(LevelUpFont.bodyStrong())
                    .foregroundStyle(LevelUpColor.glassText)
                    .frame(width: 82, height: 54)
                    .background(LevelUpColor.destructive.opacity(0.88), in: Capsule(style: .continuous))
            }
            .buttonStyle(.plain)
            .opacity(isShowingDelete || dragOffset < -10 ? 1 : 0)
            .padding(.trailing, 8)

            LevelUpFrostedGlassCard(
                cornerRadius: 26,
                contentPadding: 16,
                glassOverlayColor: Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255),
                glassOverlayOpacity: 0.24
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
                        Text(task.subtitle)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                            .strikethrough(task.completed, color: LevelUpColor.glassText.opacity(0.60))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer()

                    Button(action: onToggle) {
                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 26, weight: .regular))
                            .foregroundStyle(task.completed ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.72))
                    }
                    .buttonStyle(.plain)
                }
            }
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .highPriorityGesture(
            DragGesture(minimumDistance: 18)
                .onChanged { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    onSwipeActivity()
                    withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.86)) {
                        dragOffset = max(-92, min(34, value.translation.width * 0.46))
                    }
                }
                .onEnded { value in
                    defer {
                        onSwipeActivity()
                    }
                    guard abs(value.translation.width) > abs(value.translation.height),
                          abs(value.translation.width) > 54 else {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = isShowingDelete ? -92 : 0
                        }
                        return
                    }

                    if value.translation.width > 0 {
                        isShowingDelete = false
                        onComplete()
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = 0
                        }
                    } else {
                        isShowingDelete = true
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            dragOffset = -92
                        }
                    }
                }
        )
    }

    private var iconName: String {
        switch task.category.uppercased() {
        case "HEALTH": return "dumbbell"
        case "CAREER": return "book"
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
                    (
                        Text("Hello, ")
                            .font(.system(size: 32, weight: .regular, design: .default))
                        + Text(displayName)
                            .font(.system(size: 32, weight: .bold, design: .default))
                        + Text("!")
                            .font(.system(size: 32, weight: .regular, design: .default))
                    )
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
}

private struct TodayProgressGlassCard: View {
    let completedCount: Int
    let totalCount: Int
    let progress: Double
    let weeklyProgress: Double
    let streakDays: Int
    let message: String
    let allDone: Bool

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
                        color: LevelUpColor.glassText,
                        size: 74,
                        trackColor: LevelUpColor.glassText.opacity(0.20),
                        labelColor: LevelUpColor.glassText,
                        lineWidth: 7,
                        labelFont: .system(size: 20, weight: .light)
                    )
                    .padding(.leading, 12)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(completedCount) of \(totalCount) tasks done")
                            .font(.system(size: 24, weight: .medium))
                            .tracking(-0.9)
                            .foregroundStyle(LevelUpColor.glassText)
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                        Text(message)
                            .font(.system(size: 18, weight: .light))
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
                        valueFont: .system(size: 18, weight: .medium),
                        labelFont: .system(size: 16, weight: .regular)
                    )
                    .frame(width: 120, alignment: .leading)

                    StatPill(
                        icon: "arrow.up.right",
                        value: "\(Int((weeklyProgress * 100).rounded()))%",
                        label: "Weekly",
                        color: LevelUpColor.glassText,
                        valueColor: LevelUpColor.glassText,
                        labelColor: LevelUpColor.glassText.opacity(0.70),
                        valueFont: .system(size: 18, weight: .medium),
                        labelFont: .system(size: 16, weight: .regular)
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
            glassOverlayColor: Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255),
            glassOverlayOpacity: 0.24
        ) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    BundledImage(name: "brain_icon", contentMode: .fit)
                        .frame(width: 36, height: 36)
                        .colorMultiply(LevelUpColor.glassText)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Psychology suggests it takes about 66 days to build a habit.")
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
                .font(.system(size: 24, weight: .semibold))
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
            return Calendar.current.isDate(date, inSameDayAs: today) ? .today : .future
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
        VStack(spacing: 8) {
            Text(day.isToday ? "Today" : day.label)
                .font(LevelUpFont.captionEmphasized())
                .foregroundStyle(day.isToday ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.70))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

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

            Circle()
                .fill(.white)
                .frame(width: 4, height: 4)
                .opacity(day.isToday ? 1 : 0)
        }
    }

    private var progressColor: Color {
        day.progress >= 1 ? LevelUpColor.sage : LevelUpColor.gold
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

struct GoalsPlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var selectedStatus: GoalsStatusFilter = .active
    @State private var selectedArea = "All"
    @State private var isShowingCreateGoal = false
    @State private var isShowingPaywall = false
    @State private var selectedGoal: Goal?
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
                        ForEach(visibleGoals) { goal in
                            Button {
                                selectedGoal = goal
                            } label: {
                                GoalGlassCard(goal: goal, currentTask: currentTaskTitle(for: goal))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 170)
            }

            if selectedStatus == .active {
                FloatingAddGoalButton {
                    firstGoalGuidanceStep = 0
                    if !isPro && state.activeGoals.count >= 3 {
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
                    selectedGoal = nil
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

    private func currentTaskTitle(for goal: Goal) -> String {
        state.tasks.first { $0.goalId == goal.id && !$0.completed }?.title
            ?? state.tasks.first { $0.goalId == goal.id }?.title
            ?? "Take the first step"
    }

    private func count(for status: GoalsStatusFilter) -> Int {
        switch status {
        case .active:
            return state.activeGoals.count
        case .completed:
            return state.completedGoals.count
        }
    }
}

private struct GoalGlassCard: View {
    let goal: Goal
    let currentTask: String

    var body: some View {
        GlassPanel {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    CategoryPill(label: goal.category)

                    Text(goal.title)
                        .font(LevelUpFont.goalTitle())
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(2)

                    Text(goal.detail.isEmpty ? goal.timeline : goal.detail)
                        .font(LevelUpFont.caption())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

                    Text(statusLabel)
                        .font(LevelUpFont.tiny())
                        .foregroundStyle(statusColor)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(goal.completed ? goal.vision : currentTask)
                            .font(LevelUpFont.caption())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.82))
                    }

                }

                Spacer()

                VStack(spacing: 10) {
                    RingProgressView(
                        progress: goal.progress,
                        label: "\(Int((goal.progress * 100).rounded()))%",
                        color: .white,
                        size: 62,
                        trackColor: .white.opacity(0.20),
                        labelColor: .white,
                        lineWidth: 5,
                        labelFont: .system(size: 14, weight: .semibold, design: .rounded)
                    )

                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statusLabel: String {
        if goal.completed { return "COMPLETED" }
        if goal.startedAt == nil && goal.progress <= 0 { return "NOT STARTED" }
        return "CURRENT TASK"
    }

    private var statusColor: Color {
        LevelUpColor.glassText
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
                    .padding(.bottom, 12)
            }
        }
    }

    private var paywallHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(LevelUpColor.ink)
                    .frame(width: 56, height: 56)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.72), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(.top, 26)

            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 16) {
                    (Text("Level up\n") + Text("your potential.").italic())
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .lineSpacing(-1)
                        .foregroundStyle(LevelUpColor.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("Unlock unlimited goals, AI support and powerful tools to help you grow every day.")
                        .font(.system(size: 16, weight: .regular))
                        .lineSpacing(3)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.74))
                        .frame(maxWidth: 230, alignment: .leading)
                }
                .padding(.trailing, 96)

                Group {
                    if bundledUIImage(named: "paywall_hero") != nil {
                        BundledImage(name: "paywall_hero", contentMode: .fit)
                        .frame(width: 96, height: 96)
                    } else {
                        paywallHeroFallback
                    }
                }
                .padding(.top, 2)
            }
        }
    }

    private var paywallHeroFallback: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .frame(width: 112, height: 112)
                .rotationEffect(.degrees(7))
                .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(.white.opacity(0.82), lineWidth: 1))
                .shadow(color: .white.opacity(0.18), radius: 18)
            Image(systemName: "chevron.up.2")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(LevelUpColor.sage)
        }
    }

    private var paywallPlansVisual: some View {
        BundledImage(name: "paywall_plans", contentMode: .fit)
            .frame(maxWidth: .infinity)
            .frame(height: 222)
    }

    private var paywallBottomOptions: some View {
        VStack(spacing: 7) {
            Text("CHOOSE YOUR PLAN")
                .font(LevelUpFont.eyebrow())
                .tracking(2.4)
                .foregroundStyle(LevelUpColor.muted)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(spacing: 7) {
                planOption(title: "Annual", subtitle: "Billed yearly", price: "799,00 Kč", detail: "66,58 Kč / month", badge: "Save 50%", id: "annual")
                planOption(title: "Monthly", subtitle: "Billed monthly", price: "149,00 Kč", detail: "", badge: nil, id: "monthly")
            }

            LevelUpFrostedGlassCard(cornerRadius: 18, contentPadding: 11, glassOverlayOpacity: 0.10) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(LevelUpColor.sage.opacity(0.12))
                        .frame(width: 38, height: 38)
                        .overlay(Image(systemName: "shield.checkered").font(.system(size: 22)).foregroundStyle(LevelUpColor.sage))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("7-day free trial. Cancel anytime.")
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.ink)
                        Text("No commitment, cancel before the trial ends.")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(LevelUpColor.muted)
                    }
                }
            }

            Button {
                isPro = true
                dismiss()
            } label: {
                Text("Start 7-Day Free Trial")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        LinearGradient(colors: [LevelUpColor.sage, Color(hex: 0x244329)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
            }
            .buttonStyle(.plain)

            VStack(spacing: 5) {
                Text("No payment today")
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.muted)
                Text("Restore Purchase   •   Terms of Use   •   Privacy Policy")
                    .font(LevelUpFont.caption())
                    .foregroundStyle(LevelUpColor.sage)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func planSummaryCard(title: String, icon: String, headline: String, subtitle: String, included: [String], excluded: [String], isHighlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 17, weight: .heavy))
                    .tracking(1.3)
                if isHighlighted {
                    Text("Most popular")
                        .font(.system(size: 10, weight: .bold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(LevelUpColor.ink.opacity(0.10), in: Capsule(style: .continuous))
                }
            }
            .foregroundStyle(LevelUpColor.sage)

            Circle()
                .fill(.white.opacity(0.34))
                .frame(width: 54, height: 54)
                .overlay(Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundStyle(LevelUpColor.ink.opacity(0.70)))

            VStack(alignment: .leading, spacing: 6) {
                Text(headline)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(LevelUpColor.ink)
                    .lineLimit(2)
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(LevelUpColor.muted)
                    .lineLimit(2)
            }

            VStack(alignment: .leading, spacing: 10) {
                ForEach(included, id: \.self) { item in
                    paywallFeature(item, systemImage: "checkmark.circle.fill", color: LevelUpColor.green, isIncluded: true)
                }
                ForEach(excluded, id: \.self) { item in
                    paywallFeature(item, systemImage: "xmark.circle.fill", color: .gray.opacity(0.52), isIncluded: false)
                }
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 338, alignment: .topLeading)
        .background(isHighlighted ? LevelUpColor.sage.opacity(0.08) : .white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.74), lineWidth: 1))
    }

    private func paywallFeature(_ text: String, systemImage: String, color: Color, isIncluded: Bool) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 16)
            Text(text)
                .font(.system(size: 12.5, weight: isIncluded ? .semibold : .regular))
                .foregroundStyle(isIncluded ? LevelUpColor.ink : LevelUpColor.muted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func planOption(title: String, subtitle: String, price: String, detail: String, badge: String?, id: String) -> some View {
        Button {
            selectedPlan = id
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    if let badge {
                        Text(badge)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.sage)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(LevelUpColor.sage.opacity(0.12), in: Capsule(style: .continuous))
                    }
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(LevelUpColor.ink)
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
                    .foregroundStyle(selectedPlan == id ? LevelUpColor.green : LevelUpColor.muted.opacity(0.42))
                    .padding(.leading, 8)
            }
            .padding(13)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(selectedPlan == id ? 0.12 : 0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(selectedPlan == id ? LevelUpColor.sage.opacity(0.88) : .white.opacity(0.64), lineWidth: selectedPlan == id ? 1.3 : 1))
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
            .foregroundStyle(LevelUpColor.muted)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(LevelUpColor.cream, in: Capsule(style: .continuous))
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
    var repeatWeekdays: Set<Int> = []
    var completed = false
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
    let onSave: (DailyTaskCreation) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var subtitle = ""
    @State private var selectedGoalId = ""
    @State private var newGoalTitle = ""
    @State private var category = "Health"
    @State private var plannedFor: Date
    @State private var repeatEndDate: Date
    @State private var scheduleMode: TaskScheduleMode = .oneTime
    @State private var repeatWeekdays: Set<Int> = []
    @State private var repeatTotal = "10"
    @State private var validationMessage = ""

    private let categories = ["Health", "Career", "Personal", "Finance", "Relationships"]
    private let newGoalId = "__new_goal__"

    init(
        selectedDate: Date,
        goals: [Goal],
        onSave: @escaping (DailyTaskCreation) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.selectedDate = selectedDate
        self.goals = goals
        self.onSave = onSave
        self.onCancel = onCancel
        _plannedFor = State(initialValue: selectedDate)
        _repeatEndDate = State(initialValue: Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate)
        _selectedGoalId = State(initialValue: goals.first?.id ?? "__new_goal__")
        _category = State(initialValue: goals.first?.category ?? "Health")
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

                            TextField("Run 1 km", text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                            TextField("Optional note", text: $subtitle)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                            Picker("Goal", selection: $selectedGoalId) {
                                if goals.isEmpty == false {
                                    ForEach(goals) { goal in
                                        Text(goal.title).tag(goal.id)
                                    }
                                }
                                Text("Create new goal").tag(newGoalId)
                            }
                            .pickerStyle(.menu)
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

                                Picker("Life area", selection: $category) {
                                    ForEach(categories, id: \.self) { area in
                                        Text(area).tag(area)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            DatePicker("Date", selection: $plannedFor, displayedComponents: .date)
                                .font(LevelUpFont.body1())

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
                                DatePicker("Repeat until", selection: $repeatEndDate, in: plannedFor..., displayedComponents: .date)
                                    .font(LevelUpFont.body1())

                                TextField("Number of repetitions", text: $repeatTotal)
                                    .keyboardType(.numberPad)
                                    .font(LevelUpFont.body1())
                                    .padding(14)
                                    .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
        let repeatCount = scheduleMode == .oneTime ? 1 : max(1, Int(repeatTotal) ?? 1)
        let selectedGoal = goals.first(where: { $0.id == selectedGoalId })
        let cleanGoalTitle = newGoalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if selectedGoal == nil && cleanGoalTitle.isEmpty {
            validationMessage = "Choose a goal or add a new goal name."
            return
        }

        let goalId = selectedGoal?.id ?? UUID().uuidString
        let weekdays = scheduleMode == .daily ? Array(1...7) : repeatWeekdays.sorted()
        let dates = scheduleMode == .oneTime
            ? [Calendar.current.startOfDay(for: plannedFor)]
            : scheduledDates(start: plannedFor, end: repeatEndDate, maxCount: repeatCount, weekdays: weekdays)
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
                subtitle: cleanSubtitle.isEmpty ? "Planned for \(date.formatted(date: .abbreviated, time: .omitted))" : cleanSubtitle,
                category: selectedGoal?.category ?? category,
                completed: false,
                goalId: goalId,
                plannedFor: date,
                dueDate: date,
                repeatGroupId: groupId,
                repeatIndex: index + 1,
                repeatTotal: dates.count,
                repeatWeekdays: weekdays,
                completedAt: nil
            )
        }

        let newGoal: Goal?
        if selectedGoal == nil {
            let deadline = dates.last ?? plannedFor
            newGoal = Goal(
                id: goalId,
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

    private func scheduledDates(start: Date, end: Date, maxCount: Int, weekdays: [Int]) -> [Date] {
        let calendar = Calendar.current
        let normalized = calendar.startOfDay(for: start)
        let normalizedEnd = calendar.startOfDay(for: end)
        guard maxCount > 0, weekdays.isEmpty == false else { return [normalized] }
        let selected = Set(weekdays)
        var dates: [Date] = []
        var cursor = normalized
        while cursor <= normalizedEnd && dates.count < maxCount {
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
                .foregroundStyle(LevelUpColor.glassText)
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
    @State private var deadline = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var taskDrafts = [GoalTaskDraft()]
    @State private var validationMessage = ""
    @State private var didHydrate = false
    @State private var isShowingAiOptions = false
    @State private var isShowingPaywall = false
    @State private var isGeneratingAiPlan = false

    private let categories = ["Health", "Career", "Personal", "Finance", "Relationships"]

    init(initialGoal: Goal? = nil, onSave: @escaping (Goal) -> Void, onCancel: @escaping () -> Void) {
        self.initialGoal = initialGoal
        self.onSave = onSave
        self.onCancel = onCancel
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenCloseSaveHeader(title: initialGoal == nil ? "Add new goal" : "Edit goal", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Goal name")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            TextField("Run 5 km", text: $title)
                                .font(LevelUpFont.body1())
                                .textInputAutocapitalization(.sentences)
                                .padding(14)
                                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                            Text("Life area")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.muted)

                            Picker("Life area", selection: $category) {
                                ForEach(categories, id: \.self) { category in
                                    Text(category).tag(category)
                                }
                            }
                            .pickerStyle(.segmented)

                            DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                                .font(LevelUpFont.body1())

                            HStack {
                                Text("Task plan")
                                    .font(LevelUpFont.eyebrow())
                                    .tracking(1.5)
                                    .foregroundStyle(LevelUpColor.muted)
                                Spacer()
                                Button {
                                    if isPro {
                                        isShowingAiOptions = true
                                    } else {
                                        isShowingPaywall = true
                                    }
                                } label: {
                                    Label(isGeneratingAiPlan ? "Drafting..." : "Generate with AI", systemImage: "sparkles")
                                        .font(LevelUpFont.captionEmphasized())
                                }
                                .buttonStyle(.bordered)
                                .disabled(isGeneratingAiPlan)
                            }

                            ForEach(Array(taskDrafts.indices), id: \.self) { index in
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("Task \(index + 1)")
                                            .font(LevelUpFont.captionEmphasized())
                                            .foregroundStyle(LevelUpColor.muted)
                                        Spacer()
                                        if taskDrafts.count > 1 {
                                            Button {
                                                taskDrafts.remove(at: index)
                                            } label: {
                                                Image(systemName: "trash")
                                                    .foregroundStyle(LevelUpColor.destructive)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }

                                    TextField("Task title", text: $taskDrafts[index].title)
                                        .font(LevelUpFont.body1())
                                        .textInputAutocapitalization(.sentences)
                                        .padding(14)
                                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                    TextField("Optional note", text: $taskDrafts[index].subtitle)
                                        .font(LevelUpFont.body1())
                                        .textInputAutocapitalization(.sentences)
                                        .padding(14)
                                        .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                    Picker("Task schedule", selection: $taskDrafts[index].scheduleMode) {
                                        ForEach(TaskScheduleMode.allCases) { mode in
                                            Text(mode.rawValue).tag(mode)
                                        }
                                    }
                                    .pickerStyle(.segmented)

                                    if taskDrafts[index].scheduleMode == .oneTime {
                                        DatePicker("Task date", selection: $taskDrafts[index].dueDate, in: Date()...deadline, displayedComponents: .date)
                                            .font(LevelUpFont.body1())
                                    } else if taskDrafts[index].scheduleMode == .daily {
                                        DatePicker("Repeat until", selection: $taskDrafts[index].dueDate, in: Date()...deadline, displayedComponents: .date)
                                            .font(LevelUpFont.body1())
                                    } else if taskDrafts[index].scheduleMode == .weekdays {
                                        WeekdaySelectionRow(selectedWeekdays: $taskDrafts[index].repeatWeekdays)
                                        DatePicker("Repeat until", selection: $taskDrafts[index].dueDate, in: Date()...deadline, displayedComponents: .date)
                                            .font(LevelUpFont.body1())
                                    }
                                }
                                .padding(14)
                                .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }

                            Button {
                                taskDrafts.append(GoalTaskDraft(dueDate: deadline))
                            } label: {
                                Label("Add task", systemImage: "plus.circle")
                                    .font(LevelUpFont.body1Emphasized())
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)

                            if validationMessage.isEmpty == false {
                                Text(validationMessage)
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.destructive)
                            }
                        }
                    }

                    PrimaryGlassSaveButton(title: initialGoal == nil ? "Create goal" : "Save changes", action: save)
                }
                .padding(22)
                .padding(.bottom, 40)
            }
        }
        .onAppear(perform: hydrateIfNeeded)
        .sheet(isPresented: $isShowingAiOptions) {
            AiPlanOptionsSheet { daysPerWeek, minutesPerSession, weekdays in
                isShowingAiOptions = false
                generateAiPlan(daysPerWeek: daysPerWeek, minutesPerSession: minutesPerSession, weekdays: weekdays)
            } onCancel: {
                isShowingAiOptions = false
            }
            .presentationDetents([.medium])
            .presentationBackground(.ultraThinMaterial)
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanTitle.isEmpty == false else {
            validationMessage = "Add a goal name first."
            return
        }
        guard taskDrafts.isEmpty == false else {
            validationMessage = "Add at least one task."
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
                dueDate: min(draft.dueDate, deadline),
                repeatsDaily: draft.scheduleMode == .daily,
                repeatWeekdays: draft.scheduleMode == .weekdays ? draft.repeatWeekdays.sorted() : []
            )
        }
        let firstTaskTitle = milestones.first?.title ?? "Take the first step"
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
            paused: initialGoal?.paused ?? false
        )
        onSave(goal)
    }

    private func hydrateIfNeeded() {
        guard didHydrate == false, let initialGoal else { return }
        didHydrate = true
        title = initialGoal.title
        category = initialGoal.category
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
                repeatWeekdays: Set(milestone.repeatWeekdays),
                completed: milestone.completed
            )
        }
        if taskDrafts.isEmpty {
            taskDrafts = [GoalTaskDraft(title: initialGoal.detail, dueDate: deadline)]
        }
    }

    private func generateAiPlan(daysPerWeek: Int, minutesPerSession: Int, weekdays: [Int]) {
        isGeneratingAiPlan = true
        validationMessage = ""
        Task {
            let result = await state.generateTaskPlan(
                goalTitle: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "My goal" : title,
                category: category,
                deadline: deadline,
                daysPerWeek: daysPerWeek,
                minutesPerSession: minutesPerSession,
                preferredWeekdays: weekdays
            )
            taskDrafts = result.tasks.map { milestone in
                GoalTaskDraft(
                    id: UUID().uuidString,
                    title: milestone.title,
                    subtitle: milestone.subtitle,
                    scheduleMode: milestone.repeatsDaily ? .daily : (milestone.repeatWeekdays.isEmpty ? .oneTime : .weekdays),
                    dueDate: milestone.dueDate ?? deadline,
                    repeatWeekdays: Set(milestone.repeatWeekdays),
                    completed: false
                )
            }
            validationMessage = result.note
            isGeneratingAiPlan = false
        }
    }
}

private struct AiPlanOptionsSheet: View {
    let onGenerate: (Int, Int, [Int]) -> Void
    let onCancel: () -> Void

    @State private var daysPerWeek = 3
    @State private var minutesPerSession = 30
    @State private var weekdays: Set<Int> = [1, 3, 5]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("AI task plan")
                    .font(LevelUpFont.heading4())
                Spacer()
                Button(action: onCancel) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 26))
                }
                .buttonStyle(.plain)
            }

            Text("Lucy will create a draft. You can edit every task before saving.")
                .font(LevelUpFont.body2())

            Stepper("\(daysPerWeek) days per week", value: $daysPerWeek, in: 1...7)
                .onChange(of: daysPerWeek) { _, value in
                    let defaults = [1, 3, 5, 2, 4, 6, 7]
                    weekdays = Set(defaults.prefix(value))
                }

            WeekdaySelectionRow(selectedWeekdays: $weekdays)

            Picker("Time per session", selection: $minutesPerSession) {
                ForEach([15, 30, 45, 60], id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            }
            .pickerStyle(.segmented)

            PrimaryGlassSaveButton(title: "Generate draft") {
                onGenerate(max(1, weekdays.count), minutesPerSession, weekdays.sorted())
            }
        }
        .padding(22)
    }
}

private struct GoalDetailScreen: View {
    let goal: Goal
    let tasks: [DailyTask]
    let onSave: (Goal) -> Void
    let onToggleTask: (DailyTask) -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void
    let onClose: () -> Void

    @State private var isEditing = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Button(action: onClose) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button(action: { isEditing = true }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        CategoryPill(label: goal.category)
                        Text(goal.title)
                            .font(LevelUpFont.titleLarge())
                            .foregroundStyle(LevelUpColor.ink)
                        Text(goal.detail)
                            .font(LevelUpFont.body())
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                    }

                    GlassPanel {
                        HStack(spacing: 20) {
                            RingProgressView(
                                progress: goal.progress,
                                label: "\(Int((goal.progress * 100).rounded()))%",
                                color: .white,
                                size: 104,
                                trackColor: .white.opacity(0.22),
                                labelColor: .white,
                                lineWidth: 9,
                                labelFont: .system(size: 24, weight: .semibold, design: .rounded)
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                Text(goal.completed ? "Completed" : "In progress")
                                    .font(LevelUpFont.heading5Emphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                                Text("Deadline \(goal.timeline)")
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                Text("\(tasks.filter(\.completed).count) of \(tasks.count) tasks done")
                                    .font(LevelUpFont.captionEmphasized())
                                    .foregroundStyle(LevelUpColor.glassText)
                            }
                        }
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("TASKS")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.8)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

                            if tasks.isEmpty {
                                Text("No tasks generated yet.")
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                            } else {
                                ForEach(tasks) { task in
                                    Button {
                                        onToggleTask(task)
                                    } label: {
                                        HStack(spacing: 12) {
                                            Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                                                .font(.system(size: 24, weight: .regular))
                                                .foregroundStyle(task.completed ? .white : LevelUpColor.muted)
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(task.title)
                                                    .font(LevelUpFont.body1Emphasized())
                                                    .foregroundStyle(LevelUpColor.glassText)
                                                Text(task.subtitle)
                                                    .font(LevelUpFont.caption())
                                                    .foregroundStyle(LevelUpColor.glassText.opacity(0.70))
                                            }
                                            Spacer()
                                        }
                                        .padding(.vertical, 6)
                                    }
                                    .buttonStyle(.plain)
                                }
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
    }
}

private struct LevelUpCalendarScreen: View {
    @State private var selectedDate: Date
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

                LevelUpFrostedGlassCard(cornerRadius: 28) {
                    VStack(alignment: .leading, spacing: 20) {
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
                                        summary: service.summary(for: date, tasks: tasks, goals: goals, history: history)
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
                        }
                    }
                }

                Spacer()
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
}

private struct CalendarDayButton: View {
    let date: Date
    let selectedDate: Date
    let currentMonthDate: Date
    let summary: CalendarDaySummary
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
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .frame(width: 14, height: 14)
                        .background(
                            Circle()
                                .fill(.white.opacity(0.24))
                        )
                        .offset(x: 14, y: -14)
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
    @Binding var selectedArea: String
    private let filters = ["All", "Health", "Career", "Personal", "Finance", "Relationships"]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.self) { filter in
                    Button {
                        selectedArea = filter
                    } label: {
                        Text(filter)
                            .font(LevelUpFont.bodyStrong())
                            .foregroundStyle(filter == selectedArea ? LevelUpColor.glassText : LevelUpColor.glassText.opacity(0.74))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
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

struct FutureMePlaceholderView: View {
    @EnvironmentObject private var state: LevelUpAppState
    @State private var isEditingVision = false
    @State private var isShowingImagePicker = false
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

                GlassPanel {
                    VStack(alignment: .leading, spacing: 18) {
                        ZStack {
                            VStack(spacing: 4) {
                                Text(state.user.name.isEmpty ? "Emma" : state.user.name)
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
                                    isShowingEditOptions = true
                                } label: {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(LevelUpColor.glassText)
                                        .frame(width: 52, height: 52)
                                        .background(.white.opacity(0.18), in: Circle())
                                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Edit Future Me")
                            }
                        }

                        FutureImagePlaceholder(imagePath: state.user.futureImagePath) {
                            isShowingImagePicker = true
                        } onRemove: {}

                        VStack(alignment: .leading, spacing: 12) {
                            Text("MY VISION")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.8)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))

                            Text(formattedMyVision)
                                .font(LevelUpFont.heading5())
                                .foregroundStyle(LevelUpColor.glassText)
                                .lineSpacing(6)
                        }
                        .padding(.top, 6)
                    }
                }

                GlassPanel {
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
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 0) {
                                ForEach(visibleLifeAreas, id: \.area) { item in
                                    Button {
                                        selectedLifeArea = LifeAreaGoalsSelection(area: item.area, vision: item.vision, goals: item.goals)
                                    } label: {
                                        LifeAreaSummaryCard(area: item.area, vision: item.vision, goals: item.goals) { goal in
                                            selectedGoal = goal
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.leading, 8)
                        }
                        .overlay(alignment: .trailing) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.58))
                                .padding(.trailing, 2)
                        }
                    }
                }

                Button {
                    isShowingFutureLetter = true
                } label: {
                    FutureLetterCard(userName: state.user.name.isEmpty ? "Emma" : state.user.name)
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
            Button("Edit visions and name") {
                isEditingVision = true
            }
            Button("Choose Future Me image") {
                isShowingImagePicker = true
            }
            if state.user.futureImagePath.isEmpty == false {
                Button("Remove Future Me image", role: .destructive) {
                    var updated = state.user
                    updated.futureImagePath = ""
                    state.saveUser(updated)
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        #if canImport(PhotosUI) && canImport(UIKit)
        .sheet(isPresented: $isShowingImagePicker) {
            FutureImagePicker { url in
                if let url {
                    var updated = state.user
                    updated.futureImagePath = url.path
                    state.saveUser(updated)
                }
                isShowingImagePicker = false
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
                    selectedGoal = nil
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
            FutureLetterScreen(userName: state.user.name.isEmpty ? "Emma" : state.user.name)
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

    private var visibleLifeAreas: [(area: String, vision: String, goals: [Goal])] {
        let defaultAreas = ["Health", "Finance", "Personal", "Career", "Relationships"]
        let areaNames = defaultAreas
        let fallbackGoals: [String: [String]] = [
            "Health": ["Run 5 km without stopping", "Run 10 km", "Run a half marathon"],
            "Finance": ["Build emergency fund", "Save $5,000", "Invest monthly"],
            "Personal": ["Morning routine", "Journal weekly", "Deep work ritual"],
            "Career": ["Build MVP", "Test POC", "Find investor"],
            "Relationships": ["Call someone I love", "Plan a shared ritual", "Build deeper connection"]
        ]
        let areas = areaNames.map { area in
            let realGoals = state.goals.filter { $0.category.caseInsensitiveCompare(area) == .orderedSame }
            let goals = realGoals.isEmpty
                ? (fallbackGoals[area] ?? []).enumerated().map { index, title in
                    let deadline = sampleDeadline(for: area, index: index)
                    return Goal(
                        id: "sample_\(area)_\(title)",
                        category: area,
                        title: title,
                        detail: "Sample goal",
                        progress: index == 0 ? 0.2 : 0,
                        vision: state.user.areaVisions[area] ?? "",
                        timeline: deadline.formatted(date: .abbreviated, time: .omitted),
                        completed: false,
                        milestones: [
                            Milestone(
                                id: "sample_milestone_\(area)_\(index)",
                                title: title,
                                subtitle: "Planned step",
                                completed: false,
                                dueDate: deadline,
                                repeatsDaily: false,
                                repeatWeekdays: []
                            )
                        ],
                        startedAt: nil,
                        completedAt: nil,
                        paused: false
                    )
                }
                : realGoals
            let savedVision = state.user.areaVisions[area] ?? ""
            let vision = savedVision.isEmpty ? "Add your vision for \(area.lowercased())" : savedVision
            return (area: area, vision: vision.withTrailingSentencePeriod(), goals: goals)
        }
        return areas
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

    private var formattedMyVision: String {
        let orderedAreaVisions = ["Health", "Finance", "Personal", "Career", "Relationships"]
            .compactMap { state.user.areaVisions[$0]?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }

        if orderedAreaVisions.isEmpty == false {
            return orderedAreaVisions
                .map { $0.withTrailingSentencePeriod() }
                .joined(separator: " ")
        }

        let fallback = state.user.vision.isEmpty
            ? "Run a half marathon. Build financial freedom. Build deeper relationships. Become disciplined and calm. Build my own mobile app."
            : state.user.vision
        return fallback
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

private struct EditFutureVisionScreen: View {
    let onSave: (UserProfile) -> Void
    let onCancel: () -> Void

    @State private var name: String
    @State private var healthVision: String
    @State private var financeVision: String
    @State private var personalVision: String
    @State private var careerVision: String
    @State private var relationshipsVision: String

    private let originalUser: UserProfile

    init(user: UserProfile, onSave: @escaping (UserProfile) -> Void, onCancel: @escaping () -> Void) {
        self.originalUser = user
        self.onSave = onSave
        self.onCancel = onCancel
        _name = State(initialValue: user.name)
        _healthVision = State(initialValue: user.areaVisions["Health"] ?? "")
        _financeVision = State(initialValue: user.areaVisions["Finance"] ?? "")
        _personalVision = State(initialValue: user.areaVisions["Personal"] ?? "")
        _careerVision = State(initialValue: user.areaVisions["Career"] ?? "")
        _relationshipsVision = State(initialValue: user.areaVisions["Relationships"] ?? "")
    }

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenCloseSaveHeader(title: "Edit vision", onClose: onCancel, onSave: save)

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 16) {
                            labeledField("Name", text: $name, placeholder: "Emma")

                            Text("LIFE AREA VISIONS")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.5)
                                .foregroundStyle(LevelUpColor.glassText.opacity(0.72))
                                .padding(.top, 6)

                            labeledField("Health", text: $healthVision, placeholder: "Run a half marathon")
                            labeledField("Finance", text: $financeVision, placeholder: "Build financial freedom")
                            labeledField("Personal", text: $personalVision, placeholder: "Become disciplined and calm")
                            labeledField("Career", text: $careerVision, placeholder: "Create my own mobile app")
                            labeledField("Relationships", text: $relationshipsVision, placeholder: "Build deeper relationships")
                        }
                    }

                    PrimaryGlassSaveButton(title: "Save vision", action: save)
                }
                .padding(22)
                .padding(.bottom, 40)
            }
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
                .padding(14)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func save() {
        var updated = originalUser
        updated.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.areaVisions = [
            "Health": healthVision,
            "Finance": financeVision,
            "Personal": personalVision,
            "Career": careerVision,
            "Relationships": relationshipsVision
        ].mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        updated.vision = ["Health", "Finance", "Personal", "Career", "Relationships"]
            .compactMap { updated.areaVisions[$0] }
            .filter { $0.isEmpty == false }
            .map { $0.withTrailingSentencePeriod() }
            .joined(separator: " ")
        onSave(updated)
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

private struct LifeAreaSummaryCard: View {
    let area: String
    let vision: String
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
        .frame(width: 118, height: 154, alignment: .top)
        .padding(.vertical, 6)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.white.opacity(0.24))
                .frame(width: 1)
                .padding(.vertical, 18)
        }
    }

    private var iconName: String {
        switch area {
        case "Health": return "dumbbell"
        case "Finance": return "dollarsign.circle"
        case "Personal": return "heart"
        case "Career": return "briefcase"
        case "Relationships": return "person.2"
        default: return "sparkles"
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

private struct FutureLetterScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""
    @AppStorage("level_up_future_letter_reminder_timestamp") private var reminderTimestamp: Double = 0
    @AppStorage("level_up_future_letter_delivery") private var deliveryMode = "app"
    @AppStorage("level_up_future_letter_email") private var deliveryEmail = ""
    @AppStorage("level_up_is_pro") private var isPro = false
    @State private var reminderDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
    @State private var isShowingPaywall = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Spacer()
                        Button {
                            saveReminder()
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

                    Text("Letter to your\nfuture self")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)
                        .lineSpacing(-1)

                    Text("Write to Future \(userName). Choose when she should read it.")
                        .font(LevelUpFont.body())
                        .foregroundStyle(LevelUpColor.ink.opacity(0.72))

                    LevelUpFrostedGlassCard(cornerRadius: 26, contentPadding: 18, glassOverlayOpacity: 0.12) {
                        TextEditor(text: $letterText)
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(LevelUpColor.ink)
                            .frame(minHeight: 300)
                            .scrollContentBackground(.hidden)
                            .overlay(alignment: .topLeading) {
                                if letterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text("Dear future me...")
                                        .font(.system(size: 18, weight: .regular))
                                        .foregroundStyle(LevelUpColor.ink.opacity(0.38))
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                        .allowsHitTesting(false)
                                }
                            }
                    }

                    LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 18, glassOverlayOpacity: 0.10) {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Delivery")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.2)
                                .foregroundStyle(LevelUpColor.ink.opacity(0.64))

                            HStack(spacing: 10) {
                                deliveryButton(title: "In app", icon: "bell", mode: "app")
                                deliveryButton(title: "Email", icon: "envelope", mode: "email")
                            }

                            if deliveryMode == "email", isPro {
                                TextField("", text: $deliveryEmail, prompt: Text("Email address").foregroundStyle(LevelUpColor.ink.opacity(0.42)))
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(LevelUpColor.ink)
                                    .padding(.horizontal, 14)
                                    .frame(height: 48)
                                    .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            }
                            VStack(alignment: .leading, spacing: 10) {
                                Text(deliveryMode == "email" ? "Send on" : "Remind me on")
                                    .font(LevelUpFont.body1Emphasized())
                                    .foregroundStyle(LevelUpColor.ink)

                                VStack(spacing: 10) {
                                    fullWidthDatePicker
                                    fullWidthTimePicker
                                }
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)
                                .tint(LevelUpColor.ink)
                            }
                        }
                    }

                    Button {
                        saveReminder()
                        dismiss()
                    } label: {
                        Text("Save letter")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            if reminderTimestamp > 0 {
                reminderDate = Date(timeIntervalSince1970: reminderTimestamp)
            }
        }
        .fullScreenCover(isPresented: $isShowingPaywall) {
            LevelUpPaywallView()
        }
    }

    private var fullWidthDatePicker: some View {
        ZStack(alignment: .leading) {
            Text(reminderDate.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year()))
                .font(LevelUpFont.body1Emphasized())
                .foregroundStyle(LevelUpColor.ink)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 44)

            DatePicker(
                "Date",
                selection: $reminderDate,
                in: Date()...,
                displayedComponents: [.date]
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .environment(\.locale, Locale(identifier: "en_US_POSIX"))
            .opacity(0.02)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
        }
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
        .contentShape(Capsule(style: .continuous))
    }

    private var fullWidthTimePicker: some View {
        DatePicker(
            "Time",
            selection: $reminderDate,
            displayedComponents: [.hourAndMinute]
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(.white.opacity(0.22), in: Capsule(style: .continuous))
    }

    private func deliveryButton(title: String, icon: String, mode: String) -> some View {
        Button {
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
}

private struct FutureLetterReadOnlyScreen: View {
    @Environment(\.dismiss) private var dismiss
    let userName: String

    @AppStorage("level_up_future_letter_text") private var letterText = ""

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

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

                    VStack(alignment: .leading, spacing: 12) {
                        Text("FROM LUCY")
                            .font(LevelUpFont.body1())
                            .foregroundStyle(LevelUpColor.glassText)
                            .tracking(2.2)
                            .padding(.horizontal, 16)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(videos) { video in
                                LucyVideoCoverCard(video: video, width: geometry.size.width * 0.62, height: 238) {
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
                    .frame(width: geometry.size.width, alignment: .leading)

                    if videos.isEmpty {
                        GlassPanel {
                            Text("More videos are coming soon.")
                                .font(LevelUpFont.bodyStrong())
                                .foregroundStyle(LevelUpColor.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)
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

            FocusSessionCard()
                .padding(.horizontal, 8)

            Button {
                isShowingGrounding = true
            } label: {
                Grounding54321BannerCard()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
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
                }

                if selectedTopic == .discipline {
                    FocusSessionCard()
                }
            }
            .padding(.horizontal, 8)
        }
    }

    private func motivateTopicFilterBar(width: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MotivateTopic.allCases) { topic in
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
            contentPadding: 18,
            glassOverlayColor: Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255),
            glassOverlayOpacity: 0.16
        ) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(selectedMinutes) MIN FOCUS SESSION")
                        .font(LevelUpFont.body1Emphasized())
                        .tracking(0.7)
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    ScienceBasedTag()
                }

                Text("Short focused sessions boost productivity\nand reduce stress.")
                    .font(.system(size: 14, weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.82))

                HStack(alignment: .center, spacing: 12) {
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

                        Text("Choose a duration, start and protect one small block of attention.")
                            .font(.system(size: 12, weight: .regular))
                            .lineSpacing(3)
                            .foregroundStyle(LevelUpColor.glassText.opacity(0.74))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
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
                    .frame(height: 48)
                    .background(.white.opacity(0.16), in: Capsule(style: .continuous))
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

            GeometryReader { proxy in
                let isLandscape = proxy.size.width > proxy.size.height
                let diameter = focusCircleDiameter(for: proxy.size)
                let ringWidth: CGFloat = isLandscape ? 8 : 14
                VStack {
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
                    .padding(.top, 54)
                    .padding(.horizontal, 24)

                    Spacer()

                    ZStack {
                        Circle()
                            .stroke(.white.opacity(0.18), lineWidth: ringWidth)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(.white.opacity(0.92), style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                            .rotationEffect(.degrees(-90))

                        FocusGlowLight()
                            .offset(glowOffset(size: diameter * 0.96))

                        VStack(spacing: 8) {
                            Text(timeLabel)
                                .font(.system(size: proxy.size.width > proxy.size.height ? 42 : 58, weight: .light))
                                .foregroundStyle(LevelUpColor.ink)
                            Text(didFinish ? "Focus complete" : "\(minutes) min focus")
                                .font(.system(size: proxy.size.width > proxy.size.height ? 15 : 18, weight: .semibold))
                                .foregroundStyle(LevelUpColor.ink.opacity(0.70))
                            if didFinish {
                                Text("Nice work. Take one breath before you return.")
                                    .font(.system(size: 15, weight: .regular))
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(LevelUpColor.ink.opacity(0.62))
                                    .padding(.horizontal, 28)
                            }
                        }
                    }
                    .frame(width: diameter, height: diameter)

                    Spacer()

                    Button {
                        if didFinish {
                            dismiss()
                        } else {
                            togglePause()
                        }
                    } label: {
                        Text(actionTitle)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 62)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 34)
                    .padding(.bottom, 34)
                }
            }
        }
        .onAppear {
            startedAt = Date()
            remainingSeconds = totalSeconds
            didFinish = false
            startLiveActivity()
        }
        .onDisappear {
            endLiveActivity(afterCompletion: didFinish)
        }
        .onReceive(timer) { _ in
            guard !isPaused, !didFinish else { return }
            remainingSeconds = max(0, totalSeconds - Int(Date().timeIntervalSince(startedAt).rounded(.down)))
            if remainingSeconds <= 0 {
                remainingSeconds = 0
                didFinish = true
                updateLiveActivity(isPaused: false)
                endLiveActivity(afterCompletion: true)
            }
        }
    }

    private var timeLabel: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func togglePause() {
        if isPaused {
            if let pauseStartedAt {
                startedAt = startedAt.addingTimeInterval(Date().timeIntervalSince(pauseStartedAt))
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
        if didFinish { return "Done" }
        return isPaused ? "Resume" : "Pause"
    }

    private func glowOffset(size: CGFloat) -> CGSize {
        let radius = size / 2
        let angle = progress * 2 * Double.pi - Double.pi / 2
        return CGSize(width: CGFloat(cos(angle)) * radius, height: CGFloat(sin(angle)) * radius)
    }

    private func focusCircleDiameter(for size: CGSize) -> CGFloat {
        let isLandscape = size.width > size.height
        if isLandscape {
            return max(92, min(size.height * 0.24, 122))
        }
        return max(220, min(size.width * 0.58, size.height * 0.42))
    }

    private func liveActivityState(isPaused: Bool) -> FocusSessionActivityAttributes.ContentState {
        FocusSessionActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(TimeInterval(max(0, remainingSeconds))),
            isPaused: isPaused,
            title: "\(minutes) min focus"
        )
    }

    private func startLiveActivity() {
        guard liveActivity == nil else { return }
        guard #available(iOS 16.2, *) else { return }

        let attributes = FocusSessionActivityAttributes(title: "\(minutes) min focus")
        let state = liveActivityState(isPaused: false)

        do {
            liveActivity = try Activity<FocusSessionActivityAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: state.endDate.addingTimeInterval(30)),
                pushType: nil
            )
        } catch {
            liveActivity = nil
        }
    }

    private func updateLiveActivity(isPaused: Bool) {
        guard #available(iOS 16.2, *), let liveActivity else { return }
        let state = liveActivityState(isPaused: isPaused)
        Task {
            await liveActivity.update(ActivityContent(state: state, staleDate: state.endDate.addingTimeInterval(30)))
        }
    }

    private func endLiveActivity(afterCompletion: Bool) {
        guard #available(iOS 16.2, *), let liveActivity else { return }
        let state = liveActivityState(isPaused: didFinish)
        self.liveActivity = nil
        Task {
            await liveActivity.end(
                ActivityContent(state: state, staleDate: nil),
                dismissalPolicy: afterCompletion ? .after(Date().addingTimeInterval(60)) : .immediate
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
            glassOverlayColor: Color(red: 105 / 255, green: 92 / 255, blue: 83 / 255),
            glassOverlayOpacity: 0.14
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
                    HStack(spacing: 8) {
                        Text("5-4-3-2-1 RESET")
                            .font(LevelUpFont.body1Emphasized())
                            .tracking(0.8)
                            .foregroundStyle(LevelUpColor.glassText)
                        ScienceBasedTag()
                    }

                    Text("Ground yourself through your senses.")
                        .font(LevelUpFont.body2())
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.78))
                }

                Spacer()

                Image(systemName: "arrow.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(LevelUpColor.glassText)
            }
        }
    }
}

private struct Grounding54321Screen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var answers = Array(repeating: "", count: 5)
    @FocusState private var focusedPrompt: Int?

    private let prompts: [(count: String, title: String, subtitle: String, icon: String)] = [
        ("5", "things you can see", "Look around and name five visible details.", "eye"),
        ("4", "things you can touch", "Notice textures, temperature, pressure or weight.", "hand.tap"),
        ("3", "things you can hear", "Listen for three sounds near or far.", "ear"),
        ("2", "things you can smell", "Find two scents, even very subtle ones.", "nose"),
        ("1", "thing you can taste", "Notice one taste or sensation in your mouth.", "mouth")
    ]

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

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
                            ScienceBasedTag()
                        }

                        Text("Reset through your senses.")
                            .font(LevelUpFont.heading2())
                            .tracking(-1.1)
                            .italic()
                            .foregroundStyle(LevelUpColor.ink)
                    }

                    Text("Move slowly. Let your attention land on the world around you.")
                        .font(LevelUpFont.body1())
                        .lineSpacing(5)
                        .foregroundStyle(LevelUpColor.ink.opacity(0.76))

                    VStack(spacing: 12) {
                        ForEach(prompts.indices, id: \.self) { index in
                            groundingPrompt(index)
                        }
                    }

                    Button {
                        dismissKeyboard()
                        dismiss()
                    } label: {
                        Text("Reset")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.glassText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { dismissKeyboard() }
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
}

private struct DailyReflectionScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var text: String
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var displayedMonth = Calendar.current.startOfDay(for: Date())
    @State private var isShowingMonthCalendar = false
    @State private var moodIndex = 2
    @State private var win = ""
    @State private var learn = ""
    @State private var next = ""

    private let defaults = UserDefaults.standard
    private let calendar = Calendar.current

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
HStack(spacing: 10) {
    Spacer()
    Button {
        saveCurrentReflection()
        displayedMonth = selectedDate
        isShowingMonthCalendar = true
    } label: {
        Image(systemName: "calendar")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(LevelUpColor.ink.opacity(0.74))
            .frame(width: 48, height: 48)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.70), lineWidth: 1))
    }
    .buttonStyle(.plain)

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
.padding(.top, 62)

                    Text("Daily reflection")
                        .font(LevelUpFont.heading2())
                        .padding(.top, -18)
                        .tracking(-1.1)
                        .foregroundStyle(LevelUpColor.ink)

                    Text("Reflect. Learn. Grow.")
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .italic()
                        .foregroundStyle(LevelUpColor.ink)

                    reflectionWeekOverview

                    moodPrompt
                    reflectionPrompt("What went well today?", text: $win)
                    reflectionPrompt("What did I learn about myself?", text: $learn)
                    reflectionPrompt("What is one small step for tomorrow?", text: $next)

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
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)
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
    HStack(spacing: 12) {
        ForEach(reflectionWeekDates, id: \.self) { day in
            let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
            Button {
                saveCurrentReflection()
                selectedDate = calendar.startOfDay(for: day)
            } label: {
                VStack(spacing: 8) {
                    Text(weekLabel(for: day))
                        .font(.system(size: 13, weight: isSelected ? .bold : .semibold))
                        .foregroundStyle(LevelUpColor.ink.opacity(isSelected ? 0.92 : 0.58))

                    ZStack {
                        Circle()
                            .fill(isSelected ? .white.opacity(0.28) : .white.opacity(0.12))
                            .frame(width: 46, height: 46)
                            .overlay(Circle().stroke(.white.opacity(isSelected ? 0.86 : 0.42), lineWidth: 1.2))

                        Text("\(calendar.component(.day, from: day))")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(LevelUpColor.ink.opacity(0.88))
                    }

                    Circle()
                        .fill(hasReflection(on: day) ? LevelUpColor.ink.opacity(0.70) : .clear)
                        .frame(width: 5, height: 5)
                }
                .frame(width: 48)
            }
            .buttonStyle(.plain)
        }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .contentShape(Rectangle())
    .gesture(
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                if value.translation.width < -30 {
                    shiftReflectionDate(by: 1)
                } else if value.translation.width > 30 {
                    shiftReflectionDate(by: -1)
                }
            }
    )
}

private var reflectionWeekDates: [Date] {
    let weekday = calendar.component(.weekday, from: selectedDate)
    let daysFromMonday = (weekday + 5) % 7
    let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: selectedDate) ?? selectedDate
    return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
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
        ["mood", "win", "learn", "next"].contains { suffix in
            let value = defaults.string(forKey: reflectionKey(suffix, date: date)) ?? ""
            return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
    }

    private func loadReflection(for date: Date) {
        moodIndex = defaults.object(forKey: reflectionKey("mood", date: date)) as? Int ?? 2
        win = defaults.string(forKey: reflectionKey("win", date: date)) ?? ""
        learn = defaults.string(forKey: reflectionKey("learn", date: date)) ?? ""
        next = defaults.string(forKey: reflectionKey("next", date: date)) ?? ""
    }

    private func saveCurrentReflection() {
        defaults.set(moodIndex, forKey: reflectionKey("mood", date: selectedDate))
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
                ForEach(0..<5, id: \.self) { index in
                    Button {
                        moodIndex = index
                    } label: {
                        MoodFaceIcon(mood: index, isSelected: index == moodIndex)
                            .frame(width: 52, height: 52)
                            .background(index == moodIndex ? LevelUpColor.ink.opacity(0.18) : .white.opacity(0.18), in: Circle())
                            .overlay(Circle().stroke(index == moodIndex ? LevelUpColor.ink.opacity(0.92) : .white.opacity(0.42), lineWidth: index == moodIndex ? 2.2 : 1))
                            .scaleEffect(index == moodIndex ? 1.08 : 1)
                            .shadow(color: index == moodIndex ? LevelUpColor.ink.opacity(0.16) : .clear, radius: 10, y: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func reflectionPrompt(_ question: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(question)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(LevelUpColor.ink)
            TextEditor(text: text)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(LevelUpColor.ink)
                .frame(minHeight: 104)
                .scrollContentBackground(.hidden)
                .padding(12)
                .background(.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.48), lineWidth: 1))
        }
    }
}

private struct MoodFaceIcon: View {
    let mood: Int
    let isSelected: Bool

    var body: some View {
        ZStack {
            HStack(spacing: 10) {
                Circle()
                    .fill(LevelUpColor.ink.opacity(isSelected ? 0.88 : 0.58))
                    .frame(width: 3.8, height: 3.8)
                Circle()
                    .fill(LevelUpColor.ink.opacity(isSelected ? 0.88 : 0.58))
                    .frame(width: 3.8, height: 3.8)
            }
            .offset(y: -5)

            MoodMouth(mood: mood)
                .stroke(LevelUpColor.ink.opacity(isSelected ? 0.88 : 0.58), style: StrokeStyle(lineWidth: 2.1, lineCap: .round))
                .frame(width: 24, height: 16)
                .offset(y: 6)
        }
        .accessibilityLabel(["Very good", "Good", "Okay", "Low", "Very low"][mood])
    }
}

private struct MoodMouth: Shape {
    let mood: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let start = CGPoint(x: rect.minX + 4, y: rect.midY)
        let end = CGPoint(x: rect.maxX - 4, y: rect.midY)
        let curveY: CGFloat
        switch mood {
        case 0: curveY = rect.maxY + 3
        case 1: curveY = rect.maxY - 1
        case 2: curveY = rect.midY
        case 3: curveY = rect.minY + 3
        default: curveY = rect.minY - 2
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
        LevelUpFrostedGlassCard(cornerRadius: 24, contentPadding: 18, glassOverlayOpacity: 0.12) {
            ZStack(alignment: .topLeading) {
                Text("“")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundStyle(LevelUpColor.glassText.opacity(0.20))
                    .offset(x: -2, y: -18)

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    quoteText
                        .font(.system(size: 23, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText)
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
        LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 12, glassOverlayOpacity: 0.08) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Box breathing")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)

                    ScienceBasedTag()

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
        LevelUpFrostedGlassCard(cornerRadius: 22, contentPadding: 12, glassOverlayOpacity: 0.08) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily reflection")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LevelUpColor.glassText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text("Reflect. Learn. Grow.")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(LevelUpColor.glassText.opacity(0.76))
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                        .textInputAutocapitalization(.sentences)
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

private struct ScienceBasedTag: View {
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
    }
}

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
                        .font(LevelUpFont.heading2())
                        .tracking(-1.1)
                        .italic()
                        .foregroundStyle(LevelUpColor.ink)
                        .padding(.top, 4)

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
                    .padding(.top, 54)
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
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: [])
            try? AVAudioSession.sharedInstance().setActive(true)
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
            .foregroundStyle(LevelUpColor.glassText)
            .opacity(animate ? 1 : 0.42)
            .offset(y: animate ? -8 : 4)

            Text("Swipe up for more from Lucy")
                .font(LevelUpFont.body2Emphasized())
                .foregroundStyle(LevelUpColor.glassText)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.black.opacity(0.32), in: Capsule(style: .continuous))
        .overlay(
            Capsule(style: .continuous)
                .stroke(.white.opacity(0.28), lineWidth: 1)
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

private struct AccountSettingsSheet: View {
    @EnvironmentObject private var state: LevelUpAppState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LevelUpHaptics.enabledKey) private var hapticsEnabled = true
    @AppStorage(LevelUpColor.darkTextModeKey) private var darkTextMode = false
    @State private var authError = ""
    @State private var isSigningIn = false
    @State private var isEditingName = false
    @State private var editedName = ""
    @State private var isShowingResetConfirmation = false

    var body: some View {
        ZStack {
            LevelUpAppBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ProfileAvatar(size: 58, session: state.authSession)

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
                                .frame(width: 36, height: 36)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("ACCOUNT")
                                .font(LevelUpFont.eyebrow())
                                .tracking(1.6)
                                .foregroundStyle(LevelUpColor.muted)

                            Label(state.authSession?.isSignedIn == true ? "Signed in with Google" : "Local testing mode", systemImage: state.authSession?.isSignedIn == true ? "checkmark.circle.fill" : "person.crop.circle")
                                .font(LevelUpFont.body1Emphasized())
                                .foregroundStyle(LevelUpColor.ink)

                            if let email = state.authSession?.email, email.isEmpty == false {
                                Text(email)
                                    .font(LevelUpFont.body2())
                                    .foregroundStyle(LevelUpColor.muted)
                            }

                            Text("Your local goals, tasks and history stay available on this device.")
                                .font(LevelUpFont.caption())
                                .foregroundStyle(LevelUpColor.muted)
                        }
                    }

                    Button {
                        editedName = state.user.name
                        isEditingName = true
                    } label: {
                        settingsButtonLabel("Edit name", systemImage: "person.crop.circle")
                    }
                    .buttonStyle(.plain)

                    GlassPanel {
                        VStack(spacing: 14) {
                            settingsToggle(
                                "Zprávy od Lucy",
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
                            settingsToggle("Dark mode", isOn: $darkTextMode)
                        }
                    }

                    if state.authSession?.isSignedIn == true {
                        Button(role: .destructive) {
                            state.signOut()
                            dismiss()
                        } label: {
                            settingsButtonLabel("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            signInWithGoogle()
                        } label: {
                            settingsButtonLabel(isSigningIn ? "Signing in..." : "Sign in with Google", systemImage: "g.circle")
                        }
                        .buttonStyle(.plain)
                        .disabled(isSigningIn)

                        Button {
                            state.continueAsGuest()
                            dismiss()
                        } label: {
                            settingsButtonLabel("Continue without account", systemImage: "person")
                        }
                        .buttonStyle(.plain)
                    }

                    Button(role: .destructive) {
                        isShowingResetConfirmation = true
                    } label: {
                        settingsButtonLabel("Reset account", systemImage: "arrow.counterclockwise.circle")
                    }
                    .buttonStyle(.plain)

                    if authError.isEmpty == false {
                        Text(authError)
                            .font(LevelUpFont.captionEmphasized())
                            .foregroundStyle(LevelUpColor.destructive)
                    }
                }
                .padding(22)
                .padding(.top, 54)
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
    }

    private var accountTitle: String {
        let sessionName = state.authSession?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if sessionName.isEmpty == false { return sessionName }
        let userName = state.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return userName.isEmpty ? "LevelUp account" : userName
    }

    private var accountSubtitle: String {
        if state.authSession?.isSignedIn == true { return "Google sync is ready" }
        if state.authSession?.isGuest == true { return "Using LevelUp as guest" }
        return "Choose how you want to continue"
    }

    private func settingsButtonLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
            Text(text)
                .font(LevelUpFont.body1Emphasized())
            Spacer()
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
            Color.black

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
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(contentPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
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
