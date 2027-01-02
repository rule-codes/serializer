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
        .library(name: "Serializer Test Support", targets: ["Serializer Test Support"]),
    ],
    traits: [
        .trait(name: "Either", description: "Serialization integration for Either"),
        .trait(name: "Map", description: "Borrowed serialization contramaps"),
        .trait(name: "Pair", description: "Structural serialization products"),
        .trait(name: "Optic", description: "Serialization integration for Optic"),
        .trait(name: "Always", description: "Discarding serialization for Always"),
        .trait(name: "Lazy", description: "Deferred serialization factories"),
        .trait(name: "Tagged", description: "Serialization of tagged values"),
        .trait(name: "Repetition", description: "Bounded and separated serialization"),
        .trait(name: "Byte", description: "Byte integration"),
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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Serializer",
            dependencies: [
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Repetition"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Repetition"])),
                .product(name: "Always", package: "always", condition: .when(traits: ["Always"])),
                .product(name: "Lazy", package: "lazy", condition: .when(traits: ["Lazy"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
                .product(
                    name: "Either",
                    package: "either",
                    condition: .when(traits: ["Either", "Map", "Pair", "Optic", "Lazy", "Repetition"])
                ),
                .product(name: "Map", package: "map", condition: .when(traits: ["Map", "Optic"])),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Pair"])),
                .product(name: "Optic", package: "optic", condition: .when(traits: ["Optic"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byte"])),
                .product(name: "Carrier", package: "carrier", condition: .when(traits: ["Byte"])),
            ],
            path: "Sources/Serializer"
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
                .target(name: "Serializer Test Support"),
                .target(name: "Serializer"),
                .product(name: "Cardinal Test Support", package: "cardinal", condition: .when(traits: ["Repetition"])),
                .product(name: "Always", package: "always", condition: .when(traits: ["Always"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["Either", "Map", "Pair", "Optic", "Lazy", "Repetition"])),
                .product(name: "Lazy", package: "lazy", condition: .when(traits: ["Lazy"])),
                .product(name: "Optic", package: "optic", condition: .when(traits: ["Optic"])),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Pair"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byte"])),
                .product(name: "Carrier", package: "carrier", condition: .when(traits: ["Byte"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Serializer Tests"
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
