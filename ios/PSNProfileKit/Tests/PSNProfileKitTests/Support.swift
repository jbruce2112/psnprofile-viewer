import Foundation
import XCTest
@testable import PSNProfileKit

struct FakeProvider: ProfileDataProvider {
    var result: ProfileAndGames?
    var trophyList: [Trophy]?

    func profileAndGames(psnId: String) async throws -> ProfileAndGames {
        guard let result else { throw URLError(.notConnectedToInternet) }
        return result
    }

    func trophies(gameId: String, psnId: String) async throws -> [Trophy] {
        guard let trophyList else { throw URLError(.notConnectedToInternet) }
        return trophyList
    }
}

func temporaryFile() -> URL {
    FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
        .appendingPathComponent("profile.json")
}

/// A saved store with made-up data for the PSN ID "someone". CI also uses it for screenshots.
let savedProfileURL = Bundle.module.url(
    forResource: "saved-profile", withExtension: "json", subdirectory: "Fixtures"
)!

func savedProfile() async throws -> ProfileAndGames {
    let store = ProfileStore(fileURL: savedProfileURL)
    let profile = await store.profile(for: "someone")
    return ProfileAndGames(profile: try XCTUnwrap(profile), games: await store.games(for: "someone"))
}
