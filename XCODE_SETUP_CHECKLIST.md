# Xcode Setup Checklist For Native Swift Replacement

Use this when creating the native SwiftUI app target/project.

Current native project:

- `LevelUpNative.xcodeproj`
- Scheme: `LevelUp`
- App target: `LevelUp`
- Widget target: `LevelUpWidgetExtension`
- Debug simulator build has passed with signing disabled.
- Firebase and GoogleSignIn Swift packages are already attached to the native project.

## Main App Target

- Product name: `LevelUp`
- Display name: `level up.`
- Bundle identifier: `com.lucienadvornik.levelup`
- Team: `M4942ZW3UU`
- Minimum iOS: `18.0`
- Version: keep current marketing version or increase intentionally
- Build: must be higher than the last uploaded Flutter build
- App icon: copy from `ios/Runner/Assets.xcassets/AppIcon.appiconset`
- Launch screen: use the current launch visual, not Flutter-generated defaults

## Capabilities

Enable:

- App Groups
  - `group.com.lucienadvornik.levelup`
- Push Notifications are not required for local notifications
- Sign in with Apple
- In-App Purchase

## Firebase

Copy into the native target:

- `ios/Runner/GoogleService-Info.plist`

Swift Package dependencies already attached:

- `https://github.com/firebase/firebase-ios-sdk`
  - FirebaseCore
  - FirebaseAuth
  - FirebaseFirestore
  - FirebaseStorage
- `https://github.com/google/GoogleSignIn-iOS`
  - GoogleSignIn

Info.plist already prepared:

- Keep URL scheme `levelup`
- Keep reversed Google client ID URL scheme from `GoogleService-Info.plist`
- Add photo library usage text:
  - `NSPhotoLibraryUsageDescription`
  - `LevelUp lets you choose a Future Me image from your photo library.`

## Widget Target

- Bundle identifier: `com.lucienadvornik.levelup.widget`
- App Group: `group.com.lucienadvornik.levelup`
- Reuse existing native file:
  - `/Users/lucienadvornik/Development/levelup/ios/LevelUpWidgetExtension/LevelUpWidget.swift`

The native app should write widget data directly through `WidgetDataService` instead of using Flutter method channels.

## Data Migration

The Swift storage layer intentionally reads the same local keys as Flutter:

- `level_up_auth_session`
- `level_up_user`
- `level_up_goals`
- `level_up_tasks`
- `level_up_task_history`
- `level_up_reminder_settings`
- legacy fallback: `level_up_missions`

This is required so existing local testers do not lose data when replacing Flutter with Swift.

## Release Replacement

Before uploading native Swift build:

- Confirm bundle ID exactly matches the Flutter app.
- Confirm Firebase Google login still works.
- Confirm local guest mode still works.
- Confirm widgets appear in widget gallery.
- Confirm local notifications ask permission and schedule.
- Confirm Firebase Storage videos load.
- Confirm StoreKit products load and Restore Purchase works.
- Confirm the app and widget both bundle `PrivacyInfo.xcprivacy`.
- Confirm archive validates in Xcode Organizer.
