// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "serializer",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Serializer", targets: ["Serializer"]),

        .library(name: "Serializer Foundation Integration", targets: ["Serializer Foundation Integration"]),
        .library(name: "Serializer Test Support", targets: ["Serializer Test Support"]),
    ],
    traits: [
        .trait(name: "Either", description: "Serialization integration for Either"),
        .trait(name: "Map", description: "Borrowed serialization contramaps", enabledTraits: ["Either"]),
        .trait(name: "Pair", description: "Structural serialization products", enabledTraits: ["Either"]),
        .trait(name: "Optic", description: "Serialization integration for Optic", enabledTraits: ["Map"]),
        .trait(name: "Always", description: "Discarding serialization for Always"),
        .trait(name: "Lazy", description: "Deferred serialization factories", enabledTraits: ["Either"]),
        .trait(name: "Tagged", description: "Serialization of tagged values"),
        .trait(name: "Repetition", description: "Bounded and separated serialization", enabledTraits: ["Either"]),
        .trait(name: "Byte", description: "Absorbed Byte integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/repetition", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/always", branch: "main"),
        .package(url: "https://github.com/rule-codes/lazy", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/map", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
    ],
    targets: [
        .target(name: "Serializer Core"),
        .target(
            name: "Serializer",
            dependencies: [
                .target(name: "Serializer Core"),
                .product(name: "Repetition", package: "repetition"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Always", package: "always"),
                .product(name: "Lazy", package: "lazy"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Either", package: "either"),
                .product(name: "Map", package: "map"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Carrier", package: "carrier"),
            ],
            path: "Sources/Serializer"
        ),

        .target(
            name: "Serializer Foundation Integration",
            dependencies: [
                .target(name: "Serializer")
            ],
            path: "Sources/Serializer Foundation Integration"
        ),
        .target(
            name: "Serializer Test Support",
            dependencies: [
                .target(name: "Serializer")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Serializer Tests",
            dependencies: [
                .target(name: "Serializer"),
                .product(name: "Either", package: "either"),
                .target(name: "Serializer Test Support"),
            ],
            path: "Tests/Serializer Tests"
        ),
        .testTarget(
            name: "Absorbed swift-serializer-byte Serializer Byte Tests",
            dependencies: [.product(name: "Byte", package: "byte"), .product(name: "Carrier", package: "carrier"), .target(name: "Serializer")],
            path: "Tests/Absorbed/swift-serializer-byte/Serializer Byte Tests"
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
