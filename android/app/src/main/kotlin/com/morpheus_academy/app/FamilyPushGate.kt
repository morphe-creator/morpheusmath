package com.morpheus_academy.app

import android.app.NotificationManager
import android.os.Build
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

/**
 * The legacy Flutter SharedPreferences backend stores "flutter."-prefixed keys
 * in FlutterSharedPreferences. No FCM component runs by manifest default on
 * upgrade/fresh install. Only persisted eligible classification can enable them.
 * This is client protection, not token revocation or legal guardian proof.
 */
internal object FamilyPushGate {
    private val components = listOf(
        "io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingReceiver",
        "com.google.firebase.iid.FirebaseInstanceIdReceiver",
        "io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService",
        "io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingBackgroundService",
        "com.google.firebase.messaging.FirebaseMessagingService"
    )
    fun canEnable(context: Context): Boolean = try {
        val band = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.family_age_band_v1", null)
        band == "age14to17" || band == "adult"
    } catch (_: Exception) { false }

    fun reconcile(context: Context): Boolean {
        val enable = canEnable(context)
        val pm = context.packageManager
        val state = if (enable) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        return try {
            // Clear any previously granted system notification proxy; eligible users
            // continue to receive through the ordinary FCM application receiver.
            if (!enable && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val notificationManager = context.getSystemService(NotificationManager::class.java)
                    ?: throw IllegalStateException("Notification service unavailable")
                notificationManager.setNotificationDelegate(null)
            }
            for (name in components) {
                pm.setComponentEnabledSetting(ComponentName(context.packageName, name),
                    state, PackageManager.DONT_KILL_APP)
            }
            components.all {
                pm.getComponentEnabledSetting(ComponentName(context.packageName, it)) == state
            }
        } catch (_: Exception) {
            // Never knowingly leave a partially enabled path after failure.
            components.forEach {
                try {
                    pm.setComponentEnabledSetting(ComponentName(context.packageName, it),
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
                } catch (_: Exception) {}
            }
            false
        }
    }
}
