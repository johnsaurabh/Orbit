# Orbit

Orbit is a native iOS GitHub intelligence dashboard built to show production-grade iOS engineering depth: GraphQL networking, actor-isolated state, offline cache, SwiftUI dashboards, widgets, testable services, and a polished recruiter-facing architecture story.

The app runs in **demo mode** out of the box and can be connected to the real GitHub GraphQL API by adding a token in Settings.

## Product

Orbit gives developers a command center for their GitHub life:

- Review queue grouped by urgency, repository, and CI state
- Contribution heatmap and weekly activity trend
- Repository health overview with issue, PR, star, and language signals
- Live-style event feed for mentions, assignments, merges, and failed checks
- Offline-first dashboard with stale-data indicators
- Widget-ready snapshot for pending reviews and activity streak

## Why This Impresses

This is intentionally shaped like a real app, not a weekend screen clone:

- `GitHubGraphQLClient` uses typed operations, async/await, retries, and typed decoding
- `DashboardStore` is an actor, keeping refresh and cache mutation isolated
- `DiskCache` stores dashboard snapshots with TTL metadata
- View models are `@MainActor`, small, and testable
- Demo mode and live mode share the same `GitHubServing` protocol
- Swift Charts and custom SwiftUI grids are used for dense, useful data
- Widget source is included for a second app target

## Structure

```text
Orbit
  OrbitApp
    App
    DesignSystem
    Models
    Services
    ViewModels
    Views
  OrbitWidget
  OrbitTests
  docs
```

## Build on macOS

This repository includes an XcodeGen spec because this environment does not include Xcode.

```bash
brew install xcodegen
cd Orbit
xcodegen generate
open Orbit.xcodeproj
```

Then run the `Orbit` scheme on an iOS 17+ simulator.

## Live GitHub Mode

Create a fine-grained GitHub token with read access for repositories, issues, pull requests, and notifications. Paste it into Orbit Settings. The demo provider remains available so reviewers can use the app without credentials.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Recruiter Demo Script](docs/DEMO_SCRIPT.md)
- [GitHub GraphQL Notes](docs/GITHUB_GRAPHQL.md)

