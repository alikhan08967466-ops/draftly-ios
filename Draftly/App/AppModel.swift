import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    var selectedTab: AppTab = .home
    var currentUser: UserAccount?
    var templates: [DocumentTemplate] = []
    var documents: [DraftDocument] = []
    var commentsByDocument: [UUID: [DocumentComment]] = [:]
    var selectedDocumentID: UUID?
    var syncState: SyncState = .idle
    var lastError: String?
    var isLoading = false
    var simulateOffline = false

    private let service = MockCloudSyncService()

    var selectedDocument: DraftDocument? {
        guard let id = selectedDocumentID else { return nil }
        return documents.first(where: { $0.id == id })
    }

    var starredDocuments: [DraftDocument] {
        documents.filter(\.isStarred)
    }

    func signIn(email: String) async {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            lastError = "Enter an email address."
            return
        }
        isLoading = true
        lastError = nil
        do {
            currentUser = try await service.signIn(email: trimmed)
            await refreshWorkspace()
        } catch {
            lastError = error.localizedDescription
        }
        isLoading = false
    }

    func refreshWorkspace() async {
        guard let user = currentUser else { return }
        syncState = .syncing
        do {
            async let fetchedTemplates = service.fetchTemplates()
            async let fetchedDocuments = service.fetchDocuments(userID: user.id)
            templates = try await fetchedTemplates
            documents = try await fetchedDocuments
            selectedDocumentID = documents.first?.id
            syncState = .saved(.now)
        } catch {
            syncState = .failed(error.localizedDescription)
            lastError = error.localizedDescription
        }
    }

    func setOfflineSimulation(_ value: Bool) {
        simulateOffline = value
        Task { await service.setReachable(!value) }
    }

    func createBlankDocument() {
        guard let user = currentUser else { return }
        let doc = DraftDocument(
            id: UUID(),
            title: "Untitled Document",
            body: "Start writing...",
            templateID: nil,
            createdAt: .now,
            updatedAt: .now,
            ownerID: user.id,
            isStarred: false
        )
        documents.insert(doc, at: 0)
        selectedDocumentID = doc.id
        selectedTab = .editor
        Task { await save(doc) }
    }

    func createFromTemplate(_ template: DocumentTemplate) {
        guard let user = currentUser else { return }
        let doc = DraftDocument(
            id: UUID(),
            title: template.starterTitle,
            body: template.starterContent,
            templateID: template.id,
            createdAt: .now,
            updatedAt: .now,
            ownerID: user.id,
            isStarred: false
        )
        documents.insert(doc, at: 0)
        selectedDocumentID = doc.id
        selectedTab = .editor
        Task { await save(doc) }
    }

    func open(_ document: DraftDocument) {
        selectedDocumentID = document.id
        selectedTab = .editor
    }

    func toggleStar(documentID: UUID) {
        guard let idx = documents.firstIndex(where: { $0.id == documentID }) else { return }
        documents[idx].isStarred.toggle()
        Task { await save(documents[idx]) }
    }

    func updateDocument(documentID: UUID, title: String, body: String) async {
        guard let idx = documents.firstIndex(where: { $0.id == documentID }) else { return }
        documents[idx].title = title.isEmpty ? "Untitled Document" : title
        documents[idx].body = body
        documents[idx].updatedAt = .now
        await save(documents[idx])
    }

    func loadComments(documentID: UUID) async {
        do {
            commentsByDocument[documentID] = try await service.fetchComments(documentID: documentID)
        } catch {
            lastError = error.localizedDescription
        }
    }

    func addComment(documentID: UUID, target: String, text: String) async {
        guard let user = currentUser else { return }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        do {
            let comment = try await service.addComment(documentID: documentID, author: user.displayName, target: target, text: text)
            commentsByDocument[documentID, default: []].insert(comment, at: 0)
        } catch {
            lastError = error.localizedDescription
        }
    }

    func exportSelected(as format: ExportFormat) throws -> URL {
        guard let selectedDocument else { throw URLError(.badURL) }
        return try ExportService.export(document: selectedDocument, format: format)
    }

    private func save(_ document: DraftDocument) async {
        syncState = .syncing
        do {
            let saved = try await service.save(document: document)
            if let idx = documents.firstIndex(where: { $0.id == saved.id }) {
                documents[idx] = saved
            }
            documents.sort { $0.updatedAt > $1.updatedAt }
            syncState = .saved(saved.updatedAt)
        } catch {
            syncState = .failed(error.localizedDescription)
            lastError = error.localizedDescription
        }
    }
}
