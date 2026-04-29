import XCTest
@testable import Orbit

final class DiskCacheTests: XCTestCase {
    func testCacheRoundTripsSnapshot() async throws {
        let cache = DiskCache(baseURL: FileManager.default.temporaryDirectory.appending(path: UUID().uuidString))

        try await cache.save(SampleData.snapshot)
        let cached = try await cache.loadSnapshot()

        XCTAssertEqual(cached.snapshot.profile.login, SampleData.snapshot.profile.login)
        XCTAssertTrue(cached.isFresh)
    }
}

