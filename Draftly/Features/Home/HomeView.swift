import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerCard
                actions
                documentsList(title: "Recent", items: appModel.documents)
                if !appModel.starredDocuments.isEmpty {
                    documentsList(title: "Starred", items: appModel.starredDocuments)
                }
            }
            .padding()
        }
        .navigationTitle("Home")
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome back").font(.headline).foregroundStyle(.white.opacity(0.85))
            Text("Simple writing. Fast templates. Cloud saving.").font(.title3.bold()).foregroundStyle(.white)
            Text(appModel.syncState.label).font(.footnote).foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button("Blank document") { appModel.createBlankDocument() }
                .buttonStyle(.borderedProminent)
            Button("From template") { appModel.selectedTab = .templates }
                .buttonStyle(.bordered)
        }
    }

    private func documentsList(title: String, items: [DraftDocument]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            ForEach(items) { doc in
                Button {
                    appModel.open(doc)
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(doc.title).font(.subheadline.bold()).foregroundStyle(.primary)
                            Text(doc.updatedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            appModel.toggleStar(documentID: doc.id)
                        } label: {
                            Image(systemName: doc.isStarred ? "star.fill" : "star")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
