// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "learn-more",
    platforms: [.macOS(.v15)],
    dependencies: [
        // Skerry, still named swift-astro until its rename lands.
        .package(path: "../../swift-astro/swift-astro"),
    ],
    targets: [
        .executableTarget(
            name: "LearnMore",
            dependencies: [
                .product(name: "SwiftAstro", package: "swift-astro"),
            ],
            exclude: ["routes.manifest"],
            resources: [.copy("Public"), .copy("Fragments")],
            plugins: [
                .plugin(name: "SwiftAstroPlugin", package: "swift-astro"),
            ]
        ),
        .testTarget(
            name: "LearnMoreTests",
            dependencies: [
                "LearnMore",
                .product(name: "SwiftAstroTesting", package: "swift-astro"),
            ]
        ),
    ]
)
