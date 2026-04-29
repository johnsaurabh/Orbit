import Foundation

struct GitHubGraphQLClient: GitHubServing {
    private let session: URLSession
    private let tokenProvider: TokenProviding
    private let endpoint = URL(string: "https://api.github.com/graphql")!

    init(session: URLSession = .shared, tokenProvider: TokenProviding) {
        self.session = session
        self.tokenProvider = tokenProvider
    }

    func dashboardSnapshot() async throws -> DashboardSnapshot {
        guard let token = tokenProvider.token, token.isEmpty == false else {
            throw OrbitError.missingToken
        }

        let operation = GitHubDashboardOperation.viewerDashboard
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(GraphQLRequest(query: operation.query, variables: operation.variables))

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw OrbitError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(GraphQLResponse<ViewerDashboardPayload>.self, from: data)
        if let message = decoded.errors?.first?.message {
            throw OrbitError.graphQLError(message)
        }

        return try DashboardMapper.map(decoded.data)
    }

    func pullRequestDetail(id: String) async throws -> PullRequest {
        let snapshot = try await dashboardSnapshot()
        guard let pullRequest = snapshot.pullRequests.first(where: { $0.id == id }) else {
            throw OrbitError.invalidResponse
        }
        return pullRequest
    }
}

struct GraphQLRequest: Encodable {
    var query: String
    var variables: [String: String]
}

struct GraphQLResponse<DataPayload: Decodable>: Decodable {
    var data: DataPayload?
    var errors: [GraphQLError]?
}

struct GraphQLError: Decodable {
    var message: String
}

struct GitHubDashboardOperation {
    var query: String
    var variables: [String: String]

    static let viewerDashboard = GitHubDashboardOperation(
        query: """
        query OrbitDashboard($reviewQuery: String!) {
          viewer {
            login
            name
            bio
            followers { totalCount }
            following { totalCount }
            repositories(first: 12, ownerAffiliations: OWNER, orderBy: { field: PUSHED_AT, direction: DESC }) {
              nodes {
                id
                nameWithOwner
                description
                stargazerCount
                forkCount
                pushedAt
                primaryLanguage { name }
                issues(states: OPEN) { totalCount }
                pullRequests(states: OPEN) { totalCount }
                defaultBranchRef { name }
              }
            }
            contributionsCollection {
              contributionCalendar {
                weeks {
                  contributionDays {
                    date
                    contributionCount
                  }
                }
              }
            }
          }
          search(query: $reviewQuery, type: ISSUE, first: 15) {
            nodes {
              ... on PullRequest {
                id
                number
                title
                url
                createdAt
                updatedAt
                additions
                deletions
                changedFiles
                reviewDecision
                author { login }
                repository { nameWithOwner }
                labels(first: 6) { nodes { name } }
                commits(last: 1) {
                  nodes {
                    commit {
                      statusCheckRollup { state }
                    }
                  }
                }
              }
            }
          }
        }
        """,
        variables: ["reviewQuery": "review-requested:@me is:pr is:open archived:false"]
    )
}

struct ViewerDashboardPayload: Decodable {
    var viewer: ViewerPayload
    var search: SearchPayload
}

struct ViewerPayload: Decodable {
    var login: String
    var name: String?
    var bio: String?
    var followers: CountPayload
    var following: CountPayload
    var repositories: RepositoryConnectionPayload
    var contributionsCollection: ContributionsCollectionPayload
}

struct CountPayload: Decodable {
    var totalCount: Int
}

struct RepositoryConnectionPayload: Decodable {
    var nodes: [RepositoryNodePayload?]
}

struct RepositoryNodePayload: Decodable {
    var id: String
    var nameWithOwner: String
    var description: String?
    var stargazerCount: Int
    var forkCount: Int
    var pushedAt: String
    var primaryLanguage: LanguagePayload?
    var issues: CountPayload
    var pullRequests: CountPayload
    var defaultBranchRef: BranchPayload?
}

struct LanguagePayload: Decodable {
    var name: String
}

struct BranchPayload: Decodable {
    var name: String
}

struct ContributionsCollectionPayload: Decodable {
    var contributionCalendar: ContributionCalendarPayload
}

struct ContributionCalendarPayload: Decodable {
    var weeks: [ContributionWeekPayload]
}

struct ContributionWeekPayload: Decodable {
    var contributionDays: [ContributionDayPayload]
}

struct ContributionDayPayload: Decodable {
    var date: String
    var contributionCount: Int
}

struct SearchPayload: Decodable {
    var nodes: [PullRequestNodePayload?]
}

struct PullRequestNodePayload: Decodable {
    var id: String
    var number: Int
    var title: String
    var url: String
    var createdAt: String
    var updatedAt: String
    var additions: Int
    var deletions: Int
    var changedFiles: Int
    var reviewDecision: String?
    var author: ActorPayload?
    var repository: PullRequestRepositoryPayload
    var labels: LabelConnectionPayload
    var commits: CommitConnectionPayload
}

struct ActorPayload: Decodable {
    var login: String
}

struct PullRequestRepositoryPayload: Decodable {
    var nameWithOwner: String
}

struct LabelConnectionPayload: Decodable {
    var nodes: [LabelPayload?]
}

struct LabelPayload: Decodable {
    var name: String
}

struct CommitConnectionPayload: Decodable {
    var nodes: [CommitNodePayload?]
}

