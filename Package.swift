// swift-tools-version: 6.1
import PackageDescription

// This manifest exposes the SDK at the repository root, so that a client app can
// depend on it directly:
//
//   .package(url: "https://github.com/BeaconX-Pro/NanoBeacon-Swift.git", branch: "main")
//
// The SDK sources live in SDK/Sources/MKNanoBeacon and are shared with the example
// Xcode project, there is only a single copy of the source code.
let package = Package(
    name: "MKNanoBeacon",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MKNanoBeacon", targets: ["MKNanoBeacon"])
    ],
    dependencies: [
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
    ],
    targets: [
        .target(
            name: "MKNanoBeacon",
            dependencies: [
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule")
            ],
            path: "SDK/Sources/MKNanoBeacon",
            swiftSettings: [.define("DEBUG", .when(configuration: .debug))],
            linkerSettings: [.linkedFramework("CoreBluetooth")]
        )
    ]
)
