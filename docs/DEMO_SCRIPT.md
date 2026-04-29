# Recruiter Demo Script

1. Launch Orbit in demo mode.
2. Point out the review queue: urgency, CI state, repository, labels, and requested-review metadata.
3. Open a pull request detail and show the timeline, status checks, changed files, and reviewer state.
4. Return to the dashboard and explain the activity heatmap and weekly trend.
5. Toggle between demo and live GitHub mode in Settings.
6. Discuss the architecture: protocol-backed providers, actor-isolated store, disk cache, SwiftUI view models, and widget snapshot.

Recommended technical talking points:

- GraphQL avoids over-fetching and lets the dashboard gather cross-resource data in a single operation.
- Actor isolation protects cache mutation and refresh ordering.
- Demo mode is not throwaway; it uses the same model contract as production data.
- The app is designed for responsible API usage with TTLs, cache metadata, and retry boundaries.

