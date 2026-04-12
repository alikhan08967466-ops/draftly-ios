import SwiftUI

struct AppView: View {
    @State private var appModel = AppModel()

    var body: some View {
        Group {
            if appModel.currentUser == nil {
                SignInView()
            } else {
                RootTabsView()
            }
        }
        .environment(appModel)
    }
}

private struct RootTabsView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        @Bindable var appModel = appModel

        TabView(selection: $appModel.selectedTab) {
            NavigationStack { HomeView() }
                .tabItem { Label(AppTab.home.title, systemImage: AppTab.home.symbol) }
                .tag(AppTab.home)

            NavigationStack { TemplatesView() }
                .tabItem { Label(AppTab.templates.title, systemImage: AppTab.templates.symbol) }
                .tag(AppTab.templates)

            NavigationStack { EditorView() }
                .tabItem { Label(AppTab.editor.title, systemImage: AppTab.editor.symbol) }
                .tag(AppTab.editor)

            NavigationStack { CommentsView() }
                .tabItem { Label(AppTab.comments.title, systemImage: AppTab.comments.symbol) }
                .tag(AppTab.comments)

            NavigationStack { ProfileView() }
                .tabItem { Label(AppTab.profile.title, systemImage: AppTab.profile.symbol) }
                .tag(AppTab.profile)
        }
    }
}
