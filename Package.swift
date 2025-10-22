// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Meshtastic",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        // Main library product containing all modules
        .library(
            name: "MeshtasticKit",
            targets: ["MeshtasticCore", "MeshtasticBLE", "MeshtasticPersistence", "MeshtasticUI"]
        ),
        // Individual module products for granular imports
        .library(name: "MeshtasticCore", targets: ["MeshtasticCore"]),
        .library(name: "MeshtasticBLE", targets: ["MeshtasticBLE"]),
        .library(name: "MeshtasticPersistence", targets: ["MeshtasticPersistence"]),
        .library(name: "MeshtasticUI", targets: ["MeshtasticUI"]),
    ],
    dependencies: [
        // External dependencies
        .package(url: "https://github.com/stephencelis/SQLite.swift", from: "0.15.0"),
        .package(url: "https://github.com/emqx/CocoaMQTT", from: "2.0.0"),
        .package(url: "https://github.com/apple/swift-protobuf.git", from: "1.19.0"),
        // Local protobufs package
        .package(path: "./MeshtasticProtobufs"),
    ],
    targets: [
        // MARK: - Core Module
        // Core business logic, models, helpers, extensions
        .target(
            name: "MeshtasticCore",
            dependencies: [
                "MeshtasticProtobufs",
                .product(name: "SQLite", package: "SQLite.swift"),
                .product(name: "CocoaMQTT", package: "CocoaMQTT"),
            ],
            path: "Sources/MeshtasticCore",
            resources: [
                .process("Resources")
            ],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),

        // MARK: - BLE Module
        // Bluetooth Low Energy management
        .target(
            name: "MeshtasticBLE",
            dependencies: [
                "MeshtasticCore",
                "MeshtasticProtobufs",
            ],
            path: "Sources/MeshtasticBLE",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),

        // MARK: - Persistence Module
        // Core Data and database management
        .target(
            name: "MeshtasticPersistence",
            dependencies: [
                "MeshtasticCore",
                "MeshtasticProtobufs",
                .product(name: "SQLite", package: "SQLite.swift"),
            ],
            path: "Sources/MeshtasticPersistence",
            resources: [
                .process("Resources")
            ],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),

        // MARK: - UI Module
        // SwiftUI views and UI components
        .target(
            name: "MeshtasticUI",
            dependencies: [
                "MeshtasticCore",
                "MeshtasticBLE",
                "MeshtasticPersistence",
                "MeshtasticProtobufs",
                .product(name: "CocoaMQTT", package: "CocoaMQTT"),
            ],
            path: "Sources/MeshtasticUI",
            resources: [
                .process("Resources")
            ],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        ),

        // MARK: - Tests
        .testTarget(
            name: "MeshtasticTests",
            dependencies: [
                "MeshtasticCore",
                "MeshtasticBLE",
                "MeshtasticPersistence",
                "MeshtasticUI",
            ],
            path: "Tests/MeshtasticTests"
        ),
    ]
)
