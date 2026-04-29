import XCTest
@testable import Orbit

@MainActor
final class DashboardViewModelTests: XCTestCase {
    func testBootstrapLoadsSnapshot() async {
        let tokenStore = InMemoryTokenStore()
        let settings = SettingsStore(tokenStore: tokenStore)
        let cache = DiskCache(baseURL: FileManager.default.temporaryDirectory.appending(path: UUID().uuidString))
        let store = DashboardStore(cache: cache, demoService: MockGitHubService(), liveService: MockGitHubService())
        let viewModel = DashboardViewModel(store: store, settings: settings)

        await viewModel.bootstrap()

        XCTAssertEqual(viewModel.snapshot?.profile.login, "saurabhdev")
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
}

final class InMemoryTokenStore: TokenProviding {
    var token: String?

    func save(token: String?) throws {
        self.token = token
    }
}

