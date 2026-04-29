import Foundation

protocol GitHubServing: Sendable {
    func dashboardSnapshot() async throws -> DashboardSnapshot
    func pullRequestDetail(id: String) async throws -> PullRequest
}

enum OrbitMode: String, CaseIterable, Identifiable {
    case demo
    case live

    var id: String { rawValue }
}

enum OrbitError: LocalizedError, Equatable {
    case missingToken
    case invalidResponse
    case cacheMiss
    case graphQLError(String)

    var errorDescription: String? {
        switch self {
        case .missingToken:
            return "Add a GitHub token in Settings to use live mode."
        case .invalidResponse:
            return "GitHub returned a response Orbit could not read."
        case .cacheMiss:
            return "No cached dashboard is available."
        case .graphQLError(let message):
            return message
        }
    }
}

