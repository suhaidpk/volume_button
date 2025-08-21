package com.example.v_button   // 👈 IMPORTANT: must match your package name in android/app/build.gradle

import android.media.AudioManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "volume_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val audioManager = getSystemService(AUDIO_SERVICE) as AudioManager
            try {
                when (call.method) {
                    "volumeUp" -> {
                        audioManager.adjustVolume(
                            AudioManager.ADJUST_RAISE,
                            AudioManager.FLAG_SHOW_UI or AudioManager.FLAG_PLAY_SOUND
                        )
                        result.success(null)
                    }
                    "volumeDown" -> {
                        audioManager.adjustVolume(
                            AudioManager.ADJUST_LOWER,
                            AudioManager.FLAG_SHOW_UI or AudioManager.FLAG_PLAY_SOUND
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("AUDIO_ERROR", e.message, null)
            }
        }
    }
}
