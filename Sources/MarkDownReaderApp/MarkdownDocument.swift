import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let markDownReaderMarkdown = UTType(importedAs: "net.daringfireball.markdown")
}

struct MarkdownDocument: FileDocument {
    static let readableContentTypes: [UTType] = [
        .markDownReaderMarkdown,
        .plainText,
    ]

    var text: String

    init(text: String = "") {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }

        try self.init(data: data)
    }

    init(data: Data) throws {
        if let text = String(data: data, encoding: .utf8) {
            self.text = text
            return
        }

        if let text = String(data: data, encoding: .unicode) {
            self.text = text
            return
        }

        throw CocoaError(.fileReadInapplicableStringEncoding)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        .init(regularFileWithContents: encodedData())
    }

    func encodedData() -> Data {
        Data(text.utf8)
    }
}
