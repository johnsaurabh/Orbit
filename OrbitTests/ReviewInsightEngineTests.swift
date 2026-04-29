import XCTest
@testable import Orbit

final class ReviewInsightEngineTests: XCTestCase {
    func testFailingConcurrencyChangeIsUrgent() {
        let engine = ReviewInsightEngine()
        let pullRequest = SampleData.pullRequests[0]

        let insight = engine.insight(for: pullRequest)

        XCTAssertEqual(insight.priority, .urgent)
        XCTAssertTrue(insight.reasons.contains { $0.contains("Failing CI") })
        XCTAssertTrue(insight.reasons.contains { $0.contains("Concurrency") })
    }

    func testInsightsSortHighestPriorityFirst() {
        let engine = ReviewInsightEngine()

        let insights = engine.insights(for: SampleData.pullRequests)

        XCTAssertEqual(insights.first?.priority, .urgent)
        XCTAssertTrue(insights.prefix(2).contains { $0.pullRequestID == "PR_101" })
    }
}
