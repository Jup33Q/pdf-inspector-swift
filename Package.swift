// swift-tools-version:5.9
import PackageDescription

// useLocalFramework toggle:
//   true  → local dev, uses the XCFramework built by ./build-xcframework.sh
//           at Frameworks/PdfInspectorFFI.xcframework.
//   false → release mode; CI rewrites this flag plus the url/checksum lines
//           below when publishing a tag (Ferrostar-style flow).
let useLocalFramework = false

let ffiTarget: Target = useLocalFramework
    ? .binaryTarget(
        name: "PdfInspectorFFI",
        path: "Frameworks/PdfInspectorFFI.xcframework"
    )
    : .binaryTarget(
        name: "PdfInspectorFFI",
        url: "https://github.com/jup33q/pdf-inspector-swift/releases/download/0.1.0/PdfInspectorFFI.xcframework.zip",
        checksum: "f833bd953d10c229f975a9fb0daabebf544e9cc5903543dce6cef9aa73c7e39d"
    )

let package = Package(
    name: "PdfInspectorSwift",
    platforms: [
        .macOS(.v12),
        .iOS(.v15),
    ],
    products: [
        .library(name: "PdfInspectorSwift", targets: ["PdfInspectorSwift"]),
    ],
    targets: [
        ffiTarget,
        .target(
            name: "PdfInspectorSwift",
            dependencies: ["PdfInspectorFFI"],
            path: "Sources/PdfInspectorSwift"
        ),
    ]
)
