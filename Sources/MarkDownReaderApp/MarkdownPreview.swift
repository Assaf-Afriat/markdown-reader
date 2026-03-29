import AppKit
import SwiftUI

struct MarkdownPreview: NSViewRepresentable {
    let markdown: String
    let fileURL: URL?
    let appearance: ReaderAppearance

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        guard let textView = scrollView.documentView as? NSTextView else {
            return scrollView
        }

        scrollView.drawsBackground = true
        textView.isEditable = false
        textView.isSelectable = true
        textView.isRichText = true
        textView.importsGraphics = true
        textView.usesInspectorBar = false
        textView.textContainerInset = NSSize(width: 28, height: 28)
        textView.linkTextAttributes = [
            .foregroundColor: NSColor.linkColor,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]

        if let textContainer = textView.textContainer {
            textContainer.widthTracksTextView = true
            textContainer.containerSize = NSSize(width: 0, height: CGFloat.greatestFiniteMagnitude)
            textContainer.lineFragmentPadding = 0
        }

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else {
            return
        }

        scrollView.backgroundColor = appearance.previewBackgroundColor
        textView.backgroundColor = appearance.previewBackgroundColor
        textView.insertionPointColor = appearance.previewTextColor
        textView.linkTextAttributes = [
            .foregroundColor: appearance.linkColor,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]

        textView.textStorage?.setAttributedString(
            MarkdownRenderer.render(
                markdown: markdown,
                baseURL: fileURL?.deletingLastPathComponent(),
                appearance: appearance
            )
        )
    }
}
