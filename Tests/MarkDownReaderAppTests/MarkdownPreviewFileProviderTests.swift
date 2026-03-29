import Foundation
import XCTest
@testable import MarkDownReaderApp

final class MarkdownPreviewFileProviderTests: XCTestCase {
    func testUsesOriginalFileWhenDiskContentsMatch() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let sourceURL = root.appendingPathComponent("sample.md")
        try Data("# Hello\n".utf8).write(to: sourceURL)

        let provider = MarkdownPreviewFileProvider(fileManager: fileManager, previewRootURL: root.appendingPathComponent("Previews", isDirectory: true))
        let previewURL = provider.preparePreviewFile(markdown: "# Hello\n", sourceURL: sourceURL)

        XCTAssertEqual(previewURL, sourceURL)
    }

    func testCreatesTemporarySnapshotWhenContentDiffers() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let sourceURL = root.appendingPathComponent("sample.md")
        try Data("# Old\n".utf8).write(to: sourceURL)

        let provider = MarkdownPreviewFileProvider(fileManager: fileManager, previewRootURL: root.appendingPathComponent("Previews", isDirectory: true))
        let previewURL = try XCTUnwrap(provider.preparePreviewFile(markdown: "# New\n", sourceURL: sourceURL))

        XCTAssertNotEqual(previewURL, sourceURL)
        XCTAssertEqual(try String(contentsOf: previewURL, encoding: .utf8), "# New\n")
        XCTAssertEqual(previewURL.pathExtension, "md")
    }

    func testCreatesPreviewFileForUnsavedDocument() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let provider = MarkdownPreviewFileProvider(fileManager: fileManager, previewRootURL: root.appendingPathComponent("Previews", isDirectory: true))
        let previewURL = try XCTUnwrap(provider.preparePreviewFile(markdown: "draft", sourceURL: nil))

        XCTAssertEqual(try String(contentsOf: previewURL, encoding: .utf8), "draft")
        XCTAssertEqual(previewURL.lastPathComponent, "Preview.md")
    }

    func testCleanupRemovesTemporarySnapshot() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let provider = MarkdownPreviewFileProvider(fileManager: fileManager, previewRootURL: root.appendingPathComponent("Previews", isDirectory: true))
        let previewURL = try XCTUnwrap(provider.preparePreviewFile(markdown: "draft", sourceURL: nil))

        XCTAssertTrue(fileManager.fileExists(atPath: previewURL.path))

        provider.cleanup()

        XCTAssertFalse(fileManager.fileExists(atPath: previewURL.path))
    }
}
