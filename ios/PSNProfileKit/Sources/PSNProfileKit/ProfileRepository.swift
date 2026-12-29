import Foundation

/// Reads come from the store; refreshes load from the data provider and save to the store.
/// A failed refresh leaves the cached data in place, as in the Android app.
public struct ProfileRepository: Sendable {
    public let store: ProfileStore
    private let provider: (any ProfileDataProvider)?

    public var hasDataProvider: Bool { provider != nil }

    public init(provider: (any ProfileDataProvider)?, store: ProfileStore) {
        self.provider = provider
        self.store = store
    }

    /// Returns false when a refresh was attempted and failed.
    @discardableResult
    public func refreshProfileAndGames() async -> Bool {
        guard let provider, let psnId = await store.currentUser() else { return true }
        do {
            let result = try await provider.profileAndGames(psnId: psnId)
            try await store.save(result, for: psnId)
        } catch {
            print("Couldn't refresh profile and games: \(error)")
            return false
        }
        return true
    }

    /// Returns false when a refresh was attempted and failed.
    @discardableResult
    public func refreshTrophies(gameId: String) async -> Bool {
        guard let provider, let psnId = await store.currentUser() else { return true }
        do {
            let trophies = try await provider.trophies(gameId: gameId, psnId: psnId)
            // Every game has trophies, so an empty result is a failure; keep what we had.
            guard !trophies.isEmpty else { return false }
            try await store.save(trophies, gameId: gameId, for: psnId)
        } catch {
            print("Couldn't refresh trophies for \(gameId): \(error)")
            return false
        }
        return true
    }
}
