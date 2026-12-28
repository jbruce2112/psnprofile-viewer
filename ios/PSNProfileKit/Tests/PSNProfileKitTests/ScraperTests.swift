import XCTest
@testable import PSNProfileKit

/// The same expectations as the Android app's PSNProfileScraperTest.
final class ScraperTests: XCTestCase {
    func testProfile() throws {
        let profile = try parsedGameList().profile
        XCTAssertEqual(profile.psnId, "jbruce2112")
        XCTAssertEqual(profile.level, 246)
        XCTAssertEqual(profile.levelProgressPercent, 6, accuracy: 0.001)
        XCTAssertEqual(profile.avatarURL.absoluteString, "https://i.psnprofiles.com/avatars/m/Gf53ede390.png")
        XCTAssertEqual(profile.totalTrophies, 1449)
        XCTAssertEqual(profile.totalPlatinum, 19)
        XCTAssertEqual(profile.totalGold, 70)
        XCTAssertEqual(profile.totalSilver, 218)
        XCTAssertEqual(profile.totalBronze, 1142)
        XCTAssertEqual(profile.gamesPlayed, 70)
        XCTAssertEqual(profile.completedGames, 14)
        XCTAssertEqual(profile.completionPercent, 38.8, accuracy: 0.001)
        XCTAssertEqual(profile.unearnedTrophies, 1748)
        XCTAssertEqual(profile.trophiesPerDay, 0.52, accuracy: 0.001)
        XCTAssertEqual(profile.worldRank, 629214)
        XCTAssertEqual(profile.countryRank, 202971)
    }

    func testGames() throws {
        let games = try parsedGameList().games
        let named = { (name: String) in try XCTUnwrap(games.first { $0.name == name }) }

        XCTAssertEqual(games.count, 70)
        XCTAssertEqual(games[0].name, "Killzone: Mercenary")
        XCTAssertEqual(games[0].platform, "Vita")
        XCTAssertEqual(games[0].id, "2111-killzone-mercenary")
        XCTAssertEqual(try named("Guacamelee!").platform, "PS3, Vita")
        XCTAssertNil(try named("Galaga Legions DX").platinum)
        XCTAssertEqual(try named("Guacamelee!").platinum, 0)
        XCTAssertEqual(try named("Cat Quest").platinum, 1)
        XCTAssertEqual(try named("inFamous Second Son").gold, 2)
        XCTAssertEqual(try named("inFamous Second Son").silver, 11)
        XCTAssertEqual(try named("inFamous Second Son").bronze, 34)
        XCTAssertEqual(try named("Taco Master").completionPercent, 16, accuracy: 0.001)
        XCTAssertEqual(try named("Cat Quest").earnedTrophies, 23)
        XCTAssertEqual(try named("Cat Quest").totalTrophies, 23)
        XCTAssertEqual(try named("Taco Master").totalTrophies, 34)
    }

    func testTrophies() throws {
        let trophies = try Scraper().trophies(html: fixture("trophylist-zerodawn"))

        XCTAssertEqual(trophies.count, 79)
        XCTAssertEqual(trophies[0].name, "All trophies obtained")
        XCTAssertEqual(trophies[0].description, "Obtained all Horizon Zero Dawn trophies.")
        XCTAssertEqual(trophies[0].grade, "Platinum")
        XCTAssertEqual(
            trophies[0].imageURL.absoluteString,
            "https://i.psnprofiles.com/games/1b7ae5/trophies/1S848de1.png"
        )
        XCTAssertTrue(trophies[0].earned)
        XCTAssertFalse(try XCTUnwrap(trophies.first { $0.name == "New Game+ Completed" }).earned)
    }

    func testOtherPagesAreRejected() {
        XCTAssertThrowsError(try Scraper().profileAndGames(html: "<html><body>Just a moment...</body></html>")) {
            XCTAssertEqual($0 as? ScraperError, .notAProfilePage)
        }
    }

    func testPageURLs() {
        let fetcher = WebPageFetcher()
        XCTAssertEqual(
            fetcher.url(for: ["trophies", "6915-cat-quest", "someone"]).absoluteString,
            "https://psnprofiles.com/trophies/6915-cat-quest/someone"
        )
    }
}
