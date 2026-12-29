package com.bruce32.psnprofileviewer.application

import android.util.Log
import com.bruce32.psnprofileviewer.database.ProfilePersistence
import com.bruce32.psnprofileviewer.provider.InstalledDataProvider
import com.bruce32.psnprofileviewer.provider.ProfileDataProvider
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.withContext

class ProfileRepository(
    private val provider: ProfileDataProvider? = InstalledDataProvider.get(),
    private val persistence: ProfilePersistence = ProfilePersistence.get()
) {

    val hasDataProvider = provider != null

    val profile = persistence.getProfile()

    val games = persistence.getGames()

    fun trophies(gameId: String) = persistence.getTrophies(gameId)

    suspend fun refreshProfileAndGames() {
        val currentUser = persistence.getCurrentUser().first() ?: return
        val result = load("profile and games") { it.profileAndGames(currentUser.psnId) } ?: return
        Log.d("Repository", "Insert profile ${result.profile}")
        persistence.insertProfile(result.profile)
        Log.d("Repository", "Insert ${result.games.size} games ${result.games}")
        persistence.insertGames(result.games)
    }

    suspend fun refreshTrophies(gameId: String) {
        val currentUser = persistence.getCurrentUser().first() ?: return
        val trophies = load("trophies for $gameId") { it.trophies(gameId, currentUser.psnId) } ?: return
        persistence.insertTrophies(trophies)
    }

    /** Returns null when there is no provider or it fails, so saved data stays in place. */
    private suspend fun <T> load(what: String, request: suspend (ProfileDataProvider) -> T): T? {
        val provider = provider ?: return null
        return try {
            withContext(Dispatchers.IO) { request(provider) }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            Log.e("Repository", "Couldn't load $what", e)
            null
        }
    }
}
