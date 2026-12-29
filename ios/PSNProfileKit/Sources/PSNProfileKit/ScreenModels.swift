import Foundation
import Observation

/// Shown in place of data when the app is built without a provider and nothing is saved.
let noProviderMessage =
    "No data provider is set up, so there's nothing to load. See the project README for how to add one."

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
            state = !repository.hasDataProvider ? .empty(noProviderMessage) : .empty("Please enter a PSN ID on the Account tab to see your progress.")
            return
        }
        let games = await repository.store.games(for: psnId)
        if !games.isEmpty {
            state = .games(games.map(ListRow.init(game:)))
        } else if !repository.hasDataProvider {
            state = .empty(noProviderMessage)
        } else if refreshing {
            state = .loading
        } else if failed {
            state = .empty("Couldn't load games for \(psnId)")
        } else {
            state = .empty("Couldn't find any games for \(psnId)")
        }
    }
}

@MainActor @Observable
public final class TrophyListModel {
    public enum State: Equatable {
        case loading
        case failed(String)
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
        let succeeded = await repository.refreshTrophies(gameId: gameId)
        await showCached(refreshing: false, failed: !succeeded)
    }

    private func showCached(refreshing: Bool, failed: Bool = false) async {
        var trophies: [Trophy] = []
        if let psnId = await repository.store.currentUser() {
            trophies = await repository.store.trophies(gameId: gameId, for: psnId)
        }
        if trophies.isEmpty && !repository.hasDataProvider {
            state = .failed(noProviderMessage)
        } else if trophies.isEmpty && refreshing {
            state = .loading
        } else if trophies.isEmpty && failed {
            state = .failed("Couldn't load trophies")
        } else {
            state = .trophies(trophies.map(ListRow.init(trophy:)))
        }
    }
}

@MainActor @Observable
public final class ProfileModel {
    public private(set) var summary: ProfileSummary?
    /// Set when a refresh failed and there is nothing cached to show.
    public private(set) var errorMessage: String?
    private let repository: ProfileRepository

    public init(repository: ProfileRepository) {
        self.repository = repository
    }

    public func load() async {
        errorMessage = nil
        await showCached()
        let succeeded = await repository.refreshProfileAndGames()
        await showCached()
        if summary == nil && !repository.hasDataProvider {
            errorMessage = noProviderMessage
        } else if !succeeded && summary == nil {
            errorMessage = "Couldn't load your profile"
        }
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
