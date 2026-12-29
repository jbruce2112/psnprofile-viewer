package com.bruce32.psnprofileviewer.provider

import com.bruce32.psnprofileviewer.model.ProfileAndGames
import com.bruce32.psnprofileviewer.model.Trophy

/**
 * Where the app gets its data. Return an implementation from [createDataProvider].
 *
 * Both functions are called on a background dispatcher and may block. Throw if the data can't be
 * loaded: the app logs the error and keeps showing what it has already saved.
 */
interface ProfileDataProvider {
    /**
     * Loads a player's stats and games.
     *
     * The app looks up saved data by PSN ID, so `profile.psnId` and each game's `playerPsnId`
     * must equal [psnId], ignoring case.
     */
    suspend fun profileAndGames(psnId: String): ProfileAndGames

    /**
     * Loads every trophy in a game, earned or not.
     *
     * [gameId] is the `id` this provider gave the game. Each trophy's `gameId` and `playerPsnId`
     * must equal the arguments (ignoring case for the PSN ID).
     */
    suspend fun trophies(gameId: String, psnId: String): List<Trophy>
}
