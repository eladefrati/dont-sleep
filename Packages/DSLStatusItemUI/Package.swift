// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLStatusItemUI",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLStatusItemUI", targets: ["DSLStatusItemUI"]),
    ],
    dependencies: [
        .package(name: "DSLApplicationSupport", path: "../DSLApplicationSupport"),
    ],
    targets: [
        .target(
            name: "DSLStatusItemUI",
            dependencies: [
                "DSLApplicationSupport"
            ]
        ),
    ]
)
