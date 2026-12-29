// swift-tools-version:5.10
// The rules of the game on their own, so that they can be tested without an iPhone: `swift test`
import PackageDescription
let package = Package(name: "PramDadCore", products: [.library(name: "PramDadCore", targets: ["PramDadCore"])],
    targets: [.target(name: "PramDadCore", path: "PramDad/Core"), .testTarget(name: "CoreTests", dependencies: ["PramDadCore"], path: "Tests/CoreTests")])
