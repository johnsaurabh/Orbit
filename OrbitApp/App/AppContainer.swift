import Foundation

@MainActor
final class AppContainer: ObservableObject {
    let settings: SettingsStore
    let dashboardViewModel: DashboardViewModel
    let pullRequestsViewModel: PullRequestsViewModel
    let repositoriesViewModel: RepositoriesViewModel

    private let dashboardStore: DashboardStore
    private let demoService: MockGitHubService
    private let liveService: GitHubGraphQLClient

    init() {
        let keychain = KeychainTokenStore(service: "OrbitGitHub")
        self.settings = SettingsStore(tokenStore: keychain)
        self.demoService = MockGitHubService()
        self.liveService = GitHubGraphQLClient(tokenProvider: keychain)
        self.dashboardStore = DashboardStore(cache: DiskCache(), demoService: demoService, liveService: liveService)
        self.dashboardViewModel = DashboardViewModel(store: dashboardStore, settings: settings)
        self.pullRequestsViewModel = PullRequestsViewModel(store: dashboardStore, settings: settings)
        self.repositoriesViewModel = RepositoriesViewModel(store: dashboardStore, settings: settings)
    }
}

