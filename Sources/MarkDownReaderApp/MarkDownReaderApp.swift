import SwiftUI

@main
struct MarkDownReaderApp: App {
    var body: some Scene {
        DocumentGroup(viewing: MarkdownDocument.self) { file in
            DocumentView(
                document: file.$document,
                fileURL: file.fileURL
            )
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
