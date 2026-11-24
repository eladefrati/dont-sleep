// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLCommon",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLCommon", targets: ["DSLCommon"]),
    ],
    targets: [
        .target(name: "DSLCommon"),
    ]
)
