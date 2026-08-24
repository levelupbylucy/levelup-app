import SwiftUI
import UIKit
import AVFoundation

#if canImport(FirebaseCore)
import FirebaseCore
#endif

enum LevelUpFirebaseBootstrap {
    private static var didConfigure = false

    static func configureIfNeeded() {
        #if canImport(FirebaseCore)
        guard didConfigure == false else { return }
        FirebaseApp.configure()
        didConfigure = true
        #endif
    }
}

@main
struct LevelUpSwiftApp: App {
    @UIApplicationDelegateAdaptor(LevelUpAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var state: LevelUpAppState
    @AppStorage(LevelUpLanguage.storageKey) private var selectedLanguageRaw = LevelUpLanguage.defaultLanguage.rawValue
    @AppStorage("level_up_is_pro") private var isPro = false

    init() {
        LevelUpFirebaseBootstrap.configureIfNeeded()
        _state = StateObject(wrappedValue: LevelUpAppState())
        _ = LucyNotificationService.shared
        LevelUpAudioSession.configureForPlayback()
    }

    var body: some Scene {
        WindowGroup {
            LevelUpRootView()
                .environmentObject(state)
                .environment(\.locale, Locale(identifier: selectedLanguage.localeIdentifier))
                .onAppear {
                    Task {
                        await state.load()
                    }
                }
                .task {
                    if await LevelUpStoreKitService.purchasedProEntitlement() {
                        isPro = true
                    }
                    await observeStoreKitTransactions()
                }
                .onChange(of: scenePhase) { _, phase in
                    Task {
                        if phase == .active {
                            await state.syncFromWidgetIfNeeded()
                        } else if phase == .background {
                            await state.saveCurrentAccountSnapshotAndFlush()
                        }
                    }
                }
        }
    }

    @MainActor
    private func observeStoreKitTransactions() async {
        _ = LevelUpStoreKitService.observeProTransactions { hasPro in
            if hasPro {
                isPro = true
            }
        }
    }

    private var selectedLanguage: LevelUpLanguage {
        LevelUpLanguage.storedLanguage ?? LevelUpLanguage.defaultLanguage
    }
}

final class LevelUpAppDelegate: NSObject, UIApplicationDelegate {
    static var orientationLock: UIInterfaceOrientationMask = .portrait

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        LevelUpFirebaseBootstrap.configureIfNeeded()

        return true
    }

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        Self.orientationLock
    }
}

enum LevelUpOrientationLock {
    static func set(_ mask: UIInterfaceOrientationMask) {
        LevelUpAppDelegate.orientationLock = mask
        DispatchQueue.main.async {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            if #available(iOS 16.0, *) {
                scenes.forEach { scene in
                    scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
                    scene.windows.first { $0.isKeyWindow }?.rootViewController?
                        .setNeedsUpdateOfSupportedInterfaceOrientations()
                }
            } else {
                UIViewController.attemptRotationToDeviceOrientation()
            }
        }
    }
}

enum LevelUpAudioSession {
    static func configureForPlayback() {
        Task.detached(priority: .utility) {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback, mode: .moviePlayback, options: [])
            try? session.setActive(true)
        }
    }
}
