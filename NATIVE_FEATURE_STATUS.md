# Native Swift Feature Status

Date: 2026-07-18

## Implemented In Migration Sources

- App identity constants
- Design token constants
- Codable data models matching Flutter model names and JSON fields
- Local persistence using the same Flutter storage keys
- Main app state foundation
- Guest mode
- Google/Firebase Auth wrapper
- Firestore profile/user document write foundation
- Firebase Storage video URL service
- AI task planner client
- AI future image client
- Local fallback task planner
- Daily quote catalog with 30 rotating quotes
- Lucy local notification rule engine
- WidgetKit App Group data writer
- Photo library picker wrapper
- Placeholder tab shell for Home, Goals, Future Me, Motivate
- Goal/task scheduler for one-time, daily, and weekday-repeating tasks
- Goal progress calculation from linked tasks
- Planned-day streak foundation
- Calendar day summary service with task history and goal deadlines
- Goal draft validation service
- Native Info.plist template
- Native App Group entitlements template
- XcodeGen-style project manifest for future project generation
- Native Xcode project: `LevelUpNative.xcodeproj`
- Main app target: `LevelUp`
- Widget extension target: `LevelUpWidgetExtension`
- Widget extension embedded into the main app target
- Firebase Swift packages wired into the native Xcode project
- GoogleSignIn Swift package wired into the native Xcode project
- Copied current key image/video assets into `NativeAssets`
- Copied `GoogleService-Info.plist` into `NativeProjectFiles`

## Intentionally Placeholder Until Figma

- Final screen layouts
- Exact visual spacing
- Interaction polish
- Onboarding visual sequence
- Goal editor visual design
- Future Me visual design
- Motivate video cards

## Build Validation

- `swiftc` typecheck: passed.
- `xcodebuild` iOS Simulator build with signing disabled: passed.
- `xcodebuild` iPhoneOS Release build with signing disabled: passed.
- Swift Package resolve for Firebase and GoogleSignIn: passed.
- Debug iOS Simulator build with Firebase and GoogleSignIn linked: passed.
- Widget extension build/embed path: passed in the native project build.

## Still Needed For Production Archive

- Add app assets to the native asset catalog.
- Confirm Google Sign-In on a real simulator/device after UI login is implemented.
- Configure signing in Xcode for the app and widget targets.
- Decide whether to keep the Flutter project as a separate folder or replace the iOS target in-place after parity.

## Recommended Next Coding Step

Replace the placeholder screens with the Figma-matched SwiftUI screens, starting with the shared top bar, bottom tabs, and Lucy coach entry point.
