// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "msgpack-org-messagepack",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Msgpack Messagepack", targets: ["Msgpack Messagepack"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main")
    ],
    targets: [
        .target(
            name: "Msgpack Messagepack",
            dependencies: [
                .product(name: "Byte", package: "byte")
            ]
        ),
        .testTarget(
            name: "Msgpack Messagepack Tests",
            dependencies: [
                .target(name: "Msgpack Messagepack")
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
