// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "WSTagsField",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "WSTagsField",
            targets: ["WSTagsField"])
    ],
    targets: [
        .target(
            name: "WSTagsField",
            path: "Source"),
        .testTarget(
            name: "WSTagsFieldTests",
            dependencies: ["WSTagsField"],
            path: "Tests/WSTagsFieldTests")
    ]
)
