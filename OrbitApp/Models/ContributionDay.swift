import Foundation

struct ContributionDay: Identifiable, Codable, Equatable {
    var id: String { date.ISO8601Format() }
    var date: Date
    var count: Int
}

struct ActivityEvent: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var subtitle: String
    var repository: String
    var kind: ActivityKind
    var occurredAt: Date
}

enum ActivityKind: String, Codable, CaseIterable {
    case review
    case merge
    case mention
    case issue
    case check
}

