import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public protocol ProfileService: Sendable {
    func profileAndGames(psnId: String) async throws -> ProfileAndGames
    func trophies(gameId: String, psnId: String) async throws -> [Trophy]
}

/// Returns the HTML of a PSNProfiles page, addressed by its path components.
public protocol PageFetching: Sendable {
    func page(_ pathComponents: [String]) async throws -> String
}

public struct WebPageFetcher: PageFetching {
    private let baseURL: URL
    private let session: URLSession

    public init(baseURL: URL = URL(string: "https://psnprofiles.com")!, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    public func url(for pathComponents: [String]) -> URL {
        pathComponents.reduce(baseURL) { $0.appendingPathComponent($1) }
    }

    public func page(_ pathComponents: [String]) async throws -> String {
        let (data, response) = try await session.data(from: url(for: pathComponents))
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return String(decoding: data, as: UTF8.self)
    }
}

public struct ScrapingProfileService: ProfileService {
    private let fetcher: PageFetching
    private let scraper = Scraper()

    public init(fetcher: PageFetching = WebPageFetcher()) {
        self.fetcher = fetcher
    }

    public func profileAndGames(psnId: String) async throws -> ProfileAndGames {
        try scraper.profileAndGames(html: await fetcher.page([psnId]))
    }

    public func trophies(gameId: String, psnId: String) async throws -> [Trophy] {
        try scraper.trophies(html: await fetcher.page(["trophies", gameId, psnId]))
    }
}
