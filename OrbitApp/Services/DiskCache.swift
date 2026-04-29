import Foundation

actor DiskCache {
    private let fileManager: FileManager
    private let cacheURL: URL
    private let ttl: TimeInterval

    init(fileManager: FileManager = .default, baseURL: URL? = nil, ttl: TimeInterval = 60 * 5) {
        self.fileManager = fileManager
        self.ttl = ttl
        let base = baseURL
            ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        self.cacheURL = base.appending(path: "Orbit/dashboard-cache.json")
    }

    func save(_ snapshot: DashboardSnapshot) throws {
        let envelope = CachedSnapshot(snapshot: snapshot, cachedAt: Date(), ttl: ttl)
        let data = try JSONEncoder.orbit.encode(envelope)
        try fileManager.createDirectory(at: cacheURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: cacheURL, options: [.atomic])
    }

    func loadSnapshot() throws -> CachedSnapshot {
        guard fileManager.fileExists(atPath: cacheURL.path) else {
            throw OrbitError.cacheMiss
        }

        let data = try Data(contentsOf: cacheURL)
        return try JSONDecoder.orbit.decode(CachedSnapshot.self, from: data)
    }
}

struct CachedSnapshot: Codable, Equatable {
    var snapshot: DashboardSnapshot
    var cachedAt: Date
    var ttl: TimeInterval

    var isFresh: Bool {
        Date().timeIntervalSince(cachedAt) < ttl
    }
}

extension JSONEncoder {
    static var orbit: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var orbit: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
