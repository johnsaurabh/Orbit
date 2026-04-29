import SwiftUI

struct RootView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        TabView {
            DashboardScreen(viewModel: container.dashboardViewModel)
                .tabItem { Label("Dashboard", systemImage: "chart.xyaxis.line") }

            PullRequestsScreen(viewModel: container.pullRequestsViewModel)
                .tabItem { Label("Reviews", systemImage: "checklist") }

            RepositoriesScreen(viewModel: container.repositoriesViewModel)
                .tabItem { Label("Repos", systemImage: "folder") }

            SettingsScreen(settings: container.settings)
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

