// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-1123",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 1123",
            targets: ["IETF RFC 1123"]
        ),
        .library(
            name: "IETF RFC 1123 Foundation Integration",
            targets: ["IETF RFC 1123 Foundation Integration"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Wire coders for RFC 1123 types")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main",
            traits: [
                .trait(name: "Parser", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: [.trait(name: "Serializer", condition: .when(traits: ["Coder"]))]
        ),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Append", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 1123",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
            ]
        ),
        .target(
            name: "IETF RFC 1123 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 1123")
            ]
        ),
        .testTarget(
            name: "IETF RFC 1123 Foundation Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 1123"),
                .target(name: "IETF RFC 1123 Foundation Integration"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 1123 Tests",
            dependencies: [
                .target(name: "IETF RFC 1123"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "Byte", package: "byte"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
            ]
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
