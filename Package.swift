// swift-tools-version: 6.2
import PackageDescription

let mainActorByDefault: [SwiftSetting] = [.defaultIsolation(MainActor.self)]

let package = Package(
    name: "CrosshairCursor",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "CrosshairCursor", swiftSettings: mainActorByDefault),
        .testTarget(
            name: "CrosshairCursorTests",
            dependencies: ["CrosshairCursor"],
            swiftSettings: mainActorByDefault
        ),
    ]
)
