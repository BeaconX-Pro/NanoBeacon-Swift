// swift-tools-version: 6.1
import PackageDescription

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
            swiftSettings: [.define("DEBUG", .when(configuration: .debug))],
            linkerSettings: [.linkedFramework("CoreBluetooth")]
        )
    ]
)
