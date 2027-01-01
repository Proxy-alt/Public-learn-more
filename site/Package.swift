// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "learn-more",
    platforms: [.macOS(.v15)],
    dependencies: [
        // Patch releases only: a 0.2 may change the API.
        .package(url: "https://github.com/Skerry-swift/skerry.git", .upToNextMinor(from: "0.1.0")),
    ],
    targets: [
        .executableTarget(
            name: "LearnMore",
            dependencies: [
                .product(name: "Skerry", package: "skerry"),
            ],
            exclude: ["routes.manifest"],
            resources: [.copy("Public"), .copy("Fragments")],
            plugins: [
                .plugin(name: "SkerryPlugin", package: "skerry"),
            ]
        ),
        .testTarget(
            name: "LearnMoreTests",
            dependencies: [
                "LearnMore",
                .product(name: "SkerryTesting", package: "skerry"),
            ]
        ),
    ]
)
