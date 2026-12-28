import Foundation
import SwiftSoup

public enum ScraperError: Error, Equatable {
    /// The page is not a profile page (unknown PSN ID, bot check, or a changed layout).
    case notAProfilePage
}

/// Parses PSNProfiles HTML. The selectors match the Android app's PSNProfileScraperImpl.
public struct Scraper: Sendable {
    public init() {}

    public func profileAndGames(html: String) throws -> ProfileAndGames {
        let doc = try SwiftSoup.parse(html)
        let username = try doc.select("span.username").text().trimmingCharacters(in: .whitespaces)
        let avatar = try doc.select("div.avatar div img").attr("src")
        let stats = try doc.select("span.stat.grow").array().map { $0.ownText() }

        guard !username.isEmpty, let avatarURL = URL(string: avatar), stats.count >= 5 else {
            throw ScraperError.notAProfilePage
        }

        let levelProgress = try doc.select("div.progress-bar.level div")
            .attr("style")
            .replacingOccurrences(of: "width: ", with: "")
            .replacingOccurrences(of: "%;", with: "")

        let profile = Profile(
            psnId: username,
            level: int(try doc.select("li.icon-sprite.level").text()),
            avatarURL: avatarURL,
            levelProgressPercent: double(levelProgress),
            totalTrophies: int(try doc.select("li.total").text()),
            totalPlatinum: int(try doc.select("li.platinum").text()),
            totalGold: int(try doc.select("li.gold").text()),
            totalSilver: int(try doc.select("li.silver").text()),
            totalBronze: int(try doc.select("li.bronze").text()),
            gamesPlayed: int(stats[0]),
            completedGames: int(stats[1]),
            completionPercent: double(stats[2]),
            unearnedTrophies: int(stats[3]),
            trophiesPerDay: double(stats[4]),
            worldRank: int(try doc.select("span.rank.stat a").first()?.ownText() ?? ""),
            countryRank: int(try doc.select("span.country-rank.stat a").first()?.ownText() ?? "")
        )

        let games = try doc.select("#gamesTable tr").array().compactMap(parseGame)
        return ProfileAndGames(profile: profile, games: games)
    }

    public func trophies(html: String) throws -> [Trophy] {
        let doc = try SwiftSoup.parse(html)
        return try doc.select("#content table.zebra tr").array().compactMap(parseTrophy)
    }

    private func parseGame(_ row: Element) throws -> Game? {
        let title = try row.select("a.title")
        let components = try title.attr("href").split(separator: "/")
        guard components.count > 1,
              let coverURL = URL(string: try row.select("picture.game img").attr("src"))
        else { return nil }

        let platform = try row.select("span.tag.platform").array()
            .map { try $0.text() }
            .joined(separator: ", ")

        let platinumClass = try row.select("img.icon-sprite").attr("class")
        let platinum: Int? = platinumClass.contains("completion")
            ? nil
            : (platinumClass.hasSuffix("earned") ? 1 : 0)

        // Spans are: gold icon, gold, silver icon, silver, bronze icon, bronze, completion.
        let counts = try row.select("div.trophy-count div span").array().map { try $0.text() }
        let bold = try row.select("div.small-info b").array().map { try $0.text() }
        guard counts.count > 6, let earned = bold.first else { return nil }

        let allEarned = try row.select("div.small-info").first()?.text().hasPrefix("All") ?? false
        let total = allEarned ? earned : (bold.count > 1 ? bold[1] : "")

        return Game(
            id: String(components[1]),
            name: try title.text(),
            coverURL: coverURL,
            platform: platform,
            platinum: platinum,
            gold: int(counts[1]),
            silver: int(counts[3]),
            bronze: int(counts[5]),
            completionPercent: double(counts[6]),
            earnedTrophies: int(earned),
            totalTrophies: int(total)
        )
    }

    private func parseTrophy(_ row: Element) throws -> Trophy? {
        guard let title = try row.select("td a.title").first(),
              let imageURL = URL(string: try row.select("td a picture img").attr("src"))
        else { return nil }

        return Trophy(
            name: title.ownText(),
            description: title.parent()?.ownText() ?? "",
            grade: try row.select("td:last-child span img").attr("title"),
            imageURL: imageURL,
            earned: row.hasClass("completed")
        )
    }

    private func int(_ text: String) -> Int {
        Int(clean(text)) ?? 0
    }

    private func double(_ text: String) -> Double {
        Double(clean(text)) ?? 0
    }

    private func clean(_ text: String) -> String {
        text.replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "%", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
