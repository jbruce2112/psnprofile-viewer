package com.bruce32.psnprofileviewer.provider

import android.content.Context

object InstalledDataProvider {
    private var provider: ProfileDataProvider? = null

    fun initialize(context: Context) {
        provider = createDataProvider(context.applicationContext)
    }

    fun get() = provider
}
