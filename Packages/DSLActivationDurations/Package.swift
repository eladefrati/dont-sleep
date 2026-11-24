// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLActivationDurations",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLActivationDurations", targets: ["DSLActivationDurations"]),
    ],
    dependencies: [
        .package(name: "DSLCommon", path: "../DSLCommon"),
    ],
    targets: [
        .target(
            name: "DSLActivationDurations",
            dependencies: [
                .product(name: "DSLCommon", package: "DSLCommon"),
            ]
        ),
        .testTarget(name: "DSLActivationDurationsTests", dependencies: ["DSLActivationDurations"]),
    ],
    cxxLanguageStandard: .cxx2b
)
