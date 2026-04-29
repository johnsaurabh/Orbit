import Foundation

@MainActor
final class PullRequestsViewModel: ObservableObject {
    @Published private(set) var pullRequests: [PullRequest] = []
    @Published private(set) var insights: [ReviewInsight] = []
    @Published var selectedState: ReviewState?
    @Published var searchText = ""

    private let store: DashboardStore
    private let settings: SettingsStore
    private let insightEngine = ReviewInsightEngine()

    init(store: DashboardStore, settings: SettingsStore) {
        self.store = store
        self.settings = settings
    }

    var filteredPullRequests: [PullRequest] {
        pullRequests
            .filter { selectedState == nil || $0.reviewState == selectedState }
            .filter { searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) || $0.repository.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.impactScore > $1.impactScore }
    }

    func refresh() async {
        do {
            let snapshot = try await store.snapshot(mode: settings.mode, policy: .cacheFirst)
            pullRequests = snapshot.pullRequests
            insights = insightEngine.insights(for: snapshot.pullRequests)
        } catch {
            pullRequests = []
            insights = []
        }
    }

    func insight(for pullRequest: PullRequest) -> ReviewInsight? {
        insights.first { $0.pullRequestID == pullRequest.id }
    }
}
