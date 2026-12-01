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
        .library(name: "Msgpack Org Messagepack", targets: ["Msgpack Org Messagepack"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main")
    ],
    targets: [
        .target(
            name: "Msgpack Org Messagepack",
            dependencies: [
                .product(name: "Byte", package: "byte")
            ]
        ),
        .testTarget(
            name: "Msgpack Org Messagepack Tests",
            dependencies: [
                .target(name: "Msgpack Org Messagepack")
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
