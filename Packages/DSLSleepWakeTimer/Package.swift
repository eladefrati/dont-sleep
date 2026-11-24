// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "DSLSleepWakeTimer",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "DSLSleepWakeTimer", targets: ["DSLSleepWakeTimer"]),
    ],
    dependencies: [
        .package(name: "DSLApplicationSupport", path: "../DSLApplicationSupport")
    ],
    targets: [
        .target(name: "DSLSleepWakeTimer", dependencies: ["DSLApplicationSupport"]),
        .testTarget(name: "DSLSleepWakeTimerTests", dependencies: ["DSLSleepWakeTimer"]),
    ]
)
