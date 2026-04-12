import Foundation

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case templates
    case editor
    case comments
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .templates: return "Templates"
        case .editor: return "Editor"
        case .comments: return "Comments"
        case .profile: return "Profile"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .templates: return "square.grid.2x2.fill"
        case .editor: return "doc.text.fill"
        case .comments: return "text.bubble.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }
}
