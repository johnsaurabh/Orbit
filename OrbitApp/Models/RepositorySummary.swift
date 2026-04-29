import Foundation

struct RepositorySummary: Identifiable, Codable, Equatable {
    var id: String
    var nameWithOwner: String
    var description: String
    var primaryLanguage: String
    var stars: Int
    var forks: Int
    var openIssues: Int
    var openPullRequests: Int
    var defaultBranch: String
    var lastPushedAt: Date
    var health: RepositoryHealth
}

enum RepositoryHealth: String, Codable, CaseIterable {
    case strong
    case watch
    case attention
}

