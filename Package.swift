// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FoilPackKit",
    platforms: [.iOS(.v17)],
    products: [.library(name: "FoilPackKit", targets: ["FoilPackKit"])],
    targets: [
        .target(name: "FoilPackKit", resources: [.process("Resources")]),
        .testTarget(name: "FoilPackKitTests", dependencies: ["FoilPackKit"])
    ]
)
