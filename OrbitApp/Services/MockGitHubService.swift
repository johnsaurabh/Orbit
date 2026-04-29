import Foundation

struct MockGitHubService: GitHubServing {
    func dashboardSnapshot() async throws -> DashboardSnapshot {
        SampleData.snapshot
    }

    func pullRequestDetail(id: String) async throws -> PullRequest {
        guard let pullRequest = SampleData.snapshot.pullRequests.first(where: { $0.id == id }) else {
            throw OrbitError.invalidResponse
        }
        return pullRequest
    }
}

enum SampleData {
    static let now = Date(timeIntervalSince1970: 1_776_960_000)

    static let snapshot = DashboardSnapshot(
        generatedAt: now,
        profile: DeveloperProfile(
            login: "saurabhdev",
            displayName: "Saurabh",
            avatarURL: URL(string: "https://avatars.githubusercontent.com/u/1"),
            bio: "iOS engineer building focused developer tools.",
            followers: 142,
            following: 37
        ),
        metrics: DashboardMetrics(
            pendingReviews: 6,
            openPullRequests: 11,
            mergedThisWeek: 8,
            failingChecks: 2,
            contributionStreak: 19
        ),
        pullRequests: pullRequests,
        repositories: repositories,
        contributions: contributions,
        events: events
    )

    static let pullRequests: [PullRequest] = [
        PullRequest(
            id: "PR_101",
            number: 101,
            title: "Add actor-isolated notification fanout",
            repository: "meridian-ios",
            author: "maya",
            url: URL(string: "https://github.com/example/meridian-ios/pull/101")!,
            createdAt: now.addingTimeInterval(-86_400 * 2),
            updatedAt: now.addingTimeInterval(-2_400),
            labels: ["concurrency", "notifications"],
            additions: 340,
            deletions: 88,
            changedFiles: 12,
            checkState: .failing,
            reviewState: .requested,
            timeline: [
                TimelineItem(id: "t1", kind: .opened, actor: "maya", message: "Opened the pull request", occurredAt: now.addingTimeInterval(-86_400 * 2)),
                TimelineItem(id: "t2", kind: .checkRun, actor: "CI", message: "Snapshot tests failed on iPhone SE", occurredAt: now.addingTimeInterval(-3_600)),
                TimelineItem(id: "t3", kind: .reviewRequested, actor: "maya", message: "Requested your review", occurredAt: now.addingTimeInterval(-2_400))
            ]
        ),
        PullRequest(
            id: "PR_98",
            number: 98,
            title: "Refactor GraphQL pagination pipeline",
            repository: "orbit-api",
            author: "devon",
            url: URL(string: "https://github.com/example/orbit-api/pull/98")!,
            createdAt: now.addingTimeInterval(-86_400 * 4),
            updatedAt: now.addingTimeInterval(-7_200),
            labels: ["graphql", "performance"],
            additions: 521,
            deletions: 190,
            changedFiles: 18,
            checkState: .pending,
            reviewState: .changesRequested,
            timeline: [
                TimelineItem(id: "t4", kind: .opened, actor: "devon", message: "Opened the pull request", occurredAt: now.addingTimeInterval(-86_400 * 4)),
                TimelineItem(id: "t5", kind: .comment, actor: "saurabhdev", message: "Asked for retry policy clarification", occurredAt: now.addingTimeInterval(-10_000))
            ]
        ),
        PullRequest(
            id: "PR_77",
            number: 77,
            title: "Ship repository health cards",
            repository: "portfolio-lab",
            author: "nina",
            url: URL(string: "https://github.com/example/portfolio-lab/pull/77")!,
            createdAt: now.addingTimeInterval(-86_400),
            updatedAt: now.addingTimeInterval(-1_800),
            labels: ["swiftui"],
            additions: 210,
            deletions: 44,
            changedFiles: 7,
            checkState: .passing,
            reviewState: .approved,
            timeline: [
                TimelineItem(id: "t6", kind: .opened, actor: "nina", message: "Opened the pull request", occurredAt: now.addingTimeInterval(-86_400)),
                TimelineItem(id: "t7", kind: .checkRun, actor: "CI", message: "All checks passed", occurredAt: now.addingTimeInterval(-1_800))
            ]
        )
    ]

    static let repositories: [RepositorySummary] = [
        RepositorySummary(id: "R1", nameWithOwner: "saurabhdev/meridian-ios", description: "News workflow app with a SwiftUI command center.", primaryLanguage: "Swift", stars: 184, forks: 21, openIssues: 9, openPullRequests: 5, defaultBranch: "main", lastPushedAt: now.addingTimeInterval(-600), health: .watch),
        RepositorySummary(id: "R2", nameWithOwner: "saurabhdev/orbit-api", description: "GraphQL experiments and API observability tools.", primaryLanguage: "TypeScript", stars: 92, forks: 12, openIssues: 4, openPullRequests: 3, defaultBranch: "main", lastPushedAt: now.addingTimeInterval(-9_000), health: .attention),
        RepositorySummary(id: "R3", nameWithOwner: "saurabhdev/portfolio-lab", description: "Portfolio-grade iOS project prototypes.", primaryLanguage: "Swift", stars: 241, forks: 34, openIssues: 2, openPullRequests: 1, defaultBranch: "main", lastPushedAt: now.addingTimeInterval(-18_000), health: .strong)
    ]

    static let contributions: [ContributionDay] = (0..<35).map { offset in
        ContributionDay(date: Calendar.current.date(byAdding: .day, value: -offset, to: now)!, count: [0, 1, 3, 5, 8, 13, 21][offset % 7])
    }.reversed()

    static let events: [ActivityEvent] = [
        ActivityEvent(id: "E1", title: "Review requested", subtitle: "Actor-isolated notification fanout", repository: "meridian-ios", kind: .review, occurredAt: now.addingTimeInterval(-2_400)),
        ActivityEvent(id: "E2", title: "Checks failed", subtitle: "Snapshot tests failed on iPhone SE", repository: "meridian-ios", kind: .check, occurredAt: now.addingTimeInterval(-3_600)),
        ActivityEvent(id: "E3", title: "Merged", subtitle: "Repository health cards", repository: "portfolio-lab", kind: .merge, occurredAt: now.addingTimeInterval(-18_000)),
        ActivityEvent(id: "E4", title: "Mentioned you", subtitle: "Need eyes on pagination tradeoff", repository: "orbit-api", kind: .mention, occurredAt: now.addingTimeInterval(-24_000))
    ]
}

