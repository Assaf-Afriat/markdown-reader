import AppKit
import Foundation
import SwiftUI

enum ReaderAppearance: String, CaseIterable {
    case light
    case dark

    @MainActor
    static var systemDefault: ReaderAppearance {
        let match = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua])
        return match == .darkAqua ? .dark : .light
    }

    var colorScheme: ColorScheme {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }

    var nextAppearanceSymbol: String {
        switch self {
        case .light:
            return "moon.fill"
        case .dark:
            return "sun.max.fill"
        }
    }

    var nextAppearanceLabel: String {
        switch self {
        case .light:
            return "Switch to Dark Mode"
        case .dark:
            return "Switch to Light Mode"
        }
    }

    var windowAppearanceName: NSAppearance.Name {
        switch self {
        case .light:
            return .aqua
        case .dark:
            return .darkAqua
        }
    }

    var previewBackgroundColor: NSColor {
        switch self {
        case .light:
            return NSColor(calibratedWhite: 0.99, alpha: 1.0)
        case .dark:
            return NSColor(calibratedWhite: 0.10, alpha: 1.0)
        }
    }

    var previewTextColor: NSColor {
        switch self {
        case .light:
            return NSColor(calibratedRed: 0.12, green: 0.12, blue: 0.14, alpha: 1.0)
        case .dark:
            return NSColor(calibratedWhite: 0.92, alpha: 1.0)
        }
    }

    var linkColor: NSColor {
        switch self {
        case .light:
            return NSColor(calibratedRed: 0.04, green: 0.40, blue: 0.84, alpha: 1.0)
        case .dark:
            return NSColor(calibratedRed: 0.44, green: 0.71, blue: 1.0, alpha: 1.0)
        }
    }
}

enum MarkdownRenderer {
    static func render(markdown: String, baseURL: URL?, appearance: ReaderAppearance) -> NSAttributedString {
        let source = stripFrontMatter(from: markdown)
        let document = ExtendedMarkdownParser.standard.parse(source)

        if let rendered = configuredGenerator(baseURL: baseURL, appearance: appearance).generate(doc: document) {
            return rendered
        }

        let fallback = NSMutableAttributedString(string: source)
        applyFallbackStyling(to: fallback, appearance: appearance)
        return fallback
    }

    private static func configuredGenerator(baseURL: URL?, appearance: ReaderAppearance) -> AttributedStringGenerator {
        let palette = Palette(appearance: appearance)
        return AttributedStringGenerator(
            version: generatorVersion,
            options: [.tightLists],
            fontSize: 16,
            fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', sans-serif",
            fontColor: palette.text,
            codeFontSize: 14,
            codeFontFamily: "'SF Mono', SFMono-Regular, ui-monospace, Menlo, Consolas, monospace",
            codeFontColor: palette.text,
            codeBlockFontSize: 14,
            codeBlockFontColor: palette.text,
            codeBlockBackground: palette.codeBackground,
            borderColor: palette.border,
            blockquoteColor: palette.quote,
            h1Color: palette.heading,
            h2Color: palette.heading,
            h3Color: palette.heading,
            h4Color: palette.heading,
            maxImageWidth: "100%",
            customStyle: """
            body {
              line-height: 1.62;
              margin: 0;
              padding: 0;
              background: \(palette.background);
            }
            a {
              color: \(palette.link);
              text-decoration: none;
            }
            p, li, td, th, dd, dt, blockquote {
              line-height: 1.62;
            }
            table.mtable {
              margin: 0.9em 0 1.2em 0;
              width: 100%;
              border-collapse: collapse;
            }
            table.mtable th,
            table.mtable td {
              padding: 0.5em 0.65em;
              vertical-align: top;
            }
            table.mtable th {
              background: \(palette.tableHeaderBackground);
            }
            pre {
              border-radius: 10px;
            }
            img {
              border-radius: 10px;
            }
            """,
            imageBaseUrl: baseURL
        )
    }

    private static var generatorVersion: AttributedStringGenerator.Version {
        if #available(macOS 26, *) {
            return .OS26
        } else {
            return .preOS26
        }
    }

    private static func stripFrontMatter(from markdown: String) -> String {
        let normalized = markdown.replacingOccurrences(of: "\r\n", with: "\n")
        guard normalized.hasPrefix("---\n") else {
            return normalized
        }
        let lines = normalized.components(separatedBy: "\n")
        guard lines.count >= 3 else {
            return normalized
        }

        var closingIndex: Int?
        for index in 1..<lines.count {
            if lines[index] == "---" {
                closingIndex = index
                break
            }
        }

        guard let closingIndex, closingIndex > 1 else {
            return normalized
        }

        let frontMatterLines = Array(lines[1..<closingIndex])
        guard looksLikeFrontMatter(frontMatterLines) else {
            return normalized
        }

        let remainingLines = lines.suffix(from: closingIndex + 1)
        return remainingLines.joined(separator: "\n")
    }

    private static func looksLikeFrontMatter(_ lines: [String]) -> Bool {
        var hasMetadataField = false

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                continue
            }

            if trimmed == "---" {
                return false
            }

            if trimmed.hasPrefix("- ") {
                continue
            }

            if trimmed.contains(":") {
                hasMetadataField = true
                continue
            }

            return false
        }

        return hasMetadataField
    }

    private static func applyFallbackStyling(to attributedString: NSMutableAttributedString, appearance: ReaderAppearance) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 5
        paragraphStyle.paragraphSpacing = 10

        attributedString.addAttributes([
            .font: NSFont.systemFont(ofSize: 16),
            .foregroundColor: appearance.previewTextColor,
            .paragraphStyle: paragraphStyle,
        ], range: NSRange(location: 0, length: attributedString.length))
    }
}

private struct Palette {
    let text: String
    let heading: String
    let link: String
    let border: String
    let quote: String
    let background: String
    let codeBackground: String
    let tableHeaderBackground: String

    init(appearance: ReaderAppearance) {
        switch appearance {
        case .light:
            text = "#1f1f24"
            heading = "#101114"
            link = "#0a66d6"
            border = "#d7d9de"
            quote = "#6b7280"
            background = "#fcfcfd"
            codeBackground = "#f4f5f7"
            tableHeaderBackground = "#f5f6f8"
        case .dark:
            text = "#ebedf2"
            heading = "#ffffff"
            link = "#70b6ff"
            border = "#3a3f4b"
            quote = "#9aa3b5"
            background = "#191b20"
            codeBackground = "#23262d"
            tableHeaderBackground = "#20242b"
        }
    }
}
