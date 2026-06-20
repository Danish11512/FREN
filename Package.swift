// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FREN",
    platforms: [.iOS(.v18), .macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/groue/GRDB.swift", from: "7.11.0"),
    ],
    targets: [
        .target(
            name: "FRENCore",
            dependencies: [
                .product(name: "GRDB", package: "GRDB.swift"),
            ],
            path: "Sources/FRENCore"
        ),
        .executableTarget(
            name: "FREN",
            dependencies: ["FRENCore"],
            path: "Sources/FREN"
        ),
        .testTarget(
            name: "FRENTests",
            dependencies: ["FRENCore"],
            path: "Tests",
            swiftSettings: [.enableExperimentalFeature("Testability")]
        ),
    ]
)
