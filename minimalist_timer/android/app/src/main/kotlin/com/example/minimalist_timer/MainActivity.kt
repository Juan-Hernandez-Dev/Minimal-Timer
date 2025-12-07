package com.example.minimalist_timer

import android.app.NotificationManager
import android.content.Context
import android.media.AudioManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val DND_CHANNEL = "com.minimalist_timer/dnd"
    private val VOLUME_CHANNEL = "com.minimalist_timer/volume"
    private var previousInterruptionFilter: Int? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // DND Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DND_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "enableDND" -> {
                    val wasEnabled = enableDND()
                    result.success(wasEnabled)
                }
                "disableDND" -> {
                    disableDND()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Volume Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOLUME_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getNotificationVolume" -> {
                    val volume = getNotificationVolume()
                    result.success(volume)
                }
                "setNotificationVolume" -> {
                    val volume = call.argument<Int>("volume")
                    if (volume != null) {
                        setNotificationVolume(volume)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Volume cannot be null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun enableDND(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (notificationManager.isNotificationPolicyAccessGranted) {
                // Save current state
                previousInterruptionFilter = notificationManager.currentInterruptionFilter
                val wasAlreadyEnabled = previousInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_PRIORITY ||
                                       previousInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_ALARMS ||
                                       previousInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_NONE

                // Enable DND (Priority only mode)
                notificationManager.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
                return wasAlreadyEnabled
            }
        }
        return false
    }

    private fun disableDND() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (notificationManager.isNotificationPolicyAccessGranted) {
                // Restore previous state or set to all
                val filterToSet = previousInterruptionFilter ?: NotificationManager.INTERRUPTION_FILTER_ALL
                notificationManager.setInterruptionFilter(filterToSet)
                previousInterruptionFilter = null
            }
        }
    }

    private fun getNotificationVolume(): Int {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        return audioManager.getStreamVolume(AudioManager.STREAM_NOTIFICATION)
    }

    private fun setNotificationVolume(volume: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_NOTIFICATION)
        val clampedVolume = volume.coerceIn(0, maxVolume)
        audioManager.setStreamVolume(
            AudioManager.STREAM_NOTIFICATION,
            clampedVolume,
            0 // No flags (silent change)
        )
    }
}
