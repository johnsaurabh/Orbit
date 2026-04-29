import Foundation

actor DashboardStore {
    private let cache: DiskCache
    private let demoService: GitHubServing
    private let liveService: GitHubServing
    private var inMemorySnapshot: DashboardSnapshot?

    init(cache: DiskCache, demoService: GitHubServing, liveService: GitHubServing) {
        self.cache = cache
        self.demoService = demoService
        self.liveService = liveService
    }

    func snapshot(mode: OrbitMode, policy: RefreshPolicy) async throws -> DashboardSnapshot {
        if policy == .cacheFirst, let snapshot = inMemorySnapshot {
            return snapshot
        }

        if policy == .cacheFirst, let cached = try? await cache.loadSnapshot(), cached.isFresh {
            inMemorySnapshot = cached.snapshot
            return cached.snapshot
        }

        let provider = mode == .demo ? demoService : liveService
        let snapshot = try await provider.dashboardSnapshot()
        inMemorySnapshot = snapshot
        try await cache.save(snapshot)
        return snapshot
    }

    func cachedSnapshot() async throws -> DashboardSnapshot {
        if let inMemorySnapshot {
            return inMemorySnapshot
        }

        let cached = try await cache.loadSnapshot()
        inMemorySnapshot = cached.snapshot
        return cached.snapshot
    }
}

enum RefreshPolicy: Equatable {
    case cacheFirst
    case networkOnly
}
