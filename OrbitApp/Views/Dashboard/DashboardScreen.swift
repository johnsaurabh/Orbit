import SwiftUI
import Charts

struct DashboardScreen: View {
    @ObservedObject var viewModel: DashboardViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                OrbitTheme.background.ignoresSafeArea()

                if let snapshot = viewModel.snapshot {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            ProfileHeader(snapshot: snapshot, isLoading: viewModel.isLoading) {
                                Task { await viewModel.refresh() }
                            }
                            MetricsGrid(metrics: snapshot.metrics)
                            ContributionHeatmap(days: snapshot.contributions)
                            ActivityTrendChart(days: snapshot.contributions)
                            EventFeed(events: snapshot.events)
                        }
                        .padding(16)
                    }
                } else {
                    ProgressView("Loading Orbit")
                        .tint(OrbitTheme.accent)
                        .foregroundStyle(OrbitTheme.text)
                }
            }
            .navigationTitle("Orbit")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await viewModel.bootstrap() }
            .refreshable { await viewModel.refresh() }
            .alert("Orbit could not refresh", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

private struct ProfileHeader: View {
    var snapshot: DashboardSnapshot
    var isLoading: Bool
    var refresh: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.profile.displayName)
                        .font(.title.bold())
                        .foregroundStyle(OrbitTheme.text)
                    Text("@\(snapshot.profile.login)")
                        .foregroundStyle(OrbitTheme.muted)
                    Text(snapshot.profile.bio)
                        .font(.subheadline)
                        .foregroundStyle(OrbitTheme.muted)
                }
                Spacer()
                Button(action: refresh) {
                    Image(systemName: isLoading ? "arrow.triangle.2.circlepath.circle" : "arrow.clockwise")
                        .font(.title3)
                }
                .buttonStyle(.borderedProminent)
                .tint(OrbitTheme.accent)
            }

            HStack {
                Label("\(snapshot.profile.followers)", systemImage: "person.2")
                Label("\(snapshot.profile.following)", systemImage: "arrow.left.arrow.right")
                Spacer()
                Text("Updated \(snapshot.generatedAt.formatted(date: .omitted, time: .shortened))")
            }
            .font(.caption)
            .foregroundStyle(OrbitTheme.muted)
        }
        .padding(18)
        .background(OrbitTheme.elevated)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct MetricsGrid: View {
    var metrics: DashboardMetrics

    private var items: [(String, Int, String, Color)] {
        [
            ("Reviews", metrics.pendingReviews, "checklist", OrbitTheme.warning),
            ("Open PRs", metrics.openPullRequests, "arrow.triangle.pull", OrbitTheme.info),
            ("Merged", metrics.mergedThisWeek, "arrow.merge", OrbitTheme.accent),
            ("Failing", metrics.failingChecks, "exclamationmark.triangle", OrbitTheme.danger),
            ("Streak", metrics.contributionStreak, "flame", OrbitTheme.accent)
        ]
    }

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 12)], spacing: 12) {
            ForEach(items, id: \.0) { item in
                OrbitCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Image(systemName: item.2)
                            .foregroundStyle(item.3)
                        Text("\(item.1)")
                            .font(.title2.bold())
                            .foregroundStyle(OrbitTheme.text)
                        Text(item.0)
                            .font(.caption)
                            .foregroundStyle(OrbitTheme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

private struct ContributionHeatmap: View {
    var days: [ContributionDay]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        OrbitCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Contribution Heatmap")
                    .font(.headline)
                    .foregroundStyle(OrbitTheme.text)
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(days) { day in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(color(for: day.count))
                            .aspectRatio(1, contentMode: .fit)
                            .accessibilityLabel("\(day.count) contributions")
                    }
                }
            }
        }
    }

    private func color(for count: Int) -> Color {
        switch count {
        case 0: return OrbitTheme.elevated
        case 1...3: return OrbitTheme.accent.opacity(0.35)
        case 4...8: return OrbitTheme.accent.opacity(0.65)
        default: return OrbitTheme.accent
        }
    }
}

private struct ActivityTrendChart: View {
    var days: [ContributionDay]

    var body: some View {
        OrbitCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Activity Trend")
                    .font(.headline)
                    .foregroundStyle(OrbitTheme.text)
                Chart(days) { day in
                    LineMark(x: .value("Date", day.date), y: .value("Contributions", day.count))
                        .foregroundStyle(OrbitTheme.accent)
                    AreaMark(x: .value("Date", day.date), y: .value("Contributions", day.count))
                        .foregroundStyle(OrbitTheme.accent.opacity(0.18))
                }
                .chartXAxis(.hidden)
                .frame(height: 180)
            }
        }
    }
}

private struct EventFeed: View {
    var events: [ActivityEvent]

    var body: some View {
        OrbitCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Live Feed")
                    .font(.headline)
                    .foregroundStyle(OrbitTheme.text)
                ForEach(events) { event in
                    HStack(spacing: 12) {
                        Image(systemName: icon(for: event.kind))
                            .foregroundStyle(OrbitTheme.accent)
                            .frame(width: 28, height: 28)
                            .background(OrbitTheme.accent.opacity(0.12))
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .foregroundStyle(OrbitTheme.text)
                            Text("\(event.repository) - \(event.subtitle)")
                                .font(.caption)
                                .foregroundStyle(OrbitTheme.muted)
                        }
                        Spacer()
                    }
                }
            }
        }
    }

    private func icon(for kind: ActivityKind) -> String {
        switch kind {
        case .review: return "text.badge.checkmark"
        case .merge: return "arrow.merge"
        case .mention: return "at"
        case .issue: return "exclamationmark.circle"
        case .check: return "checkmark.seal"
        }
    }
}
