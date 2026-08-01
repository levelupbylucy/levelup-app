import SwiftUI
import UIKit
import AVFoundation

@main
struct LevelUpSwiftApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var state = LevelUpAppState()

    init() {
        _ = LucyNotificationService.shared
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: [])
        try? AVAudioSession.sharedInstance().setActive(true)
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
