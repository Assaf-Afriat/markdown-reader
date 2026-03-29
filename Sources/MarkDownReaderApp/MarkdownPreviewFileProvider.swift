import Foundation

final class MarkdownPreviewFileProvider {
    private let fileManager: FileManager
    private let previewRootURL: URL

    private var sessionDirectoryURL: URL?
    private var activePreviewURL: URL?

    init(fileManager: FileManager = .default, previewRootURL: URL? = nil) {
        self.fileManager = fileManager

        if let previewRootURL {
            self.previewRootURL = previewRootURL
        } else if let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first {
            self.previewRootURL = cachesDirectory.appendingPathComponent("MarkDownReader/PreviewSnapshots", isDirectory: true)
        } else {
            self.previewRootURL = fileManager.temporaryDirectory.appendingPathComponent("MarkDownReader/PreviewSnapshots", isDirectory: true)
        }
    }

    func preparePreviewFile(markdown: String, sourceURL: URL?) -> URL? {
        if let sourceURL, fileContents(at: sourceURL) == markdown {
            discardTemporaryPreview()
            activePreviewURL = sourceURL
            return sourceURL
        }

        do {
            let previewURL = try makePreviewURL(for: sourceURL)
            try Data(markdown.utf8).write(to: previewURL, options: .atomic)
            activePreviewURL = previewURL
            return previewURL
        } catch {
            return sourceURL
        }
    }

    func cleanup() {
        discardTemporaryPreview()

        if let sessionDirectoryURL {
            try? fileManager.removeItem(at: sessionDirectoryURL)
        }

        sessionDirectoryURL = nil
        activePreviewURL = nil
    }

    private func fileContents(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }

        if let utf8 = String(data: data, encoding: .utf8) {
            return utf8
        }

        if let unicode = String(data: data, encoding: .unicode) {
            return unicode
        }

        return nil
    }

    private func makePreviewURL(for sourceURL: URL?) throws -> URL {
        let directoryURL = try prepareSessionDirectory()
        let fileName = previewFileName(for: sourceURL)
        return directoryURL.appendingPathComponent(fileName, isDirectory: false)
    }

    private func prepareSessionDirectory() throws -> URL {
        if let sessionDirectoryURL {
            return sessionDirectoryURL
        }

        let directoryURL = previewRootURL.appendingPathComponent(ProcessInfo.processInfo.globallyUniqueString, isDirectory: true)
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        sessionDirectoryURL = directoryURL
        return directoryURL
    }

    private func previewFileName(for sourceURL: URL?) -> String {
        let baseName = sourceURL?.deletingPathExtension().lastPathComponent ?? "Preview"
        let sanitizedBaseName = sanitize(baseName)
        return sanitizedBaseName + ".md"
    }

    private func sanitize(_ name: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: "/:\\")
        let cleanedScalars = name.unicodeScalars.map { scalar -> Character in
            invalidCharacters.contains(scalar) ? "_" : Character(scalar)
        }

        let cleaned = String(cleanedScalars)
        return cleaned.isEmpty ? "Preview" : cleaned
    }

    private func discardTemporaryPreview() {
        guard
            let activePreviewURL,
            let sessionDirectoryURL,
            activePreviewURL.path.hasPrefix(sessionDirectoryURL.path)
        else {
            return
        }

        try? fileManager.removeItem(at: activePreviewURL)
        self.activePreviewURL = nil
    }
}
