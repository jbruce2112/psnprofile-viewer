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
    public var worldRank: Int
    public var countryRank: Int
}

public struct Game: Codable, Equatable, Identifiable, Sendable {
    /// The PSNProfiles slug, e.g. "2111-killzone-mercenary".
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
}

public struct Trophy: Codable, Equatable, Identifiable, Sendable {
    public var name: String
    public var description: String
    public var grade: String
    public var imageURL: URL
    public var earned: Bool

    public var id: String { name }
}

public struct ProfileAndGames: Equatable, Sendable {
    public var profile: Profile
    public var games: [Game]
}
