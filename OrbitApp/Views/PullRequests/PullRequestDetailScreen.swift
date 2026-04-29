import SwiftUI

struct PullRequestDetailScreen: View {
    var pullRequest: PullRequest

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                OrbitCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            StatusPill(text: pullRequest.checkState.title, color: pullRequest.checkState.color)
                            StatusPill(text: pullRequest.reviewState.title, color: OrbitTheme.info)
                        }
                        Text(pullRequest.title)
                            .font(.title2.bold())
                            .foregroundStyle(OrbitTheme.text)
                        Text("\(pullRequest.repository) #\(pullRequest.number) by \(pullRequest.author)")
                            .foregroundStyle(OrbitTheme.muted)
                    }
                }

                OrbitCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Change Risk")
                            .font(.headline)
                            .foregroundStyle(OrbitTheme.text)
                        HStack {
                            MetricColumn(title: "Files", value: "\(pullRequest.changedFiles)")
                            MetricColumn(title: "Added", value: "+\(pullRequest.additions)")
                            MetricColumn(title: "Deleted", value: "-\(pullRequest.deletions)")
                            MetricColumn(title: "Score", value: "\(pullRequest.impactScore)")
                        }
                    }
                }

                OrbitCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Timeline")
                            .font(.headline)
                            .foregroundStyle(OrbitTheme.text)
                        ForEach(pullRequest.timeline) { item in
                            HStack(alignment: .top, spacing: 10) {
                                Circle()
                                    .fill(OrbitTheme.accent)
                                    .frame(width: 8, height: 8)
                                    .padding(.top, 6)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.message)
                                        .foregroundStyle(OrbitTheme.text)
                                    Text("\(item.actor) - \(item.occurredAt.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption)
                                        .foregroundStyle(OrbitTheme.muted)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(OrbitTheme.background)
        .navigationTitle("Pull Request")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MetricColumn: View {
    var title: String
    var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.headline)
                .foregroundStyle(OrbitTheme.text)
            Text(title)
                .font(.caption)
                .foregroundStyle(OrbitTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

