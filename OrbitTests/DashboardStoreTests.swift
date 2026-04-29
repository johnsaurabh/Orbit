import XCTest
@testable import Orbit

final class DashboardStoreTests: XCTestCase {
    func testCacheFirstReturnsDemoSnapshot() async throws {
        let cache = DiskCache(baseURL: FileManager.default.temporaryDirectory.appending(path: UUID().uuidString))
        let store = DashboardStore(cache: cache, demoService: MockGitHubService(), liveService: MockGitHubService())

        let snapshot = try await store.snapshot(mode: .demo, policy: .cacheFirst)

        XCTAssertEqual(snapshot.metrics.contributionStreak, 19)
        XCTAssertEqual(snapshot.pendingReviews.count, 2)
    }
}

