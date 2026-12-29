package com.bruce32.psnprofileviewer.database

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import com.bruce32.psnprofileviewer.model.CurrentUser
import com.bruce32.psnprofileviewer.model.Game
import com.bruce32.psnprofileviewer.model.Profile
import com.bruce32.psnprofileviewer.model.Trophy

@Database(
    entities = [Profile::class, Game::class, Trophy::class, CurrentUser::class],
    version = 2,
    exportSchema = false
)
@TypeConverters(ProfileTypeConverters::class)
abstract class ProfileDatabase : RoomDatabase() {
    abstract fun profileDao(): ProfileDao

    companion object {
        /** Makes the ranks nullable. SQLite can't alter a column, so the table is rebuilt. */
        val MIGRATION_1_2 = object : Migration(1, 2) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL(
                    """
                    CREATE TABLE Profile_new (
                        psnId TEXT NOT NULL, level INTEGER NOT NULL, avatarURL TEXT NOT NULL,
                        levelProgressPercent REAL NOT NULL, totalTrophies INTEGER NOT NULL,
                        totalPlatinum INTEGER NOT NULL, totalGold INTEGER NOT NULL,
                        totalSilver INTEGER NOT NULL, totalBronze INTEGER NOT NULL,
                        gamesPlayed INTEGER NOT NULL, completedGames INTEGER NOT NULL,
                        completionPercent REAL NOT NULL, unearnedTrophies INTEGER NOT NULL,
                        trophiesPerDay REAL NOT NULL, worldRank INTEGER, countryRank INTEGER,
                        PRIMARY KEY(psnId)
                    )
                    """
                )
                val columns = "psnId, level, avatarURL, levelProgressPercent, totalTrophies, " +
                    "totalPlatinum, totalGold, totalSilver, totalBronze, gamesPlayed, " +
                    "completedGames, completionPercent, unearnedTrophies, trophiesPerDay, " +
                    "worldRank, countryRank"
                db.execSQL("INSERT INTO Profile_new ($columns) SELECT $columns FROM Profile")
                db.execSQL("DROP TABLE Profile")
                db.execSQL("ALTER TABLE Profile_new RENAME TO Profile")
            }
        }
    }
}
