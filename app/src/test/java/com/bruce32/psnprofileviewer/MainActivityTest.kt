package com.bruce32.psnprofileviewer

import android.graphics.Insets
import android.os.Looper
import android.view.View
import android.view.WindowInsets
import android.widget.TextView
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf

@RunWith(AndroidJUnit4::class)
class MainActivityTest {

    private lateinit var scenario: ActivityScenario<MainActivity>

    @Before
    fun setup() {
        scenario = ActivityScenario.launch(MainActivity::class.java)
    }

    @After
    fun tearDown() {
        scenario.close()
    }

    @Test
    fun `game list title is shown in toolbar on launch`() {
        scenario.onActivity {
            assertEquals("Games", it.supportActionBar?.title)
        }
    }

    @Test
    fun `app opens and says that no data provider is set up`() {
        val message = "No data provider is set up"
        val deadline = System.currentTimeMillis() + 5_000
        var shown = ""
        while (!shown.startsWith(message) && System.currentTimeMillis() < deadline) {
            Thread.sleep(50)
            shadowOf(Looper.getMainLooper()).idle()
            scenario.onActivity { shown = it.findViewById<TextView>(R.id.messageView).text.toString() }
        }
        assertTrue(shown, shown.startsWith(message))
    }

    @Test
    fun `content is kept clear of system bars`() {
        scenario.onActivity {
            dispatchInsets(it, WindowInsets.Type.systemBars(), Insets.of(10, 50, 20, 30))

            val container = it.findViewById<View>(R.id.fragment_container_view)
            assertEquals(50, it.findViewById<View>(R.id.status_bar_background).layoutParams.height)
            assertEquals(10, container.paddingLeft)
            assertEquals(20, container.paddingRight)
            assertEquals(30, container.paddingBottom)
        }
    }

    @Test
    fun `content is kept clear of keyboard`() {
        scenario.onActivity {
            dispatchInsets(it, WindowInsets.Type.ime(), Insets.of(0, 0, 0, 400))

            assertEquals(400, it.findViewById<View>(R.id.fragment_container_view).paddingBottom)
        }
    }

    private fun dispatchInsets(activity: MainActivity, type: Int, insets: Insets) {
        activity.findViewById<View>(R.id.content_layout).dispatchApplyWindowInsets(
            WindowInsets.Builder().setInsets(type, insets).build()
        )
    }
}
