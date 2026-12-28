import Foundation
import Observation

@MainActor @Observable
public final class GameListModel {
    public enum State: Equatable {
        case loading
        case empty(String)
        case games([ListRow])
    }

    public private(set) var state: State = .loading
    private let repository: ProfileRepository

    public init(repository: ProfileRepository) {
        self.repository = repository
    }

    /// Shows cached games straight away, then refreshes them.
    public func load() async {
        await showCached(refreshing: true)
        let succeeded = await repository.refreshProfileAndGames()
        await showCached(refreshing: false, failed: !succeeded)
    }

    private func showCached(refreshing: Bool, failed: Bool = false) async {
        guard let psnId = await repository.store.currentUser() else {
            state = .empty("Please enter a PSN ID on the Account tab to see your progress.")
            return
        }
        let games = await repository.store.games(for: psnId)
        if !games.isEmpty {
            state = .games(games.map(ListRow.init(game:)))
        } else if refreshing {
            state = .loading
        } else if failed {
            state = .empty("Couldn't load games for \(psnId) from PSNProfiles.com")
        } else {
            state = .empty("Couldn't find any games for \(psnId) on PSNProfiles.com")
        }
    }
}

@MainActor @Observable
public final class TrophyListModel {
    public enum State: Equatable {
        case loading
        case trophies([ListRow])
    }

    public private(set) var state: State = .loading
    private let repository: ProfileRepository
    private let gameId: String

    public init(gameId: String, repository: ProfileRepository) {
        self.gameId = gameId
        self.repository = repository
    }

    public func load() async {
        await showCached(refreshing: true)
        await repository.refreshTrophies(gameId: gameId)
        await showCached(refreshing: false)
    }

    private func showCached(refreshing: Bool) async {
        var trophies: [Trophy] = []
        if let psnId = await repository.store.currentUser() {
            trophies = await repository.store.trophies(gameId: gameId, for: psnId)
        }
        state = trophies.isEmpty && refreshing ? .loading : .trophies(trophies.map(ListRow.init(trophy:)))
    }
}

@MainActor @Observable
public final class ProfileModel {
    public private(set) var summary: ProfileSummary?
    private let repository: ProfileRepository

    public init(repository: ProfileRepository) {
        self.repository = repository
    }

    public func load() async {
        await showCached()
        await repository.refreshProfileAndGames()
        await showCached()
    }

    private func showCached() async {
        guard let psnId = await repository.store.currentUser(),
              let profile = await repository.store.profile(for: psnId)
        else {
            summary = nil
            return
        }
        summary = ProfileSummary(profile: profile)
    }
}

@MainActor @Observable
public final class SwitchAccountModel {
    public private(set) var currentUser: String?
    public private(set) var isSwitching = false
    private let repository: ProfileRepository

    public init(repository: ProfileRepository) {
        self.repository = repository
    }

    public func load() async {
        currentUser = await repository.store.currentUser()
    }

    /// Returns false, changing nothing, when the entry is blank or can't be saved.
    public func switchAccount(to entry: String) async -> Bool {
        let psnId = entry.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !psnId.isEmpty, !isSwitching else { return false }

        isSwitching = true
        defer { isSwitching = false }
        do {
            try await repository.store.setCurrentUser(psnId)
        } catch {
            print("Couldn't save the PSN ID: \(error)")
            return false
        }
        currentUser = psnId
        await repository.refreshProfileAndGames()
        return true
    }
}
