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
                .onAppear {
                    Task {
                        await state.load()
                    }
                }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active else { return }
                    Task {
                        await state.syncFromWidgetIfNeeded()
                    }
                }
        }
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
