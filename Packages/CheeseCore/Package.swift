// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CheeseCore",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [.library(name: "CheeseCore", targets: ["CheeseCore"])],
    targets: [
        .target(name: "CheeseCore"),
        .testTarget(name: "CheeseCoreTests", dependencies: ["CheeseCore"])
    ]
)
