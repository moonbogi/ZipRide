// swift-tools-version: 5.9
// NOTE: This Package.swift is for reference only.
// The actual Xcode project uses the .xcodeproj target.
// Add the RIBs dependency via Xcode → File → Add Package Dependencies.
//
// RIBs SPM URL: https://github.com/uber/RIBs-iOS
// Recommended tag: 0.14.1
//
// Once added, replace the local RIBsCore.swift base classes with:
//   import RIBs
// and remove Sources/RIBs/Core/RIBsCore.swift.

import PackageDescription

let package = Package(
    name: "ZipRide",
    platforms: [.iOS(.v16)],
    dependencies: [
        .package(
            url: "https://github.com/uber/RIBs-iOS.git",
            from: "0.14.1"
        )
    ],
    targets: [
        .target(
            name: "ZipRide",
            dependencies: [
                .product(name: "RIBs", package: "RIBs")
            ],
            path: "Sources"
        )
    ]
)
