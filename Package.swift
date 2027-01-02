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
        .library(name: "Renderer", targets: ["Renderer"]),
        .library(name: "Renderer Test Support", targets: ["Renderer Test Support"]),
        .library(name: "Renderer Document", targets: ["Renderer Document"]),
        .library(name: "Renderer Document Test Support", targets: ["Renderer Document Test Support"]),
    ],
    traits: [
        .trait(name: "Byte", description: "Renderer Document: a rendered document, over Byte")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/empty", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Renderer",
            dependencies: [
                .product(name: "Empty", package: "empty"),
                .product(name: "Pair", package: "pair"),
            ]
        ),
        .target(
            name: "Renderer Test Support",
            dependencies: [.target(name: "Renderer")],
            path: "Tests/Renderer Test Support"
        ),
        .testTarget(
            name: "Renderer Tests",
            dependencies: [.target(name: "Renderer"), .target(name: "Renderer Test Support")]
        ),
        .target(
            name: "Renderer Document",
            dependencies: [
                .target(name: "Renderer"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byte"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Byte"])),
            ],
            path: "Sources/Renderer Document"
        ),
        .target(
            name: "Renderer Document Test Support",
            dependencies: [.target(name: "Renderer Document")],
            path: "Tests/Renderer Document Test Support"
        ),
        .testTarget(
            name: "Renderer Document Tests",
            dependencies: [
                .target(name: "Renderer Document"),
                .target(name: "Renderer Document Test Support"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byte"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Byte"])),
            ],
            path: "Tests/Renderer Document Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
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
