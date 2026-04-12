import SwiftUI

struct TemplatesView: View {
    @Environment(AppModel.self) private var appModel
    @State private var selected: TemplateCategory?

    private var shownTemplates: [DocumentTemplate] {
        if let selected {
            return appModel.templates.filter { $0.category == selected }
        }
        return appModel.templates
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                categoryBar
                ForEach(shownTemplates) { template in
                    Button {
                        appModel.createFromTemplate(template)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(template.name).font(.headline).foregroundStyle(.primary)
                                Spacer()
                                Text(template.category.rawValue).font(.caption).foregroundStyle(.blue)
                            }
                            Text(template.preview).font(.subheadline).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Templates")
    }

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                chip("All", active: selected == nil) { selected = nil }
                ForEach(TemplateCategory.allCases) { category in
                    chip(category.rawValue, active: selected == category) { selected = category }
                }
            }
        }
    }

    private func chip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(active ? Color.blue : Color(.secondarySystemBackground), in: Capsule())
                .foregroundStyle(active ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}
