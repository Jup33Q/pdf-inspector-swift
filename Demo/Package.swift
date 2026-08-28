// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PdfInspectorDemo",
    platforms: [.macOS(.v12)],
    dependencies: [
        .package(name: "PdfInspectorSwift", path: ".."),
    ],
    targets: [
        .executableTarget(
            name: "pdf-inspector-demo",
            dependencies: [.product(name: "PdfInspectorSwift", package: "PdfInspectorSwift")],
            path: "Sources/pdf-inspector-demo"
        ),
    ]
)
