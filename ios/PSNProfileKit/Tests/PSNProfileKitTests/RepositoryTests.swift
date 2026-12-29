import XCTest
@testable import PSNProfileKit

final class RepositoryTests: XCTestCase {
    func testDataSurvivesReloadingTheStore() async throws {
        let file = temporaryFile()
        let store = ProfileStore(fileURL: file)
        try await store.setCurrentUser("JBruce2112")
        let repository = ProfileRepository(provider: FakeProvider(result: try await savedProfile()), store: store)
        await repository.refreshProfileAndGames()

        let reloaded = ProfileStore(fileURL: file)
        let user = await reloaded.currentUser()
        let games = await reloaded.games(for: "jbruce2112")
        let profile = await reloaded.profile(for: "jbruce2112")
        XCTAssertEqual(user, "JBruce2112")
        XCTAssertEqual(games.count, 3)
        XCTAssertEqual(profile?.level, 246)
    }

    func testFailedRefreshKeepsCachedData() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.setCurrentUser("someone")
        try await store.save(try await savedProfile(), for: "someone")

        await ProfileRepository(provider: FakeProvider(), store: store).refreshProfileAndGames()

        let games = await store.games(for: "someone")
        XCTAssertEqual(games.count, 3)
    }

    func testNewestOrderComesFirstAndOlderGamesStay() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        var result = try await savedProfile()
        let all = result.games
        try await store.save(result, for: "someone")

        result.games = [all[2], all[0]]
        try await store.save(result, for: "someone")

        let games = await store.games(for: "someone")
        XCTAssertEqual(games.count, 3)
        XCTAssertEqual(games.prefix(3).map(\.id), [all[2].id, all[0].id, all[1].id])
    }

    func testAccountsAreKeptApart() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.save(try await savedProfile(), for: "first")
        let games = await store.games(for: "second")
        XCTAssertTrue(games.isEmpty)
    }

    @MainActor
    func testGameListStates() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        let failing = GameListModel(repository: ProfileRepository(provider: FakeProvider(), store: store))

        await failing.load()
        XCTAssertEqual(failing.state, .empty("Please enter a PSN ID on the Account tab to see your progress."))

        try await store.setCurrentUser("someone")
        await failing.load()
        XCTAssertEqual(failing.state, .empty("Couldn't load games for someone"))

        let noGames = ProfileAndGames(profile: try await savedProfile().profile, games: [])
        let none = GameListModel(repository: ProfileRepository(provider: FakeProvider(result: noGames), store: store))
        await none.load()
        XCTAssertEqual(none.state, .empty("Couldn't find any games for someone"))

        let working = GameListModel(repository: ProfileRepository(
            provider: FakeProvider(result: try await savedProfile()), store: store
        ))
        await working.load()
        guard case .games(let rows) = working.state else { return XCTFail("expected games") }
        XCTAssertEqual(rows.count, 3)
    }

    @MainActor
    func testTrophyListAndAccountSwitching() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        let trophies = await ProfileStore(fileURL: savedProfileURL).trophies(gameId: "game-1", for: "someone")
        let repository = ProfileRepository(
            provider: FakeProvider(result: try await savedProfile(), trophyList: trophies), store: store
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
        XCTAssertEqual(rows.count, 3)

        let profile = ProfileModel(repository: repository)
        await profile.load()
        XCTAssertEqual(profile.summary?.heading, "someone")
    }

    @MainActor
    func testFailuresShowAsErrors() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        try await store.setCurrentUser("someone")
        let repository = ProfileRepository(provider: FakeProvider(), store: store)

        let trophies = TrophyListModel(gameId: "game", repository: repository)
        await trophies.load()
        XCTAssertEqual(trophies.state, .failed("Couldn't load trophies"))

        let profile = ProfileModel(repository: repository)
        await profile.load()
        XCTAssertEqual(profile.errorMessage, "Couldn't load your profile")
    }

    @MainActor
    func testEveryScreenSaysWhenThereIsNoProvider() async throws {
        let store = ProfileStore(fileURL: temporaryFile())
        let repository = ProfileRepository(provider: nil, store: store)

        for user in [nil, "someone"] {
            if let user { try await store.setCurrentUser(user) }

            let games = GameListModel(repository: repository)
            await games.load()
            XCTAssertEqual(games.state, .empty(noProviderMessage))

            let trophies = TrophyListModel(gameId: "game", repository: repository)
            await trophies.load()
            XCTAssertEqual(trophies.state, .failed(noProviderMessage))

            let profile = ProfileModel(repository: repository)
            await profile.load()
            XCTAssertEqual(profile.errorMessage, noProviderMessage)
        }
    }

    @MainActor
    func testSavedDataStillShowsWithoutAProvider() async throws {
        let repository = ProfileRepository(provider: nil, store: ProfileStore(fileURL: savedProfileURL))

        let games = GameListModel(repository: repository)
        await games.load()
        guard case .games(let rows) = games.state else { return XCTFail("expected games") }
        XCTAssertEqual(rows.count, 3)
    }

    func testRanksAreLeftOutWhenTheProviderHasNone() async throws {
        var profile = try await savedProfile().profile
        profile.worldRank = nil
        profile.countryRank = nil
        XCTAssertEqual(
            ProfileSummary(profile: profile).stats.map(\.label),
            ["Games Played", "Overall Completion", "Completed Games", "Unearned Trophies", "PSN Level"]
        )
    }

    func testRowAndProfileText() async throws {
        let result = try await savedProfile()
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
