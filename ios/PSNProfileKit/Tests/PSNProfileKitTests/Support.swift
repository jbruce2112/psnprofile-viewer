import Foundation
@testable import PSNProfileKit

func fixture(_ name: String) throws -> String {
    let url = Bundle.module.url(forResource: name, withExtension: "html", subdirectory: "Fixtures")!
    return try String(contentsOf: url, encoding: .utf8)
}

struct FakeService: ProfileService {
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

func parsedGameList() throws -> ProfileAndGames {
    try Scraper().profileAndGames(html: fixture("gamelist"))
}
