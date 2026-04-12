import SwiftUI

struct ProfileView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        @Bindable var appModel = appModel

        List {
            Section("Account") {
                if let user = appModel.currentUser {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(user.displayName).font(.headline)
                        Text(user.email).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }

            Section("Cloud") {
                Text(appModel.syncState.label)
                Toggle("Simulate offline mode", isOn: $appModel.simulateOffline)
                    .onChange(of: appModel.simulateOffline) { _, newValue in
                        appModel.setOfflineSimulation(newValue)
                    }
            }

            Section("About") {
                Text("Draftly - Easy Document Editor")
                Text("Free writing, templates, and simple editing")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Profile")
    }
}
