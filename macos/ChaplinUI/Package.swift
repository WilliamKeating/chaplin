// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ChaplinUI",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ChaplinUI", targets: ["ChaplinUI"])
    ],
    targets: [
        .executableTarget(
            name: "ChaplinUI",
            path: "Sources/ChaplinUI",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
