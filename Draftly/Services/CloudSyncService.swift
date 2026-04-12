import Foundation

actor MockCloudSyncService {
    private var templates = DocumentTemplate.defaults
    private var documentsByUser: [UUID: [DraftDocument]] = [:]
    private var commentsByDocument: [UUID: [DocumentComment]] = [:]
    private var reachable = true

    func setReachable(_ value: Bool) {
        reachable = value
    }

    func signIn(email: String) async throws -> UserAccount {
        try await simulateNetwork()
        let name = email.split(separator: "@").first.map(String.init)?.capitalized ?? "Draftly User"
        return UserAccount(id: UUID(), email: email, displayName: name)
    }

    func fetchTemplates() async throws -> [DocumentTemplate] {
        try await simulateNetwork()
        return templates
    }

    func fetchDocuments(userID: UUID) async throws -> [DraftDocument] {
        try await simulateNetwork()
        return documentsByUser[userID, default: seedDocuments(userID: userID)].sorted { $0.updatedAt > $1.updatedAt }
    }

    func save(document: DraftDocument) async throws -> DraftDocument {
        try await simulateNetwork()
        var saved = document
        saved.updatedAt = .now
        var docs = documentsByUser[saved.ownerID, default: []]
        if let idx = docs.firstIndex(where: { $0.id == saved.id }) {
            docs[idx] = saved
        } else {
            docs.insert(saved, at: 0)
        }
        documentsByUser[saved.ownerID] = docs
        return saved
    }

    func fetchComments(documentID: UUID) async throws -> [DocumentComment] {
        try await simulateNetwork()
        return commentsByDocument[documentID, default: []]
    }

    func addComment(documentID: UUID, author: String, target: String, text: String) async throws -> DocumentComment {
        try await simulateNetwork()
        let comment = DocumentComment(
            id: UUID(),
            documentID: documentID,
            authorName: author,
            targetLabel: target,
            text: text,
            createdAt: .now
        )
        commentsByDocument[documentID, default: []].insert(comment, at: 0)
        return comment
    }

    private func seedDocuments(userID: UUID) -> [DraftDocument] {
        [
            DraftDocument(
                id: UUID(),
                title: "Weekly Meeting Summary",
                body: "Wins\n- Great planning\n\nNext actions\n- Share notes",
                templateID: nil,
                createdAt: .now.addingTimeInterval(-86_400),
                updatedAt: .now.addingTimeInterval(-3_600),
                ownerID: userID,
                isStarred: true
            ),
            DraftDocument(
                id: UUID(),
                title: "Biology Revision Notes",
                body: "Cell structure\n\nMitochondria\n- Energy",
                templateID: nil,
                createdAt: .now.addingTimeInterval(-172_800),
                updatedAt: .now.addingTimeInterval(-7_200),
                ownerID: userID,
                isStarred: false
            )
        ]
    }

    private func simulateNetwork() async throws {
        try await Task.sleep(for: .milliseconds(250))
        if !reachable {
            throw URLError(.notConnectedToInternet)
        }
    }
}

enum ExportService {
    static func export(document: DraftDocument, format: ExportFormat) throws -> URL {
        let content = """
        \(document.title)

        \(document.body)
        """
        let data = Data(content.utf8)
        let base = document.title.replacingOccurrences(of: " ", with: "_")
        let filename = "\(base.isEmpty ? "DraftlyExport" : base).\(format.fileExtension)"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url, options: .atomic)
        return url
    }
}
