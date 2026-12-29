import Foundation

/// One row of the game list or the trophy list.
public struct ListRow: Equatable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var secondary: String?
    public var description: String
    public var imageURL: URL
    public var trailingText: String
    public var highlighted: Bool
}

public struct Stat: Equatable, Identifiable, Sendable {
    public var label: String
    public var value: String

    public var id: String { label }
}

public struct ProfileSummary: Equatable, Sendable {
    public var heading: String
    public var imageURL: URL
    public var subheading: String
    public var stats: [Stat]
}

extension ListRow {
    public init(game: Game) {
        var counts: [(Int, String)] = []
        if let platinum = game.platinum { counts.append((platinum, "Platinum")) }
        counts += [(game.gold, "Gold"), (game.silver, "Silver"), (game.bronze, "Bronze")]

        self.init(
            id: game.id,
            title: game.name,
            secondary: game.platform,
            description: trophyCounts(counts),
            imageURL: game.coverURL,
            trailingText: "\(Int(game.completionPercent))%",
            highlighted: game.platinum == 1 || game.earnedTrophies == game.totalTrophies
        )
    }

    public init(trophy: Trophy) {
        self.init(
            id: trophy.id,
            title: trophy.name,
            secondary: nil,
            description: trophy.description,
            imageURL: trophy.imageURL,
            trailingText: trophy.grade,
            highlighted: trophy.earned
        )
    }
}

extension ProfileSummary {
    public init(profile: Profile) {
        self.init(
            heading: profile.psnId,
            imageURL: profile.avatarURL,
            subheading: trophyCounts([
                (profile.totalPlatinum, "Platinum"),
                (profile.totalGold, "Gold"),
                (profile.totalSilver, "Silver"),
                (profile.totalBronze, "Bronze")
            ]),
            stats: [
                Stat(label: "Games Played", value: String(profile.gamesPlayed)),
                Stat(label: "Overall Completion", value: String(format: "%.2f%%", profile.completionPercent)),
                Stat(label: "Completed Games", value: grouped(profile.completedGames)),
                Stat(label: "Unearned Trophies", value: grouped(profile.unearnedTrophies)),
                profile.worldRank.map { Stat(label: "World Rank", value: grouped($0)) },
                profile.countryRank.map { Stat(label: "Country Rank", value: grouped($0)) },
                Stat(label: "PSN Level", value: String(profile.level))
            ].compactMap { $0 }
        )
    }
}

private func trophyCounts(_ counts: [(Int, String)]) -> String {
    counts.map { "\(grouped($0.0)) \($0.1)" }.joined(separator: ", ")
}

private func grouped(_ value: Int) -> String {
    value.formatted(.number)
}
