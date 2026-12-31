package com.morpheus_academy.app

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.core.view.ViewCompat
import android.speech.SpeechRecognizer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        FamilyPushGate.reconcile(this)
        super.onCreate(savedInstanceState)
        // Keep the native window aligned with Flutter's explicit edge-to-edge
        // mode. Flutter consumes the insets; do not set a legacy cutout mode.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            }
        }
        enterImmersiveMode()
    }

    // Edge-to-edge remains enabled. Hide only the ordinary system bars, not
    // the desktop window caption or the display cutout / keyboard insets.
    private fun enterImmersiveMode() {
        val decor = window.decorView
        if (ViewCompat.getRootWindowInsets(decor)?.isVisible(WindowInsetsCompat.Type.ime()) == true) return
        val controller = WindowCompat.getInsetsController(window, decor)
        controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        controller.hide(WindowInsetsCompat.Type.statusBars() or WindowInsetsCompat.Type.navigationBars())
    }

    override fun onPostResume() {
        super.onPostResume()
        window.decorView.post { if (hasWindowFocus()) enterImmersiveMode() }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) window.decorView.post { if (hasWindowFocus()) enterImmersiveMode() }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mophe/family_push_gate")
            .setMethodCallHandler { call, result ->
                if (call.method == "reconcile") result.success(FamilyPushGate.reconcile(this))
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mophe/system_ui")
            .setMethodCallHandler { call, result ->
                if (call.method == "enterImmersive") {
                    enterImmersiveMode()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mophe/word_local_speech")
            .setMethodCallHandler { call, result ->
                if (call.method == "available") {
                    result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                        SpeechRecognizer.isOnDeviceRecognitionAvailable(this))
                } else {
                    result.notImplemented()
                }
            }
    }
}
