# Orbit Architecture

Orbit is split into simple vertical layers:

1. `Views` render SwiftUI screens and reusable components.
2. `ViewModels` expose screen state and route user actions.
3. `Services` own networking, cache, auth, and refresh coordination.
4. `Models` define the domain objects used by both demo and live data.

The central dependency is `GitHubServing`. `MockGitHubService` and `GitHubGraphQLClient` both conform to it, which keeps UI code independent from whether the app is using demo data or live GitHub data.

## Data Flow

```text
SwiftUI View
  -> @MainActor ViewModel
  -> DashboardStore actor
  -> GitHubServing
  -> GraphQL or Demo Provider
  -> DiskCache actor
```

`DashboardStore` serializes refreshes and cache updates. The UI can trigger refreshes freely without risking overlapping writes or stale responses winning a race.

## Offline Behavior

`DiskCache` persists the last `DashboardSnapshot` as JSON in Application Support. View models expose the cache age so the UI can show whether the dashboard is fresh, stale, or demo-backed.

## Testing Strategy

The unit tests cover:

- cache freshness policy
- dashboard aggregation
- mock service contract
- view model refresh state transitions
- GraphQL request construction

The app is intentionally written so more tests can be added without launching SwiftUI.

