import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import PSNProfileKit

final class RepositoryTests: XCTestCase {
    func testDataSurvivesReloadingTheStore() async throws {
        let file = temporaryFile()
        let store = ProfileStore(fileURL: file)
        try await store.setCurrentUser("JBruce2112")
        let repository = ProfileRepository(service: FakeService(result: try parsedGameList()), store: store)
        await repository.refreshProfileAndGames()

        let reloaded = ProfileStore(fileURL: file)
        let user = await reloaded.currentUser()
        let games = await reloaded.games(for: "jbruce2112")
        let profile = await reloaded.profile(for: "jbruce2112")
        XCTAssertEqual(user, "JBruce2112")
        XCTAssertEqual(games.count, 70)
        XCTAssertEqual(profile?.level, 246)
    }

    func testFailedRefreshKeepsCachedData() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.setCurrentUser("someone")
        try await store.save(try parsedGameList(), for: "someone")

        await ProfileRepository(service: FakeService(), store: store).refreshProfileAndGames()

        let games = await store.games(for: "someone")
        XCTAssertEqual(games.count, 70)
    }

    func testNewestOrderComesFirstAndOlderGamesStay() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        var result = try parsedGameList()
        let all = result.games
        try await store.save(result, for: "someone")

        result.games = [all[2], all[0]]
        try await store.save(result, for: "someone")

        let games = await store.games(for: "someone")
        XCTAssertEqual(games.count, 70)
        XCTAssertEqual(games.prefix(3).map(\.id), [all[2].id, all[0].id, all[1].id])
    }

    func testAccountsAreKeptApart() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.save(try parsedGameList(), for: "first")
        let games = await store.games(for: "second")
        XCTAssertTrue(games.isEmpty)
    }

    @MainActor
    func testGameListStates() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        let failing = GameListModel(repository: ProfileRepository(service: FakeService(), store: store))

        await failing.load()
        XCTAssertEqual(failing.state, .empty("Please enter a PSN ID on the Account tab to see your progress."))

        try await store.setCurrentUser("someone")
        await failing.load()
        XCTAssertEqual(failing.state, .empty("Couldn't load games for someone from PSNProfiles.com"))

        let noGames = ProfileAndGames(profile: try parsedGameList().profile, games: [])
        let none = GameListModel(repository: ProfileRepository(service: FakeService(result: noGames), store: store))
        await none.load()
        XCTAssertEqual(none.state, .empty("Couldn't find any games for someone on PSNProfiles.com"))

        let working = GameListModel(repository: ProfileRepository(
            service: FakeService(result: try parsedGameList()), store: store
        ))
        await working.load()
        guard case .games(let rows) = working.state else { return XCTFail("expected games") }
        XCTAssertEqual(rows.count, 70)
    }

    @MainActor
    func testTrophyListAndAccountSwitching() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        let trophies = try Scraper().trophies(html: fixture("trophylist-zerodawn"))
        let repository = ProfileRepository(
            service: FakeService(result: try parsedGameList(), trophyList: trophies), store: store
        )

        let account = SwitchAccountModel(repository: repository)
        let blank = await account.switchAccount(to: "   ")
        XCTAssertFalse(blank)
        let switched = await account.switchAccount(to: " someone ")
        XCTAssertTrue(switched)
        XCTAssertEqual(account.currentUser, "someone")

        let list = TrophyListModel(gameId: "game", repository: repository)
        await list.load()
        guard case .trophies(let rows) = list.state else { return XCTFail("expected trophies") }
        XCTAssertEqual(rows.count, 79)

        let profile = ProfileModel(repository: repository)
        await profile.load()
        XCTAssertEqual(profile.summary?.heading, "jbruce2112")
    }

    @MainActor
    func testRefusedRequestsShowAsErrors() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [RefusingProtocol.self]
        let service = ScrapingProfileService(
            fetcher: WebPageFetcher(session: URLSession(configuration: configuration))
        )
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.setCurrentUser("someone")
        let repository = ProfileRepository(service: service, store: store)

        let games = GameListModel(repository: repository)
        await games.load()
        XCTAssertEqual(games.state, .empty("Couldn't load games for someone from PSNProfiles.com"))

        let trophies = TrophyListModel(gameId: "game", repository: repository)
        await trophies.load()
        XCTAssertEqual(trophies.state, .failed("Couldn't load trophies from PSNProfiles.com"))

        let profile = ProfileModel(repository: repository)
        await profile.load()
        XCTAssertEqual(profile.errorMessage, "Couldn't load your profile from PSNProfiles.com")
    }

    func testRowAndProfileText() throws {
        let result = try parsedGameList()
        let row = ListRow(game: result.games[0])
        XCTAssertEqual(row.description, "0 Platinum, 1 Gold, 3 Silver, 31 Bronze")
        XCTAssertEqual(row.trailingText, "61%")
        XCTAssertFalse(row.highlighted)

        let summary = ProfileSummary(profile: result.profile)
        XCTAssertEqual(summary.subheading, "19 Platinum, 70 Gold, 218 Silver, 1,142 Bronze")
        XCTAssertEqual(summary.stats.map(\.value), ["70", "38.80%", "14", "1,748", "629,214", "202,971", "246"])
    }

    func testImagesAreServedFromDiskAfterTheFirstDownload() async throws {
        let directory = temporaryFile().deletingLastPathComponent()
        let url = URL(string: "https://example.com/a.png")!

        let online = ImageStore(directory: directory) { _ in Data([1, 2, 3]) }
        _ = try await online.data(for: url)

        let offline = ImageStore(directory: directory) { _ in throw URLError(.notConnectedToInternet) }
        let data = try await offline.data(for: url)
        XCTAssertEqual(data, Data([1, 2, 3]))
    }
}
