// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLApplicationSupport",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLApplicationSupport", targets: ["DSLApplicationSupport"]),
    ],
    dependencies: [
        .package(name: "DSLCommon", path: "../DSLCommon"),
    ],
    targets: [
        .target(
            name: "DSLApplicationSupport",
            dependencies: [
                .product(name: "DSLCommon", package: "DSLCommon"),
            ]
        ),
        .testTarget(
            name: "DSLApplicationSupportTests",
            dependencies: ["DSLApplicationSupport"],
            resources: [
                .copy("Resources/TestBundle.bundle"),
                .copy("Resources/TestBundleWithoutCommit.bundle"),
            ]
        ),
    ]
)
