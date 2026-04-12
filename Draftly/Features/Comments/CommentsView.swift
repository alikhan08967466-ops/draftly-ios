import SwiftUI

struct CommentsView: View {
    @Environment(AppModel.self) private var appModel
    @State private var target = "Main section"
    @State private var draft = ""

    var body: some View {
        Group {
            if let doc = appModel.selectedDocument {
                comments(for: doc)
            } else {
                ContentUnavailableView(
                    "No document selected",
                    systemImage: "text.bubble",
                    description: Text("Open a document to view or add comments.")
                )
            }
        }
        .navigationTitle("Comments")
    }

    private func comments(for doc: DraftDocument) -> some View {
        List {
            Section("Add Comment") {
                TextField("Target section", text: $target)
                TextField("Comment", text: $draft, axis: .vertical)
                    .lineLimit(2...5)
                Button("Post") {
                    Task {
                        await appModel.addComment(documentID: doc.id, target: target, text: draft)
                        draft = ""
                    }
                }
            }

            Section("Recent") {
                let comments = appModel.commentsByDocument[doc.id, default: []]
                if comments.isEmpty {
                    Text("No comments yet").foregroundStyle(.secondary)
                }
                ForEach(comments) { comment in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(comment.authorName).font(.subheadline.bold())
                        Text(comment.targetLabel).font(.caption).foregroundStyle(.blue)
                        Text(comment.text)
                        Text(comment.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .task(id: doc.id) {
            await appModel.loadComments(documentID: doc.id)
        }
    }
}
