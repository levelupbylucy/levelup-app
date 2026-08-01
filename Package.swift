// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LevelUpSwiftMigration",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "LevelUpCore", targets: ["LevelUpCore"])
    ],
    targets: [
        .target(
            name: "LevelUpCore",
            path: "SwiftSources"
        )
    ]
)

