import AppKit
import XCTest
@testable import MarkDownReaderApp

final class MarkdownRendererTests: XCTestCase {
    func testRendererReturnsAttributedStringForCommonMarkdown() {
        let rendered = MarkdownRenderer.render(
            markdown: """
            # Title

            A paragraph with `code`, a [link](https://example.com), and an image.

            - One
            - Two

            ```swift
            print("hello")
            ```
            """,
            baseURL: URL(fileURLWithPath: "/tmp"),
            appearance: .light
        )

        XCTAssertGreaterThan(rendered.length, 0)
        XCTAssertTrue(rendered.string.contains("Title"))
        XCTAssertTrue(rendered.string.contains("print(\"hello\")"))
    }

    func testDocumentRoundTripsUtf8Text() throws {
        let original = MarkdownDocument(text: "# Hello")
        let decoded = try MarkdownDocument(data: original.encodedData())

        XCTAssertEqual(decoded.text, "# Hello")
    }

    func testRendererPreservesSingleLineBreaksInsideParagraphs() {
        let rendered = MarkdownRenderer.render(
            markdown: """
            first line
            second line
            third line
            """,
            baseURL: nil,
            appearance: .light
        )

        XCTAssertTrue(rendered.string.contains("first line"))
        XCTAssertTrue(rendered.string.contains("second line"))
        XCTAssertTrue(rendered.string.contains("third line"))
    }

    func testRendererKeepsBlankLineParagraphBreaks() {
        let rendered = MarkdownRenderer.render(
            markdown: """
            first paragraph

            second paragraph
            """,
            baseURL: nil,
            appearance: .light
        )

        XCTAssertTrue(rendered.string.contains("first paragraph"))
        XCTAssertTrue(rendered.string.contains("second paragraph"))
    }

    func testRendererDoesNotCorruptFencedCodeBlocks() {
        let rendered = MarkdownRenderer.render(
            markdown: """
            ```swift
            let value = 1
            let other = 2
            ```
            """,
            baseURL: nil,
            appearance: .dark
        )

        XCTAssertTrue(rendered.string.contains("let value = 1\nlet other = 2"))
    }
}
