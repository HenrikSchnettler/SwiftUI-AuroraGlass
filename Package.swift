// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "AuroraGlass",
    platforms: [
        .iOS("26.0"),
    ],
    products: [
        .library(name: "AuroraGlass", targets: ["AuroraGlass"]),
    ],
    targets: [
        .target(
            name: "AuroraGlass",
            path: "Sources/AuroraGlass"
        ),
    ],
    swiftLanguageModes: [.v6]
)
