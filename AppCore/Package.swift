// swift-tools-version: 6.2
import PackageDescription

// The decisions of the app, without screens or devices, so that the tests run on any machine.
let package = Package(
  name: "AppCore",
  platforms: [.iOS("26.0"), .macOS("15.0")],
  products: [.library(name: "AppCore", targets: ["AppCore"])],
  targets: [
    .target(name: "AppCore"),
    .testTarget(name: "AppCoreTests", dependencies: ["AppCore"]),
  ]
)
