// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLDeviceInfo",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLDeviceInfo", targets: ["DSLDeviceInfo"]),
    ],
    dependencies: [
        .package(name: "DSLCommon", path: "../DSLCommon"),
    ],
    targets: [
        .target(
            name: "DSLDeviceInfo",
            dependencies: [
                .product(name: "DSLCommon", package: "DSLCommon"),
            ]
        ),
    ]
)
