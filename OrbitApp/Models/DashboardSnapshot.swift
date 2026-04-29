import Foundation

struct DashboardSnapshot: Codable, Equatable {
    var generatedAt: Date
    var profile: DeveloperProfile
    var metrics: DashboardMetrics
    var pullRequests: [PullRequest]
    var repositories: [RepositorySummary]
    var contributions: [ContributionDay]
    var events: [ActivityEvent]

    var pendingReviews: [PullRequest] {
        pullRequests.filter { $0.reviewState == .requested || $0.reviewState == .changesRequested }
    }
}

struct DeveloperProfile: Codable, Equatable {
    var login: String
    var displayName: String
    var avatarURL: URL?
    var bio: String
    var followers: Int
    var following: Int
}

struct DashboardMetrics: Codable, Equatable {
    var pendingReviews: Int
    var openPullRequests: Int
    var mergedThisWeek: Int
    var failingChecks: Int
    var contributionStreak: Int
}

