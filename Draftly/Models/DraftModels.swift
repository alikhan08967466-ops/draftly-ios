import Foundation

struct UserAccount: Identifiable, Hashable {
    let id: UUID
    var email: String
    var displayName: String
}

enum TemplateCategory: String, CaseIterable, Identifiable {
    case school = "School"
    case work = "Work"
    case personal = "Personal"

    var id: String { rawValue }
}

struct DocumentTemplate: Identifiable, Hashable {
    let id: UUID
    var name: String
    var category: TemplateCategory
    var preview: String
    var starterTitle: String
    var starterContent: String
}

struct DraftDocument: Identifiable, Hashable {
    let id: UUID
    var title: String
    var body: String
    var templateID: UUID?
    var createdAt: Date
    var updatedAt: Date
    var ownerID: UUID
    var isStarred: Bool
}

struct DocumentComment: Identifiable, Hashable {
    let id: UUID
    var documentID: UUID
    var authorName: String
    var targetLabel: String
    var text: String
    var createdAt: Date
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case pdf = "PDF"
    case docx = "DOCX"

    var id: String { rawValue }
    var fileExtension: String { rawValue.lowercased() }
}

enum SyncState: Equatable {
    case idle
    case syncing
    case saved(Date)
    case failed(String)

    var label: String {
        switch self {
        case .idle:
            return "Cloud ready"
        case .syncing:
            return "Syncing..."
        case .saved(let date):
            return "Saved \(date.formatted(date: .omitted, time: .shortened))"
        case .failed(let message):
            return "Sync failed: \(message)"
        }
    }
}

extension DocumentTemplate {
    static let defaults: [DocumentTemplate] = [
        .init(id: UUID(), name: "Notes", category: .school, preview: "Capture quick notes.", starterTitle: "Class Notes", starterContent: "Topic\n\nKey points\n- "),
        .init(id: UUID(), name: "Assignment", category: .school, preview: "School assignment outline.", starterTitle: "Assignment", starterContent: "Introduction\n\nMain body\n\nConclusion"),
        .init(id: UUID(), name: "Essay", category: .school, preview: "Essay structure starter.", starterTitle: "Essay Draft", starterContent: "Title\n\nIntroduction\n\nArgument\n\nConclusion"),
        .init(id: UUID(), name: "Resume", category: .work, preview: "Professional resume layout.", starterTitle: "Your Name", starterContent: "Summary\n\nExperience\n\nSkills\n\nEducation"),
        .init(id: UUID(), name: "Business Letter", category: .work, preview: "Formal letter format.", starterTitle: "Business Letter", starterContent: "Dear [Name],\n\nI am writing to...\n\nRegards,\n[Your Name]"),
        .init(id: UUID(), name: "Meeting Notes", category: .work, preview: "Track agenda and action items.", starterTitle: "Meeting Notes", starterContent: "Agenda\n- \n\nDiscussion\n\nAction items\n- "),
        .init(id: UUID(), name: "Report", category: .work, preview: "Simple report structure.", starterTitle: "Report", starterContent: "Executive summary\n\nFindings\n\nRecommendations"),
        .init(id: UUID(), name: "To-Do / Plan", category: .personal, preview: "Simple personal planning.", starterTitle: "Weekly Plan", starterContent: "Top priorities\n- \n\nTasks\n- ")
    ]
}
