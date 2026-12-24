package com.bdaynabday.anyaudiobook

import android.os.Build
import android.os.Bundle
import android.view.View
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine

/** Shows the engine that audio_service keeps: the book goes on when this activity is gone. */
class MainActivity : AudioServiceActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Before Android 8 the navigation buttons are always white: a veil keeps them in sight
        // over a light surface.
        @Suppress("DEPRECATION")
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            window.navigationBarColor = 0x80000000.toInt()
        }
    }

    // Flutter's edge-to-edge mode starts at Android 10; before it, the app is laid out behind
    // the navigation bar here, again each time Flutter has set its own flags.
    @Suppress("DEPRECATION")
    override fun onPostResume() {
        super.onPostResume()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            window.decorView.systemUiVisibility =
                window.decorView.systemUiVisibility or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The engine may be the one an earlier activity had.
        if (!flutterEngine.plugins.has(BookPickerPlugin::class.java)) {
            flutterEngine.plugins.add(BookPickerPlugin())
        }
    }
}
