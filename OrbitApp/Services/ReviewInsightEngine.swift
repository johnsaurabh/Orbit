import Foundation

struct ReviewInsight: Identifiable, Equatable {
    var id: String { pullRequestID }
    var pullRequestID: String
    var priority: ReviewPriority
    var headline: String
    var reasons: [String]
}

enum ReviewPriority: Int, Equatable, Comparable {
    case low = 0
    case normal = 1
    case elevated = 2
    case urgent = 3

    static func < (lhs: ReviewPriority, rhs: ReviewPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

struct ReviewInsightEngine {
    func insights(for pullRequests: [PullRequest]) -> [ReviewInsight] {
        pullRequests
            .map(insight)
            .sorted {
                if $0.priority == $1.priority {
                    return $0.reasons.count > $1.reasons.count
                }
                return $0.priority > $1.priority
            }
    }

    func insight(for pullRequest: PullRequest) -> ReviewInsight {
        var reasons: [String] = []
        var score = pullRequest.impactScore

        if pullRequest.checkState == .failing {
            score += 30
            reasons.append("Failing CI should be resolved before approval.")
        }

        if pullRequest.reviewState == .changesRequested {
            score += 20
            reasons.append("Previous review requested changes.")
        }

        if pullRequest.changedFiles >= 15 {
            score += 15
            reasons.append("Large file surface area needs careful regression review.")
        }

        if pullRequest.labels.contains(where: { $0.localizedCaseInsensitiveContains("concurrency") }) {
            score += 10
            reasons.append("Concurrency changes deserve focused race-condition review.")
        }

        let priority: ReviewPriority
        switch score {
        case 80...:
            priority = .urgent
        case 50..<80:
            priority = .elevated
        case 25..<50:
            priority = .normal
        default:
            priority = .low
        }

        let headline: String
        switch priority {
        case .urgent:
            headline = "Review before merge window"
        case .elevated:
            headline = "Needs focused review"
        case .normal:
            headline = "Normal review"
        case .low:
            headline = "Low-risk review"
        }

        return ReviewInsight(
            pullRequestID: pullRequest.id,
            priority: priority,
            headline: headline,
            reasons: reasons.isEmpty ? ["No elevated risk signals detected."] : reasons
        )
    }
}

