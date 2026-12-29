import Foundation

public struct Profile: Codable, Equatable, Sendable {
    public var psnId: String
    public var level: Int
    public var avatarURL: URL
    public var levelProgressPercent: Double
    public var totalTrophies: Int
    public var totalPlatinum: Int
    public var totalGold: Int
    public var totalSilver: Int
    public var totalBronze: Int
    public var gamesPlayed: Int
    public var completedGames: Int
    public var completionPercent: Double
    public var unearnedTrophies: Int
    public var trophiesPerDay: Double
    /// nil when the data provider has no rankings.
    public var worldRank: Int?
    public var countryRank: Int?

    public init(
        psnId: String,
        level: Int,
        avatarURL: URL,
        levelProgressPercent: Double,
        totalTrophies: Int,
        totalPlatinum: Int,
        totalGold: Int,
        totalSilver: Int,
        totalBronze: Int,
        gamesPlayed: Int,
        completedGames: Int,
        completionPercent: Double,
        unearnedTrophies: Int,
        trophiesPerDay: Double,
        worldRank: Int? = nil,
        countryRank: Int? = nil
    ) {
        self.psnId = psnId
        self.level = level
        self.avatarURL = avatarURL
        self.levelProgressPercent = levelProgressPercent
        self.totalTrophies = totalTrophies
        self.totalPlatinum = totalPlatinum
        self.totalGold = totalGold
        self.totalSilver = totalSilver
        self.totalBronze = totalBronze
        self.gamesPlayed = gamesPlayed
        self.completedGames = completedGames
        self.completionPercent = completionPercent
        self.unearnedTrophies = unearnedTrophies
        self.trophiesPerDay = trophiesPerDay
        self.worldRank = worldRank
        self.countryRank = countryRank
    }
}

public struct Game: Codable, Equatable, Identifiable, Sendable {
    /// Any stable ID from the data provider. It is passed back to load the trophies.
    public var id: String
    public var name: String
    public var coverURL: URL
    public var platform: String
    /// nil when the game has no platinum, otherwise 0 (unearned) or 1 (earned).
    public var platinum: Int?
    public var gold: Int
    public var silver: Int
    public var bronze: Int
    public var completionPercent: Double
    public var earnedTrophies: Int
    public var totalTrophies: Int

    public init(
        id: String,
        name: String,
        coverURL: URL,
        platform: String,
        platinum: Int?,
        gold: Int,
        silver: Int,
        bronze: Int,
        completionPercent: Double,
        earnedTrophies: Int,
        totalTrophies: Int
    ) {
        self.id = id
        self.name = name
        self.coverURL = coverURL
        self.platform = platform
        self.platinum = platinum
        self.gold = gold
        self.silver = silver
        self.bronze = bronze
        self.completionPercent = completionPercent
        self.earnedTrophies = earnedTrophies
        self.totalTrophies = totalTrophies
    }
}

public struct Trophy: Codable, Equatable, Identifiable, Sendable {
    public var name: String
    public var description: String
    public var grade: String
    public var imageURL: URL
    public var earned: Bool

    public var id: String { name }

    public init(
        name: String,
        description: String,
        grade: String,
        imageURL: URL,
        earned: Bool
    ) {
        self.name = name
        self.description = description
        self.grade = grade
        self.imageURL = imageURL
        self.earned = earned
    }
}

public struct ProfileAndGames: Equatable, Sendable {
    public var profile: Profile
    public var games: [Game]

    public init(
        profile: Profile,
        games: [Game]
    ) {
        self.profile = profile
        self.games = games
    }
}
