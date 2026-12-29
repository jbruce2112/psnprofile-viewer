package com.bruce32.psnprofileviewer.application

import android.app.Application
import com.bruce32.psnprofileviewer.database.ProfilePersistence
import com.bruce32.psnprofileviewer.provider.InstalledDataProvider

class PSNProfileViewerApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        ProfilePersistence.initialize(this)
        InstalledDataProvider.initialize(this)
    }
}
