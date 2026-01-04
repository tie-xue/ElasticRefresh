// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ElasticRefresh",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "ElasticRefresh",
            targets: ["ElasticRefresh"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "ElasticRefresh",
            dependencies: []
        ),
        .testTarget(
            name: "ElasticRefreshTests",
            dependencies: ["ElasticRefresh"]
        ),
    ]
)
