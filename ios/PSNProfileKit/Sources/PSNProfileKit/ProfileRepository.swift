import Foundation

/// Reads come from the store; refreshes fetch from the site and save to the store.
/// A failed refresh leaves the cached data in place, as in the Android app.
public struct ProfileRepository: Sendable {
    public let store: ProfileStore
    private let service: ProfileService

    public init(service: ProfileService, store: ProfileStore) {
        self.service = service
        self.store = store
    }

    /// Returns false when a refresh was attempted and failed.
    @discardableResult
    public func refreshProfileAndGames() async -> Bool {
        guard let psnId = await store.currentUser() else { return true }
        do {
            let result = try await service.profileAndGames(psnId: psnId)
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
        guard let psnId = await store.currentUser() else { return true }
        do {
            let trophies = try await service.trophies(gameId: gameId, psnId: psnId)
            // An empty result means the page could not be read; keep what we had.
            guard !trophies.isEmpty else { return false }
            try await store.save(trophies, gameId: gameId, for: psnId)
        } catch {
            print("Couldn't refresh trophies for \(gameId): \(error)")
            return false
        }
        return true
    }
}
