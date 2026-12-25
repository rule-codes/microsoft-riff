// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "microsoft-riff",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Microsoft RIFF", targets: ["Microsoft RIFF"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/microsoft-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
    ],
    targets: [
        .target(
            name: "Microsoft RIFF",
            dependencies: [
                .product(name: "Microsoft", package: "microsoft-publications"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "Microsoft RIFF Tests",
            dependencies: [
                .target(name: "Microsoft RIFF"),
                .product(name: "Byte", package: "byte"),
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
