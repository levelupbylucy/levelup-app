# LevelUp Swift Parity Plan

Date: 2026-07-18

## Existing Flutter App Inventory

Flutter project:

`/Users/lucienadvornik/Development/levelup`

Main implementation files:

- `lib/main.dart` - app UI, onboarding, tabs, goal editor, calendar, Motivate, Future Me, shared components
- `lib/data/level_up_models.dart` - local data model
- `lib/data/level_up_storage.dart` - local JSON persistence through shared preferences
- `lib/state/level_up_app_state.dart` - app state and business logic
- `lib/services/auth_service.dart` - Firebase Auth + Google sign-in
- `lib/services/firestore_data_service.dart` - Firestore sync foundation
- `lib/services/notification_service.dart` - local Lucy notifications
- `lib/services/widget_data_service.dart` - WidgetKit shared data bridge
- `lib/services/ai_service.dart` - AI task plan / future image backend client with local task fallback
- `ios/LevelUpWidgetExtension/LevelUpWidget.swift` - native WidgetKit implementation
- `functions/index.js` - Firebase Functions backend foundation

Current approximate size:

- Flutter UI: 11,302 lines
- Models/state/services: 2,600+ lines
- Native iOS widget and platform bridge: existing Swift code under `ios/`

## App Store Replacement Requirements

To replace the Flutter app in App Store Connect, the Swift app must use the same app identity:

| Setting | Required value |
|---|---|
| Main bundle identifier | `com.lucienadvornik.levelup` |
| Widget bundle identifier | `com.lucienadvornik.levelup.widget` |
| App Group | `group.com.lucienadvornik.levelup` |
| Display name | `level up.` |
| Team ID | `M4942ZW3UU` |
| Minimum iOS target | `18.0` currently used by main app target |
| Version | `1.0.0` currently |
| Build number | Must be higher than the last uploaded build |

## Native Swift Scope Needed For Full Parity

### Core App

- Launch / splash video flow
- Onboarding, including Google login and guest mode
- Main tab shell: Home, Goals, Future Me, Motivate
- Lucy avatar and message state
- Settings / profile / login state

### Data

- User profile
- Auth session
- Life area visions
- Goals
- Daily tasks
- Daily task history
- Reminder settings
- Widget shared data
- Local persistence migration from existing Flutter keys
- Goal-to-task generation rules
- Goal progress from linked daily tasks
- Calendar summaries for past and future days

### Features

- Add/edit goals
- Goal detail
- Completed goals
- Add daily task from Home
- Calendar day history and future deadlines
- Streak logic based on planned days
- Future Me image picker
- Firebase Storage videos in Motivate
- Daily quotes
- Local Lucy notifications
- WidgetKit home screen widgets
- AI task planner endpoint client
- AI future image endpoint client

## Migration Order

### Phase 1 - Foundation

1. Create new SwiftUI app target/project.
2. Copy app identity settings.
3. Copy assets and Firebase plist.
4. Create Swift design tokens matching Flutter `AppColors` and `AppText`.
5. Create Codable models matching current local JSON keys.
6. Create local persistence that reads the same keys:
   - `level_up_auth_session`
   - `level_up_user`
   - `level_up_goals`
   - `level_up_tasks`
   - `level_up_task_history`
   - `level_up_reminder_settings`

### Phase 2 - UI Parity

1. Rebuild reusable glass components.
2. Rebuild main tab shell.
3. Rebuild Home.
4. Rebuild Goals active/completed/create/detail.
5. Rebuild Future Me.
6. Rebuild Motivate.
7. Rebuild onboarding.

Design parity is intentionally paused until Figma is provided. The current Swift files keep placeholder UI only so the business logic can continue moving.

### Phase 3 - Native Integrations

1. Firebase Auth + Google sign-in.
2. Firestore sync foundation.
3. Firebase Storage video loading.
4. Photo library picker.
5. Local notifications.
6. WidgetKit shared data updates.

### Phase 4 - Release Replacement

1. Archive native Swift app.
2. Confirm bundle ID is `com.lucienadvornik.levelup`.
3. Confirm build number is higher than Flutter build.
4. Upload to App Store Connect.
5. TestFlight smoke test.
6. Keep Flutter project as rollback backup until Swift build is approved.

## Risks

- Full visual parity is non-trivial because most Flutter screens are hand-built in one large file.
- Existing local data is JSON in shared preferences; native Swift must read the same stored keys or users will lose local data.
- WidgetKit already exists in Swift and can be reused, but it currently receives data through a Flutter method channel. Native Swift should write directly to App Group `UserDefaults`.
- Firebase dependencies must be re-added natively through Swift Package Manager or CocoaPods.
- Google sign-in URL scheme must stay aligned with `GoogleService-Info.plist`.

## Recommendation

Do not switch the App Store build to Swift until the native app passes a parity checklist on a real device:

- Existing user data opens correctly.
- Google sign-in works.
- Guest mode works.
- Home tasks and calendar history are correct.
- Goals can be created, edited, completed.
- Future Me image upload works.
- Motivate Firebase videos open fullscreen.
- Lucy notifications request permission and schedule correctly.
- Widgets appear and show real data.
