// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FREN",
    platforms: [.iOS(.v18)],
    dependencies: [
        .package(url: "https://github.com/groue/GRDB.swift", from: "7.11.0"),
    ],
    targets: [
        .executableTarget(
            name: "FREN",
            dependencies: [
                .product(name: "GRDB", package: "GRDB.swift"),
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "FRENTests",
            dependencies: [
                "FREN",
            ],
            path: "Tests"
        ),
    ]
)
