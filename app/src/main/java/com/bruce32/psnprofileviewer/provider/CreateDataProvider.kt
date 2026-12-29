package com.bruce32.psnprofileviewer.provider

import android.content.Context

/**
 * The one place to plug in a data source: return your [ProfileDataProvider] here.
 *
 * Called once, when the app starts. [context] is the application context. While this returns null,
 * the app opens but only says that no data provider is set up.
 */
@Suppress("UNUSED_PARAMETER")
fun createDataProvider(context: Context): ProfileDataProvider? = null
