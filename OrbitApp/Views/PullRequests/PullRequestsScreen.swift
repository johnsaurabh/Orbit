import SwiftUI

struct PullRequestsScreen: View {
    @ObservedObject var viewModel: PullRequestsViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                OrbitTheme.background.ignoresSafeArea()
                List {
                    Section {
                        Picker("Review state", selection: $viewModel.selectedState) {
                            Text("All").tag(ReviewState?.none)
                            ForEach(ReviewState.allCases, id: \.self) { state in
                                Text(state.title).tag(Optional(state))
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(OrbitTheme.background)
                    }

                    ForEach(viewModel.filteredPullRequests) { pullRequest in
                        NavigationLink {
                            PullRequestDetailScreen(pullRequest: pullRequest)
                        } label: {
                            PullRequestRow(pullRequest: pullRequest, insight: viewModel.insight(for: pullRequest))
                        }
                        .listRowBackground(OrbitTheme.surface)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Review Queue")
            .searchable(text: $viewModel.searchText, prompt: "Search PRs or repositories")
            .task { await viewModel.refresh() }
            .refreshable { await viewModel.refresh() }
        }
    }
}

private struct PullRequestRow: View {
    var pullRequest: PullRequest
    var insight: ReviewInsight?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("#\(pullRequest.number)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(OrbitTheme.muted)
                Text(pullRequest.repository)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(OrbitTheme.accent)
                Spacer()
                StatusPill(text: pullRequest.checkState.title, color: pullRequest.checkState.color)
            }

            Text(pullRequest.title)
                .font(.headline)
                .foregroundStyle(OrbitTheme.text)

            if let insight {
                Label(insight.headline, systemImage: "scope")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(priorityColor(insight.priority))
            }

            HStack {
                Label("\(pullRequest.changedFiles)", systemImage: "doc.on.doc")
                Label("+\(pullRequest.additions)", systemImage: "plus")
                Label("-\(pullRequest.deletions)", systemImage: "minus")
                Spacer()
                Text(pullRequest.reviewState.title)
            }
            .font(.caption)
            .foregroundStyle(OrbitTheme.muted)
        }
        .padding(.vertical, 8)
    }

    private func priorityColor(_ priority: ReviewPriority) -> Color {
        switch priority {
        case .urgent: return OrbitTheme.danger
        case .elevated: return OrbitTheme.warning
        case .normal: return OrbitTheme.info
        case .low: return OrbitTheme.muted
        }
    }
}
