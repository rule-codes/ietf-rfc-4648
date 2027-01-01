// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ietf-rfc-4648",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 4648", targets: ["IETF RFC 4648"]),
        .library(
            name: "IETF RFC 4648 Foundation Integration",
            targets: ["IETF RFC 4648 Foundation Integration"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Base64 bytes as coder's Textual, which states their text for every format")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Base"]
        ),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 4648",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Binary", package: "binary"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ],
            swiftSettings: [
                .enableExperimentalFeature("Lifetimes")
            ]
        ),
        .target(
            name: "IETF RFC 4648 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 4648"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 4648 Tests",
            dependencies: [
                .target(name: "IETF RFC 4648"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Random", package: "random"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 4648 Foundation Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 4648"),
                .target(name: "IETF RFC 4648 Foundation Integration"),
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
