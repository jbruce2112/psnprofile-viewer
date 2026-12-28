import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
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

/// Answers every request with a 403, as PSNProfiles does when it blocks the app.
final class RefusingProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let response = HTTPURLResponse(url: request.url!, statusCode: 403, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocolDidFinishLoading(self)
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
