import Foundation

/// On-disk storage for offline use, kept separately for each PSN ID (case-insensitive).
public actor ProfileStore {
    private struct Account: Codable {
        var profile: Profile?
        var games: [Game] = []
        var trophies: [String: [Trophy]] = [:]
    }

    private struct Contents: Codable {
        var currentUser: String?
        var accounts: [String: Account] = [:]
    }

    private let fileURL: URL
    private var contents: Contents

    public init(fileURL: URL) {
        self.fileURL = fileURL
        let saved = try? Data(contentsOf: fileURL)
        contents = saved.flatMap { try? JSONDecoder().decode(Contents.self, from: $0) } ?? Contents()
    }

    public static func defaultFileURL() -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile.json")
    }

    public func currentUser() -> String? { contents.currentUser }

    public func setCurrentUser(_ psnId: String) throws {
        contents.currentUser = psnId
        try save()
    }

    public func profile(for psnId: String) -> Profile? { account(psnId).profile }

    public func games(for psnId: String) -> [Game] { account(psnId).games }

    public func trophies(gameId: String, for psnId: String) -> [Trophy] {
        account(psnId).trophies[gameId] ?? []
    }

    /// Keeps the order of the newest fetch. Games that dropped off the site's
    /// first page stay cached after them.
    public func save(_ result: ProfileAndGames, for psnId: String) throws {
        var account = account(psnId)
        let fresh = Set(result.games.map(\.id))
        account.profile = result.profile
        account.games = result.games + account.games.filter { !fresh.contains($0.id) }
        contents.accounts[psnId.lowercased()] = account
        try save()
    }

    public func save(_ trophies: [Trophy], gameId: String, for psnId: String) throws {
        var account = account(psnId)
        account.trophies[gameId] = trophies
        contents.accounts[psnId.lowercased()] = account
        try save()
    }

    private func account(_ psnId: String) -> Account {
        contents.accounts[psnId.lowercased()] ?? Account()
    }

    private func save() throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try JSONEncoder().encode(contents).write(to: fileURL, options: .atomic)
    }
}
