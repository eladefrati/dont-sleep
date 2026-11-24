// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLApplicationEvents",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLApplicationEvents", targets: ["DSLApplicationEvents"]),
    ],
    dependencies: [
        .package(name: "DSLCommon", path: "../DSLCommon"),
    ],
    targets: [
        .target(
            name: "DSLApplicationEvents",
            dependencies: [
                .product(name: "DSLCommon", package: "DSLCommon"),
            ]
        ),
        .testTarget(name: "DSLApplicationEventsTests", dependencies: ["DSLApplicationEvents"]),
    ]
)
