import Foundation

// ---------------------------------------------------------------------------
// Ergonomic facade over the UniFFI-generated free functions
// (`processPdf`, `detectPdf`, `classifyPdf`, `extractPagesMarkdown`).
// Rust-side docs apply here unchanged; page indexing follows upstream:
//   - `classify` and per-page results are **0-indexed**
//   - process-level page lists (`pagesNeedingOcr`, `pagesWithTables`,
//     `pagesWithColumns`, `ocrReasonsByPage`) are **1-indexed**
// ---------------------------------------------------------------------------

/// Swift names for the generated UniFFI records/enums.
public typealias PdfProcessResult = FfiProcessResult
public typealias PdfClassification = FfiClassification
public typealias PdfPagesResult = FfiPagesResult
public typealias PdfPageMarkdown = FfiPageMarkdown
public typealias PdfPageOcrReasons = FfiPageOcrReasons
public typealias PdfType = FfiPdfType
public typealias PdfErrorCode = FfiErrorCode

/// Namespaced entry points. All functions take the whole PDF as an in-memory
/// `Data` buffer; file IO is the caller's job. Errors are thrown as
/// `PdfInspectorError` (`Swift.Error`), one case per `PdfErrorCode`.
public enum PdfInspector {
    /// Full pipeline: classify + extract markdown for the whole document.
    /// Process-level page lists in the result are **1-indexed**.
    public static func process(data: Data) throws -> PdfProcessResult {
        try processPdf(data: data)
    }

    /// Detection-only pipeline (classification + layout, no markdown).
    public static func detect(data: Data) throws -> PdfProcessResult {
        try detectPdf(data: data)
    }

    /// Lightest routing entry: PDF type + pages needing OCR (**0-indexed**).
    public static func classify(data: Data) throws -> PdfClassification {
        try classifyPdf(data: data)
    }

    /// Per-page markdown for hybrid pipelines. `pages` is a list of
    /// **0-indexed** page numbers; `nil` extracts every page in document order.
    public static func extractPagesMarkdown(
        data: Data,
        pages: [UInt32]? = nil
    ) throws -> PdfPagesResult {
        try PdfInspectorSwift.extractPagesMarkdown(data: data, pages: pages)
    }
}
