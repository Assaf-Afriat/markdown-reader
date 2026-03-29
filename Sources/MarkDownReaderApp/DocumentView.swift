import SwiftUI

struct DocumentView: View {
    @Binding var document: MarkdownDocument

    let fileURL: URL?

    @State private var appearance = ReaderAppearance.systemDefault
    @State private var isEditing = false
    @State private var editorText = ""
    @State private var errorMessage: String?

    var body: some View {
        content
            .preferredColorScheme(appearance.colorScheme)
            .background(WindowAppearanceApplier(appearance: appearance))
            .frame(minWidth: 760, minHeight: 540)
            .toolbar {
                ToolbarItemGroup {
                    Button {
                        toggleAppearance()
                    } label: {
                        Image(systemName: appearance.nextAppearanceSymbol)
                    }
                    .help(appearance.nextAppearanceLabel)
                    .accessibilityLabel(appearance.nextAppearanceLabel)

                    Button {
                        toggleEditing()
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .help(isEditing ? "Done Editing" : "Edit Markdown")
                    .accessibilityLabel(isEditing ? "Done Editing" : "Edit Markdown")

                    Button {
                        reloadFromDisk()
                    } label: {
                        Image(systemName: "arrow.clockwise.circle")
                    }
                    .help("Reload from Disk")
                    .accessibilityLabel("Reload from Disk")
                    .disabled(fileURL == nil)
                }
            }
            .alert("Unable to Reload File", isPresented: errorBinding) {
                Button("OK", role: .cancel) { }
            } message: {
                SwiftUI.Text(errorMessage ?? "An unknown error occurred.")
            }
            .onAppear {
                editorText = document.text
            }
            .onChange(of: document.text) { _, newValue in
                if !isEditing {
                    editorText = newValue
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if isEditing {
            MarkdownEditor(text: $editorText)
                .onChange(of: editorText) { _, newValue in
                    document.text = newValue
                }
        } else {
            MarkdownPreview(
                markdown: document.text,
                fileURL: fileURL,
                appearance: appearance
            )
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    errorMessage = nil
                }
            }
        )
    }

    private func toggleEditing() {
        if isEditing {
            document.text = editorText
        } else {
            editorText = document.text
        }

        isEditing.toggle()
    }

    private func toggleAppearance() {
        appearance = appearance == .light ? .dark : .light
    }

    private func reloadFromDisk() {
        guard let fileURL else {
            return
        }

        do {
            let data = try Data(contentsOf: fileURL)
            guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .unicode) else {
                throw CocoaError(.fileReadInapplicableStringEncoding)
            }

            document.text = text
            editorText = text
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct MarkdownEditor: View {
    @Binding var text: String

    var body: some View {
        TextEditor(text: $text)
            .font(.system(.body, design: .monospaced))
            .padding(20)
            .scrollContentBackground(.hidden)
            .background(Color(nsColor: .textBackgroundColor))
    }
}

private struct WindowAppearanceApplier: NSViewRepresentable {
    let appearance: ReaderAppearance

    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)
        applyAppearance(to: view.window)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            applyAppearance(to: nsView.window)
        }
    }

    private func applyAppearance(to window: NSWindow?) {
        window?.appearance = NSAppearance(named: appearance.windowAppearanceName)
    }
}
