import SwiftUI

struct RepositoriesScreen: View {
    @ObservedObject var viewModel: RepositoriesViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                OrbitTheme.background.ignoresSafeArea()
                List {
                    Section {
                        Picker("Health", selection: $viewModel.selectedHealth) {
                            Text("All").tag(RepositoryHealth?.none)
                            ForEach(RepositoryHealth.allCases, id: \.self) { health in
                                Text(health.title).tag(Optional(health))
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(OrbitTheme.background)
                    }

                    ForEach(viewModel.filteredRepositories) { repository in
                        RepositoryRow(repository: repository)
                            .listRowBackground(OrbitTheme.surface)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Repositories")
            .task { await viewModel.refresh() }
            .refreshable { await viewModel.refresh() }
        }
    }
}

private struct RepositoryRow: View {
    var repository: RepositorySummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(repository.nameWithOwner)
                    .font(.headline)
                    .foregroundStyle(OrbitTheme.text)
                Spacer()
                StatusPill(text: repository.health.title, color: repository.health.color)
            }
            Text(repository.description)
                .font(.subheadline)
                .foregroundStyle(OrbitTheme.muted)

            HStack {
                Label(repository.primaryLanguage, systemImage: "circle.fill")
                Label("\(repository.stars)", systemImage: "star")
                Label("\(repository.openPullRequests)", systemImage: "arrow.triangle.pull")
                Label("\(repository.openIssues)", systemImage: "exclamationmark.circle")
            }
            .font(.caption)
            .foregroundStyle(OrbitTheme.muted)
        }
        .padding(.vertical, 8)
    }
}
