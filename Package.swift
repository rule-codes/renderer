// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "renderer",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Renderer", targets: ["Renderer"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/empty", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
    ],
    targets: [
        .target(
            name: "Renderer",
            dependencies: [
                .product(name: "Empty", package: "empty"),
                .product(name: "Pair", package: "pair"),
            ]
        ),
        .testTarget(name: "Renderer Tests", dependencies: [.target(name: "Renderer")]),
        .testTarget(name: "Renderer Empty Tests", dependencies: [.target(name: "Renderer")]),
        .testTarget(name: "Renderer Pair Tests", dependencies: [.target(name: "Renderer")]),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
