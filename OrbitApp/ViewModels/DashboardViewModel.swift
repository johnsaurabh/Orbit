import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var snapshot: DashboardSnapshot?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let store: DashboardStore
    private let settings: SettingsStore

    init(store: DashboardStore, settings: SettingsStore) {
        self.store = store
        self.settings = settings
    }

    func bootstrap() async {
        await refresh(policy: .cacheFirst)
    }

    func refresh(policy: RefreshPolicy = .networkOnly) async {
        isLoading = true
        defer { isLoading = false }

        do {
            snapshot = try await store.snapshot(mode: settings.mode, policy: policy)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            snapshot = try? await store.cachedSnapshot()
        }
    }
}

