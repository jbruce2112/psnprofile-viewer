package com.bruce32.psnprofileviewer.database

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class ProfileMigrationTest {

    @Test
    fun `saved data survives the upgrade from version 1`() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        createVersion1Database(context)

        // No destructive fallback here, so a schema mismatch fails the test.
        val database = Room.databaseBuilder(context, ProfileDatabase::class.java, NAME)
            .addMigrations(ProfileDatabase.MIGRATION_1_2)
            .build()

        val (user, profile, games) = runBlocking {
            val dao = database.profileDao()
            Triple(dao.getCurrentUser().first(), dao.getProfile().first(), dao.getGames().first())
        }
        database.close()

        assertEquals("someone", user?.psnId)
        assertEquals(246, profile?.level)
        assertEquals(629214, profile?.worldRank)
        assertEquals(listOf("game1"), games.map { it.id })
    }

    private fun createVersion1Database(context: Context) {
        val file = context.getDatabasePath(NAME)
        file.parentFile?.mkdirs()
        SQLiteDatabase.openOrCreateDatabase(file, null).use { db ->
            db.execSQL("CREATE TABLE `Profile` (`psnId` TEXT NOT NULL, `level` INTEGER NOT NULL, `avatarURL` TEXT NOT NULL, `levelProgressPercent` REAL NOT NULL, `totalTrophies` INTEGER NOT NULL, `totalPlatinum` INTEGER NOT NULL, `totalGold` INTEGER NOT NULL, `totalSilver` INTEGER NOT NULL, `totalBronze` INTEGER NOT NULL, `gamesPlayed` INTEGER NOT NULL, `completedGames` INTEGER NOT NULL, `completionPercent` REAL NOT NULL, `unearnedTrophies` INTEGER NOT NULL, `trophiesPerDay` REAL NOT NULL, `worldRank` INTEGER NOT NULL, `countryRank` INTEGER NOT NULL, PRIMARY KEY(`psnId`))")
            db.execSQL("CREATE TABLE `Game` (`name` TEXT NOT NULL, `coverURL` TEXT NOT NULL, `platform` TEXT NOT NULL, `platinum` INTEGER, `id` TEXT NOT NULL, `gold` INTEGER NOT NULL, `silver` INTEGER NOT NULL, `bronze` INTEGER NOT NULL, `completionPercent` REAL NOT NULL, `earnedTrophies` INTEGER NOT NULL, `totalTrophies` INTEGER NOT NULL, `playerPsnId` TEXT NOT NULL, PRIMARY KEY(`id`))")
            db.execSQL("CREATE TABLE `Trophy` (`name` TEXT NOT NULL, `description` TEXT NOT NULL, `grade` TEXT NOT NULL, `imageURL` TEXT NOT NULL, `earned` INTEGER NOT NULL, `gameId` TEXT NOT NULL, `playerPsnId` TEXT NOT NULL, `id` TEXT NOT NULL, PRIMARY KEY(`id`))")
            db.execSQL("CREATE TABLE `CurrentUser` (`psnId` TEXT NOT NULL, `id` INTEGER NOT NULL, PRIMARY KEY(`id`))")
            db.execSQL("INSERT INTO Profile VALUES ('someone', 246, 'https://example.com/a.png', 6.0, 1449, 19, 70, 218, 1142, 70, 14, 38.8, 1748, 0.52, 629214, 202971)")
            db.execSQL("INSERT INTO Game VALUES ('Some Game', 'https://example.com/g.png', 'PS4', 1, 'game1', 1, 2, 3, 50.0, 7, 14, 'someone')")
            db.execSQL("INSERT INTO CurrentUser VALUES ('someone', 1)")
            db.version = 1
        }
    }

    private companion object {
        const val NAME = "migration-test"
    }
}
