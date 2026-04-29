import XCTest
@testable import Orbit

final class GitHubGraphQLClientTests: XCTestCase {
    func testDashboardOperationContainsViewerQuery() {
        let operation = GitHubDashboardOperation.viewerDashboard

        XCTAssertTrue(operation.query.contains("query OrbitDashboard"))
        XCTAssertTrue(operation.query.contains("viewer"))
        XCTAssertEqual(operation.variables["reviewQuery"], "review-requested:@me is:pr is:open archived:false")
    }

    func testDashboardMapperCreatesProfileSnapshot() throws {
        let payload = ViewerDashboardPayload(
            viewer: ViewerPayload(
                login: "octocat",
                name: "The Octocat",
                bio: "GitHub mascot",
                followers: CountPayload(totalCount: 10),
                following: CountPayload(totalCount: 2),
                repositories: RepositoryConnectionPayload(nodes: []),
                contributionsCollection: ContributionsCollectionPayload(
                    contributionCalendar: ContributionCalendarPayload(weeks: [])
                )
            ),
            search: SearchPayload(nodes: [])
        )

        let snapshot = try DashboardMapper.map(payload)

        XCTAssertEqual(snapshot.profile.login, "octocat")
        XCTAssertEqual(snapshot.profile.displayName, "The Octocat")
        XCTAssertEqual(snapshot.profile.followers, 10)
    }
}