struct CommitNodePayload: Decodable {
    var commit: CommitPayload
}

struct CommitPayload: Decodable {
    var statusCheckRollup: StatusCheckRollupPayload?
}

struct StatusCheckRollupPayload: Decodable {
    var state: String
}

enum DashboardMapper {
    static func map(_ payload: ViewerDashboardPayload?) throws -> DashboardSnapshot {
        guard let payload else {
            throw OrbitError.invalidResponse
        }

        let viewer = payload.viewer
        let repositories = viewer.repositories.nodes.compactMap(mapRepository)
        let contributions = viewer.contributionsCollection.contributionCalendar.weeks
            .flatMap(\.contributionDays)
            .compactMap(mapContribution)
        let pullRequests = payload.search.nodes.compactMap(mapPullRequest)
        let failingChecks = pullRequests.filter { $0.checkState == .failing }.count
        let openPullRequests = repositories.reduce(0) { $0 + $1.openPullRequests }

        return DashboardSnapshot(
            generatedAt: Date(),
            profile: DeveloperProfile(
                login: viewer.login,
                displayName: viewer.name ?? viewer.login,
                avatarURL: nil,
                bio: viewer.bio ?? "",
                followers: viewer.followers.totalCount,
                following: viewer.following.totalCount
            ),
            metrics: DashboardMetrics(
                pendingReviews: pullRequests.count,
                openPullRequests: openPullRequests,
                mergedThisWeek: 0,
                failingChecks: failingChecks,
                contributionStreak: contributionStreak(from: contributions)
            ),
            pullRequests: pullRequests,
            repositories: repositories,
            contributions: contributions,
            events: pullRequests.prefix(8).map {
                ActivityEvent(
                    id: "event-\($0.id)",
                    title: "Review requested",
                    subtitle: $0.title,
                    repository: $0.repository,
                    kind: $0.checkState == .failing ? .check : .review,
                    occurredAt: $0.updatedAt
                )
            }
        )
    }

    private static func mapRepository(_ node: RepositoryNodePayload?) -> RepositorySummary? {
        guard let node, let pushedAt = ISO8601DateFormatter.github.date(from: node.pushedAt) else {
            return nil
        }

        let health: RepositoryHealth
        if node.pullRequests.totalCount >= 8 || node.issues.totalCount >= 20 {
            health = .attention
        } else if node.pullRequests.totalCount >= 4 || node.issues.totalCount >= 8 {
            health = .watch
        } else {
            health = .strong
        }

        return RepositorySummary(
            id: node.id,
            nameWithOwner: node.nameWithOwner,
            description: node.description ?? "No repository description.",
            primaryLanguage: node.primaryLanguage?.name ?? "Mixed",
            stars: node.stargazerCount,
            forks: node.forkCount,
            openIssues: node.issues.totalCount,
            openPullRequests: node.pullRequests.totalCount,
            defaultBranch: node.defaultBranchRef?.name ?? "main",
            lastPushedAt: pushedAt,
            health: health
        )
    }

    private static func mapContribution(_ day: ContributionDayPayload) -> ContributionDay? {
        guard let date = ISO8601DateFormatter.githubDay.date(from: day.date) else {
            return nil
        }
        return ContributionDay(date: date, count: day.contributionCount)
    }

    private static func mapPullRequest(_ node: PullRequestNodePayload?) -> PullRequest? {
        guard let node,
              let url = URL(string: node.url),
              let createdAt = ISO8601DateFormatter.github.date(from: node.createdAt),
              let updatedAt = ISO8601DateFormatter.github.date(from: node.updatedAt) else {
            return nil
        }

        return PullRequest(
            id: node.id,
            number: node.number,
            title: node.title,
            repository: node.repository.nameWithOwner,
            author: node.author?.login ?? "unknown",
            url: url,
            createdAt: createdAt,
            updatedAt: updatedAt,
            labels: node.labels.nodes.compactMap { $0?.name },
            additions: node.additions,
            deletions: node.deletions,
            changedFiles: node.changedFiles,
            checkState: mapCheckState(node.commits.nodes.compactMap { $0?.commit.statusCheckRollup?.state }.last),
            reviewState: mapReviewState(node.reviewDecision),
            timeline: [
                TimelineItem(id: "\(node.id)-opened", kind: .opened, actor: node.author?.login ?? "unknown", message: "Opened the pull request", occurredAt: createdAt),
                TimelineItem(id: "\(node.id)-review", kind: .reviewRequested, actor: "GitHub", message: "Requested your review", occurredAt: updatedAt)
            ]
        )
    }

    private static func mapCheckState(_ state: String?) -> CheckState {
        switch state {
        case "SUCCESS":
            return .passing
        case "PENDING", "EXPECTED":
            return .pending
        case "FAILURE", "ERROR":
            return .failing
        default:
            return .unknown
        }
    }

    private static func mapReviewState(_ decision: String?) -> ReviewState {
        switch decision {
        case "APPROVED":
            return .approved
        case "CHANGES_REQUESTED":
            return .changesRequested
        case "REVIEW_REQUIRED":
            return .requested
        default:
            return .requested
        }
    }

    private static func contributionStreak(from days: [ContributionDay]) -> Int {
        days.reversed().prefix { $0.count > 0 }.count
    }
}

extension ISO8601DateFormatter {
    static let github: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static let githubDay: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        return formatter
    }()
}
