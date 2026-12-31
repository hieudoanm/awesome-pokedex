// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Pokebar",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "Pokebar", targets: ["Pokebar"]),
        .library(name: "PokebarCore", targets: ["PokebarCore"]),
    ],
    targets: [
        .target(
            name: "PokebarCore",
            path: "Sources/PokebarCore"
        ),
        .executableTarget(
            name: "Pokebar",
            dependencies: ["PokebarCore"],
            path: "Sources/Pokebar"
        ),
        .testTarget(
            name: "PokebarCoreTests",
            dependencies: ["PokebarCore"],
            path: "Tests/PokebarCoreTests"
        ),
    ]
)
