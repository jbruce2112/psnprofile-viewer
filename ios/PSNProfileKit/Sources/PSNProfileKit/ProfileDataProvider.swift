/// Where the app gets its data. Return an implementation from `makeDataProvider()` in the app.
///
/// Throw if the data can't be loaded: the app keeps showing what it has already saved, or says
/// that loading failed when there is nothing saved.
public protocol ProfileDataProvider: Sendable {
    /// Loads a player's stats and games.
    func profileAndGames(psnId: String) async throws -> ProfileAndGames

    /// Loads every trophy in a game, earned or not. `gameId` is the `id` this provider gave the game.
    func trophies(gameId: String, psnId: String) async throws -> [Trophy]
}
