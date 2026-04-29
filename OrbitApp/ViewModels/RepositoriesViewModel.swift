import Foundation

@MainActor
final class RepositoriesViewModel: ObservableObject {
    @Published private(set) var repositories: [RepositorySummary] = []
    @Published var selectedHealth: RepositoryHealth?

    private let store: DashboardStore
    private let settings: SettingsStore

    init(store: DashboardStore, settings: SettingsStore) {
        self.store = store
        self.settings = settings
    }

    var filteredRepositories: [RepositorySummary] {
        repositories
            .filter { selectedHealth == nil || $0.health == selectedHealth }
            .sorted { $0.stars > $1.stars }
    }

    func refresh() async {
        do {
            repositories = try await store.snapshot(mode: settings.mode, policy: .cacheFirst).repositories
        } catch {
            repositories = []
        }
    }
}

