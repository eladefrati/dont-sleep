// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLUserNotifications",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLUserNotifications", targets: ["DSLUserNotifications"]),
    ],
    dependencies: [
        .package(name: "DSLCommon", path: "../DSLCommon"),
    ],
    targets: [
        .target(
            name: "DSLUserNotifications",
            dependencies: [
                .product(name: "DSLCommon", package: "DSLCommon"),
            ]
        ),
    ]
)
