import XCTest
@testable import Orbit

final class MockGitHubServiceTests: XCTestCase {
    func testDemoSnapshotHasRecruiterReadyData() async throws {
        let service = MockGitHubService()

        let snapshot = try await service.dashboardSnapshot()

        XCTAssertEqual(snapshot.profile.login, "saurabhdev")
        XCTAssertGreaterThanOrEqual(snapshot.pullRequests.count, 3)
        XCTAssertGreaterThanOrEqual(snapshot.repositories.count, 3)
        XCTAssertFalse(snapshot.contributions.isEmpty)
        XCTAssertEqual(snapshot.metrics.pendingReviews, 6)
    }

    func testPullRequestDetailFindsKnownPR() async throws {
        let service = MockGitHubService()

        let pullRequest = try await service.pullRequestDetail(id: "PR_101")

        XCTAssertEqual(pullRequest.number, 101)
        XCTAssertEqual(pullRequest.checkState, .failing)
        XCTAssertGreaterThan(pullRequest.impactScore, 0)
    }
}

