import Foundation

struct PullRequest: Identifiable, Codable, Equatable {
    var id: String
    var number: Int
    var title: String
    var repository: String
    var author: String
    var url: URL
    var createdAt: Date
    var updatedAt: Date
    var labels: [String]
    var additions: Int
    var deletions: Int
    var changedFiles: Int
    var checkState: CheckState
    var reviewState: ReviewState
    var timeline: [TimelineItem]

    var impactScore: Int {
        changedFiles * 3 + labels.count * 2 + (checkState == .failing ? 20 : 0)
    }
}

enum CheckState: String, Codable, CaseIterable {
    case passing
    case pending
    case failing
    case unknown
}

enum ReviewState: String, Codable, CaseIterable {
    case requested
    case approved
    case changesRequested
    case commented
    case none
}

struct TimelineItem: Identifiable, Codable, Equatable {
    var id: String
    var kind: TimelineKind
    var actor: String
    var message: String
    var occurredAt: Date
}

enum TimelineKind: String, Codable {
    case opened
    case reviewRequested
    case checkRun
    case comment
    case merged
}

