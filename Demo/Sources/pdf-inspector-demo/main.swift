import Foundation
import PdfInspectorSwift

// macOS CLI smoke test for the UniFFI/XCFramework path.
// Usage: pdf-inspector-demo <file.pdf>
// Prints the extracted markdown to stdout (aligned with `pdf2md --raw`).

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write("usage: pdf-inspector-demo <file.pdf>\n".data(using: .utf8)!)
    exit(2)
}

let path = CommandLine.arguments[1]
let data: Data
do {
    data = try Data(contentsOf: URL(fileURLWithPath: path))
} catch {
    FileHandle.standardError.write("error: cannot read \(path): \(error)\n".data(using: .utf8)!)
    exit(2)
}

do {
    let result = try PdfInspector.process(data: data)
    FileHandle.standardError.write(
        "type=\(result.pdfType) pages=\(result.pageCount) confidence=\(result.confidence) ms=\(result.processingTimeMs)\n"
            .data(using: .utf8)!)
    guard let markdown = result.markdown else {
        FileHandle.standardError.write("error: no markdown (scanned/image PDF?)\n".data(using: .utf8)!)
        exit(1)
    }
    print(markdown, terminator: "")
} catch let e as PdfInspectorError {
    FileHandle.standardError.write("PdfInspectorError: \(e)\n".data(using: .utf8)!)
    exit(1)
}
