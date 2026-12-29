// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PSNProfileKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "PSNProfileKit", targets: ["PSNProfileKit"])
    ],
    targets: [
        .target(name: "PSNProfileKit"),
        .testTarget(
            name: "PSNProfileKitTests",
            dependencies: ["PSNProfileKit"],
            resources: [.copy("Fixtures")]
        )
    ]
)
