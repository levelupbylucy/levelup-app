# LevelUp Swift Migration

This folder is the native iOS migration starting point for replacing the current Flutter LevelUp app with a SwiftUI app.

Current Flutter source:

`/Users/lucienadvornik/Development/levelup`

Replacement rule for App Store Connect:

- Keep the same main bundle identifier: `com.lucienadvornik.levelup`
- Keep the same display name: `level up.`
- Keep the same Apple team: `M4942ZW3UU`
- Keep the same App Group: `group.com.lucienadvornik.levelup`
- Keep the widget bundle identifier: `com.lucienadvornik.levelup.widget`
- Keep Firebase configuration through `GoogleService-Info.plist`
- Ship the Swift app with a higher build number than the last Flutter build

Important:

This is not meant to delete the Flutter project. The migration should happen in staged parity slices until the Swift version can fully replace the Flutter build.

Current status:

- Non-design native foundation is in place.
- Swift sources typecheck with `swiftc`.
- A native Xcode project exists at `LevelUpNative.xcodeproj`.
- The `LevelUp` app target builds for iOS Simulator with code signing disabled.
- The `LevelUp` app target builds for iPhoneOS Release with code signing disabled.
- The `LevelUpWidgetExtension` target is attached and embedded in the app target.
- Screen design parity is intentionally waiting for Figma.

Open locally:

`open LevelUpNative.xcodeproj`

Validated command:

`xcodebuild -quiet -project LevelUpNative.xcodeproj -scheme LevelUp -configuration Debug -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO build`

`xcodebuild -quiet -project LevelUpNative.xcodeproj -scheme LevelUp -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO build`
