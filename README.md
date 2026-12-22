```text
█▀█▄   █▄ ▄██ ▀██▀                         ██            ▄▀█▄       █   ▄██  █
█ ▄█ ███ ▄██▄  ██  ███▄ █▀█ ▄███ ▄██▄ ▄██▄ ███ ▄██▄  ███ █▄  ▄▄ ▄█ ██  ▄██▄ ███▀
█▀▀ ██ █  ██   ██  █ ██ ▀█▄ ██ █ ████ █    ██  ██ █  █    ▀█▄ ███▀  █   ██   █
█   ▀█▄█  ██  ▄██▄ █ ██ █▄█ ██▄█ ▀█▄▀ ▀▄█▀ ▀██▀▀█▄█  █   ▀▄█▀ █▀█  ██▄  █▀   ███
                            ██
```

SwiftPM bindings for [firecrawl/pdf-inspector](https://github.com/firecrawl/pdf-inspector)
(crates.io release, pinned `~1.17`) — PDF classification (text-based / scanned /
image-based / mixed) and Markdown extraction, packaged as a UniFFI-generated
Swift source target + an XCFramework binary target.

Design: the bindings only expose the **mem-only** API — input is always
`Data` (passed straight through to Rust as `&[u8]`), file IO stays in the
host app.

## Requirements

- macOS 12+ / iOS 15+
- Swift 5.9+

## Installation

### From a release (binary target)

Add the package in Xcode or `Package.swift`:

```swift
.package(url: "https://github.com/jup33q/pdf-inspector-swift.git", from: "0.1.0")
```

Release mode downloads a prebuilt `PdfInspectorFFI.xcframework.zip` from
GitHub Releases (the `useLocalFramework` flag and the url/checksum lines in
`Package.swift` are rewritten by CI when a tag is published).

### Local development (path dependency)

```swift
.package(name: "PdfInspectorSwift", path: "/path/to/pdf-inspector-swift")
```

With `useLocalFramework = true` in `Package.swift`, the binary target points
at `Frameworks/PdfInspectorFFI.xcframework`, produced by
`./build-xcframework.sh` (arm64 iOS device + arm64/x86_64 iOS simulator lipo
+ arm64 macOS). The script expects the companion Rust crate `ffi-core` as a
sibling directory (`../ffi-core`) — it lives in the development monorepo
and is not part of this repository.

## Usage

```swift
import PdfInspectorSwift

let data = try Data(contentsOf: url)
do {
    let result = try PdfInspector.process(data: data)
    print(result.pdfType)          // .textBased / .scanned / .imageBased / .mixed
    print(result.confidence)
    print(result.pagesNeedingOcr)  // process-level page lists are 1-indexed
    print(result.markdown ?? "")
} catch let e as PdfInspectorError {
    // PascalCase cases, one per PdfErrorCode:
    // .Io / .Parse / .Encrypted / .InvalidStructure / .NotAPdf / .InternalPanic
    print(e)
}
```

Entry points (all synchronous, CPU-bound — call them off the main thread):

| Function | Purpose |
|---|---|
| `PdfInspector.process(data:)` | full pipeline: classify + whole-document markdown |
| `PdfInspector.detect(data:)` | classification + layout, no markdown |
| `PdfInspector.classify(data:)` | lightest routing entry (0-indexed OCR page list) |
| `PdfInspector.extractPagesMarkdown(data:pages:)` | per-page markdown for hybrid pipelines (0-indexed input) |

> ⚠️ **Page indexing pitfall** (upstream quirk, kept as-is):
> `classify` / per-page results are **0-indexed**; process-level page lists
> (`pagesNeedingOcr`, `pagesWithTables`, `pagesWithColumns`) are **1-indexed**.

All Rust entries are `catch_unwind`-guarded — a panic in the PDF parser
surfaces as `PdfInspectorError.InternalPanic`, never unwinds across FFI.

## Demo

`Demo/` is a small macOS CLI smoke test (path dependency on this package):

```sh
cd Demo
swift run pdf-inspector-demo /path/to/file.pdf   # prints markdown, aligned with `pdf2md --raw`
```

## Acknowledgments

- [firecrawl/pdf-inspector](https://github.com/firecrawl/pdf-inspector) — the
  underlying PDF classification / extraction engine (Rust, MIT), by
  [Firecrawl](https://github.com/firecrawl). This repository is an unofficial,
  self-built binding; all credit for the core library goes to the upstream
  authors.
- [mozilla/uniffi-rs](https://github.com/mozilla/uniffi-rs) — the Rust → Swift
  binding generator used here (proc-macro mode).
