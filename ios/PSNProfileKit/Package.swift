// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PSNProfileKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "PSNProfileKit", targets: ["PSNProfileKit"])
    ],
    dependencies: [
        // Swift port of jsoup, which the Android app uses.
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.15.1")
    ],
    targets: [
        .target(name: "PSNProfileKit", dependencies: ["SwiftSoup"]),
        .testTarget(
            name: "PSNProfileKitTests",
            dependencies: ["PSNProfileKit"],
            resources: [.copy("Fixtures")]
        )
    ]
)
