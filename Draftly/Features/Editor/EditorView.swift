import SwiftUI
import UIKit

struct EditorView: View {
    @Environment(AppModel.self) private var appModel
    @State private var title = ""
    @State private var content = ""
    @State private var autosaveTask: Task<Void, Never>?
    @State private var shareItem: ShareItem?

    var bodyContent: some View {
        Group {
            if let doc = appModel.selectedDocument {
                editor(for: doc)
            } else {
                ContentUnavailableView(
                    "No document selected",
                    systemImage: "doc.text",
                    description: Text("Open or create a document first.")
                )
            }
        }
        .navigationTitle("Editor")
        .sheet(item: $shareItem) { item in
            ShareSheet(activityItems: [item.url])
        }
    }

    var body: some View { bodyContent }

    private func editor(for doc: DraftDocument) -> some View {
        VStack(spacing: 12) {
            TextField("Document title", text: $title)
                .font(.title2.bold())

            Text(appModel.syncState.label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            TextEditor(text: $content)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    formatButton("Bold", symbol: "bold") { wrap("**", suffix: "**") }
                    formatButton("Italic", symbol: "italic") { wrap("*", suffix: "*") }
                    formatButton("Underline", symbol: "underline") { wrap("_", suffix: "_") }
                    formatButton("Heading", symbol: "textformat.size.larger") { content += "\n# " }
                    formatButton("Bullets", symbol: "list.bullet") { content += "\n- " }
                    formatButton("Left", symbol: "text.alignleft") { content += "\n[Align: Left]\n" }
                    formatButton("Center", symbol: "text.aligncenter") { content += "\n[Align: Center]\n" }
                    formatButton("Right", symbol: "text.alignright") { content += "\n[Align: Right]\n" }
                }
            }

            Menu {
                ForEach(ExportFormat.allCases) { format in
                    Button("Export \(format.rawValue)") {
                        do {
                            let url = try appModel.exportSelected(as: format)
                            shareItem = ShareItem(url: url)
                        } catch {
                            appModel.lastError = error.localizedDescription
                        }
                    }
                }
            } label: {
                Label("Export / Share", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
        .padding()
        .task(id: doc.id) {
            title = doc.title
            content = doc.body
        }
        .onChange(of: title) { _, _ in scheduleAutosave(docID: doc.id) }
        .onChange(of: content) { _, _ in scheduleAutosave(docID: doc.id) }
        .onDisappear { autosaveTask?.cancel() }
    }

    private func formatButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color(.secondarySystemBackground), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func wrap(_ prefix: String, suffix: String) {
        content += "\(prefix)text\(suffix)"
    }

    private func scheduleAutosave(docID: UUID) {
        autosaveTask?.cancel()
        let currentTitle = title
        let currentBody = content
        autosaveTask = Task {
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
            await appModel.updateDocument(documentID: docID, title: currentTitle, body: currentBody)
        }
    }
}

private struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
}

private struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
