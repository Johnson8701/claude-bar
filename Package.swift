// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClaudeBar",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "ClaudeBar", targets: ["ClaudeBar"])],
    targets: [
        .executableTarget(name: "ClaudeBar", path: "Sources/ClaudeBar"),
        .testTarget(name: "ClaudeBarTests", dependencies: ["ClaudeBar"], path: "Tests/ClaudeBarTests")
    ]
)
