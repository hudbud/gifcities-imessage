// swift-tools-version:5.9
// Command-line harness that exercises GifCitiesService against the live
// gifcities.org site. Runs on macOS with just Command Line Tools:
//
//     cd Tools/livecheck && swift run
//
// The shared model/service files are symlinked into Sources/livecheck so this
// always tests the exact code the app ships.
import PackageDescription

let package = Package(
    name: "livecheck",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup", from: "2.6.0"),
    ],
    targets: [
        .executableTarget(
            name: "livecheck",
            dependencies: ["SwiftSoup"]
        ),
    ]
)
