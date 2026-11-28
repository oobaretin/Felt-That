// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FeltThatCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "FeltThatCore", targets: ["FeltThatCore"])
    ],
    targets: [
        .target(name: "FeltThatCore"),
        .testTarget(
            name: "FeltThatCoreTests",
            dependencies: ["FeltThatCore"]
        )
    ]
)