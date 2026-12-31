// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Inforadio",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "Inforadio", path: "Sources/Inforadio")
    ]
)
