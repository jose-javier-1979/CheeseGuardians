// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CGGenerator",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "cg-generator", targets: ["CGGenerator"])],
    dependencies: [.package(name: "CheeseCore", path: "../../Packages/CheeseCore")],
    targets: [
        .target(name: "CGSpecCore", dependencies: [.product(name: "CheeseCore", package: "CheeseCore")]),
        .executableTarget(name: "CGGenerator", dependencies: ["CGSpecCore"]),
        .testTarget(name: "CGGeneratorTests", dependencies: ["CGSpecCore"])
    ]
)
