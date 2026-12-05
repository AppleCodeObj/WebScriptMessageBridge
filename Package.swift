// swift-tools-version: 5.9
import PackageDescription
let package = Package(
    name: "WebScriptMessageBridge",
    platforms: [.iOS(.v16)],
    products: [.library(name: "WebScriptMessageBridge", type: .static, targets: ["WebScriptMessageBridge"])],
    dependencies: [
        .package(url: "https://github.com/AppleCodeObj/LocationPermissionFlow.git", from: "1.0.1"),
        .package(url: "https://github.com/AppleCodeObj/ProtocolTokenGenerator.git", from: "1.0.1"),
        .package(url: "https://github.com/AppleCodeObj/DeviceProfileEncoder.git", from: "1.0.1")
    ],
    targets: [.target(name: "WebScriptMessageBridge", dependencies: [
        .product(name: "LocationPermissionFlow", package: "LocationPermissionFlow"),
        .product(name: "ProtocolTokenGenerator", package: "ProtocolTokenGenerator"),
        .product(name: "DeviceProfileEncoder", package: "DeviceProfileEncoder")
    ])]
)
