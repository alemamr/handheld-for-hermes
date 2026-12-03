// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "HandheldKit",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [.library(name: "HandheldKit", targets: ["HandheldKit"])],
    targets: [
        .target(name: "HandheldKit", swiftSettings: [.swiftLanguageMode(.v6)]),
        .testTarget(name: "HandheldKitTests", dependencies: ["HandheldKit"]),
    ]
)
